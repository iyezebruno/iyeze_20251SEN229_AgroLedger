CREATE OR REPLACE FUNCTION fnc_is_dml_restricted (
    p_check_date IN DATE DEFAULT TRUNC(SYSDATE),
    p_reason_out OUT VARCHAR2
) RETURN VARCHAR2
IS
    v_target_date      DATE := TRUNC(p_check_date);
    v_day_abbr         VARCHAR2(10);
    v_next_month_start DATE;
    v_next_month_end   DATE;
    v_holiday_count    PLS_INTEGER := 0;
    v_holiday_names    VARCHAR2(300);
BEGIN
    p_reason_out := NULL;
    v_day_abbr := UPPER(TO_CHAR(v_target_date, 'DY', 'NLS_DATE_LANGUAGE=AMERICAN'));
    IF v_day_abbr IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        p_reason_out := 'DML blocked: ' || TO_CHAR(v_target_date, 'YYYY-MM-DD') ||
                        ' is a weekday (' || v_day_abbr || ').';
        RETURN 'Y';
    END IF;

    v_next_month_start := TRUNC(ADD_MONTHS(v_target_date, 1), 'MM');
    v_next_month_end   := LAST_DAY(ADD_MONTHS(v_target_date, 1));

    SELECT COUNT(*),
           SUBSTR(
               LISTAGG(holiday_name || ' (' || TO_CHAR(holiday_date, 'YYYY-MM-DD') || ')', '; ')
                   WITHIN GROUP (ORDER BY holiday_date),
               1, 300
           )
    INTO   v_holiday_count,
           v_holiday_names
    FROM   holidays
    WHERE  is_active = 'Y'
      AND  TRUNC(holiday_date) BETWEEN v_next_month_start AND v_next_month_end;

    IF v_holiday_count > 0 THEN
        p_reason_out := 'DML blocked: upcoming month (' ||
                        TO_CHAR(v_next_month_start, 'MON YYYY') ||
                        ') has active holiday(s) in HOLIDAYS: ' ||
                        SUBSTR(v_holiday_names, 1, 250) || '.';
        RETURN 'Y';
    END IF;

    p_reason_out := 'DML allowed: ' || TO_CHAR(v_target_date, 'YYYY-MM-DD') ||
                    ' is a weekend (' || v_day_abbr ||
                    ') and no active holiday exists in upcoming month (' ||
                    TO_CHAR(v_next_month_start, 'MON YYYY') || ').';
    RETURN 'N';
EXCEPTION
    WHEN OTHERS THEN
        p_reason_out := 'Restriction evaluation error: ' || SQLERRM;
        RAISE_APPLICATION_ERROR(-20301, p_reason_out);
END fnc_is_dml_restricted;
/
SHOW ERRORS
