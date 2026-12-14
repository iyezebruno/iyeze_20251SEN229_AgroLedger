/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/dml/06_clean.sql
*/

SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    v_rows NUMBER;
BEGIN
    -- Step 1: Trim leading/trailing whitespace on text fields
    UPDATE stg_harvest_data
    SET coop_name           = TRIM(coop_name),
        district            = TRIM(district),
        sector              = TRIM(sector),
        member_alias        = TRIM(member_alias),
        member_phone_masked = TRIM(member_phone_masked),
        member_gender       = UPPER(TRIM(member_gender)),
        season_code         = UPPER(TRIM(season_code)),
        season_name         = TRIM(season_name),
        crop_name           = TRIM(crop_name),
        crop_category       = UPPER(TRIM(crop_category)),
        quality_grade       = REPLACE(UPPER(TRIM(quality_grade)), ' ', '_'),
        supplier_name       = TRIM(supplier_name),
        input_name          = TRIM(input_name);
    v_rows := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 1 (Trim & standardize text/code casing): ' || v_rows || ' rows updated');

    -- Step 2: Normalize missing or non-standard quality grades to STANDARD
    UPDATE stg_harvest_data
    SET quality_grade = 'STANDARD'
    WHERE quality_grade IS NULL
       OR quality_grade NOT IN ('GRADE_A', 'GRADE_B', 'GRADE_C', 'STANDARD');
    v_rows := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 2 (Normalize quality_grade to STANDARD): ' || v_rows || ' rows updated');

    -- Step 3: Normalize missing/invalid gender values to NULL
    UPDATE stg_harvest_data
    SET member_gender = NULL
    WHERE member_gender IS NOT NULL
      AND member_gender NOT IN ('M', 'F', 'MALE', 'FEMALE', 'OTHER');
    v_rows := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 3 (Clear invalid member_gender values): ' || v_rows || ' rows updated');

    -- Step 4: Normalize crop_category values to allowed categories
    UPDATE stg_harvest_data
    SET crop_category = CASE
        WHEN crop_category IN ('GRAIN', 'GRAINS', 'CEREAL', 'CEREALS') THEN 'GRAIN'
        WHEN crop_category IN ('LEGUME', 'LEGUMES', 'BEAN', 'BEANS') THEN 'LEGUME'
        WHEN crop_category IN ('TUBER', 'TUBERS', 'ROOT') THEN 'TUBER'
        WHEN crop_category IN ('VEGETABLE', 'VEGETABLES') THEN 'VEGETABLE'
        WHEN crop_category IN ('FRUIT', 'FRUITS') THEN 'FRUIT'
        ELSE 'OTHER'
    END
    WHERE crop_category IS NOT NULL;
    v_rows := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 4 (Standardize crop_category): ' || v_rows || ' rows updated');

    COMMIT;
END;
/
