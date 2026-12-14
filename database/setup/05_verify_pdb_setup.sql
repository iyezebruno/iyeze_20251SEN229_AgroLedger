/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: Group I
  Project Name: AgroLedger
  Script: 05_verify_pdb_setup.sql
*/

WHENEVER SQLERROR CONTINUE

-- 1. Check CDB archive log mode
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT log_mode, open_mode
FROM v$database;

-- 2. Switch into the AgroLedger PDB and verify status
ALTER SESSION SET CONTAINER = i_20251sen229_bruno_agro_db;
SHOW CON_NAME;

SELECT con_id, name, open_mode
FROM v$pdbs
WHERE name = 'I_20251SEN229_BRUNO_AGRO_DB';

-- 3. Verify BRUNO_ADMIN user and granted roles
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BRUNO_ADMIN';

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'BRUNO_ADMIN'
ORDER BY granted_role;

-- 4. Verify AgroLedger tablespaces and quotas
SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX', 'AGRI_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, max_bytes
FROM dba_ts_quotas
WHERE username = 'BRUNO_ADMIN'
ORDER BY tablespace_name;
