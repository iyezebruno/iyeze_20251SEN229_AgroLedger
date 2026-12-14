/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/functions/02_fnc_calc_delivery_value.sql
*/

CREATE OR REPLACE FUNCTION fnc_calc_delivery_value (
    p_qty_kg  IN harvest_delivery.harvest_qty_kg%TYPE,
    p_crop_id IN crop.crop_id%TYPE
) RETURN NUMBER IS
    v_unit_price   crop.unit_price_rwf%TYPE;
    v_total_value  NUMBER(14, 2);
    e_invalid_qty  EXCEPTION;
    e_invalid_crop EXCEPTION;
BEGIN
    IF p_qty_kg IS NULL OR p_qty_kg < 0 THEN
        RAISE e_invalid_qty;
    END IF;

    IF p_crop_id IS NULL THEN
        RAISE e_invalid_crop;
    END IF;

    SELECT unit_price_rwf
    INTO   v_unit_price
    FROM   crop
    WHERE  crop_id = p_crop_id;

    v_total_value := ROUND(p_qty_kg * v_unit_price, 2);
    RETURN v_total_value;
EXCEPTION
    WHEN e_invalid_qty THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'Invalid quantity: harvest_qty_kg must be a non-negative number.'
        );
    WHEN e_invalid_crop THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'Invalid crop_id: crop_id cannot be NULL.'
        );
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'Crop not found for crop_id ' || p_crop_id || '.'
        );
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Multiple crop records matched crop_id ' || p_crop_id || '.'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Numeric conversion error while calculating delivery value.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20099,
            'Unexpected error in fnc_calc_delivery_value: ' || SQLERRM
        );
END fnc_calc_delivery_value;
/
SHOW ERRORS FUNCTION fnc_calc_delivery_value;
