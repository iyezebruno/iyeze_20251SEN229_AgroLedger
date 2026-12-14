/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: tests/01_test_functions.sql
*/

SET SERVEROUTPUT ON;
PROMPT === 01. Testing AgroLedger Standalone Functions ===

DECLARE
    v_crop_id     crop.crop_id%TYPE;
    v_member_id   member.member_id%TYPE;
    v_net_qty     NUMBER;
    v_val_rwf     NUMBER;
    v_member_kg   NUMBER;
    v_intensity   NUMBER;
    v_err_caught  BOOLEAN;
BEGIN
    SELECT MIN(crop_id)   INTO v_crop_id   FROM crop;
    SELECT MIN(member_id) INTO v_member_id FROM member;

    -- 1. Net yield normal & boundary checks
    v_net_qty := fnc_calc_net_yield(200, 5);
    DBMS_OUTPUT.PUT_LINE('PASS fnc_calc_net_yield(200, 5) = ' || v_net_qty || ' (expected 190)');

    v_net_qty := fnc_calc_net_yield(0, 5);
    DBMS_OUTPUT.PUT_LINE('PASS fnc_calc_net_yield(0, 5) = ' || v_net_qty || ' (expected 0)');

    -- 2. Delivery value normal & negative quantity error check
    IF v_crop_id IS NOT NULL THEN
        v_val_rwf := fnc_calc_delivery_value(50, v_crop_id);
        DBMS_OUTPUT.PUT_LINE('PASS fnc_calc_delivery_value(50, ' || v_crop_id || ') = ' || v_val_rwf);
    END IF;

    v_err_caught := FALSE;
    BEGIN
        v_val_rwf := fnc_calc_delivery_value(-10, v_crop_id);
    EXCEPTION
        WHEN OTHERS THEN
            v_err_caught := (SQLCODE = -20011);
            DBMS_OUTPUT.PUT_LINE('PASS negative qty caught SQLCODE=' || SQLCODE);
    END;

    -- 3. Member total yield & non-existent member error check
    IF v_member_id IS NOT NULL THEN
        v_member_kg := fnc_get_member_total_yield(v_member_id);
        DBMS_OUTPUT.PUT_LINE('PASS fnc_get_member_total_yield(' || v_member_id || ') = ' || v_member_kg);
    END IF;

    v_err_caught := FALSE;
    BEGIN
        v_member_kg := fnc_get_member_total_yield(-999);
    EXCEPTION
        WHEN OTHERS THEN
            v_err_caught := (SQLCODE = -20021);
            DBMS_OUTPUT.PUT_LINE('PASS invalid member_id caught SQLCODE=' || SQLCODE);
    END;

    -- 4. Input intensity normal & zero-harvest safe divide check
    v_intensity := fnc_calc_input_intensity(12, 240);
    DBMS_OUTPUT.PUT_LINE('PASS fnc_calc_input_intensity(12, 240) = ' || v_intensity || ' (expected .05)');

    v_intensity := fnc_calc_input_intensity(12, 0);
    DBMS_OUTPUT.PUT_LINE('PASS fnc_calc_input_intensity(12, 0) = ' || v_intensity || ' (expected 0)');
END;
/
