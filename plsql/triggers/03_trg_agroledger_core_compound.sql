CREATE OR REPLACE TRIGGER trg_stg_harvest_compound
FOR INSERT OR UPDATE OR DELETE ON stg_harvest_data
COMPOUND TRIGGER
    TYPE t_row_keys IS TABLE OF VARCHAR2(200) INDEX BY PLS_INTEGER;
    g_row_keys      t_row_keys;
    g_dml_op        VARCHAR2(10);
    g_is_restricted VARCHAR2(1);
    g_reason_msg    VARCHAR2(400);
    g_rows_touched  PLS_INTEGER := 0;

BEFORE STATEMENT IS
BEGIN
    g_row_keys.DELETE;
    g_rows_touched := 0;
    g_dml_op := CASE
                    WHEN INSERTING THEN 'INSERT'
                    WHEN UPDATING  THEN 'UPDATE'
                    WHEN DELETING  THEN 'DELETE'
                END;
    g_is_restricted := fnc_is_dml_restricted(TRUNC(SYSDATE), g_reason_msg);
    IF g_is_restricted = 'Y' THEN
        prc_log_dml_audit('STG_HARVEST_DATA', g_dml_op, 'DENIED', g_reason_msg, 'BEFORE_STATEMENT');
        RAISE_APPLICATION_ERROR(-20320, g_reason_msg);
    END IF;
END BEFORE STATEMENT;

AFTER EACH ROW IS
BEGIN
    g_rows_touched := g_rows_touched + 1;
    g_row_keys(g_rows_touched) := CASE
                                    WHEN INSERTING THEN 'NEW_ROW#'
                                    WHEN UPDATING  THEN 'UPD_ROW#'
                                    WHEN DELETING  THEN 'DEL_ROW#'
                                 END || g_rows_touched;
END AFTER EACH ROW;

AFTER STATEMENT IS
    v_sample_keys VARCHAR2(200);
BEGIN
    IF g_rows_touched = 0 THEN
        v_sample_keys := '0 rows matched';
    ELSIF g_rows_touched = 1 THEN
        v_sample_keys := g_row_keys(1);
    ELSE
        v_sample_keys := SUBSTR(g_row_keys(1) || ' .. ' || g_row_keys(g_rows_touched) ||
                                ' (' || g_rows_touched || ' rows)', 1, 200);
    END IF;
    prc_log_dml_audit('STG_HARVEST_DATA', g_dml_op, 'ALLOWED', g_reason_msg, v_sample_keys);
END AFTER STATEMENT;
END trg_stg_harvest_compound;
/
SHOW ERRORS
