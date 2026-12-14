/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/tests/09_cascade_tests.sql
*/

-- A. Test ON DELETE CASCADE (harvest_delivery -> delivery_input)
-- Pick a delivery_id that has rows in delivery_input, count child rows, delete the delivery, and re-check.
SELECT COUNT(*) AS child_rows_before
FROM delivery_input
WHERE delivery_id = (SELECT MIN(delivery_id) FROM delivery_input);

DELETE FROM harvest_delivery
WHERE delivery_id = (SELECT MIN(delivery_id) FROM delivery_input);

SELECT COUNT(*) AS remaining_matching_delivery_inputs
FROM delivery_input di
WHERE NOT EXISTS (
    SELECT 1 FROM harvest_delivery hd WHERE hd.delivery_id = di.delivery_id
);

ROLLBACK;

-- B. Test ON DELETE SET NULL (supplier -> input_item)
-- Create a temporary supplier + input_item, delete the supplier, and check supplier_id becomes NULL.
INSERT INTO supplier (supplier_name) VALUES ('TEMP_TEST_SUPPLIER_999');

INSERT INTO input_item (supplier_id, input_name)
SELECT supplier_id, 'TEMP_TEST_INPUT_999'
FROM supplier
WHERE supplier_name = 'TEMP_TEST_SUPPLIER_999';

DELETE FROM supplier
WHERE supplier_name = 'TEMP_TEST_SUPPLIER_999';

SELECT input_name, supplier_id
FROM input_item
WHERE input_name = 'TEMP_TEST_INPUT_999';

ROLLBACK;

-- C. Test NO ACTION / default restrict (parent with child rows -> ORA-02292)
-- Expected to fail with ORA-02292 when a cooperative/season/crop already has deliveries.
DELETE FROM cooperative
WHERE coop_id IN (SELECT DISTINCT coop_id FROM harvest_delivery);

ROLLBACK;
