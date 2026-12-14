ALTER SESSION SET CONTAINER = I_20251SEN229_BRUNO_AGRO_DB;
ALTER SESSION SET CURRENT_SCHEMA = BRUNO_ADMIN;

CREATE OR REPLACE FUNCTION bruno_admin.fnc_is_dml_restricted (
    p_check_date IN  DATE DEFAULT SYSDATE,
    p_reason     OUT VARCHAR2
) RETURN VARCHAR2
IS
    v_day_abbr      VARCHAR2(3);
    v_next_mon_start DATE;
    v_next_mon_end   DATE;
    v_hol_list      VARCHAR2(4000);
BEGIN
    v_day_abbr := TO_CHAR(p_check_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

    IF v_day_abbr IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        p_reason := 'DML blocked: weekday (' || v_day_abbr || ') modifications are restricted.';
        RETURN 'Y';
    END IF;

    v_next_mon_start := ADD_MONTHS(TRUNC(p_check_date, 'MM'), 1);
    v_next_mon_end   := LAST_DAY(v_next_mon_start);

    SELECT LISTAGG(holiday_name || ' (' || TO_CHAR(holiday_date, 'YYYY-MM-DD') || ')', '; ')
           WITHIN GROUP (ORDER BY holiday_date)
    INTO   v_hol_list
    FROM   bruno_admin.holidays
    WHERE  holiday_date BETWEEN v_next_mon_start AND v_next_mon_end
      AND  UPPER(is_active) = 'Y';

    IF v_hol_list IS NOT NULL THEN
        p_reason := 'DML blocked: upcoming month (' ||
                    TO_CHAR(v_next_mon_start, 'MON YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') ||
                    ') has active holiday(s) in HOLIDAYS: ' || v_hol_list || '.';
        RETURN 'Y';
    END IF;

    p_reason := 'DML allowed: unrestricted weekend date and no active upcoming-month holidays.';
    RETURN 'N';
END fnc_is_dml_restricted;
/
SHOW ERRORS
