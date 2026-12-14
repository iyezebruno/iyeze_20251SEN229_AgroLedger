ALTER SESSION SET CONTAINER = I_20251SEN229_BRUNO_AGRO_DB;
ALTER SESSION SET CURRENT_SCHEMA = BRUNO_ADMIN;

CREATE OR REPLACE TRIGGER bruno_admin.trg_holidays_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON bruno_admin.holidays
DECLARE
    v_op         VARCHAR2(10);
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(4000);
BEGIN
    v_op := CASE
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING  THEN 'UPDATE'
                WHEN DELETING  THEN 'DELETE'
            END;

    v_restricted := bruno_admin.fnc_is_dml_restricted(SYSDATE, v_reason);

    IF v_restricted = 'Y' THEN
        bruno_admin.prc_log_dml_audit(
            p_table_name      => 'HOLIDAYS',
            p_dml_operation   => v_op,
            p_decision_status => 'DENIED',
            p_row_key_info    => 'STATEMENT_LEVEL',
            p_reason_message  => v_reason
        );
        RAISE_APPLICATION_ERROR(-20001, v_reason);
    ELSE
        bruno_admin.prc_log_dml_audit(
            p_table_name      => 'HOLIDAYS',
            p_dml_operation   => v_op,
            p_decision_status => 'ALLOWED',
            p_row_key_info    => 'STATEMENT_LEVEL',
            p_reason_message  => v_reason
        );
    END IF;
END trg_holidays_dml_guard;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER bruno_admin.trg_stg_harvest_compound
FOR INSERT OR UPDATE OR DELETE ON bruno_admin.stg_harvest_data
COMPOUND TRIGGER

    v_op         VARCHAR2(10);
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(4000);
    v_row_count  PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        v_op := CASE
                    WHEN INSERTING THEN 'INSERT'
                    WHEN UPDATING  THEN 'UPDATE'
                    WHEN DELETING  THEN 'DELETE'
                END;

        v_restricted := bruno_admin.fnc_is_dml_restricted(SYSDATE, v_reason);

        IF v_restricted = 'Y' THEN
            bruno_admin.prc_log_dml_audit(
                p_table_name      => 'STG_HARVEST_DATA',
                p_dml_operation   => v_op,
                p_decision_status => 'DENIED',
                p_row_key_info    => 'BEFORE_STATEMENT',
                p_reason_message  => v_reason
            );
            RAISE_APPLICATION_ERROR(-20002, v_reason);
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        v_row_count := v_row_count + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        bruno_admin.prc_log_dml_audit(
            p_table_name      => 'STG_HARVEST_DATA',
            p_dml_operation   => v_op,
            p_decision_status => 'ALLOWED',
            p_row_key_info    => 'ROWS=' || v_row_count,
            p_reason_message  => v_reason
        );
    END AFTER STATEMENT;

END trg_stg_harvest_compound;
/
SHOW ERRORS
