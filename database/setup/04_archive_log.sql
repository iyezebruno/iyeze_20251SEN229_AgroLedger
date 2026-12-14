/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: Group I
  Project Name: AgroLedger
  Script: 04_archive_log.sql
*/

WHENEVER SQLERROR CONTINUE

-- Archive log mode is controlled at the CDB root level
ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME;

-- 1. Check current archive log mode, log mode, and destination settings
ARCHIVE LOG LIST;

SELECT log_mode,
       open_mode,
       database_role,
       force_logging
FROM v$database;

-- 2. Check Fast Recovery Area (FRA) size and usage
SELECT name,
       space_limit / 1024 / 1024 AS limit_mb,
       space_used / 1024 / 1024  AS used_mb,
       number_of_files
FROM v$recovery_file_dest;

-- 3. Check archive log destination parameters
SELECT dest_id,
       status,
       binding,
       destination
FROM v$archive_dest
WHERE destination IS NOT NULL
ORDER BY dest_id;

-- Optional: If LOG_MODE is NOARCHIVELOG and you need to enable ARCHIVELOG mode,
-- run these statements in CDB$ROOT (uncomment only when ready for a brief restart):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- ARCHIVE LOG LIST;
