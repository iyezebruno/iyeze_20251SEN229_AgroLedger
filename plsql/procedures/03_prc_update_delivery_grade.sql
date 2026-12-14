/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/procedures/03_prc_update_delivery_grade.sql
*/

CREATE OR REPLACE PROCEDURE prc_update_delivery_grade (
    p_delivery_id     IN  harvest_delivery.delivery_id%TYPE,
    p_new_grade       IN  harvest_delivery.quality_grade%TYPE,
    p_loss_pct        IN  NUMBER DEFAULT 5,
    p_out_prev_grade  OUT harvest_delivery.quality_grade%TYPE,
    p_out_net_qty_kg  OUT NUMBER
) IS
    v_harvest_qty_kg  harvest_delivery.harvest_qty_kg%TYPE;
    v_clean_grade     harvest_delivery.quality_grade%TYPE;
    e_invalid_grade   EXCEPTION;
    e_missing_id      EXCEPTION;
    e_delivery_not_found EXCEPTION;
BEGIN
    SAVEPOINT sp_before_grade_update;

    IF p_delivery_id IS NULL THEN
        RAISE e_missing_id;
    END IF;

    v_clean_grade := UPPER(TRIM(p_new_grade));
    IF v_clean_grade IS NULL OR v_clean_grade NOT IN ('GRADE_A', 'GRADE_B', 'STANDARD', 'REJECTED') THEN
        RAISE e_invalid_grade;
    END IF;

    BEGIN
        SELECT quality_grade,
               harvest_qty_kg
        INTO   p_out_prev_grade,
               v_harvest_qty_kg
        FROM   harvest_delivery
        WHERE  delivery_id = p_delivery_id
        FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_delivery_not_found;
    END;

    UPDATE harvest_delivery
    SET    quality_grade = v_clean_grade
    WHERE  delivery_id   = p_delivery_id;

    p_out_net_qty_kg := fnc_calc_net_yield(v_harvest_qty_kg, p_loss_pct);

EXCEPTION
    WHEN e_missing_id THEN
        ROLLBACK TO sp_before_grade_update;
        RAISE_APPLICATION_ERROR(
            -20121,
            'Invalid delivery_id: delivery_id cannot be NULL.'
        );
    WHEN e_invalid_grade THEN
        ROLLBACK TO sp_before_grade_update;
        RAISE_APPLICATION_ERROR(
            -20122,
            'Invalid quality grade: allowed values are GRADE_A, GRADE_B, STANDARD, REJECTED.'
        );
    WHEN e_delivery_not_found THEN
        ROLLBACK TO sp_before_grade_update;
        RAISE_APPLICATION_ERROR(
            -20123,
            'Harvest delivery not found for delivery_id ' || p_delivery_id || '.'
        );
    WHEN VALUE_ERROR THEN
        ROLLBACK TO sp_before_grade_update;
        RAISE_APPLICATION_ERROR(
            -20124,
            'Numeric or data conversion error in prc_update_delivery_grade.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_before_grade_update;
        RAISE_APPLICATION_ERROR(
            -20199,
            'Unexpected error in prc_update_delivery_grade: ' || SQLERRM
        );
END prc_update_delivery_grade;
/
SHOW ERRORS PROCEDURE prc_update_delivery_grade;
