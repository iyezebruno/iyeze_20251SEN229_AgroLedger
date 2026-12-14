/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/procedures/01_prc_record_harvest_delivery.sql
*/

CREATE OR REPLACE PROCEDURE prc_record_harvest_delivery (
    p_coop_id         IN  harvest_delivery.coop_id%TYPE,
    p_member_id       IN  harvest_delivery.member_id%TYPE,
    p_season_code     IN  harvest_delivery.season_code%TYPE,
    p_crop_id         IN  harvest_delivery.crop_id%TYPE,
    p_harvest_qty_kg  IN  harvest_delivery.harvest_qty_kg%TYPE,
    p_quality_grade   IN  harvest_delivery.quality_grade%TYPE DEFAULT 'STANDARD',
    p_harvest_date    IN  harvest_delivery.harvest_date%TYPE  DEFAULT SYSDATE,
    p_out_delivery_id OUT harvest_delivery.delivery_id%TYPE,
    p_out_value_rwf   OUT NUMBER
) IS
    v_count          NUMBER;
    v_clean_grade    harvest_delivery.quality_grade%TYPE;
    e_invalid_qty    EXCEPTION;
    e_invalid_grade  EXCEPTION;
    e_missing_parent EXCEPTION;
    v_err_detail     VARCHAR2(200);
BEGIN
    SAVEPOINT sp_before_record_delivery;

    IF p_harvest_qty_kg IS NULL OR p_harvest_qty_kg <= 0 THEN
        RAISE e_invalid_qty;
    END IF;

    v_clean_grade := UPPER(TRIM(NVL(p_quality_grade, 'STANDARD')));
    IF v_clean_grade NOT IN ('GRADE_A', 'GRADE_B', 'STANDARD', 'REJECTED') THEN
        RAISE e_invalid_grade;
    END IF;

    SELECT COUNT(*) INTO v_count FROM cooperative WHERE coop_id = p_coop_id;
    IF v_count = 0 THEN
        v_err_detail := 'Cooperative not found for coop_id ' || NVL(TO_CHAR(p_coop_id), 'NULL');
        RAISE e_missing_parent;
    END IF;

    SELECT COUNT(*) INTO v_count FROM member WHERE member_id = p_member_id;
    IF v_count = 0 THEN
        v_err_detail := 'Member not found for member_id ' || NVL(TO_CHAR(p_member_id), 'NULL');
        RAISE e_missing_parent;
    END IF;

    SELECT COUNT(*) INTO v_count FROM season WHERE season_code = p_season_code;
    IF v_count = 0 THEN
        v_err_detail := 'Season not found for season_code ' || NVL(p_season_code, 'NULL');
        RAISE e_missing_parent;
    END IF;

    SELECT COUNT(*) INTO v_count FROM crop WHERE crop_id = p_crop_id;
    IF v_count = 0 THEN
        v_err_detail := 'Crop not found for crop_id ' || NVL(TO_CHAR(p_crop_id), 'NULL');
        RAISE e_missing_parent;
    END IF;

    p_out_value_rwf := fnc_calc_delivery_value(p_harvest_qty_kg, p_crop_id);

    INSERT INTO harvest_delivery (
        coop_id,
        member_id,
        season_code,
        crop_id,
        harvest_date,
        harvest_qty_kg,
        quality_grade
    ) VALUES (
        p_coop_id,
        p_member_id,
        p_season_code,
        p_crop_id,
        NVL(p_harvest_date, SYSDATE),
        p_harvest_qty_kg,
        v_clean_grade
    )
    RETURNING delivery_id INTO p_out_delivery_id;

EXCEPTION
    WHEN e_invalid_qty THEN
        ROLLBACK TO sp_before_record_delivery;
        RAISE_APPLICATION_ERROR(
            -20101,
            'Invalid harvest quantity: harvest_qty_kg must be greater than 0.'
        );
    WHEN e_invalid_grade THEN
        ROLLBACK TO sp_before_record_delivery;
        RAISE_APPLICATION_ERROR(
            -20102,
            'Invalid quality grade: allowed values are GRADE_A, GRADE_B, STANDARD, REJECTED.'
        );
    WHEN e_missing_parent THEN
        ROLLBACK TO sp_before_record_delivery;
        RAISE_APPLICATION_ERROR(
            -20103,
            'Foreign key validation failed: ' || v_err_detail || '.'
        );
    WHEN VALUE_ERROR THEN
        ROLLBACK TO sp_before_record_delivery;
        RAISE_APPLICATION_ERROR(
            -20104,
            'Numeric or data conversion error in prc_record_harvest_delivery.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_before_record_delivery;
        RAISE_APPLICATION_ERROR(
            -20199,
            'Unexpected error in prc_record_harvest_delivery: ' || SQLERRM
        );
END prc_record_harvest_delivery;
/
SHOW ERRORS PROCEDURE prc_record_harvest_delivery;
