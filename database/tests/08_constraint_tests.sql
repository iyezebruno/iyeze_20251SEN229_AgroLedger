/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/tests/08_constraint_tests.sql
*/

-- 1. UNIQUE violation (duplicate cooperative name -> ORA-00001)
INSERT INTO cooperative (coop_name, district, sector)
SELECT coop_name, district, sector
FROM cooperative
WHERE ROWNUM = 1;

-- 2. CHECK violation (negative or zero unit price -> ORA-02290)
INSERT INTO crop (crop_name, crop_category, unit_price_rwf)
VALUES ('Test Invalid Crop', 'GRAIN', -500);

-- 3. CHECK violation (negative harvest quantity -> ORA-02290)
INSERT INTO harvest_delivery (coop_id, member_id, season_code, crop_id, harvest_date, harvest_qty_kg, quality_grade)
SELECT coop_id, member_id, season_code, crop_id, SYSDATE, -10, 'STANDARD'
FROM harvest_delivery
WHERE ROWNUM = 1;

-- 4. FOREIGN KEY violation (non-existent cooperative ID -> ORA-02291)
INSERT INTO harvest_delivery (coop_id, member_id, season_code, crop_id, harvest_date, harvest_qty_kg, quality_grade)
SELECT 999999, member_id, season_code, crop_id, SYSDATE, 25, 'STANDARD'
FROM harvest_delivery
WHERE ROWNUM = 1;

-- 5. NOT NULL violation (missing required crop_name -> ORA-01400)
INSERT INTO crop (crop_name, crop_category, unit_price_rwf)
VALUES (NULL, 'GRAIN', 1000);

-- 6. READ-ONLY view protection test (DML on read-only view -> ORA-42399)
UPDATE vw_crop_catalog_ro
SET unit_price_rwf = unit_price_rwf + 10
WHERE ROWNUM = 1;

ROLLBACK;
