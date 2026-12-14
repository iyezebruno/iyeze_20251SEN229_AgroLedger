SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100
SET FEEDBACK ON

ALTER SESSION SET CONTAINER = I_20251SEN229_BRUNO_AGRO_DB;
ALTER SESSION SET CURRENT_SCHEMA = BRUNO_ADMIN;

SHOW CON_NAME
SELECT SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS active_schema FROM dual;

DELETE FROM bruno_admin.dml_audit_log;
COMMIT;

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

SELECT object_type, object_name, status
FROM   all_objects
WHERE  owner = 'BRUNO_ADMIN'
  AND  object_name IN (
           'PRC_LOG_DML_AUDIT',
           'FNC_IS_DML_RESTRICTED',
           'TRG_HOLIDAYS_DML_GUARD',
           'TRG_STG_HARVEST_COMPOUND',
           'SEQ_DML_AUDIT_LOG'
       )
ORDER  BY 1, 2;

SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM   all_triggers
WHERE  owner = 'BRUNO_ADMIN'
ORDER  BY trigger_name;

SELECT 'HOLIDAYS' AS table_name, COUNT(*) AS exact_rows FROM bruno_admin.holidays
UNION ALL
SELECT 'STG_HARVEST_DATA', COUNT(*) FROM bruno_admin.stg_harvest_data
UNION ALL
SELECT 'DML_AUDIT_LOG', COUNT(*) FROM bruno_admin.dml_audit_log
ORDER  BY 1;
