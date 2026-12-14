/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/functions/03_fnc_get_member_total_yield.sql
*/

CREATE OR REPLACE FUNCTION fnc_get_member_total_yield (
    p_member_id   IN member.member_id%TYPE,
    p_season_code IN season.season_code%TYPE DEFAULT NULL
) RETURN NUMBER IS
    v_member_count NUMBER;
    v_total_kg     NUMBER(14, 2);
    e_invalid_member EXCEPTION;
BEGIN
    IF p_member_id IS NULL OR p_member_id <= 0 THEN
        RAISE e_invalid_member;
    END IF;

    SELECT COUNT(*)
    INTO   v_member_count
    FROM   member
    WHERE  member_id = p_member_id;

    IF v_member_count = 0 THEN
        RAISE e_invalid_member;
    END IF;

    IF p_season_code IS NULL THEN
        SELECT NVL(SUM(harvest_qty_kg), 0)
        INTO   v_total_kg
        FROM   harvest_delivery
        WHERE  member_id = p_member_id;
    ELSE
        SELECT NVL(SUM(harvest_qty_kg), 0)
        INTO   v_total_kg
        FROM   harvest_delivery
        WHERE  member_id = p_member_id
          AND  season_code = p_season_code;
    END IF;

    RETURN ROUND(v_total_kg, 2);
EXCEPTION
    WHEN e_invalid_member THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Invalid or non-existent member_id: ' || NVL(TO_CHAR(p_member_id), 'NULL') || '.'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20022,
            'Numeric or data conversion error in fnc_get_member_total_yield.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20099,
            'Unexpected error in fnc_get_member_total_yield: ' || SQLERRM
        );
END fnc_get_member_total_yield;
/
SHOW ERRORS FUNCTION fnc_get_member_total_yield;
