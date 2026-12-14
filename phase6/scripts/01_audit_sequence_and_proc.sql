ALTER SESSION SET CONTAINER = I_20251SEN229_BRUNO_AGRO_DB;
ALTER SESSION SET CURRENT_SCHEMA = BRUNO_ADMIN;

BEGIN
    EXECUTE IMMEDIATE 'DROP SEQUENCE bruno_admin.seq_dml_audit_log';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE <> -2289 THEN RAISE; END IF;
END;
/

CREATE SEQUENCE bruno_admin.seq_dml_audit_log
    START WITH 1
    INCREMENT BY 1
    NOCACHE;

CREATE OR REPLACE PROCEDURE bruno_admin.prc_log_dml_audit (
    p_table_name      IN VARCHAR2,
    p_dml_operation   IN VARCHAR2,
    p_decision_status IN VARCHAR2,
    p_row_key_info    IN VARCHAR2,
    p_reason_message  IN VARCHAR2
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO bruno_admin.dml_audit_log (
        audit_id,
        db_username,
        session_user,
        event_ts,
        table_name,
        dml_operation,
        decision_status,
        reason_message,
        row_key_info
    ) VALUES (
        bruno_admin.seq_dml_audit_log.NEXTVAL,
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
END prc_log_dml_audit;
/
SHOW ERRORS
