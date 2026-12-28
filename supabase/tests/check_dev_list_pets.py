#!/usr/bin/env python3
"""Hosted Edge Function checks. Never print signed URLs, tokens or passwords."""
import argparse
import getpass
import json
import sys
import urllib.parse
import urllib.request
import uuid

from check_dev_access import BASE_URL, EMAILS, PNG, CheckFailed, Client, get_fixture_pets, require


def invoke(client, role, body, expected=200):
    status, raw = client.request('POST', '/functions/v1/list-pets', role, body)
    require(status == expected, f'list-pets returned HTTP {status}, expected {expected}')
    return json.loads(raw)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verbose', action='store_true')
    args = parser.parse_args()
    key = getpass.getpass('Dev Supabase publishable key: ').strip()
    require(key.startswith('sb_publishable_'), 'Use only the dev publishable key')
    client = Client(key, args.verbose)
    invoke(client, None, {}, 401)
    for role in ('adopter-a', 'shelter-a', 'shelter-b'):
        client.login(role, getpass.getpass(f'Password for {EMAILS[role]}: '))
    fixtures = get_fixture_pets(client)
    bimba, luna, coco = (fixtures[n] for n in ('QA Bimba', 'QA Luna', 'QA Coco'))
    sid = bimba['shelter_id']
    filters = {'shelter_id': sid, 'size': 'medium', 'sex': 'female', 'age_group': ['adult']}
    catalog = invoke(client, 'adopter-a', filters)
    require(bimba['id'] in {p['id'] for p in catalog['pets']}, 'Bimba missing from filtered catalog')
    require(all(p['shelter_id'] == sid and p['size'] == 'medium' and p['sex'] == 'female' and p['age_group'] == 'adult' and p['listing_status'] == 'listed' for p in catalog['pets']), 'Catalog filter mismatch')
    require(luna['id'] not in {p['id'] for p in catalog['pets']}, 'Draft leaked')
    require(coco['id'] not in {p['id'] for p in catalog['pets']}, 'Wrong shelter leaked')
    males = invoke(client, 'adopter-a', {'shelter_id': sid, 'sex': 'male', 'size': 'medium', 'age_group': 'adult'})
    require(bimba['id'] not in {p['id'] for p in males['pets']} and all(p['sex'] == 'male' for p in males['pets']), 'Sex filter mismatch')
    invoke(client, 'adopter-a', {'size': 'invalid'}, 400)
    invoke(client, 'adopter-a', {'page_size': 51}, 400)
    invoke(client, 'adopter-a', {'listing_status': 'draft'}, 400)
    print('PASS: catalog filters, draft exclusion and input validation')
    inventory = {'scope': 'shelter', 'shelter_id': sid}
    owned = invoke(client, 'shelter-a', inventory)
    require({bimba['id'], luna['id']} <= {p['id'] for p in owned['pets']}, 'Own inventory incomplete')
    require(all(p['shelter_id'] == sid for p in owned['pets']), 'Unexpected shelter inventory')
    invoke(client, 'adopter-a', inventory, 403)
    invoke(client, 'shelter-b', inventory, 403)
    first = invoke(client, 'shelter-a', {**inventory, 'page_size': 1})
    second = invoke(client, 'shelter-a', {**inventory, 'page_size': 1, 'page': 1})
    require(first['has_more'] and len(first['pets']) == len(second['pets']) == 1 and first['pets'][0]['id'] != second['pets'][0]['id'], 'Pagination mismatch')
    print('PASS: inventory ownership, scope and pagination')
    created = []
    try:
        for pet in (bimba, luna):
            existing = client.rows('shelter-a', 'pet_photos', select='object_key,sort_order', pet_id=f"eq.{pet['id']}", order='sort_order.asc')
            if existing:
                cover = existing[0]['object_key']
                synthetic = False
            else:
                cover = f"{pet['id']}/qa-list-pets-{uuid.uuid4().hex}.png"
                require(client.upload('shelter-a', 'pet-photos', cover) in (200, 201), 'QA cover upload failed')
                created.append(cover)
                require(client.change('shelter-a', 'POST', 'pet_photos', {'pet_id': pet['id'], 'provider': 'supabase', 'bucket': 'pet-photos', 'object_key': cover, 'sort_order': 0}) == 201, 'QA cover registration failed')
                synthetic = True
            role = 'adopter-a' if pet is bimba else 'shelter-a'
            body = filters if pet is bimba else {**inventory, 'listing_status': 'draft'}
            result = invoke(client, role, body)
            match = next((p for p in result['pets'] if p['id'] == pet['id']), None)
            require(match is not None and len(match['photos']) == 1, 'Expected one cover photo')
            photo = match['photos'][0]
            require(photo['object_key'] == cover and photo['url'] and photo['expires_at'], 'Cover signing failed')
            url = urllib.parse.urlparse(photo['url'])
            require(url.scheme == 'https' and url.netloc == urllib.parse.urlparse(BASE_URL).netloc and url.path.startswith('/storage/v1/object/sign/pet-photos/'), 'Unexpected signed URL origin')
            # Do not pass signed URLs to Client.request because verbose logs show request URLs.
            try:
                with client.opener.open(urllib.request.Request(photo['url']), timeout=30) as response:
                    data = response.read()
                    require(response.status == 200 and bool(data) and (not synthetic or data == PNG), 'Signed image content mismatch')
            except OSError:
                raise CheckFailed('Signed image download failed') from None
        unauthorised = invoke(client, 'shelter-b', {'shelter_id': sid})
        require(luna['id'] not in {p['id'] for p in unauthorised['pets']}, 'Private draft leaked in catalog')
        print('PASS: signed listed and owned draft cover image downloads')
    finally:
        for path in reversed(created):
            require(client.change('shelter-a', 'DELETE', 'pet_photos', object_key=f'eq.{path}') in (200, 204), 'QA metadata cleanup failed')
            require(client.remove('shelter-a', 'pet-photos', path) in (200, 204), 'QA photo cleanup failed')
    print('All list-pets hosted checks passed.')


if __name__ == '__main__':
    try:
        main()
    except (CheckFailed, KeyboardInterrupt) as error:
        print(f'FAIL: {error}', file=sys.stderr)
        sys.exit(1)
