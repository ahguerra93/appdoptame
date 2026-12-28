#!/usr/bin/env python3
"""Check AppDóptame workflow RPCs against hosted dev with test-account sessions."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta
import getpass
import json
import sys
import threading
import uuid

from check_dev_access import (
    Client,
    EMAILS,
    PNG,
    CheckFailed,
    exactly_one,
    get_fixture_pets,
    require,
)

DOCUMENT_TYPES = ("photo_with_id", "official_id")
WORKFLOW_SHELTER = "QA Workflow Shelter"
WORKFLOW_PET = "QA Workflow Pet"
SHELTER_REJECTION_REASON = "QA workflow: resubmit shelter registration"


def call_rpc(client, role, name, **params):
    status, body = client.request("POST", f"/rest/v1/rpc/{name}", role, params)
    require(status == 200, f"{role} {name} returned HTTP {status} ({error_code(body)})")
    return rpc_result(body, name)


def rpc_result(body, name):
    result = json.loads(body)
    if isinstance(result, list):
        result = exactly_one(result, f"{name} response")
    require(isinstance(result, dict), f"{name} returned an unexpected response")
    return result


def error_code(body):
    try:
        data = json.loads(body)
    except (ValueError, UnicodeError):
        return "unknown error"
    if isinstance(data, dict):
        code = data.get("code")
        if isinstance(code, str) and len(code) <= 10 and code.isalnum():
            return code
    return "unknown error"


def expect_rpc_error(client, role, name, expected_code, **params):
    status, body = client.request("POST", f"/rest/v1/rpc/{name}", role, params)
    code = error_code(body)
    expected_status = 403 if expected_code == "42501" else 400
    require(
        status == expected_status and code == expected_code,
        f"{role} {name}: expected HTTP {expected_status}/{expected_code}, got HTTP {status}/{code}",
    )


def upload_identity_images(client, role, verification_id, prefix):
    bucket = "identity-documents"
    paths = []
    for kind in DOCUMENT_TYPES:
        path = f"{client.ids[role]}/{verification_id}/{prefix}-{kind}.png"
        status, content = client.download(role, bucket, path)
        if status == 200:
            require(content == PNG, "Existing identity image is not the synthetic PNG")
        else:
            require(client.upload(role, bucket, path) in (200, 201), "Identity image upload failed")
        rows = client.rows(role, "identity_documents", select="object_key",
                           verification_id=f"eq.{verification_id}", document_type=f"eq.{kind}")
        if rows:
            require(exactly_one(rows, "identity document")["object_key"] == path,
                    "Existing identity document has a different path")
        else:
            require(client.change(role, "POST", "identity_documents", {
                "verification_id": verification_id, "document_type": kind,
                "provider": "supabase", "bucket": bucket, "object_key": path,
            }) == 201, "Identity image metadata insert failed")
        paths.append(path)
    return paths


def approve_shelter_identity(client, shelter_id):
    expect_rpc_error(client, "shelter-b", "start_shelter_identity", "42501", p_shelter_id=shelter_id)
    attempt = call_rpc(client, "shelter-a", "start_shelter_identity", p_shelter_id=shelter_id)
    verification_id = attempt["id"]
    require(attempt["shelter_id"] == shelter_id, "Identity attempt belongs to another registration")
    if attempt["status"] == "approved":
        return
    expect_rpc_error(client, "admin", "review_shelter", "22023", p_shelter_id=shelter_id, p_approved=True)
    bucket = "identity-documents"
    if attempt["status"] == "draft":
        paths = upload_identity_images(client, "shelter-a", verification_id, "qa-registration")
        require(client.download("admin", bucket, paths[0])[0] in (400, 403, 404),
                "Admin could read a draft identity file")
        call_rpc(client, "shelter-a", "submit_identity_verification", p_verification_id=verification_id)
    else:
        paths = upload_identity_images(client, "shelter-a", verification_id, "qa-registration")
    status, content = client.download("admin", bucket, paths[0])
    require(status == 200 and content == PNG, "Admin could not read the submitted identity file")
    require(client.download("shelter-b", bucket, paths[0])[0] in (400, 403, 404),
            "Another shelter could read the submitted identity file")
    expect_rpc_error(client, "shelter-a", "review_identity_verification", "42501",
                     p_verification_id=verification_id, p_approved=True)
    approved = call_rpc(client, "admin", "review_identity_verification",
                        p_verification_id=verification_id, p_approved=True)
    require(approved["status"] == "approved", "Identity approval failed")
    require(client.download("admin", bucket, paths[0])[0] in (400, 403, 404),
            "Admin could still read the identity file after review")


def check_identity_workflow(client):
    shelter = workflow_shelter(client)
    require(shelter["status"] == "pending", "Run this phase on a pending QA shelter registration")
    approve_shelter_identity(client, shelter["id"])
    print("PASS: request-scoped shelter identity approval and document access")


def shelter_notifications(client, shelter_id, status):
    rows = client.rows(
        "shelter-a", "notifications", select="data", event_type="eq.shelter_reviewed"
    )
    return [
        row for row in rows
        if row["data"].get("shelter_id") == shelter_id and row["data"].get("status") == status
    ]


def workflow_shelter(client):
    rows = client.rows(
        "shelter-a", "shelters", select="id,name,representative_id,status,reviewed_by,reviewed_at,rejection_reason",
        name=f"eq.{WORKFLOW_SHELTER}",
    )
    if not rows:
        code = client.change("shelter-a", "POST", "shelters", {
            "representative_id": client.ids["shelter-a"],
            "name": WORKFLOW_SHELTER,
            "contact_email": "qa-workflow-shelter@example.com",
            "phone": "+12025550103",
            "address": "Synthetic workflow address",
            "city": "Santa Cruz",
        })
        require(code == 201, f"Workflow shelter creation returned HTTP {code}")
        rows = client.rows(
            "shelter-a", "shelters", select="id,name,representative_id,status,reviewed_by,reviewed_at,rejection_reason",
            name=f"eq.{WORKFLOW_SHELTER}",
        )
    shelter = exactly_one(rows, "workflow shelter")
    require(shelter["representative_id"] == client.ids["shelter-a"],
            "Workflow shelter has an unexpected owner")
    return shelter


def check_shelter_workflow(client):
    shelter = workflow_shelter(client)
    shelter_id = shelter["id"]
    pet_data = {
        "shelter_id": shelter_id,
        "name": WORKFLOW_PET,
        "description": "Dedicated synthetic adoption workflow fixture",
        "age_group": "adult",
        "sex": "female",
        "size": "medium",
    }
    expect_rpc_error(client, "shelter-b", "review_shelter", "42501",
                     p_shelter_id=shelter_id, p_approved=True)
    expect_rpc_error(client, "shelter-b", "resubmit_shelter", "42501", p_shelter_id=shelter_id)
    require(not client.rows("shelter-b", "shelters", select="id", id=f"eq.{shelter_id}"),
            "Another shelter can read the workflow registration")

    if shelter["status"] == "pending" and not shelter_notifications(client, shelter_id, "rejected"):
        code = client.change("shelter-a", "POST", "pets", pet_data)
        require(code == 403, f"Pending shelter could create a pet (HTTP {code})")
        expect_rpc_error(client, "admin", "review_shelter", "22023",
                         p_shelter_id=shelter_id, p_approved=False)
        shelter = call_rpc(
            client, "admin", "review_shelter", p_shelter_id=shelter_id,
            p_approved=False, p_rejection_reason=SHELTER_REJECTION_REASON,
        )
        require(shelter["status"] == "rejected" and shelter["rejection_reason"] == SHELTER_REJECTION_REASON,
                "Shelter rejection was not recorded")
        require(call_rpc(
            client, "admin", "review_shelter", p_shelter_id=shelter_id,
            p_approved=False, p_rejection_reason=SHELTER_REJECTION_REASON,
        )["reviewed_at"] == shelter["reviewed_at"], "Repeated shelter rejection changed its timestamp")
    require(len(shelter_notifications(client, shelter_id, "rejected")) == 1,
            "Expected one shelter rejection notification")

    if shelter["status"] == "rejected":
        shelter = call_rpc(client, "shelter-a", "resubmit_shelter", p_shelter_id=shelter_id)
        require(shelter["status"] == "pending" and shelter["reviewed_at"] is None
                and shelter["reviewed_by"] is None and shelter["rejection_reason"] is None,
                "Resubmission did not reset the shelter review")
        require(call_rpc(client, "shelter-a", "resubmit_shelter",
                         p_shelter_id=shelter_id)["status"] == "pending",
                "Repeated resubmission did not reuse the pending registration")
    require(shelter["status"] in ("pending", "approved"), "Unexpected shelter review state")

    if shelter["status"] == "pending":
        approve_shelter_identity(client, shelter_id)
    approved = call_rpc(client, "admin", "review_shelter", p_shelter_id=shelter_id, p_approved=True)
    require(approved["status"] == "approved" and approved["reviewed_by"] == client.ids["admin"],
            "Shelter approval was not recorded")
    require(call_rpc(client, "admin", "review_shelter", p_shelter_id=shelter_id,
                     p_approved=True)["reviewed_at"] == approved["reviewed_at"],
            "Repeated shelter approval changed the timestamp")
    require(len(shelter_notifications(client, shelter_id, "approved")) == 1,
            "Expected one shelter approval notification")
    print("PASS: shelter review authorization, rejection, resubmission, approval, and notifications")

    pets = client.rows("shelter-a", "pets", select="id,listing_status,shelter_id",
                       shelter_id=f"eq.{shelter_id}", name=f"eq.{WORKFLOW_PET}")
    if not pets:
        code = client.change("shelter-a", "POST", "pets", pet_data)
        require(code == 201, f"Approved shelter could not create a pet (HTTP {code})")
        pets = client.rows("shelter-a", "pets", select="id,listing_status,shelter_id",
                           shelter_id=f"eq.{shelter_id}", name=f"eq.{WORKFLOW_PET}")
    pet = exactly_one(pets, "workflow pet")
    pet_id = pet["id"]
    require(pet["listing_status"] in ("draft", "listed", "archived"),
            "Workflow pet was already adopted. Run the publication test before adoption.")
    expect_rpc_error(client, "shelter-b", "set_pet_publication", "42501",
                     p_pet_id=pet_id, p_publish=True)
    expect_rpc_error(client, "adopter-a", "set_pet_publication", "42501",
                     p_pet_id=pet_id, p_publish=True)
    if pet["listing_status"] != "listed":
        require(not client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}"),
                "Unpublished pet appears in the catalog")
    listed = call_rpc(client, "shelter-a", "set_pet_publication", p_pet_id=pet_id, p_publish=True)
    require(listed["listing_status"] == "listed" and listed["published_at"],
            "Pet did not become listed")
    require(call_rpc(client, "shelter-a", "set_pet_publication", p_pet_id=pet_id,
                     p_publish=True)["published_at"] == listed["published_at"],
            "Repeated publication changed the timestamp")
    require(bool(client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}")),
            "Published pet missing from catalog")
    archived = call_rpc(client, "shelter-a", "set_pet_publication", p_pet_id=pet_id, p_publish=False)
    require(archived["listing_status"] == "archived", "Pet did not become archived")
    require(not client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}"),
            "Archived pet appears in the catalog")
    require(bool(client.rows("shelter-a", "pets", select="id", id=f"eq.{pet_id}")),
            "Owner lost access to archived pet")
    restored = call_rpc(client, "shelter-a", "set_pet_publication", p_pet_id=pet_id, p_publish=True)
    require(restored["listing_status"] == "listed"
            and bool(client.rows("adopter-b", "available_pets", select="id", id=f"eq.{pet_id}")),
            "Republished pet missing from catalog")
    print("PASS: publication authorization, listed visibility, unpublication, and republication")
    print("Dedicated QA shelter and pet retained for the adoption race.")


def adoption_test_pet(client, shelter_id):
    pet = exactly_one(
        client.rows("shelter-a", "pets", select="id,name,listing_status",
                    shelter_id=f"eq.{shelter_id}", name=f"eq.{WORKFLOW_PET}"),
        "workflow pet",
    )
    existing = [row for row in client.rpc("shelter-a", shelter_id) if row["pet_id"] == pet["id"]]
    if pet["listing_status"] == "listed" and not existing:
        return pet

    # A rerun uses a new synthetic pet, preserving prior workflow evidence.
    name = f"{WORKFLOW_PET} Retry {uuid.uuid4().hex[:12]}"
    code = client.change("shelter-a", "POST", "pets", {
        "shelter_id": shelter_id,
        "name": name,
        "description": "Dedicated synthetic adoption workflow fixture",
        "age_group": "adult",
        "sex": "female",
        "size": "medium",
    })
    require(code == 201, f"Retry pet creation returned HTTP {code}")
    pet = exactly_one(
        client.rows("shelter-a", "pets", select="id,name,listing_status",
                    shelter_id=f"eq.{shelter_id}", name=f"eq.{name}"),
        "retry workflow pet",
    )
    return call_rpc(client, "shelter-a", "set_pet_publication", p_pet_id=pet["id"], p_publish=True)


def adoption_row(client, role, request_id):
    return exactly_one(
        client.rows(role, "adoption_requests", select="*", id=f"eq.{request_id}"),
        f"{role} adoption request",
    )


def require_adoption_history(client, role, request_id, transitions):
    history = client.rows(
        role, "adoption_status_history", select="from_status,to_status",
        request_id=f"eq.{request_id}",
    )
    actual = [(row["from_status"], row["to_status"]) for row in history]
    require(len(actual) == len(transitions) and set(actual) == set(transitions),
            f"{role} adoption history has missing or duplicate transitions")


def require_adoption_notification(client, role, request_id, status):
    rows = client.rows(
        role, "notifications", select="data", event_type="eq.adoption_status_changed"
    )
    matches = [
        row for row in rows
        if row["data"].get("request_id") == request_id and row["data"].get("status") == status
    ]
    require(len(matches) == 1, f"{role} expected one {status} adoption notification")


def require_shelter_application_notice(client, request_id):
    rows = client.rows(
        "shelter-a", "notifications", select="data", event_type="eq.adoption_requested"
    )
    require(sum(row["data"].get("request_id") == request_id for row in rows) == 1,
            "Expected one shelter notification for each new request")


def check_review_deadline(request):
    require(request["approved_at"] and request["review_due_at"], "Acceptance timestamps are missing")
    approved_at = datetime.fromisoformat(request["approved_at"].replace("Z", "+00:00"))
    review_due_at = datetime.fromisoformat(request["review_due_at"].replace("Z", "+00:00"))
    require(review_due_at - approved_at == timedelta(days=14), "Review deadline is not 14 days")


def race_acceptances(client, second_session, first_id, second_id):
    require(client.tokens["shelter-a"] != second_session.tokens["shelter-a"],
            "The concurrency test requires two distinct authenticated shelter sessions")
    barrier = threading.Barrier(2, timeout=15)

    def accept(session, request_id):
        barrier.wait()
        return session.request(
            "POST", "/rest/v1/rpc/accept_adoption", "shelter-a", {"p_request_id": request_id},
        )

    with ThreadPoolExecutor(max_workers=2) as executor:
        first = executor.submit(accept, client, first_id)
        second = executor.submit(accept, second_session, second_id)
        results = [(first_id, *first.result()), (second_id, *second.result())]
    print("Race responses: " + ", ".join(f"HTTP {status}" for _, status, _ in results))
    winners = [(request_id, body) for request_id, status, body in results if status == 200]
    blocked = [(request_id, body) for request_id, status, body in results if status == 400]
    require(len(winners) == 1 and len(blocked) == 1 and error_code(blocked[0][1]) == "22023",
            "Concurrent acceptance did not return exactly one success and one reservation conflict")
    winner_id, body = winners[0]
    winner = rpc_result(body, "accept_adoption")
    require(winner["id"] == winner_id and winner["status"] == "in_progress",
            "Race winner has an unexpected adoption status")
    return winner, blocked[0][0]


def approve_application_identity(client, role, request_id):
    attempt = call_rpc(client, role, "start_adoption_identity", p_request_id=request_id)
    verification_id = attempt["id"]
    bucket = "identity-documents"
    paths = upload_identity_images(client, role, verification_id, "qa-adoption")
    require(call_rpc(client, role, "submit_identity_verification",
                     p_verification_id=verification_id)["status"] == "pending",
            "Adoption identity was not submitted")
    status, content = client.download("shelter-a", bucket, paths[0])
    require(status == 200 and content == PNG, "Reviewing shelter could not read the submitted image")
    require(client.download("admin", bucket, paths[0])[0] in (400, 403, 404),
            "Admin could read an adoption identity image")
    approved = call_rpc(client, "shelter-a", "review_adoption_identity",
                        p_request_id=request_id, p_verification_id=verification_id, p_approved=True)
    require(approved["status"] == "approved", "Shelter did not approve the adoption identity")
    require(client.download("shelter-a", bucket, paths[0])[0] in (400, 403, 404),
            "Shelter could still load the identity image after approval")
    return adoption_row(client, role, request_id)


def check_adoption_workflow(client, second_session):
    shelter = workflow_shelter(client)
    require(shelter["status"] == "approved", "Complete the shelter workflow first")
    pet = adoption_test_pet(client, shelter["id"])
    pet_id = pet["id"]
    print(f"Testing adoption on {pet['name']} ({pet_id})")
    require(bool(client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}")),
            "Workflow pet is not available")
    expect_rpc_error(client, "shelter-a", "submit_adoption_request", "22023", p_pet_id=pet_id)

    applicants = {}
    for role, consent in (("adopter-a", True), ("adopter-b", False)):
        request = call_rpc(client, role, "submit_adoption_request",
                           p_pet_id=pet_id, p_home_visit_consented=consent)
        require(request["status"] == "awaiting_verification" and request["verification_id"] is None,
                f"{role} application skipped request identity review")
        require(bool(request["home_visit_consented_at"]) == consent, f"{role} consent not recorded correctly")
        require(call_rpc(client, role, "submit_adoption_request", p_pet_id=pet_id)["id"] == request["id"],
                f"{role} retry created a duplicate open request")
        require(approve_application_identity(client, role, request["id"])["status"] == "pending",
                f"{role} verified application did not move to pending")
        require_shelter_application_notice(client, request["id"])
        applicants[request["id"]] = role
    first_id, second_id = applicants
    expected_ids = set(applicants)
    pending = [row for row in client.rpc("shelter-a", shelter["id"]) if row["pet_id"] == pet_id]
    require({row["request_id"] for row in pending} == expected_ids
            and all(row["status"] == "pending" for row in pending),
            "Shelter does not see both pending requests")
    expect_rpc_error(client, "shelter-b", "accept_adoption", "42501", p_request_id=first_id)
    expect_rpc_error(client, "adopter-a", "accept_adoption", "42501", p_request_id=first_id)
    print("PASS: multiple applications, scoped identity review, consent, and acceptance authorization")

    winner, loser_id = race_acceptances(client, second_session, first_id, second_id)
    winner_id = winner["id"]
    winner_role, loser_role = applicants[winner_id], applicants[loser_id]
    check_review_deadline(winner)
    require(adoption_row(client, winner_role, winner_id)["status"] == "in_progress"
            and adoption_row(client, loser_role, loser_id)["status"] == "pending",
            "Reservation did not preserve exactly one accepted request and one waiting request")
    require(not client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}"),
            "Reserved pet is still available")
    require(call_rpc(client, "shelter-a", "accept_adoption", p_request_id=winner_id)["approved_at"]
            == winner["approved_at"], "Repeated acceptance reset the 14-day clock")
    expect_rpc_error(client, "shelter-b", "submit_adoption_request", "22023", p_pet_id=pet_id)
    expect_rpc_error(client, "shelter-a", "set_pet_publication", "22023", p_pet_id=pet_id, p_publish=False)
    require_adoption_notification(client, winner_role, winner_id, "in_progress")
    print("PASS: simultaneous acceptance, single reservation, 14-day deadline, and blocked new applications")

    cancelled = call_rpc(client, "shelter-a", "cancel_adoption", p_request_id=winner_id)
    require(cancelled["status"] == "cancelled" and cancelled["closed_at"],
            "Cancellation did not close the accepted request")
    require(call_rpc(client, "shelter-a", "cancel_adoption", p_request_id=winner_id)["closed_at"]
            == cancelled["closed_at"], "Repeated cancellation changed its timestamp")
    require(bool(client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}")),
            "Cancellation did not release pet")
    require(adoption_row(client, loser_role, loser_id)["status"] == "pending",
            "Cancellation changed another pending request")
    require_adoption_notification(client, winner_role, winner_id, "cancelled")
    print("PASS: cancellation restores availability and preserves waiting applicants")

    third = call_rpc(client, "shelter-b", "submit_adoption_request", p_pet_id=pet_id)
    require(third["status"] == "awaiting_verification", "Released pet did not accept a new application")
    approve_application_identity(client, "shelter-b", third["id"])
    require_shelter_application_notice(client, third["id"])
    rejected = call_rpc(client, "shelter-a", "reject_adoption", p_request_id=third["id"])
    require(rejected["status"] == "rejected" and rejected["closed_at"], "Request was not rejected")
    require(call_rpc(client, "shelter-a", "reject_adoption", p_request_id=third["id"])["closed_at"]
            == rejected["closed_at"], "Repeated rejection changed its timestamp")
    require_adoption_notification(client, "shelter-b", third["id"], "rejected")

    replacement = call_rpc(client, winner_role, "submit_adoption_request", p_pet_id=pet_id)
    require(replacement["id"] != winner_id and replacement["status"] == "awaiting_verification",
            "Cancelled applicant could not submit a new request")
    approve_application_identity(client, winner_role, replacement["id"])
    require_shelter_application_notice(client, replacement["id"])
    accepted = call_rpc(client, "shelter-a", "accept_adoption", p_request_id=loser_id)
    check_review_deadline(accepted)
    complete = call_rpc(client, "shelter-a", "complete_adoption", p_request_id=loser_id)
    require(complete["status"] == "completed" and complete["closed_at"], "Adoption did not complete")
    require(call_rpc(client, "shelter-a", "complete_adoption", p_request_id=loser_id)["closed_at"]
            == complete["closed_at"], "Repeated completion changed its timestamp")
    closed = adoption_row(client, winner_role, replacement["id"])
    require(closed["status"] == "closed_unavailable" and closed["closed_at"],
            "Remaining waiting application was not closed")
    completed_pet = exactly_one(
        client.rows(loser_role, "pets", select="listing_status", id=f"eq.{pet_id}"),
        "adopted pet",
    )
    require(completed_pet["listing_status"] == "adopted", "Completed adoption did not mark pet adopted")
    require(not client.rows("adopter-a", "available_pets", select="id", id=f"eq.{pet_id}"),
            "Adopted pet appears in catalog")
    expect_rpc_error(client, "shelter-b", "submit_adoption_request", "22023", p_pet_id=pet_id)
    expect_rpc_error(client, "shelter-a", "set_pet_publication", "22023", p_pet_id=pet_id, p_publish=True)
    require_adoption_notification(client, loser_role, loser_id, "in_progress")
    require_adoption_notification(client, loser_role, loser_id, "completed")
    require_adoption_notification(client, winner_role, replacement["id"], "closed_unavailable")
    verified = [(None, "awaiting_verification"), ("awaiting_verification", "pending")]
    require_adoption_history(client, winner_role, winner_id,
                             [*verified, ("pending", "in_progress"), ("in_progress", "cancelled")])
    require_adoption_history(client, loser_role, loser_id,
                             [*verified, ("pending", "in_progress"), ("in_progress", "completed")])
    require_adoption_history(client, "shelter-b", third["id"], [*verified, ("pending", "rejected")])
    require_adoption_history(client, winner_role, replacement["id"],
                             [*verified, ("pending", "closed_unavailable")])
    print("PASS: rejection, completion, automatic closure, notifications, and status history")
    print("Synthetic adoption records retained for Flutter testing.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--phase", choices=("identity", "shelter", "adoption"), default="identity")
    parser.add_argument("--verbose", action="store_true",
                        help="Show request URLs, HTTP methods and response status codes")
    args = parser.parse_args()
    if not sys.stdin.isatty() or not sys.stderr.isatty():
        raise CheckFailed("Run in an interactive terminal to enter credentials without echoing.")
    key = getpass.getpass("Dev Supabase publishable key: ").strip()
    require(key.startswith("sb_publishable_"), "Use the dev publishable key (sb_publishable_...).")
    client = Client(key, verbose=args.verbose)
    second_session = Client(key, verbose=args.verbose) if args.phase == "adoption" else None
    for role, email in EMAILS.items():
        password = getpass.getpass(f"Password for {email}: ")
        client.login(role, password)
        if second_session is not None and role == "shelter-a":
            second_session.login(role, password)
            print("PASS: independent second shelter session")
        del password
    if args.phase == "identity":
        check_identity_workflow(client)
    elif args.phase == "shelter":
        check_shelter_workflow(client)
    else:
        check_adoption_workflow(client, second_session)
    print(f"All checks for {args.phase} workflow passed.")


if __name__ == "__main__":
    try:
        main()
    except (CheckFailed, KeyboardInterrupt) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        sys.exit(1)
