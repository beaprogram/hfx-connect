-- Sample data for the public demonstration only. Applied when APP_DEMO_DATA=true (see
-- FlywayMigrationConfig); never part of the real schema in db/migration.
--
-- Every service, address, phone number and email here is invented. Street names are real Halifax
-- streets so the map looks plausible; the numbers and organizations are not. Phone numbers use the
-- 555-01xx range reserved for fiction, and email addresses use example.org.
--
-- Repeatable and idempotent: Flyway re-runs it when this file changes, and every insert skips rows
-- that already exist, so a re-run never duplicates or overwrites anything.

INSERT INTO categories (name, normalized_name, slug, description) VALUES
    ('Food Support', 'food support', 'food-support', 'Food banks, community meals and grocery programs.'),
    ('Housing and Shelter', 'housing and shelter', 'housing-and-shelter', 'Emergency shelter, housing help and tenant support.'),
    ('Health Care', 'health care', 'health-care', 'Clinics and community health services.'),
    ('Mental Health', 'mental health', 'mental-health', 'Counselling, peer support and crisis lines.'),
    ('Legal Help', 'legal help', 'legal-help', 'Free or low-cost legal information and advice.'),
    ('Employment', 'employment', 'employment', 'Job search, training and workplace programs.'),
    ('Newcomer Services', 'newcomer services', 'newcomer-services', 'Settlement help, language classes and orientation.'),
    ('Youth Programs', 'youth programs', 'youth-programs', 'Drop-in centres, tutoring and activities for young people.'),
    ('Seniors', 'seniors', 'seniors', 'Programs and support for older adults.'),
    ('Learning and Libraries', 'learning and libraries', 'learning-and-libraries', 'Free learning spaces, computers and classes.')
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '26d829f1-9743-52a8-9a67-caa2fa4b76b0'::uuid, c.id, 'Harbourview Community Pantry', 'harbourview-community-pantry', 'Sample listing for the demo. Weekly grocery hampers and fresh produce. Bring any piece of ID.', '2200 Gottingen St', 'Halifax', 'NS',
    'B3K 3B4', '902-555-0100', 'harbourview0@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5883, 44.6563), 4326)::geography
FROM categories c WHERE c.slug = 'food-support'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '26d829f1-9743-52a8-9a67-caa2fa4b76b0'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '26d829f1-9743-52a8-9a67-caa2fa4b76b0'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'b300d17f-6505-5e56-9fe5-9a8f38feb282'::uuid, c.id, 'North End Supper Table', 'north-end-supper-table', 'Sample listing for the demo. Hot community supper five evenings a week. No registration needed.', '2445 Agricola St', 'Halifax', 'NS',
    'B3K 4C1', '902-555-0101', 'north1@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5946, 44.6571), 4326)::geography
FROM categories c WHERE c.slug = 'food-support'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'b300d17f-6505-5e56-9fe5-9a8f38feb282'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '17:00', TIME '20:00', FALSE), ('TUESDAY', TIME '17:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '17:00', TIME '20:00', FALSE), ('THURSDAY', TIME '17:00', TIME '20:00', FALSE), ('FRIDAY', TIME '17:00', TIME '20:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'b300d17f-6505-5e56-9fe5-9a8f38feb282'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '08ab3d56-53bf-5392-8804-9b6c3f088420'::uuid, c.id, 'Dartmouth Shared Kitchen', 'dartmouth-shared-kitchen', 'Sample listing for the demo. Community meals and a teaching kitchen with cooking classes.', '95 Portland St', 'Dartmouth', 'NS',
    'B2Y 1H5', '902-555-0102', 'dartmouth2@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5713, 44.6682), 4326)::geography
FROM categories c WHERE c.slug = 'food-support'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '08ab3d56-53bf-5392-8804-9b6c3f088420'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '08ab3d56-53bf-5392-8804-9b6c3f088420'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '191805a4-8dad-5f05-8595-1180f9bce38b'::uuid, c.id, 'Spryfield Fresh Food Market', 'spryfield-fresh-food-market', 'Sample listing for the demo. Low-cost produce market on Saturday mornings.', '16 Dentith Rd', 'Halifax', 'NS',
    'B3R 2H9', '902-555-0103', 'spryfield3@example.org', 'LOW_COST', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.6118, 44.6127), 4326)::geography
FROM categories c WHERE c.slug = 'food-support'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '191805a4-8dad-5f05-8595-1180f9bce38b'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', NULL::time, NULL::time, TRUE), ('TUESDAY', NULL::time, NULL::time, TRUE), ('WEDNESDAY', NULL::time, NULL::time, TRUE), ('THURSDAY', NULL::time, NULL::time, TRUE), ('FRIDAY', NULL::time, NULL::time, TRUE), ('SATURDAY', TIME '09:00', TIME '13:00', FALSE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '191805a4-8dad-5f05-8595-1180f9bce38b'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '3b1587de-e5df-5d7b-ae61-e6e73a66f648'::uuid, c.id, 'Sackville Family Food Bank', 'sackville-family-food-bank', 'Sample listing for the demo. Monthly food bank visits for families in the Sackville area.', '50 Cobequid Rd', 'Lower Sackville', 'NS',
    'B4C 2N1', '902-555-0104', 'sackville4@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.6782, 44.7746), 4326)::geography
FROM categories c WHERE c.slug = 'food-support'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '3b1587de-e5df-5d7b-ae61-e6e73a66f648'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '3b1587de-e5df-5d7b-ae61-e6e73a66f648'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '9d61deb1-b1c5-5c90-a248-e87d57fa646f'::uuid, c.id, 'Brunswick Street Overnight Shelter', 'brunswick-street-overnight-shelter', 'Sample listing for the demo. Overnight beds for adults, with lockers and showers. Open past midnight.', '2170 Brunswick St', 'Halifax', 'NS',
    'B3K 2Y9', '902-555-0105', 'brunswick5@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5839, 44.6526), 4326)::geography
FROM categories c WHERE c.slug = 'housing-and-shelter'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '9d61deb1-b1c5-5c90-a248-e87d57fa646f'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '19:00', TIME '07:00', FALSE), ('TUESDAY', TIME '19:00', TIME '07:00', FALSE), ('WEDNESDAY', TIME '19:00', TIME '07:00', FALSE), ('THURSDAY', TIME '19:00', TIME '07:00', FALSE), ('FRIDAY', TIME '19:00', TIME '07:00', FALSE), ('SATURDAY', TIME '19:00', TIME '07:00', FALSE), ('SUNDAY', TIME '19:00', TIME '07:00', FALSE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '9d61deb1-b1c5-5c90-a248-e87d57fa646f'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'cc9cda8d-7d44-577c-b7d0-565c89e50f7b'::uuid, c.id, 'Harbour Tenant Help Desk', 'harbour-tenant-help-desk', 'Sample listing for the demo. Help with leases, repairs and residential tenancy applications.', '5670 Spring Garden Rd', 'Halifax', 'NS',
    'B3J 1H6', '902-555-0106', 'harbour6@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5823, 44.6427), 4326)::geography
FROM categories c WHERE c.slug = 'housing-and-shelter'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'cc9cda8d-7d44-577c-b7d0-565c89e50f7b'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'cc9cda8d-7d44-577c-b7d0-565c89e50f7b'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '3d764625-8119-5c4a-8da9-190bdcb7307e'::uuid, c.id, 'Cole Harbour Housing Outreach', 'cole-harbour-housing-outreach', 'Sample listing for the demo. Outreach workers who help people find and keep housing.', '1000 Cole Harbour Rd', 'Dartmouth', 'NS',
    'B2V 1E8', '902-555-0107', 'cole7@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.4979, 44.6728), 4326)::geography
FROM categories c WHERE c.slug = 'housing-and-shelter'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '3d764625-8119-5c4a-8da9-190bdcb7307e'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '3d764625-8119-5c4a-8da9-190bdcb7307e'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'b59dc048-17c3-513f-b97b-86db3536b314'::uuid, c.id, 'Bedford Youth Housing Hub', 'bedford-youth-housing-hub', 'Sample listing for the demo. Transitional housing referrals for people aged 16 to 24.', '1650 Bedford Hwy', 'Bedford', 'NS',
    'B4A 1E6', '902-555-0108', 'bedford8@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.6553, 44.7232), 4326)::geography
FROM categories c WHERE c.slug = 'housing-and-shelter'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'b59dc048-17c3-513f-b97b-86db3536b314'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'b59dc048-17c3-513f-b97b-86db3536b314'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '34e1377a-61db-591b-866f-db3dff1b77d9'::uuid, c.id, 'Quinpool Walk-In Clinic', 'quinpool-walk-in-clinic', 'Sample listing for the demo. Walk-in primary care. Bring a Nova Scotia health card if you have one.', '6100 Quinpool Rd', 'Halifax', 'NS',
    'B3L 1A3', '902-555-0109', 'quinpool9@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5967, 44.6467), 4326)::geography
FROM categories c WHERE c.slug = 'health-care'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '34e1377a-61db-591b-866f-db3dff1b77d9'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '08:00', TIME '20:00', FALSE), ('TUESDAY', TIME '08:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '08:00', TIME '20:00', FALSE), ('THURSDAY', TIME '08:00', TIME '20:00', FALSE), ('FRIDAY', TIME '08:00', TIME '20:00', FALSE), ('SATURDAY', TIME '10:00', TIME '16:00', FALSE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '34e1377a-61db-591b-866f-db3dff1b77d9'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '3e5dbe9c-3131-5243-ac01-329f91c0f5c2'::uuid, c.id, 'Dartmouth Community Health Centre', 'dartmouth-community-health-centre', 'Sample listing for the demo. Nurses, dietitians and chronic disease programs.', '45 Alderney Dr', 'Dartmouth', 'NS',
    'B2Y 2N6', '902-555-0110', 'dartmouth10@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5666, 44.6655), 4326)::geography
FROM categories c WHERE c.slug = 'health-care'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '3e5dbe9c-3131-5243-ac01-329f91c0f5c2'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '3e5dbe9c-3131-5243-ac01-329f91c0f5c2'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'a5cd920f-f8ab-5cd0-af96-8f1d9393f95d'::uuid, c.id, 'Clayton Park Dental Day', 'clayton-park-dental-day', 'Sample listing for the demo. Low-cost dental checkups on Thursdays, sliding scale.', '278 Lacewood Dr', 'Halifax', 'NS',
    'B3M 3N8', '902-555-0111', 'clayton11@example.org', 'LOW_COST', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.6544, 44.6624), 4326)::geography
FROM categories c WHERE c.slug = 'health-care'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'a5cd920f-f8ab-5cd0-af96-8f1d9393f95d'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', NULL::time, NULL::time, TRUE), ('TUESDAY', NULL::time, NULL::time, TRUE), ('WEDNESDAY', NULL::time, NULL::time, TRUE), ('THURSDAY', TIME '10:00', TIME '15:00', FALSE), ('FRIDAY', NULL::time, NULL::time, TRUE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'a5cd920f-f8ab-5cd0-af96-8f1d9393f95d'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '945f60ae-b849-54b9-91fa-0df9fd672ab4'::uuid, c.id, 'Fairview Sexual Health Clinic', 'fairview-sexual-health-clinic', 'Sample listing for the demo. Confidential testing, contraception and information.', '3681 Dutch Village Rd', 'Halifax', 'NS',
    'B3N 2A3', '902-555-0112', 'fairview12@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.6233, 44.6623), 4326)::geography
FROM categories c WHERE c.slug = 'health-care'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '945f60ae-b849-54b9-91fa-0df9fd672ab4'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '945f60ae-b849-54b9-91fa-0df9fd672ab4'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'd7d5a3f4-7c02-558f-8e2a-535f004530cd'::uuid, c.id, 'Harbour Peer Support Circle', 'harbour-peer-support-circle', 'Sample listing for the demo. Drop-in peer support groups led by trained volunteers.', '1588 Barrington St', 'Halifax', 'NS',
    'B3J 1Z6', '902-555-0113', 'harbour13@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5745, 44.6464), 4326)::geography
FROM categories c WHERE c.slug = 'mental-health'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'd7d5a3f4-7c02-558f-8e2a-535f004530cd'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '17:00', TIME '20:00', FALSE), ('TUESDAY', TIME '17:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '17:00', TIME '20:00', FALSE), ('THURSDAY', TIME '17:00', TIME '20:00', FALSE), ('FRIDAY', TIME '17:00', TIME '20:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'd7d5a3f4-7c02-558f-8e2a-535f004530cd'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'ea6e056b-a398-51f2-8b72-9f41ecffcb04'::uuid, c.id, 'Northwest Arm Counselling Collective', 'northwest-arm-counselling-collective', 'Sample listing for the demo. Short-term counselling with fees based on income.', '6080 Young St', 'Halifax', 'NS',
    'B3K 5L2', '902-555-0114', 'northwest14@example.org', 'LOW_COST', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.6001, 44.6588), 4326)::geography
FROM categories c WHERE c.slug = 'mental-health'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'ea6e056b-a398-51f2-8b72-9f41ecffcb04'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'ea6e056b-a398-51f2-8b72-9f41ecffcb04'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '7d896ded-ca00-5e59-a008-cbbb5dd13ed3'::uuid, c.id, 'Dartmouth Wellness Drop-In', 'dartmouth-wellness-drop-in', 'Sample listing for the demo. Space to talk, rest and connect with a support worker.', '277 Pleasant St', 'Dartmouth', 'NS',
    'B2Y 3S2', '902-555-0115', 'dartmouth15@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5506, 44.6578), 4326)::geography
FROM categories c WHERE c.slug = 'mental-health'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '7d896ded-ca00-5e59-a008-cbbb5dd13ed3'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '7d896ded-ca00-5e59-a008-cbbb5dd13ed3'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'fb8d99b5-7303-5aac-873c-b8325f12a2f4'::uuid, c.id, 'Student Legal Clinic (Sample)', 'student-legal-clinic-sample', 'Sample listing for the demo. Law students under supervision help with small claims, tenancy and benefits.', '6061 University Ave', 'Halifax', 'NS',
    'B3H 4R2', '902-555-0116', 'student16@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5917, 44.6366), 4326)::geography
FROM categories c WHERE c.slug = 'legal-help'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'fb8d99b5-7303-5aac-873c-b8325f12a2f4'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'fb8d99b5-7303-5aac-873c-b8325f12a2f4'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '05ef0b33-164a-51f4-9092-cca55e578338'::uuid, c.id, 'Community Legal Information Line', 'community-legal-information-line', 'Sample listing for the demo. General legal information and referrals by phone or in person.', '5475 Spring Garden Rd', 'Halifax', 'NS',
    'B3J 3T2', '902-555-0117', 'community17@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5774, 44.642), 4326)::geography
FROM categories c WHERE c.slug = 'legal-help'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '05ef0b33-164a-51f4-9092-cca55e578338'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '05ef0b33-164a-51f4-9092-cca55e578338'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '3b7dc4e2-aeff-5a70-a22a-3fa953ee50b6'::uuid, c.id, 'Burnside Job Connect', 'burnside-job-connect', 'Sample listing for the demo. Resume help, job boards and employer hiring events.', '200 Ilsley Ave', 'Dartmouth', 'NS',
    'B3B 1V1', '902-555-0118', 'burnside18@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5788, 44.7068), 4326)::geography
FROM categories c WHERE c.slug = 'employment'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '3b7dc4e2-aeff-5a70-a22a-3fa953ee50b6'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '3b7dc4e2-aeff-5a70-a22a-3fa953ee50b6'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '8ae14539-572c-5cbf-a4f3-e1cf97275e34'::uuid, c.id, 'Halifax Trades Pathway', 'halifax-trades-pathway', 'Sample listing for the demo. Pre-apprenticeship training in carpentry and electrical work.', '5685 Leeds St', 'Halifax', 'NS',
    'B3K 2T3', '902-555-0119', 'halifax19@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5917, 44.6604), 4326)::geography
FROM categories c WHERE c.slug = 'employment'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '8ae14539-572c-5cbf-a4f3-e1cf97275e34'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '8ae14539-572c-5cbf-a4f3-e1cf97275e34'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'bc9f42fc-8e04-5e41-b770-896654f3eaf9'::uuid, c.id, 'Downtown Digital Skills Lab', 'downtown-digital-skills-lab', 'Sample listing for the demo. Free classes in spreadsheets, email and online job applications.', '1855 Granville St', 'Halifax', 'NS',
    'B3J 1Y1', '902-555-0120', 'downtown20@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5737, 44.6484), 4326)::geography
FROM categories c WHERE c.slug = 'employment'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'bc9f42fc-8e04-5e41-b770-896654f3eaf9'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'bc9f42fc-8e04-5e41-b770-896654f3eaf9'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '03856d2a-e73f-5068-8538-460ffc8d1350'::uuid, c.id, 'Welcome Centre for Newcomers', 'welcome-centre-for-newcomers', 'Sample listing for the demo. Settlement help, interpreters and community orientation.', '7071 Bayers Rd', 'Halifax', 'NS',
    'B3L 2C2', '902-555-0121', 'welcome21@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.611, 44.6559), 4326)::geography
FROM categories c WHERE c.slug = 'newcomer-services'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '03856d2a-e73f-5068-8538-460ffc8d1350'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '03856d2a-e73f-5068-8538-460ffc8d1350'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '682c724c-7fea-5d0d-a515-9d22e6e664d7'::uuid, c.id, 'Harbour English Conversation Club', 'harbour-english-conversation-club', 'Sample listing for the demo. Relaxed English conversation practice twice a week.', '2021 Brunswick St', 'Halifax', 'NS',
    'B3K 2Y5', '902-555-0122', 'harbour22@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.58, 44.65), 4326)::geography
FROM categories c WHERE c.slug = 'newcomer-services'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '682c724c-7fea-5d0d-a515-9d22e6e664d7'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '17:00', TIME '20:00', FALSE), ('TUESDAY', TIME '17:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '17:00', TIME '20:00', FALSE), ('THURSDAY', TIME '17:00', TIME '20:00', FALSE), ('FRIDAY', TIME '17:00', TIME '20:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '682c724c-7fea-5d0d-a515-9d22e6e664d7'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'caea0fb6-f6b3-5cbb-be33-9a141b4029e1'::uuid, c.id, 'Dartmouth Newcomer Family Network', 'dartmouth-newcomer-family-network', 'Sample listing for the demo. Family activities and parent support for newcomers.', '60 Queen St', 'Dartmouth', 'NS',
    'B2Y 1G4', '902-555-0123', 'dartmouth23@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5683, 44.6693), 4326)::geography
FROM categories c WHERE c.slug = 'newcomer-services'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'caea0fb6-f6b3-5cbb-be33-9a141b4029e1'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', NULL::time, NULL::time, TRUE), ('TUESDAY', NULL::time, NULL::time, TRUE), ('WEDNESDAY', NULL::time, NULL::time, TRUE), ('THURSDAY', NULL::time, NULL::time, TRUE), ('FRIDAY', NULL::time, NULL::time, TRUE), ('SATURDAY', TIME '09:00', TIME '13:00', FALSE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'caea0fb6-f6b3-5cbb-be33-9a141b4029e1'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'c867d251-8280-55e1-a7ac-f54ca21674bb'::uuid, c.id, 'North End Youth Drop-In', 'north-end-youth-drop-in', 'Sample listing for the demo. After-school space with games, snacks and homework help.', '2525 Gottingen St', 'Halifax', 'NS',
    'B3K 3C2', '902-555-0124', 'north24@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5926, 44.659), 4326)::geography
FROM categories c WHERE c.slug = 'youth-programs'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'c867d251-8280-55e1-a7ac-f54ca21674bb'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '15:00', TIME '19:00', FALSE), ('TUESDAY', TIME '15:00', TIME '19:00', FALSE), ('WEDNESDAY', TIME '15:00', TIME '19:00', FALSE), ('THURSDAY', TIME '15:00', TIME '19:00', FALSE), ('FRIDAY', TIME '15:00', TIME '19:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'c867d251-8280-55e1-a7ac-f54ca21674bb'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'c8f47004-a2af-5e29-9d55-eb17204161cf'::uuid, c.id, 'Spryfield Teen Tutoring', 'spryfield-teen-tutoring', 'Sample listing for the demo. Volunteer tutors for students in grades 7 to 12.', '300 Herring Cove Rd', 'Halifax', 'NS',
    'B3R 1V8', '902-555-0125', 'spryfield25@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.6011, 44.6198), 4326)::geography
FROM categories c WHERE c.slug = 'youth-programs'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'c8f47004-a2af-5e29-9d55-eb17204161cf'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '15:00', TIME '19:00', FALSE), ('TUESDAY', TIME '15:00', TIME '19:00', FALSE), ('WEDNESDAY', TIME '15:00', TIME '19:00', FALSE), ('THURSDAY', TIME '15:00', TIME '19:00', FALSE), ('FRIDAY', TIME '15:00', TIME '19:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'c8f47004-a2af-5e29-9d55-eb17204161cf'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'd1b94fd8-b35f-509e-9664-1e31720ffec0'::uuid, c.id, 'Sackville Youth Sports Night', 'sackville-youth-sports-night', 'Sample listing for the demo. Free basketball and soccer evenings for ages 12 to 18.', '1 Sackville Dr', 'Lower Sackville', 'NS',
    'B4C 2R2', '902-555-0126', 'sackville26@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.687, 44.7701), 4326)::geography
FROM categories c WHERE c.slug = 'youth-programs'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'd1b94fd8-b35f-509e-9664-1e31720ffec0'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '17:00', TIME '20:00', FALSE), ('TUESDAY', TIME '17:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '17:00', TIME '20:00', FALSE), ('THURSDAY', TIME '17:00', TIME '20:00', FALSE), ('FRIDAY', TIME '17:00', TIME '20:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'd1b94fd8-b35f-509e-9664-1e31720ffec0'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '5e2e52e9-728f-5bac-bf5a-69aad77cef7c'::uuid, c.id, 'Seniors Social Club Halifax', 'seniors-social-club-halifax', 'Sample listing for the demo. Coffee mornings, cards and gentle exercise.', '5531 Bilby St', 'Halifax', 'NS',
    'B3K 1V3', '902-555-0127', 'seniors27@example.org', 'LOW_COST', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.5957, 44.6612), 4326)::geography
FROM categories c WHERE c.slug = 'seniors'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '5e2e52e9-728f-5bac-bf5a-69aad77cef7c'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '5e2e52e9-728f-5bac-bf5a-69aad77cef7c'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '1d7deb6b-7851-5a68-90fa-719e6e7265ef'::uuid, c.id, 'Dartmouth Seniors Tech Help', 'dartmouth-seniors-tech-help', 'Sample listing for the demo. One-on-one help with phones, tablets and video calls.', '135 Ochterloney St', 'Dartmouth', 'NS',
    'B2Y 4P7', '902-555-0128', 'dartmouth28@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5651, 44.6658), 4326)::geography
FROM categories c WHERE c.slug = 'seniors'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '1d7deb6b-7851-5a68-90fa-719e6e7265ef'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', NULL::time, NULL::time, TRUE), ('TUESDAY', NULL::time, NULL::time, TRUE), ('WEDNESDAY', NULL::time, NULL::time, TRUE), ('THURSDAY', TIME '10:00', TIME '15:00', FALSE), ('FRIDAY', NULL::time, NULL::time, TRUE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '1d7deb6b-7851-5a68-90fa-719e6e7265ef'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '4eab6ee4-f371-5064-9bd5-c0ec813d9375'::uuid, c.id, 'Bedford Seniors Ride Program', 'bedford-seniors-ride-program', 'Sample listing for the demo. Volunteer drivers for medical appointments and shopping.', '1600 Bedford Hwy', 'Bedford', 'NS',
    'B4A 1E8', '902-555-0129', 'bedford29@example.org', 'LOW_COST', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.654, 44.7215), 4326)::geography
FROM categories c WHERE c.slug = 'seniors'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '4eab6ee4-f371-5064-9bd5-c0ec813d9375'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '09:00', TIME '17:00', FALSE), ('TUESDAY', TIME '09:00', TIME '17:00', FALSE), ('WEDNESDAY', TIME '09:00', TIME '17:00', FALSE), ('THURSDAY', TIME '09:00', TIME '17:00', FALSE), ('FRIDAY', TIME '09:00', TIME '17:00', FALSE), ('SATURDAY', NULL::time, NULL::time, TRUE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '4eab6ee4-f371-5064-9bd5-c0ec813d9375'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT '013fd527-535e-54b8-a9ac-ebe48cc43fc3'::uuid, c.id, 'Harbour Learning Commons', 'harbour-learning-commons', 'Sample listing for the demo. Study space, public computers and free workshops.', '5440 Spring Garden Rd', 'Halifax', 'NS',
    'B3J 1E9', '902-555-0130', 'harbour30@example.org', 'FREE', 'VERIFIED', now(),
    ST_SetSRID(ST_MakePoint(-63.5776, 44.6425), 4326)::geography
FROM categories c WHERE c.slug = 'learning-and-libraries'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT '013fd527-535e-54b8-a9ac-ebe48cc43fc3'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '08:00', TIME '20:00', FALSE), ('TUESDAY', TIME '08:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '08:00', TIME '20:00', FALSE), ('THURSDAY', TIME '08:00', TIME '20:00', FALSE), ('FRIDAY', TIME '08:00', TIME '20:00', FALSE), ('SATURDAY', TIME '10:00', TIME '16:00', FALSE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = '013fd527-535e-54b8-a9ac-ebe48cc43fc3'::uuid)
ON CONFLICT DO NOTHING;

INSERT INTO resources (id, category_id, name, slug, description, address_line_1, city, province,
    postal_code, phone, email, cost_type, verification_status, last_verified_at, location)
SELECT 'd9e572ba-f055-5041-8bbc-7b77d082fb75'::uuid, c.id, 'Woodlawn Study Hall', 'woodlawn-study-hall', 'Sample listing for the demo. Quiet study rooms and free printing for students.', '31 Eisener Blvd', 'Dartmouth', 'NS',
    'B2W 0J1', '902-555-0131', 'woodlawn31@example.org', 'FREE', 'UNVERIFIED', NULL,
    ST_SetSRID(ST_MakePoint(-63.525, 44.675), 4326)::geography
FROM categories c WHERE c.slug = 'learning-and-libraries'
ON CONFLICT DO NOTHING;

INSERT INTO resource_operating_hours (resource_id, day_of_week, opens_at, closes_at, closed)
SELECT 'd9e572ba-f055-5041-8bbc-7b77d082fb75'::uuid, h.day, h.opens, h.closes, h.closed
FROM (VALUES ('MONDAY', TIME '08:00', TIME '20:00', FALSE), ('TUESDAY', TIME '08:00', TIME '20:00', FALSE), ('WEDNESDAY', TIME '08:00', TIME '20:00', FALSE), ('THURSDAY', TIME '08:00', TIME '20:00', FALSE), ('FRIDAY', TIME '08:00', TIME '20:00', FALSE), ('SATURDAY', TIME '10:00', TIME '16:00', FALSE), ('SUNDAY', NULL::time, NULL::time, TRUE)) AS h(day, opens, closes, closed)
WHERE EXISTS (SELECT 1 FROM resources WHERE id = 'd9e572ba-f055-5041-8bbc-7b77d082fb75'::uuid)
ON CONFLICT DO NOTHING;
