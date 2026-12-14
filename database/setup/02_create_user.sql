-- ============================================================================
-- Author: IYEZE Bruno
-- Student ID: 20251SEN229
-- Project: AgroLedger (Cooperative Crop Input and Harvest Ledger)
-- File: database/setup/02_create_user.sql
-- Purpose: Create and grant privileges to bruno_admin inside the PDB
-- ============================================================================

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

-- The BRUNO_ADMIN password is typed at run time and is never stored in this repository.
SET DEFINE ON
SET VERIFY OFF
ACCEPT admin_pwd CHAR PROMPT 'Password for BRUNO_ADMIN (used only if the user does not exist yet): ' HIDE

ALTER SESSION SET CONTAINER = I_20251SEN229_BRUNO_AGRO_DB;

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM dba_users
  WHERE username = 'BRUNO_ADMIN';

  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER bruno_admin IDENTIFIED BY "&admin_pwd" DEFAULT TABLESPACE SYSTEM TEMPORARY TABLESPACE TEMP';
  END IF;
END;
/

GRANT CONNECT, RESOURCE, DBA TO bruno_admin;
-- Quotas on AGRI_DATA / AGRI_IDX are granted in 03_tablespaces.sql (a new PDB has no USERS tablespace).

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BRUNO_ADMIN';

UNDEFINE admin_pwd
