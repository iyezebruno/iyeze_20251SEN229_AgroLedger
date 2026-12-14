/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/analytics/01_ana_cooperative_season_summary.sql
*/

SELECT c.coop_id,
       c.coop_name,
       hd.season_code,
       COUNT(hd.delivery_id) AS delivery_count,
       ROUND(NVL(SUM(hd.harvest_qty_kg), 0), 2) AS gross_harvest_kg,
       -- Package constants cannot be referenced from SQL; calc_net_yield defaults to gc_default_loss_pct.
       -- Deliveries with a NULL harvest_qty_kg (rejected during cleaning) are skipped by the CASE guards.
       ROUND(NVL(SUM(CASE WHEN hd.harvest_qty_kg IS NOT NULL
                          THEN pkg_agroledger.calc_net_yield(hd.harvest_qty_kg) END), 0), 2) AS net_harvest_kg,
       ROUND(NVL(SUM(CASE WHEN hd.harvest_qty_kg IS NOT NULL
                          THEN pkg_agroledger.calc_delivery_value(hd.harvest_qty_kg, hd.crop_id) END), 0), 2) AS gross_value_rwf
FROM   cooperative c
LEFT JOIN harvest_delivery hd
       ON hd.coop_id = c.coop_id
GROUP  BY c.coop_id,
          c.coop_name,
          hd.season_code
ORDER  BY gross_value_rwf DESC NULLS LAST,
          c.coop_id;
