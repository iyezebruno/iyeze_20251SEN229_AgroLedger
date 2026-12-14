/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/analytics/02_ana_member_yield_ranking.sql
*/

WITH member_totals AS (
    SELECT m.member_id,
           m.member_alias,
           MIN(hd.coop_id) AS coop_id,   -- member has no coop_id column; take it from the member's deliveries
           pkg_agroledger.get_member_total_yield(m.member_id) AS total_yield_kg,
           COUNT(hd.delivery_id) AS delivery_count
    FROM   member m
    LEFT JOIN harvest_delivery hd
           ON hd.member_id = m.member_id
    GROUP  BY m.member_id,
              m.member_alias
)
SELECT member_id,
       member_alias,
       coop_id,
       delivery_count,
       total_yield_kg,
       DENSE_RANK() OVER (ORDER BY total_yield_kg DESC, member_id ASC) AS yield_rank,
       SUM(total_yield_kg) OVER (ORDER BY total_yield_kg DESC, member_id ASC) AS cumulative_yield_kg,
       CASE
           WHEN SUM(total_yield_kg) OVER () > 0
               THEN ROUND((total_yield_kg / SUM(total_yield_kg) OVER ()) * 100, 2)
           ELSE 0
       END AS yield_share_pct
FROM   member_totals
ORDER  BY yield_rank,
          member_id;
