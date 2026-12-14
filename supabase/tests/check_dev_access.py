#!/usr/bin/env python3
"""Exercise the seeded AppDóptame dev project using real user sessions."""

import argparse
import base64
import getpass
import json
import socket
import ssl
import sys
import urllib.error
import urllib.parse
import urllib.request
import uuid

BASE_URL = "https://uaiqnxrokvqegmuczjrr.supabase.co"
EMAILS = {
    "adopter-a": "appdoptame-adopter-a@example.com",
    "adopter-b": "appdoptame-adopter-b@example.com",
    "shelter-a": "appdoptame-shelter-a@example.com",
    "shelter-b": "appdoptame-shelter-b@example.com",
    "admin": "appdoptame-admin@example.com",
}
PET_NAMES = ("QA Bimba", "QA Coco", "QA Luna", "QA Yali")
PET_NAME_FILTER = "in.(" + ",".join(json.dumps(name) for name in PET_NAMES) + ")"
PNG = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNQ6jgDAAJGAXf1GcCGAAAAAElFTkSuQmCC"
)


class CheckFailed(Exception):
    pass


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


class Client:
    def __init__(self, key, verbose=False):
        self.key = key
        self.verbose = verbose
        self.opener = urllib.request.build_opener(NoRedirect())
        self.tokens = {}
        self.ids = {}

    def request(self, method, path, role=None, data=None, content_type="application/json"):
        headers = {"apikey": self.key}
        if role is not None:
            headers["Authorization"] = f"Bearer {self.tokens[role]}"
        if data is not None:
            headers["Content-Type"] = content_type
            if not isinstance(data, bytes):
                data = json.dumps(data).encode()
        request = urllib.request.Request(
            BASE_URL + path, data=data, headers=headers, method=method
        )
        if self.verbose:
            print(f"REQUEST: {method} {request.full_url}", flush=True)
        try:
            with self.opener.open(request, timeout=30) as response:
                if self.verbose:
                    print(f"HTTP {response.status}", flush=True)
                return response.status, response.read()
        except urllib.error.HTTPError as error:
            with error:
                if self.verbose:
                    print(f"HTTP {error.code}", flush=True)
                return error.code, error.read()
        except urllib.error.URLError as error:
            reason = error.reason
            raise CheckFailed(
                f"{method} {request.full_url}: {network_error(reason)}"
            ) from None
        except TimeoutError:
            raise CheckFailed(f"{method} {request.full_url}: connection timed out") from None

    def login(self, role, password):
        status, body = self.request(
            "POST", "/auth/v1/token?grant_type=password",
            data={"email": EMAILS[role], "password": password},
        )
        require(status == 200, f"{role} sign-in returned HTTP {status}")
        session = json.loads(body)
        self.tokens[role] = session["access_token"]
        self.ids[role] = session["user"]["id"]
        print(f"PASS: {role} sign-in")

    def rows(self, role, table, **params):
        path = "/rest/v1/" + table + "?" + urllib.parse.urlencode(params)
        status, body = self.request("GET", path, role)
        require(status == 200, f"{role} GET {table} returned HTTP {status}")
        rows = json.loads(body)
        require(isinstance(rows, list), f"{table} returned an unexpected response")
        return rows

    def rpc(self, role, shelter_id):
        status, body = self.request(
            "POST", "/rest/v1/rpc/shelter_adoption_requests",
            role, {"shelter": shelter_id},
        )
        require(status == 200, f"{role} shelter endpoint returned HTTP {status}")
        return json.loads(body)

    def change(self, role, method, table, data=None, **params):
        path = "/rest/v1/" + table + "?" + urllib.parse.urlencode(params)
        return self.request(method, path, role, data)[0]

    def upload(self, role, bucket, path):
        return self.request(
            "POST", f"/storage/v1/object/{bucket}/{path}", role, PNG, "image/png"
        )[0]

    def download(self, role, bucket, path):
        return self.request("GET", f"/storage/v1/object/authenticated/{bucket}/{path}", role)

    def remove(self, role, bucket, path):
        return self.request("DELETE", f"/storage/v1/object/{bucket}/{path}", role)[0]


def require(condition, label):
    if not condition:
        raise CheckFailed(label)


def network_error(reason):
    if isinstance(reason, ssl.SSLCertVerificationError):
        return f"TLS certificate verification failed ({reason.verify_message})"
    if isinstance(reason, socket.gaierror):
        return f"DNS lookup failed ({reason.strerror})"
    if isinstance(reason, TimeoutError):
        return "connection timed out"
    if isinstance(reason, OSError) and reason.errno is not None:
        return f"connection failed ({type(reason).__name__}, errno {reason.errno})"
    return f"network connection failed ({type(reason).__name__})"


def exactly_one(rows, label):
    require(len(rows) == 1, f"Expected one {label}, found {len(rows)}")
    return rows[0]


def get_fixture_pets(client):
    pets = {}
    for suffix in ("a", "b"):
        for pet in client.rows(
            f"shelter-{suffix}", "pets", select="id,name,shelter_id,listing_status",
            name=PET_NAME_FILTER,
        ):
            pets[pet["name"]] = pet
    require(set(pets) == set(PET_NAMES), "Seeded pet records are missing")
    return pets


def check_api(client, pets):
    seeded_pet_ids = "in.(" + ",".join(pet["id"] for pet in pets.values()) + ")"
    for role, user_id in client.ids.items():
        profile = exactly_one(client.rows(role, "profiles", select="id"), f"{role} profile")
        require(profile["id"] == user_id, f"{role} profile ownership")
        for other_id in set(client.ids.values()) - {user_id}:
            require(not client.rows(role, "profiles", select="id", id=f"eq.{other_id}"),
                    f"{role} can read another user's profile")
    print("PASS: profile isolation for all five accounts")

    for role, pet_name in (("adopter-a", "QA Bimba"), ("adopter-b", "QA Coco")):
        favorites = client.rows(role, "favorites", select="profile_id,pet_id")
        require(all(row["profile_id"] == client.ids[role] for row in favorites),
                f"{role} can read another user's favorites")
        require(any(row["pet_id"] == pets[pet_name]["id"] for row in favorites),
                f"{role} seeded favorite missing")
    print("PASS: favorite isolation")

    for role in EMAILS:
        visible = client.rows(role, "pets", select="name",
                              name=PET_NAME_FILTER)
        expected = {"QA Bimba", "QA Coco"}
        if role == "shelter-a":
            expected.add("QA Luna")
        elif role == "shelter-b":
            expected.add("QA Yali")
        require({row["name"] for row in visible} == expected, f"{role} catalog visibility")
    print("PASS: listed and draft pet visibility")

    allowed_fields = {
        "request_id", "pet_id", "status", "created_at", "review_due_at",
        "applicant_first_name", "applicant_first_surname",
        "applicant_second_surname", "applicant_phone", "applicant_city",
    }
    adopter_b_verified = bool(client.rows(
        "adopter-b", "identity_verifications", select="id", status="eq.approved",
    ))
    for role, own, other in (
        ("shelter-a", "QA Bimba", "QA Coco"), ("shelter-b", "QA Coco", "QA Bimba")
    ):
        own_id = pets[own]["shelter_id"]
        other_id = pets[other]["shelter_id"]
        requests = [row for row in client.rpc(role, own_id) if row["pet_id"] == pets[own]["id"]]
        contacts = {("+12025550101", "Santa Cruz")}
        if role == "shelter-a" and adopter_b_verified:
            contacts.add(("+12025550102", "La Paz"))
        require(
            len(requests) == len(contacts)
            and all(set(row) == allowed_fields for row in requests)
            and {(row["applicant_phone"], row["applicant_city"]) for row in requests} == contacts,
            f"{role} applicant projection",
        )
        require(not client.rpc(role, other_id), f"{role} can read another shelter's requests")
        require(not client.rows(role, "adoption_requests", select="id", pet_id=seeded_pet_ids),
                f"{role} can read raw adoption requests")
    require(not client.rpc("adopter-a", pets["QA Bimba"]["shelter_id"]),
            "Adopter can access shelter review endpoint")
    print("PASS: shelter scope and minimized applicant contact data")

    require(len(client.rows("adopter-a", "adoption_requests", select="id", pet_id=seeded_pet_ids)) == 2,
            "Verified adopter request visibility")
    require(len(client.rows("adopter-b", "adoption_requests", select="id", pet_id=seeded_pet_ids)) == 1,
            "Unverified adopter request visibility")
    verified = exactly_one(client.rows("adopter-a", "identity_verifications", select="id,status",
                                       status="eq.approved"), "approved identity")
    pending_request = exactly_one(client.rows("adopter-a", "adoption_requests", select="id",
                                             pet_id=f"eq.{pets['QA Bimba']['id']}"),
                                  "pending adoption request")
    for role, table, row_id, status in (
        ("adopter-a", "identity_verifications", verified["id"], "approved"),
        ("adopter-a", "adoption_requests", pending_request["id"], "pending"),
        ("shelter-a", "shelters", pets["QA Bimba"]["shelter_id"], "approved"),
        ("admin", "identity_verifications", verified["id"], "approved"),
    ):
        # Use the current value so even an accidental grant cannot change the fixture state.
        code = client.change(role, "PATCH", table, {"status": status}, id=f"eq.{row_id}")
        require(code in (401, 403), f"{role} can directly update {table}.status (HTTP {code})")
    require(not client.rows("shelter-a", "identity_verifications", select="id",
                            id=f"eq.{verified['id']}"), "Shelter can read adopter identity")
    print("PASS: adoption isolation and server-controlled approval statuses")


def check_download(client, role, bucket, path, allowed):
    status, content = client.download(role, bucket, path)
    if allowed:
        require(status == 200 and content == PNG, f"{role} cannot download expected {bucket} image")
    else:
        require(status in (400, 401, 403, 404), f"{role} unexpectedly accessed {bucket} (HTTP {status})")


def check_storage(client, pets):
    suffix = uuid.uuid4().hex
    avatar = f"{client.ids['adopter-a']}/qa-access-{suffix}.png"
    cleanups = []
    try:
        status = client.upload("adopter-a", "avatars", avatar)
        require(status in (200, 201), f"Avatar upload returned HTTP {status}")
        cleanups.append(("adopter-a", "avatars", avatar, None))
        check_download(client, "adopter-a", "avatars", avatar, True)
        check_download(client, "adopter-b", "avatars", avatar, False)
        foreign_avatar = f"{client.ids['adopter-a']}/qa-denied-{suffix}.png"
        status = client.upload("adopter-b", "avatars", foreign_avatar)
        if status in (200, 201):
            cleanups.append(("adopter-a", "avatars", foreign_avatar, None))
        require(status in (400, 401, 403), f"Cross-account avatar upload returned HTTP {status}")
        print("PASS: avatar upload, download, and cross-account denial")

        for name in ("QA Bimba", "QA Luna"):
            pet_id = pets[name]["id"]
            path = f"{pet_id}/qa-access-{suffix}.png"
            status = client.upload("shelter-a", "pet-photos", path)
            require(status in (200, 201), f"Pet photo upload returned HTTP {status}")
            cleanups.append(("shelter-a", "pet-photos", path, "pet_photos"))
            existing = client.rows("shelter-a", "pet_photos", select="sort_order", pet_id=f"eq.{pet_id}")
            order = max((row["sort_order"] for row in existing), default=-1) + 1
            status = client.change("shelter-a", "POST", "pet_photos", {
                "pet_id": pet_id, "provider": "supabase", "bucket": "pet-photos",
                "object_key": path, "sort_order": order,
            })
            require(status == 201, f"Pet photo registration returned HTTP {status}")
            check_download(client, "shelter-a", "pet-photos", path, True)
            check_download(client, "adopter-a", "pet-photos", path, name == "QA Bimba")
            check_download(client, "shelter-b", "pet-photos", path, name == "QA Bimba")
        foreign_photo = f"{pets['QA Bimba']['id']}/qa-denied-{suffix}.png"
        status = client.upload("shelter-b", "pet-photos", foreign_photo)
        if status in (200, 201):
            cleanups.append(("shelter-a", "pet-photos", foreign_photo, None))
        require(status in (400, 401, 403), f"Cross-shelter photo upload returned HTTP {status}")
        print("PASS: listed and draft pet photo upload and download")
    finally:
        cleanup_failed = False
        for role, bucket, path, table in reversed(cleanups):
            if table:
                status = client.change(role, "DELETE", table, object_key=f"eq.{path}")
                if status not in (200, 204):
                    print(f"Cleanup failed for {bucket} metadata: HTTP {status}", file=sys.stderr)
                    cleanup_failed = True
            status = client.remove(role, bucket, path)
            if status not in (200, 204):
                print(f"Cleanup failed for {bucket}/{path}: HTTP {status}", file=sys.stderr)
                cleanup_failed = True
        require(not cleanup_failed, "Temporary Storage cleanup failed.")


def check_identity(client, stage):
    role = "adopter-b"
    attempts = client.rows(role, "identity_verifications", select="id,status")
    expected = ("draft",) if stage == "draft" else ("pending", "approved")
    verification = exactly_one(
        [attempt for attempt in attempts if attempt["status"] in expected],
        f"Adopter B {stage} verification",
    )
    check_identity_images(client, verification["id"], stage)


def check_identity_images(client, verification_id, stage):
    role = "adopter-b"
    for document in ("photo_with_id", "official_id"):
        path = f"{client.ids[role]}/{verification_id}/qa-access-{document}.png"
        bucket = "identity-documents"
        if stage == "draft":
            status, current = client.download(role, bucket, path)
            if status != 200:
                upload_status = client.upload(role, bucket, path)
                require(upload_status in (200, 201), f"Identity upload returned HTTP {upload_status}")
            else:
                require(current == PNG, "Existing identity test image has different contents")
            metadata = client.rows(role, "identity_documents", select="object_key",
                                   verification_id=f"eq.{verification_id}", document_type=f"eq.{document}")
            if metadata:
                require(exactly_one(metadata, "identity metadata")["object_key"] == path,
                        "Existing identity document points to a different image")
            else:
                code = client.change(role, "POST", "identity_documents", {
                    "verification_id": verification_id, "document_type": document,
                    "provider": "supabase", "bucket": bucket, "object_key": path,
                })
                require(code == 201, f"Identity metadata registration returned HTTP {code}")
        check_download(client, role, bucket, path, True)
        check_download(client, "admin", bucket, path, stage == "reviewed")
        for other in ("adopter-a", "shelter-a", "shelter-b"):
            check_download(client, other, bucket, path, False)
    print(f"PASS: identity image access in {stage} stage")
    if stage == "draft":
        print("Synthetic ID images are retained for the submitted-image check.")


def check_account_access(client):
    path = "/rest/v1/rpc/current_account_access"
    status, _ = client.request("POST", path, data={})
    require(status in (401, 403), f"Anonymous account access check returned HTTP {status}")
    print("PASS: anonymous account access check denied")
    for role in EMAILS:
        status, body = client.request("POST", path, role, data={})
        require(status == 200, f"{role} account access check returned HTTP {status}")
        access = json.loads(body)
        require(
            isinstance(access, dict)
            and access.keys() == {"can_manage_shelters", "is_admin"}
            and access["can_manage_shelters"] is role.startswith("shelter-")
            and access["is_admin"] is (role == "admin"),
            f"{role} account access flags did not match expectations",
        )
        print(f"PASS: {role} account access")


INVENTORY_FIXTURES = {
    "shelter-a": ("QA Shelter A", [("QA Bimba", "listed"), ("QA Luna", "draft")]),
    "shelter-b": ("QA Shelter B", [("QA Coco", "listed"), ("QA Yali", "draft")]),
}


def check_shelter_inventory(client):
    for role, (name, expected_pets) in INVENTORY_FIXTURES.items():
        shelters = client.rows(role, "shelters", **{
            "select": "id,name,pets(id,name,age_group,listing_status)",
            "representative_id": f"eq.{client.ids[role]}",
            "status": "eq.approved",
            "order": "created_at.asc,id.asc",
            "limit": 1,
            "pets.listing_status": "in.(listed,draft)",
            "pets.order": "name.asc,id.asc",
            "pets.offset": 0,
            "pets.limit": 100,
        })
        shelter = exactly_one(shelters, f"{role} inventory shelter")
        require(shelter["name"] == name, f"{role} returned the wrong shelter")
        actual = [(pet["name"], pet["listing_status"]) for pet in shelter["pets"]]
        require(actual == expected_pets, f"{role} returned an unexpected inventory")
        print(f"PASS: {role} sees its expected listed and draft pets")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--phase", choices=("account-access", "shelter-inventory", "api", "storage", "identity-draft", "identity-reviewed"),
                        default="api")
    parser.add_argument("--verbose", action="store_true",
                        help="Show request URLs, HTTP methods and response status codes")
    args = parser.parse_args()
    if not sys.stdin.isatty() or not sys.stderr.isatty():
        raise CheckFailed("Run in an interactive terminal to enter credentials without echoing.")
    key = getpass.getpass("Dev Supabase publishable key: ").strip()
    require(key.startswith("sb_publishable_"), "Use the dev publishable key (sb_publishable_...).")
    client = Client(key, verbose=args.verbose)
    roles = INVENTORY_FIXTURES if args.phase == "shelter-inventory" else EMAILS
    for role in roles:
        email = EMAILS[role]
        client.login(role, getpass.getpass(f"Password for {email}: "))
    if args.phase == "account-access":
        check_account_access(client)
    elif args.phase == "shelter-inventory":
        check_shelter_inventory(client)
    elif args.phase == "api":
        check_api(client, get_fixture_pets(client))
    elif args.phase == "storage":
        check_storage(client, get_fixture_pets(client))
    else:
        check_identity(client, "draft" if args.phase == "identity-draft" else "reviewed")
    print("All checks for this phase passed.")


if __name__ == "__main__":
    try:
        main()
    except (CheckFailed, KeyboardInterrupt) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        sys.exit(1)
