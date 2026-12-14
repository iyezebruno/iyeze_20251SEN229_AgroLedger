CREATE OR REPLACE TRIGGER trg_holidays_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON holidays
DECLARE
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(400);
    v_op         VARCHAR2(10);
BEGIN
    v_op := CASE
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING  THEN 'UPDATE'
                WHEN DELETING  THEN 'DELETE'
            END;
    v_restricted := fnc_is_dml_restricted(TRUNC(SYSDATE), v_reason);
    IF v_restricted = 'Y' THEN
        prc_log_dml_audit('HOLIDAYS', v_op, 'DENIED', v_reason, 'STATEMENT_LEVEL');
        RAISE_APPLICATION_ERROR(-20310, v_reason);
    ELSE
        prc_log_dml_audit('HOLIDAYS', v_op, 'ALLOWED', v_reason, 'STATEMENT_LEVEL');
    END IF;
END trg_holidays_dml_guard;
/
SHOW ERRORS
