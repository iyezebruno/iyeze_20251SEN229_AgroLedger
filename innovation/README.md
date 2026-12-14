# AgroLedger: Phase VII Innovation Console

**Student:** IYEZE Bruno (`20251SEN229`) · **Group:** I
**File:** `innovation/app.py` (Streamlit + python-oracledb)

## What it does

A live web console connected to the Oracle PDB `I_20251SEN229_BRUNO_AGRO_DB` as `BRUNO_ADMIN`:

1. Confirms the active PDB and schema (`SYS_CONTEXT('USERENV', ...)`).
2. Shows live row counts for `HOLIDAYS`, `STG_HARVEST_DATA` and `DML_AUDIT_LOG`.
3. Queries staging harvest rows using a **bind variable** (`:b_limit`), never string concatenation.
4. Runs a test `INSERT` into `HOLIDAYS` through a bind variable (`:b_note`). The Phase VI trigger decides whether it is allowed; the console shows the database's answer.
5. Lists the latest `DML_AUDIT_LOG` entries, so denied attempts are visible.

All business and security rules stay in PL/SQL. The console cannot bypass them.

## Run it

From the project root:

```powershell
python -m venv .venv
.\.venv\Scripts\activate
pip install -r innovation\requirements.txt
$env:ORACLE_DSN = "localhost:1521/i_20251sen229_bruno_agro_db"
$env:ORACLE_USER = "BRUNO_ADMIN"
streamlit run innovation\app.py
```

Open http://localhost:8501 and type the password in the sidebar (or set `$env:ORACLE_PASSWORD` for the session). Never commit a password.

## Screenshots (taken on this machine, 14 Dec 2026)

| File | Shows |
| :--- | :--- |
| `screenshots/phase7_01_console_baseline.png` | Connected to `I_20251SEN229_BRUNO_AGRO_DB` as `BRUNO_ADMIN`; counts 3 / 520 / 0; bind-variable staging query. |
| `screenshots/phase7_02_connection_sidebar_table.png` | Test insert on a Monday: blocked with `ORA-20001` by `TRG_HOLIDAYS_DML_GUARD`, and the `DENIED` row in `DML_AUDIT_LOG`. |

![Console baseline](screenshots/phase7_01_console_baseline.png)

![Trigger response and audit log](screenshots/phase7_02_connection_sidebar_table.png)

## Fixes made in this version

* The test insert now writes `HOLIDAY_NAME` (the earlier `DESCRIPTION` column does not exist in `HOLIDAYS`).
