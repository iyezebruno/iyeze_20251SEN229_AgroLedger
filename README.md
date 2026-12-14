# iyeze_20251SEN229_agroLedger
**AgroLedger: Cooperative Crop Input and Harvest Ledger**

**Student:** IYEZE Bruno (`20251SEN229`)
**Group:** I
**Target Container (PDB):** `I_20251SEN229_BRUNO_AGRO_DB` (CDB `ORCL`, Oracle Database 21c)
**Schema:** `BRUNO_ADMIN`

All scripts in this repository were run on my own laptop on 14 Dec 2026. Logs are in `logs/` and next to each script, and the screenshots were taken on the same machine.

---

## Phase I: Business Process Modeling

1. **Selected business process**
   * **Process name:** Subsidized Input Distribution and Quota Verification
   * **Description:** The core cooperative workflow: smallholder farmers request subsidized seeds and fertilizers, the database checks quota and stock, distributions are logged, and harvest and analytics views are updated.
2. **Modeling tool:** `draw.io` (`diagrams.net`), BPMN 2.0
3. **Published diagram link**
   * Interactive diagram: [View Subsidized Input Distribution Process Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#G17auaTHwwnr9TOmB5m2W4eXltoUbUUGoX)
4. **Documentation & exports**
   * Process explanation: `docs/business process/business_process_explanation.pdf`
   * Diagram PDF: `docs/business process/business_process_diagram.pdf`

---

## Phase II: Data Modeling & Normalization

1. **Dataset & generation script**
   * Generator & audit script: `generate_and_audit.py` (seeded, reproducible)
   * Raw dataset: `data/raw/harvest_data.csv` (520 rows, 19 columns, 133 KB)
   * Dataset card: `data/dataset_card.md`
2. **Normalization & logical design**
   * Normalization (UNF to 3NF): `docs/design/normalization.md`
   * Data dictionary: `docs/design/data_dictionary.md`
3. **Entity-relationship diagrams**
   * ERD: `docs/design/erd.png`
   * draw.io ERD export: `docs/design/erd.drawio.png`

---

## Phase III: Database Setup, Schema & Objects

### 1. PDB, user and tablespaces (`database/setup/`, run as `SYSDBA`)

| Script | Result on this machine |
| :--- | :--- |
| `01_create_pdb.sql` | `I_20251SEN229_BRUNO_AGRO_DB` created from `PDB$SEED`, opened `READ WRITE`, state saved |
| `02_create_user.sql` | `BRUNO_ADMIN` granted `CONNECT`, `RESOURCE`, `DBA` |
| `03_tablespaces.sql` | `AGRI_DATA` (100 MB), `AGRI_IDX` (50 MB), `AGRI_TEMP` (50 MB), all autoextend, unlimited quota |
| `04_archive_log.sql` | CDB is in `NOARCHIVELOG` mode (steps to enable it are in the script, commented out) |
| `05_verify_pdb_setup.sql` | Output saved to `screenshots/05_verify_output.txt` |

Data files live in `C:\APP\ORADATA\ORCL\I_20251SEN229_BRUNO_AGRO_DB\`.

| Screenshot | Shows |
| :--- | :--- |
| `screenshots/task1_pdb_open_saved_state.png` | `SHOW PDBS` and saved `OPEN` state |
| `screenshots/task2_user_and_roles.png` | `BRUNO_ADMIN` status, default tablespaces and roles |
| `screenshots/task3_tablespaces.png` | AGRI tablespaces and quotas |
| `screenshots/task4_archive_log_mode.png` | `ARCHIVE LOG LIST` and log mode |
| `screenshots/task5_tablespace_datafiles.png` | All data and temp files of the PDB |
| `screenshots/task6_verify_output.png` | Final setup verification |

### 2. DDL (`database/ddl/`, run as `BRUNO_ADMIN`)
* Tables: `01_create_tables.sql` (8 tables)
* Constraints: `02_constraints.sql` (PK, FK, UNIQUE, CHECK)
* Indexes: `03_indexes.sql` (8 indexes in `AGRI_IDX`)
* Views: `04_views.sql` (`vw_delivery_report`, `vw_season_crop_summary`, `vw_crop_catalog_ro`)

### 3. Staging load
* Staging table: `database/dml/05_staging_load.sql`
* Insert generator: `database/dml/gen_staging_inserts.py` creates `05b_insert_staging.sql` from the CSV (one row per CSV row; the first input of `inputs_used_list` goes into `supplier_name` / `input_name` / `applied_qty_kg`)
* Staging load log: `database/dml/load_stg.log` (520 rows staged)

---

## Phase IV: ETL Loading, Testing & Verification

1. **Cleaning & target load**
   * `database/dml/06_clean.sql`: trims text, uppercases codes, gender and grades (`Grade A` becomes `GRADE_A`), and standardises crop categories
   * `database/dml/07_load_tables.sql`: loads the 3NF tables; dates in `YYYY-MM-DD` or `DD/MM/YYYY` are parsed with `DEFAULT NULL ON CONVERSION ERROR`
2. **Integrity, cascade & validation**
   * `database/tests/08_constraint_tests.sql`: UNIQUE, CHECK, FK, NOT NULL and read-only-view violations all raise the expected `ORA-` errors
   * `database/tests/09_cascade_tests.sql`: `ON DELETE CASCADE`, `SET NULL` and restrict (`ORA-02292`) behaviour
   * `database/tests/10_validation.sql`: final counts and object status
   * Combined log: `database/tests/08_09_test_results.log`
3. **Execution log & screenshot**
   * SQL\*Plus spool: `docs/phase4_execution.log`
   * Screenshot: `screenshots/phase4/phase4_validation_status.png`
4. **Verification results**

   | Table | Rows |
   | :--- | ---: |
   | `STG_HARVEST_DATA` | 520 |
   | `COOPERATIVE` | 6 |
   | `MEMBER` | 85 |
   | `SEASON` | 3 |
   | `CROP` | 4 |
   | `SUPPLIER` | 4 |
   | `INPUT_ITEM` | 5 |
   | `HARVEST_DELIVERY` | 520 |
   | `DELIVERY_INPUT` | 555 |

   * **Leftover test records from 08/09:** `0` (every test block ends with `ROLLBACK`)
   * **Object status in `I_20251SEN229_BRUNO_AGRO_DB`:** all objects `VALID` (`SELECT ... FROM user_objects WHERE status <> 'VALID'` returns no rows)

![Phase IV validation](screenshots/phase4/phase4_validation_status.png)

---

## Phase V: PL/SQL Programming & Analytics (`plsql/`)

The full object reference and run commands are in [`plsql/README.md`](plsql/README.md).

### 1. Core subprograms & `pkg_agroledger`
* **Functions (`plsql/functions/`):**
  * `fnc_calc_net_yield`: net post-harvest yield (kg) after a loss percentage (default `5.00%`).
  * `fnc_calc_delivery_value`: gross delivery value (RWF) from `harvest_qty_kg` and the crop's unit price.
  * `fnc_get_member_total_yield`: total delivered yield (kg) for a member, optionally for one season.
  * `fnc_calc_input_intensity`: applied input per kg of harvest, with safe handling of a zero harvest.
* **Procedures (`plsql/procedures/`):**
  * `prc_record_harvest_delivery`: validates foreign keys and harvest weight, inserts into `harvest_delivery`, returns the delivery ID and RWF value.
  * `prc_attach_delivery_input`: validates the delivery and input, records `delivery_input` quantities, returns total applied input and intensity.
  * `prc_update_delivery_grade`: locks the delivery row, validates `quality_grade`, updates it, returns the previous grade and recalculated net yield.
  * `prc_close_season_summary`: loops over a season's deliveries with an explicit cursor; returns delivery count, gross/net weight and gross RWF value.
* **Package (`plsql/packages/pkg_agroledger`):** specification and body grouping constants, `%TYPE` subtypes, validation helpers, calculation functions and workflow procedures under one error-handling scheme.
* **Why the logic lives in the database:** validation, yield/value calculations, row locking and season roll-ups in Oracle give the same rules to SQL\*Plus, batch scripts and applications, with fewer round-trips.

### 2. Design & engineering standards
* **Resilience to schema changes (`%TYPE` & `%ROWTYPE`):** parameters, variables and package subtypes are anchored to column and table types.
* **Configurable constants:** loss bounds and defaults are package constants (`gc_default_loss_pct`, `gc_max_loss_pct`), not scattered literals.
* **Exceptions & error codes:** predefined exceptions (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `ZERO_DIVIDE`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX`) are handled, and custom errors use `RAISE_APPLICATION_ERROR` (`-200xx` functions, `-201xx` procedures, `-202xx` package).
* **Transaction boundaries:** test scripts end with `ROLLBACK`; procedures use `SAVEPOINT` / `ROLLBACK TO` where needed.
* **Analytics & window functions (`plsql/analytics/`):**
  * `01_ana_cooperative_season_summary.sql`: yield and RWF value per cooperative and season (`LEFT JOIN`, `GROUP BY`, `NVL`, package calculations).
  * `02_ana_member_yield_ranking.sql`: member leaderboard (`CTE`, `DENSE_RANK()`, running `SUM() OVER ()`, yield share).
  * `03_ana_delivery_input_intensity.sql`: input intensity and seasonal value benchmarks (`AVG() OVER (PARTITION BY season_code)`).
* **Test results:** `01_test_functions.sql` 8/8 PASS, `02_test_procedures_and_package.sql` 5/5 PASS, `03_test_analytics.sql` no invalid objects, analytics return 18 / 85 / 520 rows (logs in `logs/`).
* **Naming conventions:** functions `fnc_<name>`, procedures `prc_<name>`, package `pkg_agroledger`, cursors `cur_<name>`, parameters `p_<name>`, local variables `v_<name>`, constants `c_<name>` / `gc_<name>`.

---

## Phase VI: Triggers, Restriction Rules & Autonomous Auditing

### Overview
Phase VI adds a business-rule restriction function, a statement trigger, a compound DML trigger and autonomous audit logging to AgroLedger. All objects are deployed and verified in **`I_20251SEN229_BRUNO_AGRO_DB`** under **`BRUNO_ADMIN`**.

### Rule
DML on `HOLIDAYS` and `STG_HARVEST_DATA` is **denied on weekdays (Mon–Fri)**, and also when the following month has an active holiday in `HOLIDAYS`. Every attempt, allowed or denied, is written to `DML_AUDIT_LOG` by an autonomous transaction, so denied attempts are kept even though the DML is rolled back.

### Tables
* `HOLIDAYS` (3 baseline rows)
* `STG_HARVEST_DATA` (520 baseline rows)
* `DML_AUDIT_LOG` (9 columns: `audit_id`, `db_username`, `session_user`, `event_ts`, `table_name`, `dml_operation`, `decision_status`, `reason_message`, `row_key_info`)

### Objects & status

| Object | Type | Purpose | Status |
| :--- | :--- | :--- | :--- |
| `FNC_IS_DML_RESTRICTED` | `FUNCTION` | Decides whether DML is restricted on a given date | `VALID` |
| `PRC_LOG_DML_AUDIT` | `PROCEDURE` | Writes audit rows with `PRAGMA AUTONOMOUS_TRANSACTION` and `SEQ_DML_AUDIT_LOG` | `VALID` |
| `SEQ_DML_AUDIT_LOG` | `SEQUENCE` | Primary keys for `DML_AUDIT_LOG` | `VALID` |
| `TRG_HOLIDAYS_DML_GUARD` | `TRIGGER` | `BEFORE STATEMENT` on `HOLIDAYS` (`INSERT OR UPDATE OR DELETE`) | `VALID` (`ENABLED`) |
| `TRG_STG_HARVEST_COMPOUND` | `TRIGGER` | `COMPOUND` on `STG_HARVEST_DATA` (`INSERT OR UPDATE OR DELETE`) | `VALID` (`ENABLED`) |

### Execution order
Run in SQL\*Plus connected to `I_20251SEN229_BRUNO_AGRO_DB` as `BRUNO_ADMIN`:

0. `queries/01_create_phase6_tables.sql`: creates `HOLIDAYS` (3 rows) and `DML_AUDIT_LOG`.
1. `phase6/scripts/01_audit_sequence_and_proc.sql`: `SEQ_DML_AUDIT_LOG` and `PRC_LOG_DML_AUDIT`.
2. `phase6/scripts/02_restriction_function.sql`: `FNC_IS_DML_RESTRICTED`.
3. `phase6/scripts/03_dml_triggers.sql`: `TRG_HOLIDAYS_DML_GUARD` and `TRG_STG_HARVEST_COMPOUND`.
4. `phase6/scripts/04_verify_phase6_cleanup.sql`: clears test audit rows, resets the sequence, checks trigger status and baseline counts.
5. `phase6/scripts/05_export_live_objects.sql`: exports the live DDL to `phase6/scripts/exported_live_objects.sql`.

> **Dependency note:** `04_verify_phase6_cleanup.sql` recreates `SEQ_DML_AUDIT_LOG`, so run `01` and `03` again afterwards to keep the procedure and triggers `VALID`.

### Verification & screenshots

**1. Valid objects & schema context**: PDB `I_20251SEN229_BRUNO_AGRO_DB`, user `BRUNO_ADMIN`, all five objects `VALID`.

![Phase VI valid objects](phase6/screenshots/phase6_01_objects_valid.png)

**2. Audit log & trigger check**: both triggers `ENABLED`, `DML_AUDIT_LOG` empty after cleanup.

![Phase VI audit log check](phase6/screenshots/phase6_02_audit_log_check.png)

**3. Baseline counts**: `DML_AUDIT_LOG = 0`, `HOLIDAYS = 3`, `STG_HARVEST_DATA = 520`.

![Phase VI baseline counts](phase6/screenshots/phase6_03_baseline_counts.png)

**4. Rule in action (Monday 14 Dec 2026)**: an `INSERT` into `HOLIDAYS` fails with `ORA-20001` and an `UPDATE` on `STG_HARVEST_DATA` fails with `ORA-20002`; both attempts are recorded as `DENIED` in `DML_AUDIT_LOG`. The audit log was then reset to its baseline.

![Phase VI trigger denial and audit](phase6/screenshots/phase6_04_trigger_denied_audit.png)

---

## Phase VII: Documentation, Innovation & Final Presentation

### Problem and objectives

**Problem statement:** Rural agricultural cooperatives often track crop input distributions and harvests in manual registers or disconnected spreadsheets. This leads to allocation errors, duplicate entries, no seasonal or district visibility, and weak auditing of sensitive data changes.

**Main objective:** Design and build an Oracle PL/SQL database and an interactive console that enforce business and security rules, log data changes, and give reliable harvest and operational insights.

**Specific objectives:**
* Normalize and model cooperative input and harvest data into a documented 3NF schema.
* Create and populate a dedicated Oracle PDB (`I_20251SEN229_BRUNO_AGRO_DB`) with repeatable SQL scripts.
* Build PL/SQL procedures, functions, a package, cursors and analytic queries for business logic and reporting.
* Enforce weekday/holiday DML restrictions, privilege controls, bind-variable SQL injection protection and audit logging.
* Deliver an interactive Phase VII console (`innovation/app.py`) and end-to-end 8-stage pipeline documentation.

### Data source
* **Dataset:** AgroLedger Cooperative Harvest & Input Dataset (staged in `STG_HARVEST_DATA` with `HOLIDAYS` and the reference/operational tables)
* **Source:** synthetic academic dataset generated by `generate_and_audit.py` (fixed random seed 42, anonymised farmer aliases and masked phone numbers)
* **License:** academic sample dataset created for this project (no third-party data)
* **Size:** `harvest_data.csv`, 133 KB, 520 rows × 19 columns; 3 holiday rows
* **Dataset card:** `data/dataset_card.md`

### Business process
* **Modeling tool:** draw.io (diagrams.net)
* **Diagram & explanation:** `docs/business process/` (see Phase I)

### Database design
* **ERD:** `docs/design/erd.png`
* **Normalization & data dictionary:** `docs/design/normalization.md`, `docs/design/data_dictionary.md`

### How to run

All commands run from the project root (for example `C:\Users\iyeze\Downloads\iyeze_20251SEN229_AgroLedger`).

1. **Create the PDB, user and tablespaces** (as SYSDBA):
   ```sql
   sqlplus / as sysdba
   @database\setup\01_create_pdb.sql
   @database\setup\02_create_user.sql
   @database\setup\03_tablespaces.sql
   @database\setup\04_archive_log.sql
   @database\setup\05_verify_pdb_setup.sql
   ```
   `01_create_pdb.sql` and `02_create_user.sql` ask for the `BRUNO_ADMIN` password when they run (the input is hidden). No password is stored in this repository.
2. **Create the schema and load the data** (as `BRUNO_ADMIN`):
   ```sql
   sqlplus bruno_admin@localhost:1521/i_20251sen229_bruno_agro_db
   @database\ddl\01_create_tables.sql
   @database\ddl\02_constraints.sql
   @database\ddl\03_indexes.sql
   @database\dml\05_staging_load.sql
   @database\dml\05b_insert_staging.sql
   @database\dml\06_clean.sql
   @database\dml\07_load_tables.sql
   @database\ddl\04_views.sql
   ```
   To rebuild `05b_insert_staging.sql` from the CSV: `python database\dml\gen_staging_inserts.py`.
3. **Deploy the PL/SQL** (Phase V): see [`plsql/README.md`](plsql/README.md).
4. **Deploy the Phase VI tables, function and triggers:** see Phase VI above.
5. **Run the tests:** `database\tests\01` to `03` (Phase V) and `08` to `10` (Phase IV).
6. **Start the Phase VII console:**
   ```powershell
   python -m venv .venv
   .\.venv\Scripts\activate
   pip install -r innovation\requirements.txt
   streamlit run innovation\app.py
   ```
   Connect to DSN `localhost:1521/i_20251sen229_bruno_agro_db` as `BRUNO_ADMIN` and type the password in the sidebar. Never hardcode passwords in code or commits.

### PL/SQL, triggers and security
* **Procedures, functions & package:** modular PL/SQL handles business operations, calculations, cursor processing and window-function analytics.
* **Triggers & rule enforcement:** DML on weekdays or before an upcoming holiday month is blocked with a clear error message.
* **Audit logging (`DML_AUDIT_LOG`):** allowed and denied actions are recorded with user, timestamp, table, operation and decision, so denied attempts stay visible.
* **Access control & SQL injection prevention:** privileges restrict unauthorized users, bind variables prevent SQL injection, and the triggers run inside the PDB whatever client is used.

### Innovation
* **Overview:** the Streamlit console (`innovation/app.py`) connects to `I_20251SEN229_BRUNO_AGRO_DB`, shows live counts (`HOLIDAYS`, `STG_HARVEST_DATA`, `DML_AUDIT_LOG`), queries with bind variables, and shows how the PL/SQL triggers answer a test insert.
* **Tools:** Python, Streamlit, python-oracledb.
* **Documentation & evidence:** [`innovation/README.md`](innovation/README.md) and `innovation/screenshots/`.

![Phase VII console](innovation/screenshots/phase7_01_console_baseline.png)

![Phase VII trigger response](innovation/screenshots/phase7_02_connection_sidebar_table.png)

### Data pipeline, challenges and future work

**8-stage data pipeline:** `docs/pipeline/data_pipeline.png` (the stages are also listed on slide 9 of the presentation).

![8-stage pipeline](docs/pipeline/data_pipeline.png)

1. **Data source (Phases 0, II):** generated raw dataset in `data/raw/`.
2. **Quality check & design (Phase II):** defect counts in `data/dataset_card.md`, UNF to 3NF, ERD and data dictionary.
3. **Database (Phase III):** PDB `I_20251SEN229_BRUNO_AGRO_DB`, user `BRUNO_ADMIN`, AGRI tablespaces.
4. **Cleaning & loading (Phase IV):** type casting, case and grade fixes, mixed date formats, load into 3NF tables.
5. **Business logic (Phase V):** procedures, functions, package, cursors and window-function analytics.
6. **Rules, security & auditing (Phase VI):** allow/deny triggers and `DML_AUDIT_LOG`.
7. **Innovation (Phase VII):** Streamlit console connected to the PDB.
8. **Final results (Phase VII):** live KPIs, filtered views, audit visibility and operational decisions.

**Challenges & solutions:**
* A new PDB has no `USERS` tablespace, so the quota grant moved to the AGRI tablespaces in `03_tablespaces.sql`.
* `&` inside text made SQL\*Plus prompt for a substitution variable; `06_clean.sql` now uses `SET DEFINE OFF`.
* Grades such as `Grade A` / `GRADE B` and genders such as `Male` were being discarded during cleaning; they are now normalised (`GRADE_A`, `MALE`) before validation.
* Mixed date formats (`YYYY-MM-DD`, `DD/MM/YYYY`, blanks) broke the load; they are now parsed with `DEFAULT NULL ON CONVERSION ERROR`.
* The audit procedure referred to columns that did not exist (`attempted_by`, `attempted_at`); it now writes the real `DML_AUDIT_LOG` columns.
* Passwords are kept out of source files; the console reads them from the sidebar or an environment variable.

**Future work:** scheduled jobs and alerts (`DBMS_SCHEDULER`), role-based reporting views, seasonal yield forecasting, and automated regression tests for the PL/SQL and the console.

### Presentation
* `docs/presentation/GrpI_20251SEN229_Bruno_AgroLedger_presentation.pptx` (10 slides)

### References
* Oracle Corporation. (2026). *Oracle Database PL/SQL Language Reference*. https://docs.oracle.com/
* Oracle Corporation. (2026). *python-oracledb Documentation*. https://python-oracledb.readthedocs.io/
* Streamlit Inc. (2026). *Streamlit Documentation*. https://docs.streamlit.io/
* Object Management Group. (2011). *Business Process Model and Notation (BPMN) Version 2.0*. https://www.omg.org/spec/BPMN/2.0/
