/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/functions/04_fnc_calc_input_intensity.sql
*/

CREATE OR REPLACE FUNCTION fnc_calc_input_intensity (
    p_applied_qty_kg IN delivery_input.applied_qty_kg%TYPE,
    p_harvest_qty_kg IN harvest_delivery.harvest_qty_kg%TYPE
) RETURN NUMBER IS
    v_intensity_ratio NUMBER(10, 4);
    e_invalid_input   EXCEPTION;
    e_invalid_harvest EXCEPTION;
BEGIN
    IF p_applied_qty_kg IS NULL OR p_applied_qty_kg < 0 THEN
        RAISE e_invalid_input;
    END IF;

    IF p_harvest_qty_kg IS NULL OR p_harvest_qty_kg < 0 THEN
        RAISE e_invalid_harvest;
    END IF;

    IF p_harvest_qty_kg = 0 THEN
        RETURN 0;
    END IF;

    v_intensity_ratio := ROUND(p_applied_qty_kg / p_harvest_qty_kg, 4);
    RETURN v_intensity_ratio;
EXCEPTION
    WHEN e_invalid_input THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'Invalid applied input quantity: must be a non-negative number.'
        );
    WHEN e_invalid_harvest THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'Invalid harvest quantity: must be a non-negative number.'
        );
    WHEN ZERO_DIVIDE THEN
        RETURN 0;
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20033,
            'Numeric conversion error while calculating input intensity.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20099,
            'Unexpected error in fnc_calc_input_intensity: ' || SQLERRM
        );
END fnc_calc_input_intensity;
/
SHOW ERRORS FUNCTION fnc_calc_input_intensity;
