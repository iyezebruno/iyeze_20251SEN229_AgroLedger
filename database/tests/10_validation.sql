/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/tests/10_validation.sql
*/

SHOW CON_NAME;

-- 1. Row counts across all 8 tables + staging
SELECT 'STG_HARVEST_DATA' AS object_name, COUNT(*) AS row_cnt FROM stg_harvest_data
UNION ALL
SELECT 'COOPERATIVE', COUNT(*) FROM cooperative
UNION ALL
SELECT 'MEMBER', COUNT(*) FROM member
UNION ALL
SELECT 'SEASON', COUNT(*) FROM season
UNION ALL
SELECT 'CROP', COUNT(*) FROM crop
UNION ALL
SELECT 'SUPPLIER', COUNT(*) FROM supplier
UNION ALL
SELECT 'INPUT_ITEM', COUNT(*) FROM input_item
UNION ALL
SELECT 'HARVEST_DELIVERY', COUNT(*) FROM harvest_delivery
UNION ALL
SELECT 'DELIVERY_INPUT', COUNT(*) FROM delivery_input;

-- 2. Confirm all user constraints are ENABLED and VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
ORDER BY table_name, constraint_type, constraint_name;

-- 3. Confirm indexes are in AGRI_IDX and VALID
SELECT index_name, table_name, tablespace_name, status
FROM user_indexes
WHERE index_name LIKE 'IDX\_%' ESCAPE '\'
ORDER BY table_name, index_name;

-- 4. Verify views return data cleanly
SELECT COUNT(*) AS delivery_report_rows FROM vw_delivery_report;
SELECT * FROM vw_season_crop_summary ORDER BY season_code, crop_name;
SELECT * FROM vw_crop_catalog_ro ORDER BY crop_name;
