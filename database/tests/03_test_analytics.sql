/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: tests/03_test_analytics.sql
*/

PROMPT === 03. Checking Invalid Objects & Running Analytics Queries ===

SELECT object_name,
       object_type,
       status
FROM   user_objects
WHERE  status <> 'VALID'
ORDER  BY object_type,
          object_name;

@plsql\analytics\01_ana_cooperative_season_summary.sql
@plsql\analytics\02_ana_member_yield_ranking.sql
@plsql\analytics\03_ana_delivery_input_intensity.sql
