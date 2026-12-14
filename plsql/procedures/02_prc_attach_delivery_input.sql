/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/procedures/02_prc_attach_delivery_input.sql
*/

CREATE OR REPLACE PROCEDURE prc_attach_delivery_input (
    p_delivery_id      IN  delivery_input.delivery_id%TYPE,
    p_input_id         IN  delivery_input.input_id%TYPE,
    p_applied_qty_kg   IN  delivery_input.applied_qty_kg%TYPE,
    p_out_total_applied OUT delivery_input.applied_qty_kg%TYPE,
    p_out_intensity    OUT NUMBER
) IS
    v_harvest_qty_kg   harvest_delivery.harvest_qty_kg%TYPE;
    v_input_count      NUMBER;
    v_existing_count   NUMBER;
    e_invalid_qty      EXCEPTION;
    e_missing_parent   EXCEPTION;
    v_err_detail       VARCHAR2(200);
BEGIN
    SAVEPOINT sp_before_attach_input;

    IF p_applied_qty_kg IS NULL OR p_applied_qty_kg <= 0 THEN
        RAISE e_invalid_qty;
    END IF;

    IF p_delivery_id IS NULL THEN
        v_err_detail := 'delivery_id cannot be NULL';
        RAISE e_missing_parent;
    END IF;

    IF p_input_id IS NULL THEN
        v_err_detail := 'input_id cannot be NULL';
        RAISE e_missing_parent;
    END IF;

    BEGIN
        SELECT harvest_qty_kg
        INTO   v_harvest_qty_kg
        FROM   harvest_delivery
        WHERE  delivery_id = p_delivery_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_err_detail := 'Delivery not found for delivery_id ' || p_delivery_id;
            RAISE e_missing_parent;
    END;

    SELECT COUNT(*)
    INTO   v_input_count
    FROM   input_item
    WHERE  input_id = p_input_id;

    IF v_input_count = 0 THEN
        v_err_detail := 'Input item not found for input_id ' || p_input_id;
        RAISE e_missing_parent;
    END IF;

    SELECT COUNT(*)
    INTO   v_existing_count
    FROM   delivery_input
    WHERE  delivery_id = p_delivery_id
      AND  input_id    = p_input_id;

    IF v_existing_count > 0 THEN
        UPDATE delivery_input
        SET    applied_qty_kg = applied_qty_kg + p_applied_qty_kg
        WHERE  delivery_id = p_delivery_id
          AND  input_id    = p_input_id
        RETURNING applied_qty_kg INTO p_out_total_applied;
    ELSE
        INSERT INTO delivery_input (
            delivery_id,
            input_id,
            applied_qty_kg
        ) VALUES (
            p_delivery_id,
            p_input_id,
            p_applied_qty_kg
        )
        RETURNING applied_qty_kg INTO p_out_total_applied;
    END IF;

    p_out_intensity := fnc_calc_input_intensity(p_out_total_applied, v_harvest_qty_kg);

EXCEPTION
    WHEN e_invalid_qty THEN
        ROLLBACK TO sp_before_attach_input;
        RAISE_APPLICATION_ERROR(
            -20111,
            'Invalid applied quantity: applied_qty_kg must be greater than 0.'
        );
    WHEN e_missing_parent THEN
        ROLLBACK TO sp_before_attach_input;
        RAISE_APPLICATION_ERROR(
            -20112,
            'Foreign key validation failed: ' || v_err_detail || '.'
        );
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_before_attach_input;
        RAISE_APPLICATION_ERROR(
            -20113,
            'Duplicate delivery_input entry detected for delivery_id ' || p_delivery_id || ' and input_id ' || p_input_id || '.'
        );
    WHEN VALUE_ERROR THEN
        ROLLBACK TO sp_before_attach_input;
        RAISE_APPLICATION_ERROR(
            -20114,
            'Numeric or data conversion error in prc_attach_delivery_input.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_before_attach_input;
        RAISE_APPLICATION_ERROR(
            -20199,
            'Unexpected error in prc_attach_delivery_input: ' || SQLERRM
        );
END prc_attach_delivery_input;
/
SHOW ERRORS PROCEDURE prc_attach_delivery_input;
