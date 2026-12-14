/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/dml/07_load_tables.sql
*/

-- 1. COOPERATIVE
INSERT INTO cooperative (coop_name, district, sector)
SELECT DISTINCT
    s.coop_name,
    NVL(s.district, 'Kigali'),
    NVL(s.sector, 'Nyarugenge')
FROM stg_harvest_data s
WHERE s.coop_name IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM cooperative c WHERE c.coop_name = s.coop_name
  );

-- 2. MEMBER
INSERT INTO member (member_alias, member_phone_masked, member_gender)
SELECT DISTINCT
    s.member_alias,
    MAX(s.member_phone_masked),
    MAX(s.member_gender)
FROM stg_harvest_data s
WHERE s.member_alias IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM member m WHERE m.member_alias = s.member_alias
  )
GROUP BY s.member_alias;

-- 3. SEASON
INSERT INTO season (season_code, season_name)
SELECT DISTINCT
    s.season_code,
    NVL(s.season_name, s.season_code)
FROM stg_harvest_data s
WHERE s.season_code IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM season se WHERE se.season_code = s.season_code
  );

-- 4. CROP
INSERT INTO crop (crop_name, crop_category, unit_price_rwf)
SELECT DISTINCT
    s.crop_name,
    NVL(s.crop_category, 'OTHER'),
    GREATEST(NVL(TO_NUMBER(REGEXP_REPLACE(s.unit_price_rwf, '[^0-9.]', '')), 100), 1)
FROM stg_harvest_data s
WHERE s.crop_name IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM crop cr WHERE cr.crop_name = s.crop_name
  );

-- 5. SUPPLIER
INSERT INTO supplier (supplier_name)
SELECT DISTINCT
    s.supplier_name
FROM stg_harvest_data s
WHERE s.supplier_name IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM supplier su WHERE su.supplier_name = s.supplier_name
  );

-- 6. INPUT_ITEM
INSERT INTO input_item (supplier_id, input_name)
SELECT DISTINCT
    su.supplier_id,
    s.input_name
FROM stg_harvest_data s
LEFT JOIN supplier su ON su.supplier_name = s.supplier_name
WHERE s.input_name IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM input_item ii WHERE ii.input_name = s.input_name
  );

-- 7. HARVEST_DELIVERY
INSERT INTO harvest_delivery (
    coop_id,
    member_id,
    season_code,
    crop_id,
    harvest_date,
    harvest_qty_kg,
    quality_grade
)
SELECT
    c.coop_id,
    m.member_id,
    se.season_code,
    cr.crop_id,
    COALESCE(
        TO_DATE(s.harvest_date DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
        TO_DATE(s.harvest_date DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY'),
        SYSDATE
    ),
    CASE
        WHEN TO_NUMBER(REGEXP_REPLACE(s.harvest_qty_kg, '[^0-9.-]', '')) > 0
        THEN TO_NUMBER(REGEXP_REPLACE(s.harvest_qty_kg, '[^0-9.-]', ''))
        ELSE NULL
    END,
    NVL(s.quality_grade, 'STANDARD')
FROM stg_harvest_data s
JOIN cooperative c ON c.coop_name = s.coop_name
JOIN member m      ON m.member_alias = s.member_alias
JOIN season se     ON se.season_code = s.season_code
JOIN crop cr       ON cr.crop_name = s.crop_name;

-- 8. DELIVERY_INPUT (one row per delivery + input_item where applied_qty_kg > 0)
INSERT INTO delivery_input (delivery_id, input_id, applied_qty_kg)
SELECT DISTINCT
    hd.delivery_id,
    ii.input_id,
    TO_NUMBER(REGEXP_REPLACE(s.applied_qty_kg, '[^0-9.]', ''))
FROM stg_harvest_data s
JOIN cooperative c ON c.coop_name = s.coop_name
JOIN member m      ON m.member_alias = s.member_alias
JOIN season se     ON se.season_code = s.season_code
JOIN crop cr       ON cr.crop_name = s.crop_name
JOIN harvest_delivery hd
    ON hd.coop_id = c.coop_id
   AND hd.member_id = m.member_id
   AND hd.season_code = se.season_code
   AND hd.crop_id = cr.crop_id
JOIN input_item ii ON ii.input_name = s.input_name
WHERE s.input_name IS NOT NULL
  AND TO_NUMBER(REGEXP_REPLACE(s.applied_qty_kg, '[^0-9.]', '')) > 0;

COMMIT;
