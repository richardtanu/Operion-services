-- Turns a COPY of the local dev database into the SIT starting data for
-- Supabase: the stores, HQ's categories and types, the real items and
-- suppliers, the units with the parts fitted to them, and the store's
-- settings. Every transaction and every test record goes.
--
-- Run it on a copy, never on the dev database itself (README.md, "SIT on
-- Render and Supabase", has the commands). Written 25 Dec 2026 from what the
-- dev database held that day; re-check the test names below before reusing
-- it on a later copy.

BEGIN;

-- 1. Every transaction, so SIT starts from a clean history: requests,
--    limits, purchases, orders, receipts, stock movements and counts,
--    expenses, alerts, photos (their files are on the laptop, not in R2),
--    work orders and service events.
TRUNCATE notifications, uploads, expenses,
    stock_adjustment_status_history, stock_adjustments, stock_movements,
    goods_receipt_items, goods_receipts,
    realisasi_status_history, realisasi_items, realisasis,
    purchase_request_status_history, purchase_request_items, purchase_requests,
    purchase_request_authorization_status_history, purchase_request_authorization_items,
    purchase_request_authorizations,
    purchase_order_status_history, purchase_order_items, purchase_orders,
    service_event_parts, service_events, work_orders, maintenance_schedules,
    part_condition_history, barcode_allocations, user_roles, user_profiles;

-- 2. Barcoded pieces: only those fitted to a unit. The others were scanned
--    in or taken by tests.
DELETE FROM part_instances WHERE installed_unit_part_id IS NULL;

-- 3. The test unit, "AK TESTING" (its notes say TESTING DATA).
DELETE FROM part_instances WHERE installed_unit_part_id IN (
    SELECT up.id FROM airsoft_unit_parts up
    JOIN airsoft_units u ON u.id = up.airsoft_unit_id
    WHERE u.serial_number = 'JBR9999');
DELETE FROM airsoft_unit_parts WHERE airsoft_unit_id IN (
    SELECT id FROM airsoft_units WHERE serial_number = 'JBR9999');
DELETE FROM airsoft_units WHERE serial_number = 'JBR9999';

-- 4. Test items, and the two test stores with everything of theirs.
CREATE TEMP TABLE test_tenants AS
    SELECT id FROM tenants WHERE code IN ('FRANCHISE_HQ', 'OUTLET_2');
CREATE TEMP TABLE test_parts AS
    SELECT id FROM parts
    WHERE name IN ('PART1', 'a test1', 'Cylinder Head Mushroom Test 2', 'Green Gas Test Can',
                   'Case2 Clamp Test', 'Case5 No Data Test', 'Case9 Gas ConvFactor')
       OR tenant_id IN (SELECT id FROM test_tenants);

DELETE FROM part_instances WHERE part_id IN (SELECT id FROM test_parts);
DELETE FROM airsoft_unit_parts WHERE part_id IN (SELECT id FROM test_parts);
UPDATE parts SET catalog_part_id = NULL WHERE catalog_part_id IN (SELECT id FROM test_parts);
DELETE FROM parts WHERE id IN (SELECT id FROM test_parts);

DELETE FROM part_type WHERE tenant_id IN (SELECT id FROM test_tenants);
DELETE FROM part_categories WHERE tenant_id IN (SELECT id FROM test_tenants);
DELETE FROM suppliers WHERE tenant_id IN (SELECT id FROM test_tenants);
DELETE FROM maintenance_rule WHERE tenant_id IN (SELECT id FROM test_tenants);

-- 5. Suppliers: HQ itself (the franchise centre, needed for orders to HQ)
--    and Tokopedia. The others had test names.
DELETE FROM suppliers WHERE NOT (franchise_centre OR name = 'Tokopedia');

-- 6. People: only the HQ super admin, still locked. Its first password comes
--    from BOOTSTRAP_ADMIN_EMAIL / BOOTSTRAP_ADMIN_PASSWORD on the server;
--    SIT's people are then added in the app, with real names.
UPDATE users SET deactivated_by = NULL;
DELETE FROM users WHERE email <> 'tanugraha.richard@gmail.com';

DELETE FROM tenants WHERE id IN (SELECT id FROM test_tenants) AND parent_id IS NOT NULL;
DELETE FROM tenants WHERE id IN (SELECT id FROM test_tenants);

-- 7. Empty shelves: the stock counts came from test purchases and scans.
--    SIT fills them the real way, with goods receipts or an approved count.
UPDATE parts SET current_stock = 0;

COMMIT;
