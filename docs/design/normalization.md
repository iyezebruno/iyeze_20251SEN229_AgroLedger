# Normalization: UNF → 1NF → 2NF → 3NF (`agroLedger`)

## 1. Unnormalized Form (UNF)
Raw records from `data/raw/harvest_data.csv` contain a repeating pipe-delimited list (`inputs_used_list`) where each entry embeds four sub-values (`input_id:input_name:qty:supplier`), alongside flat denormalized columns.

### Sample Rows (UNF — 4 Real Rows from Raw Dataset)
1. `DEL-1001 | 2026-03-14 | 2026-A | Season A 2026 | COOP-01 | Kigali AgriCoop | Gasabo | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-01 | Maize | Grain | 640 | 420 | Grade A | INP-01:NPK 17-17-17:25kg:AgriSupply Rwanda|INP-03:Certified Hybrid Seed:10kg:Rwanda Seed Corp`
2. `DEL-1002 | 18/05/2026 | 2026-B | Season B 2026 | COOP-02 | Nyagatare Maize Growers | Nyagatare | Rwimiyaga | MEM-0041 | ANON_FARMER_0041 | +25078XXXX041 | Female | CRP-02 | Irish Potato | Tuber | 920 kg | 380 RWF | grade a | INP-02:Urea Fertilizer:15kg:AgriSupply Rwanda`
3. `DEL-1003 |  | 2026-A | Season A 2026 | COOP-01 | kigali agricoop | GASABO | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-03 | Climbing Beans | Legume | 510 | 750 |  | INP-04:DAP Fertilizer:20kg:Kigali AgroVet|INP-05:Organic Compost:50kg:GreenHills Ltd`
4. `DEL-1004 | 2026-08-22 | 2027-A | Season A 2027 | COOP-03 | Musanze Irish Potato Union | Musanze | Kinigi | MEM-0068 | ANON_FARMER_0068 | +25078XXXX068 | F | CRP-02 | Irish Potato | Tuber | 1240 | 380 RWF | GRADE B | INP-01:NPK 17-17-17:25kg:AgriSupply Rwanda|INP-02:Urea Fertilizer:15kg:AgriSupply Rwanda|INP-03:Certified Hybrid Seed:10kg:Rwanda Seed Corp`

* **Split Rule (UNF → 1NF):** Removed the repeating group (`inputs_used_list` and its colon-separated sub-fields) so that every column holds a single atomic value and each row represents one delivery-input pair.

---

## 2. First Normal Form (1NF)
Every cell is atomic, repeating groups are expanded into separate rows, and the composite primary key is `(delivery_id, input_id)`.

### Sample Rows (1NF — 4 Rows Derived from Above)
1. `(DEL-1001, INP-01) | 2026-03-14 | 2026-A | Season A 2026 | COOP-01 | Kigali AgriCoop | Gasabo | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-01 | Maize | Grain | 640 | 420 | Grade A | NPK 17-17-17 | 25kg | AgriSupply Rwanda`
2. `(DEL-1001, INP-03) | 2026-03-14 | 2026-A | Season A 2026 | COOP-01 | Kigali AgriCoop | Gasabo | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-01 | Maize | Grain | 640 | 420 | Grade A | Certified Hybrid Seed | 10kg | Rwanda Seed Corp`
3. `(DEL-1002, INP-02) | 18/05/2026 | 2026-B | Season B 2026 | COOP-02 | Nyagatare Maize Growers | Nyagatare | Rwimiyaga | MEM-0041 | ANON_FARMER_0041 | +25078XXXX041 | Female | CRP-02 | Irish Potato | Tuber | 920 kg | 380 RWF | grade a | Urea Fertilizer | 15kg | AgriSupply Rwanda`
4. `(DEL-1003, INP-04) |  | 2026-A | Season A 2026 | COOP-01 | kigali agricoop | GASABO | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-03 | Climbing Beans | Legume | 510 | 750 |  | DAP Fertilizer | 20kg | Kigali AgroVet`

---

## 3. Second Normal Form (2NF)
Because the 1NF table uses composite key `(delivery_id, input_id)`, attributes that depend on only part of the composite key are separated into their own tables.

* **Split Rule (1NF → 2NF):** Removed partial dependencies on `delivery_id` alone (`harvest_date`, `season_code`, `season_name`, `coop_id`, `coop_name`, `district`, `sector`, `member_id`, `member_alias`, `member_phone_masked`, `member_gender`, `crop_id`, `crop_name`, `crop_category`, `harvest_qty_kg`, `unit_price_rwf`, `quality_grade`) into `HARVEST_DELIVERY_FLAT` and partial dependencies on `input_id` alone (`input_name`, `default_qty`, `supplier_name`) into `INPUT_ITEM_FLAT`, leaving `applied_qty` in `DELIVERY_INPUT`.

### Sample Rows (2NF)
**`DELIVERY_INPUT` (PK: `delivery_id, input_id`)**
1. `DEL-1001 | INP-01 | 25kg`
2. `DEL-1001 | INP-03 | 10kg`
3. `DEL-1002 | INP-02 | 15kg`
4. `DEL-1003 | INP-04 | 20kg`

**`HARVEST_DELIVERY_FLAT` (PK: `delivery_id`)**
1. `DEL-1001 | 2026-03-14 | 2026-A | Season A 2026 | COOP-01 | Kigali AgriCoop | Gasabo | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-01 | Maize | Grain | 640 | 420 | Grade A`
2. `DEL-1002 | 18/05/2026 | 2026-B | Season B 2026 | COOP-02 | Nyagatare Maize Growers | Nyagatare | Rwimiyaga | MEM-0041 | ANON_FARMER_0041 | +25078XXXX041 | Female | CRP-02 | Irish Potato | Tuber | 920 kg | 380 RWF | grade a`
3. `DEL-1003 |  | 2026-A | Season A 2026 | COOP-01 | kigali agricoop | GASABO | Bumbogo | MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M | CRP-03 | Climbing Beans | Legume | 510 | 750 | `
4. `DEL-1004 | 2026-08-22 | 2027-A | Season A 2027 | COOP-03 | Musanze Irish Potato Union | Musanze | Kinigi | MEM-0068 | ANON_FARMER_0068 | +25078XXXX068 | F | CRP-02 | Irish Potato | Tuber | 1240 | 380 RWF | GRADE B`

---

## 4. Third Normal Form (3NF)
Every non-key attribute now depends solely on its table's primary key and nothing else (no transitive dependencies).

* **Split Rule (`season_name`):** Removed the transitive dependency where `season_name` depended on non-key `season_code` by creating `SEASON`.
* **Split Rule (`coop_name`, `district`, `sector`):** Removed the transitive dependency where `coop_name`, `district`, and `sector` depended on non-key `coop_id` by creating `COOPERATIVE`.
* **Split Rule (`member_alias`, `member_phone_masked`, `member_gender`):** Removed the transitive dependency where member attributes depended on non-key `member_id` by creating `MEMBER`.
* **Split Rule (`crop_name`, `crop_category`, `unit_price_rwf`):** Removed the transitive dependency where crop attributes depended on non-key `crop_id` by creating `CROP`.
* **Split Rule (`supplier_name`):** Removed the transitive dependency where `supplier_name` depended on non-key `supplier_id` (extracted from `INPUT_ITEM`) by creating `SUPPLIER`.

### Sample Rows (3NF — Key Tables)
**`COOPERATIVE` (PK: `coop_id`)**
1. `COOP-01 | Kigali AgriCoop | Gasabo | Bumbogo`
2. `COOP-02 | Nyagatare Maize Growers | Nyagatare | Rwimiyaga`
3. `COOP-03 | Musanze Irish Potato Union | Musanze | Kinigi`
4. `COOP-04 | Huye Coffee & Beans Coop | Huye | Tumba`

**`MEMBER` (PK: `member_id`)**
1. `MEM-0012 | ANON_FARMER_0012 | +25078XXXX012 | M`
2. `MEM-0041 | ANON_FARMER_0041 | +25078XXXX041 | Female`
3. `MEM-0068 | ANON_FARMER_0068 | +25078XXXX068 | F`
4. `MEM-0019 | ANON_FARMER_0019 | +25078XXXX019 | Male`

**`CROP` (PK: `crop_id`)**
1. `CRP-01 | Maize | Grain | 420`
2. `CRP-02 | Irish Potato | Tuber | 380 RWF`
3. `CRP-03 | Climbing Beans | Legume | 750`
4. `CRP-04 | Soybean | Legume | 680`

**`HARVEST_DELIVERY` (PK: `delivery_id`, FKs: `coop_id`, `member_id`, `season_code`, `crop_id`)**
1. `DEL-1001 | COOP-01 | MEM-0012 | 2026-A | CRP-01 | 2026-03-14 | 640 | Grade A`
2. `DEL-1002 | COOP-02 | MEM-0041 | 2026-B | CRP-02 | 18/05/2026 | 920 kg | grade a`
3. `DEL-1003 | COOP-01 | MEM-0012 | 2026-A | CRP-03 |  | 510 | `
4. `DEL-1004 | COOP-03 | MEM-0068 | 2027-A | CRP-02 | 2026-08-22 | 1240 | GRADE B`

**`DELIVERY_INPUT` (PK: `delivery_id, input_id`, FKs: `delivery_id`, `input_id`)**
1. `DEL-1001 | INP-01 | 25kg`
2. `DEL-1001 | INP-03 | 10kg`
3. `DEL-1002 | INP-02 | 15kg`
4. `DEL-1003 | INP-04 | 20kg`

**`SEASON` (PK: `season_code`)**
1. `2026-A | Season A 2026`
2. `2026-B | Season B 2026`
3. `2027-A | Season A 2027`

**`SUPPLIER` (PK: `supplier_id`)**
1. `SUP-01 | AgriSupply Rwanda`
2. `SUP-02 | Rwanda Seed Corp`
3. `SUP-03 | Kigali AgroVet`
4. `SUP-04 | GreenHills Ltd`

**`INPUT_ITEM` (PK: `input_id`, FK: `supplier_id`)**
1. `INP-01 | SUP-01 | NPK 17-17-17`
2. `INP-02 | SUP-01 | Urea Fertilizer`
3. `INP-03 | SUP-02 | Certified Hybrid Seed`
4. `INP-04 | SUP-03 | DAP Fertilizer`
5. `INP-05 | SUP-04 | Organic Compost`

---

## 5. Raw-to-3NF Field Mapping & Phase IV Cleaning Checklist

| Raw Column | Target Table.Column (or Dropped) | Phase IV Conversion & Cleaning Notes |
| :--- | :--- | :--- |
| `delivery_id` | `HARVEST_DELIVERY.delivery_id` | Trim whitespace; keep as primary key |
| `harvest_date` | `HARVEST_DELIVERY.harvest_date` | Convert `YYYY-MM-DD` and `DD/MM/YYYY` strings to `DATE`; leave missing values as `NULL` |
| `season_code` | `SEASON.season_code`, `HARVEST_DELIVERY.season_code` | Trim whitespace and standardize code casing |
| `season_name` | `SEASON.season_name` | Standardize season label formatting |
| `coop_id` | `COOPERATIVE.coop_id`, `HARVEST_DELIVERY.coop_id` | Standardize cooperative ID |
| `coop_name` | `COOPERATIVE.coop_name` | Standardize spelling/casing (`kigali agricoop` → `Kigali AgriCoop`, `Nyagatare Maize Grwrs` → `Nyagatare Maize Growers`) |
| `district` | `COOPERATIVE.district` | Standardize district casing (`GASABO` → `Gasabo`) |
| `sector` | `COOPERATIVE.sector` | Standardize sector casing (`rwimiyaga` → `Rwimiyaga`) |
| `member_id` | `MEMBER.member_id`, `HARVEST_DELIVERY.member_id` | Standardize member ID |
| `member_alias` | `MEMBER.member_alias` | Keep anonymised alias (`ANON_FARMER_XXXX`) |
| `member_phone_masked` | `MEMBER.member_phone_masked` | Keep masked phone number (`+25078XXXX###`) |
| `member_gender` | `MEMBER.member_gender` | Normalize labels (`Male`/`M` → `M`, `Female`/`F` → `F`) |
| `crop_id` | `CROP.crop_id`, `HARVEST_DELIVERY.crop_id` | Standardize crop ID |
| `crop_name` | `CROP.crop_name` | Standardize crop name casing |
| `crop_category` | `CROP.crop_category` | Standardize category casing |
| `harvest_qty_kg` | `HARVEST_DELIVERY.harvest_qty_kg` | Strip `kg` text suffix and convert to `NUMBER`; leave missing values as `NULL` |
| `unit_price_rwf` | `CROP.unit_price_rwf` | Strip `RWF` text suffix and convert to `NUMBER` |
| `quality_grade` | `HARVEST_DELIVERY.quality_grade` | Normalize casing (`GRADE B` → `Grade B`, `grade a` → `Grade A`); leave missing values as `NULL` |
| `inputs_used_list` | `SUPPLIER`, `INPUT_ITEM`, `DELIVERY_INPUT` | Split `|` into items and `:` into `input_id`, `input_name`, `applied_qty_kg`, and `supplier_name`; strip `kg` and convert `applied_qty_kg` to `NUMBER` |