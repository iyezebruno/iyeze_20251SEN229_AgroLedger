/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: Group I
  Project Name: AgroLedger
  Script: 03_tablespaces.sql
*/

WHENEVER SQLERROR CONTINUE

ALTER SESSION SET CONTAINER = i_20251sen229_bruno_agro_db;
SHOW CON_NAME;

CREATE TABLESPACE agri_data
  DATAFILE 'C:\APP\ORADATA\ORCL\I_20251SEN229_BRUNO_AGRO_DB\agri_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 50M MAXSIZE 1G
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TABLESPACE agri_idx
  DATAFILE 'C:\APP\ORADATA\ORCL\I_20251SEN229_BRUNO_AGRO_DB\agri_idx01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 25M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TEMPORARY TABLESPACE agri_temp
  TEMPFILE 'C:\APP\ORADATA\ORCL\I_20251SEN229_BRUNO_AGRO_DB\agri_temp01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 25M MAXSIZE 500M;

ALTER USER bruno_admin
  DEFAULT TABLESPACE agri_data
  TEMPORARY TABLESPACE agri_temp
  QUOTA UNLIMITED ON agri_data
  QUOTA UNLIMITED ON agri_idx;

SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX', 'AGRI_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, file_name, bytes / 1024 / 1024 AS size_mb, autoextensible
FROM dba_data_files
WHERE tablespace_name IN ('AGRI_DATA', 'AGRI_IDX')
UNION ALL
SELECT tablespace_name, file_name, bytes / 1024 / 1024 AS size_mb, autoextensible
FROM dba_temp_files
WHERE tablespace_name = 'AGRI_TEMP';

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BRUNO_ADMIN';
