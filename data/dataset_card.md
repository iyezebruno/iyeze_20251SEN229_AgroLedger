# Dataset Card: Cooperative Crop Input and Harvest Ledger (`agroLedger`)

## 1. Dataset Metadata
* **File Path:** `data/raw/harvest_data.csv`
* **Source Link:** Simulated / Anonymised Rwandan Cooperative Agricultural Production Log (`iyeze_20251SEN229_agroLedger` project repository)
* **Licence:** CC BY 4.0 (Creative Commons Attribution 4.0 International)
* **Format:** CSV (UTF-8, comma-delimited, 19 columns)
* **Size:** 520 records (~98 KB)
* **Date Collected:** 2026-11-24
* **What One Record Represents:** One unnormalized harvest delivery batch submitted by an anonymised cooperative farmer during an agricultural season, including embedded cooperative location metadata, crop details, and a pipe-delimited repeating list (`inputs_used_list`) of agricultural inputs applied to that batch.
* **Privacy & Anonymisation:** All personal identifiable information (PII) has been anonymised prior to storage. Farmer names are replaced with pseudonymous codes (`ANON_FARMER_0001`–`ANON_FARMER_0085`), national IDs are omitted, and phone numbers are masked (`+25078XXXX001`).

---

## 2. Data Quality Audit (Counts Only — Uncleaned Raw State)
Per Phase II guidelines, no edits or fixes have been applied to `data/raw/harvest_data.csv`. All defects below are logged for cleaning in Phase IV:

| Quality Dimension | Affected Column(s) | Exact Count | Issue Description |
| :--- | :--- | :--- | :--- |
| **Duplicate Records** | Entire Row | **12** | Exact duplicate rows present in the raw export (508 unique records + 12 duplicates = 520 total rows). |
| **Missing Dates** | `harvest_date` | **32** | Empty/null harvest date strings. |
| **Missing Quantities** | `harvest_qty_kg` | **13** | Empty/null harvest quantity entries. |
| **Missing Quality Grades** | `quality_grade` | **104** | Empty/null quality grade values. |
| **Inconsistent Date Formats** | `harvest_date` | **46** | Dates stored as `DD/MM/YYYY` instead of ISO `YYYY-MM-DD`. |
| **Inconsistent Spelling / Casing** | `coop_name` | **6 spellings** (for 4 cooperatives) | e.g., `"Kigali AgriCoop"` vs `"kigali agricoop"`; `"Nyagatare Maize Growers"` vs `"Nyagatare Maize Grwrs"`. |
| **Inconsistent Spelling / Casing** | `district` | **5 spellings** (for 4 districts) | e.g., `"Gasabo"` vs `"GASABO"`. |
| **Inconsistent Labels** | `member_gender` | **4 labels** | Mixed codes and full words (`"M"`, `"F"`, `"Male"`, `"Female"`). |
| **Inconsistent Labels** | `quality_grade` | **4 labels** | Mixed casing (`"Grade A"`, `"grade a"`, `"Grade B"`, `"GRADE B"`). |
| **Numbers Stored as Text** | `harvest_qty_kg` | **20** | Values include text unit suffix (e.g., `"850 kg"`) instead of pure numeric values. |
| **Numbers Stored as Text** | `unit_price_rwf` | **131** | Values include currency suffix (e.g., `"380 RWF"`) instead of pure numeric values. |
| **Repeating Group (UNF)** | `inputs_used_list` | **520** | Multi-valued pipe-separated string containing 1 to 3 composite input records (`input_id:name:qty:supplier`) per row. |