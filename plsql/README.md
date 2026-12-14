# AgroLedger: PL/SQL Objects (Phase V and VI)

**Student:** IYEZE Bruno (`20251SEN229`) · **Group:** I
**Target PDB:** `I_20251SEN229_BRUNO_AGRO_DB` · **Schema:** `BRUNO_ADMIN`

Every object in this folder compiles `VALID` in `I_20251SEN229_BRUNO_AGRO_DB`. Evidence: `logs/deploy_*.log` and `logs/test_0*.log`.

## Folder layout

| Folder | Object | Purpose |
| :--- | :--- | :--- |
| `functions/` | `fnc_calc_net_yield` | Net harvest (kg) after a loss percentage (default 5.00 %). |
| | `fnc_calc_delivery_value` | Gross delivery value (RWF) = quantity × crop unit price. Raises `-20011` on a negative or NULL quantity. |
| | `fnc_get_member_total_yield` | Total delivered kg for a member, optionally for one season. Raises `-20021` for an unknown member. |
| | `fnc_calc_input_intensity` | Applied input kg per harvested kg; returns 0 when the harvest is 0. |
| `procedures/` | `prc_record_harvest_delivery` | Validates foreign keys and weight, inserts a delivery, returns its ID and RWF value. |
| | `prc_attach_delivery_input` | Records an input against a delivery, returns total applied input and intensity. |
| | `prc_update_delivery_grade` | Locks the row, validates the grade, updates it, returns the previous grade and net yield. |
| | `prc_close_season_summary` | Explicit cursor over a season's deliveries; returns count, gross/net kg and RWF value. |
| `packages/` | `pkg_agroledger` (spec + body) | Constants (`gc_default_loss_pct`, `gc_max_loss_pct`), `%TYPE` subtypes, validation helpers, the four calculations and four workflows. |
| `analytics/` | `01_ana_cooperative_season_summary.sql` | Yield and RWF value per cooperative and season. |
| | `02_ana_member_yield_ranking.sql` | Member leaderboard: CTE, `DENSE_RANK()`, running `SUM() OVER`, yield share. |
| | `03_ana_delivery_input_intensity.sql` | Per-delivery input intensity with `AVG() OVER (PARTITION BY season_code)`. |
| `triggers/` | Phase VI reference copies | Same logic as `phase6/scripts/` (the scripts there are the deployed versions). |

## Run order (SQL*Plus, from the project root)

```sql
CONNECT bruno_admin@localhost:1521/i_20251sen229_bruno_agro_db

@plsql\functions\01_fnc_calc_net_yield.sql
@plsql\functions\02_fnc_calc_delivery_value.sql
@plsql\functions\03_fnc_get_member_total_yield.sql
@plsql\functions\04_fnc_calc_input_intensity.sql
@plsql\procedures\01_prc_record_harvest_delivery.sql
@plsql\procedures\02_prc_attach_delivery_input.sql
@plsql\procedures\03_prc_update_delivery_grade.sql
@plsql\procedures\04_prc_close_season_summary.sql
@plsql\packages\01_pkg_agroledger_spec.sql
@plsql\packages\02_pkg_agroledger_body.sql

-- Tests (all end with ROLLBACK, so no test rows are kept)
@database\tests\01_test_functions.sql
@database\tests\02_test_procedures_and_package.sql
@database\tests\03_test_analytics.sql
```

## Test results on this machine (14 Dec 2026)

* `01_test_functions.sql`: 8 / 8 PASS (including the `-20011` and `-20021` error checks).
* `02_test_procedures_and_package.sql`: 5 / 5 PASS (record, attach, update grade, close season, invalid grade `-20212`).
* `03_test_analytics.sql`: no `INVALID` objects; the three analytics queries return 18, 85 and 520 rows.

## Error code ranges

* `-200xx`: functions · `-201xx`: procedures · `-202xx`: package

## Notes on fixes made while deploying

* Package constants cannot be used directly inside SQL, so the analytics call `pkg_agroledger.calc_net_yield(qty)` and rely on its default (`gc_default_loss_pct`).
* `MEMBER` has no `coop_id` column. The member ranking takes the cooperative from the member's deliveries (`MIN(hd.coop_id)`).
* 10 deliveries have a `NULL` harvest quantity after cleaning (invalid source values). The analytics skip them with `CASE` guards instead of failing.
