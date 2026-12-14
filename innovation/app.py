import os
import streamlit as st
import oracledb

st.set_page_config(page_title="AgroLedger Innovation Console", layout="wide")
st.title("AgroLedger — Live Oracle PDB Console (Phase VII Innovation)")

# Read credentials from environment variables (never hardcode passwords in Git)
default_dsn = os.getenv("ORACLE_DSN", "localhost:1521/I_20251SEN229_BRUNO_AGRO_DB")
default_user = os.getenv("ORACLE_USER", "BRUNO_ADMIN")

with st.sidebar:
    st.header("Oracle PDB Connection")
    dsn = st.text_input("DSN (host:port/PDB_SERVICE)", value=default_dsn)
    db_user = st.text_input("Schema / User", value=default_user)
    db_password = st.text_input("Password", value=os.getenv("ORACLE_PASSWORD", ""), type="password")
    connect_btn = st.button("Test / Refresh Connection")

def get_connection():
    if not db_password:
        raise ValueError("Enter your database password in the sidebar or set ORACLE_PASSWORD.")
    return oracledb.connect(user=db_user, password=db_password, dsn=dsn)

# 1. Verify PDB & Schema Context
try:
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
                       SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS schema_name
                FROM dual
            """)
            pdb_name, schema_name = cur.fetchone()

    st.success(f"Connected to PDB: **{pdb_name}** | Active Schema: **{schema_name}**")

    col1, col2, col3 = st.columns(3)
    with get_connection() as conn:
        with conn.cursor() as cur:
            for label, sql_stmt, target_col in [
                ("HOLIDAYS Rows", "SELECT COUNT(*) FROM HOLIDAYS", col1),
                ("STG_HARVEST_DATA Rows", "SELECT COUNT(*) FROM STG_HARVEST_DATA", col2),
                ("DML_AUDIT_LOG Rows", "SELECT COUNT(*) FROM DML_AUDIT_LOG", col3),
            ]:
                cur.execute(sql_stmt)
                count_val = cur.fetchone()[0]
                target_col.metric(label, count_val)

    # 2. Safe Parameterized Query on STG_HARVEST_DATA
    st.subheader("1. Query Staging Harvest Data (Bind Variables)")
    row_limit = st.slider("Rows to display", min_value=5, max_value=50, value=10, step=5)
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT *
                FROM (
                    SELECT t.*, ROWNUM AS rn
                    FROM STG_HARVEST_DATA t
                )
                WHERE rn <= :b_limit
                """,
                {"b_limit": row_limit},
            )
            cols = [d[0] for d in cur.description]
            rows = cur.fetchall()
            # Drop helper ROWNUM column for clean display
            if cols and cols[-1] == "RN":
                cols = cols[:-1]
                rows = [r[:-1] for r in rows]
            st.dataframe([dict(zip(cols, r)) for r in rows], use_container_width=True)

    # 3. Test DML Action (Enforced by Phase VI PL/SQL Triggers)
    st.subheader("2. Test DML Action (PL/SQL Trigger & Audit Enforcement)")
    st.caption(
        "Business rules remain in PL/SQL. Restricted actions are rejected by your Phase VI triggers "
        "and recorded in DML_AUDIT_LOG."
    )
    test_note = st.text_input("Sample Note / Filter Value (bound via :b_note)", value="Phase7_Live_Check")
    if st.button("Run Test Holiday Insert via Bind Variable"):
        try:
            with get_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        INSERT INTO HOLIDAYS (HOLIDAY_DATE, HOLIDAY_NAME)
                        VALUES (TRUNC(SYSDATE), :b_note)
                        """,
                        {"b_note": test_note},
                    )
                conn.commit()
            st.info("INSERT succeeded (check DML_AUDIT_LOG below for allowed/audited status).")
        except oracledb.DatabaseError as db_err:
            err_obj, = db_err.args
            st.warning(f"Database/Trigger Response: ORA-{err_obj.code}: {err_obj.message}")

    # 4. View Audit Log
    st.subheader("3. Recent DML_AUDIT_LOG Entries")
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT *
                FROM (
                    SELECT AUDIT_ID, DB_USERNAME, SESSION_USER, EVENT_TS,
                           TABLE_NAME, DML_OPERATION, DECISION_STATUS,
                           REASON_MESSAGE, ROW_KEY_INFO
                    FROM DML_AUDIT_LOG
                    ORDER BY AUDIT_ID DESC
                )
                WHERE ROWNUM <= :b_audit_limit
                """,
                {"b_audit_limit": 15},
            )
            a_cols = [d[0] for d in cur.description]
            a_rows = cur.fetchall()
            st.dataframe([dict(zip(a_cols, r)) for r in a_rows], use_container_width=True)

except Exception as exc:
    st.error(f"Connection / Query Error: {exc}")
    st.info(
        "Tip: Verify your Oracle listener and PDB I_20251SEN229_BRUNO_AGRO_DB are OPEN, "
        "check your DSN service name/port, and enter your password in the sidebar."
    )