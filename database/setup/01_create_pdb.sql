-- ============================================================================
-- Author: IYEZE Bruno
-- Student ID: 20251SEN229
-- Project: AgroLedger (Cooperative Crop Input and Harvest Ledger)
-- File: database/setup/01_create_pdb.sql
-- Purpose: Create, open, and persist the AgroLedger Pluggable Database
-- ============================================================================

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

-- The BRUNO_ADMIN password is typed at run time and is never stored in this repository.
SET DEFINE ON
SET VERIFY OFF
ACCEPT admin_pwd CHAR PROMPT 'Choose a password for BRUNO_ADMIN: ' HIDE

ALTER SESSION SET CONTAINER = CDB$ROOT;

CREATE PLUGGABLE DATABASE I_20251SEN229_BRUNO_AGRO_DB
  ADMIN USER bruno_admin IDENTIFIED BY "&admin_pwd"
  FILE_NAME_CONVERT = (
    'C:\APP\ORADATA\ORCL\PDBSEED\',
    'C:\APP\ORADATA\ORCL\I_20251SEN229_BRUNO_AGRO_DB\'
  );

ALTER PLUGGABLE DATABASE I_20251SEN229_BRUNO_AGRO_DB OPEN READ WRITE;
ALTER PLUGGABLE DATABASE I_20251SEN229_BRUNO_AGRO_DB SAVE STATE;

SHOW PDBS;
UNDEFINE admin_pwd
