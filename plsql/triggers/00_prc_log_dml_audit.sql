CREATE OR REPLACE PROCEDURE prc_log_dml_audit (
    p_table_name      IN dml_audit_log.table_name%TYPE,
    p_dml_operation   IN dml_audit_log.dml_operation%TYPE,
    p_decision_status IN dml_audit_log.decision_status%TYPE,
    p_reason_message  IN dml_audit_log.reason_message%TYPE,
    p_row_key_info    IN dml_audit_log.row_key_info%TYPE DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO dml_audit_log (
        db_username, session_user, event_ts, table_name,
        dml_operation, decision_status, reason_message, row_key_info
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'CURRENT_USER'),
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYSTIMESTAMP,
        UPPER(p_table_name),
        UPPER(p_dml_operation),
        UPPER(p_decision_status),
        SUBSTR(p_reason_message, 1, 400),
        SUBSTR(p_row_key_info, 1, 200)
    );
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END prc_log_dml_audit;
/
SHOW ERRORS
