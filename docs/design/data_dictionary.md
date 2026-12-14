# Data Dictionary: Cooperative Crop Input and Harvest Ledger (`agroLedger`) — Phase IV

## 1. `COOPERATIVE`
* **Purpose:** Stores agricultural cooperative organizations and the administrative districts and sectors where they operate.
* **Normalization (3NF):** Each row represents a single cooperative (`coop_id`), and `coop_name`, `district`, and `sector` depend solely on `coop_id` with no repeating groups or transitive dependencies.
* **Keys:** Surrogate/identity key `coop_id` (`NUMBER(10)`) avoids reliance on mutable names or multi-column location keys; `coop_name` is `UNIQUE` (`uq_cooperative_coop_name`) so each cooperative appears once.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `coop_id` | `NUMBER(10)` | No | `PK` (`pk_cooperative`, identity) | Uniquely identifies each cooperative across deliveries and queries. |
| `coop_name` | `VARCHAR2(120)` | No | `UQ` (`uq_cooperative_coop_name`), `NOT NULL` | Official name of the cooperative; enforced unique to prevent duplicates. |
| `district` | `VARCHAR2(60)` | No | `NOT NULL` | Administrative district used for regional reporting and filtering. |
| `sector` | `VARCHAR2(60)` | No | `NOT NULL` | Administrative sector specifying local cooperative operations. |

---

## 2. `MEMBER`
* **Purpose:** Stores anonymised farmer/member profiles in the cooperative system while protecting personal data.
* **Normalization (3NF):** `member_alias`, `member_phone_masked`, and `member_gender` depend directly on `member_id` with no transitive dependencies.
* **Keys:** `member_id` (`NUMBER(10)`) is the primary key; `member_alias` is `UNIQUE` (`uq_member_member_alias`) so each pseudonymous code maps to a single member.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `member_id` | `NUMBER(10)` | No | `PK` (`pk_member`, identity) | Stable internal key linking members to harvest delivery records. |
| `member_alias` | `VARCHAR2(40)` | No | `UQ` (`uq_member_member_alias`), `NOT NULL` | Pseudonymous code identifying the farmer without exposing real identity. |
| `member_phone_masked` | `VARCHAR2(30)` | Yes | None | Masked phone number kept optional when not recorded or masked. |
| `member_gender` | `VARCHAR2(15)` | Yes | `CK` (`ck_member_member_gender`) | Optional gender value restricted to standard codes/labels when provided. |

---

## 3. `SEASON`
* **Purpose:** Stores agricultural planting and harvesting seasons used to group deliveries over time.
* **Normalization (3NF):** `season_name` describes the single season identified by `season_code`, satisfying 3NF.
* **Keys:** Natural code `season_code` (`VARCHAR2(20)`) serves as `PK` (`pk_season`), and `season_name` is `UNIQUE` (`uq_season_season_name`) to prevent duplicate season titles.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `season_code` | `VARCHAR2(20)` | No | `PK` (`pk_season`) | Concise season code (e.g., `2026A`) used for seasonal filtering and joins. |
| `season_name` | `VARCHAR2(80)` | No | `UQ` (`uq_season_season_name`), `NOT NULL` | Descriptive display name of the agricultural season for reports. |

---

## 4. `CROP`
* **Purpose:** Stores reference details and per-kilogram pricing in RWF for harvested crops.
* **Normalization (3NF):** `crop_name`, `crop_category`, and `unit_price_rwf` depend directly on `crop_id`, keeping unit pricing centralized rather than duplicated across deliveries.
* **Keys:** `crop_id` (`NUMBER(10)`) is `PK` (`pk_crop`); `crop_name` is `UNIQUE` (`uq_crop_crop_name`) to avoid duplicate crop entries.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `crop_id` | `NUMBER(10)` | No | `PK` (`pk_crop`, identity) | Unique key for each crop referenced by harvest deliveries. |
| `crop_name` | `VARCHAR2(80)` | No | `UQ` (`uq_crop_crop_name`), `NOT NULL` | Common crop name (e.g., Maize, Beans, Irish Potato). |
| `crop_category` | `VARCHAR2(40)` | No | `CK` (`ck_crop_crop_category`), `NOT NULL` | Classification group (e.g., Grain, Tuber, Legume) for category summaries. |
| `unit_price_rwf` | `NUMBER(10,2)` | No | `CK` (`ck_crop_unit_price_rwf`), `NOT NULL` | Reference price per kg in RWF; constrained to `> 0` to prevent invalid/negative prices. |

---

## 5. `HARVEST_DELIVERY`
* **Purpose:** Stores individual harvest delivery submissions made by members for a crop and season through a cooperative.
* **Normalization (3NF):** Every non-key column (`harvest_date`, `harvest_qty_kg`, `quality_grade`) depends on `delivery_id`, while cooperative, member, season, and crop attributes stay in their parent tables.
* **Keys:** Surrogate `delivery_id` (`NUMBER(10)`) is `PK` (`pk_harvest_delivery`), with foreign keys to `COOPERATIVE`, `MEMBER`, `SEASON`, and `CROP`.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `delivery_id` | `NUMBER(10)` | No | `PK` (`pk_harvest_delivery`, identity) | Unique identifier for each harvest delivery record. |
| `coop_id` | `NUMBER(10)` | No | `FK` (`fk_harvest_delivery_coop`) -> `COOPERATIVE(coop_id)`, `NOT NULL` | References the cooperative receiving the harvest delivery. |
| `member_id` | `NUMBER(10)` | No | `FK` (`fk_harvest_delivery_member`) -> `MEMBER(member_id)`, `NOT NULL` | References the member who submitted the harvest delivery. |
| `season_code` | `VARCHAR2(20)` | No | `FK` (`fk_harvest_delivery_season`) -> `SEASON(season_code)`, `NOT NULL` | References the agricultural season in which the delivery occurred. |
| `crop_id` | `NUMBER(10)` | No | `FK` (`fk_harvest_delivery_crop`) -> `CROP(crop_id)`, `NOT NULL` | References the harvested crop type. |
| `harvest_date` | `DATE` | Yes | `DEFAULT SYSDATE` | Date of harvest delivery; defaults to `SYSDATE` when omitted and allows `NULL` if unrecorded. |
| `harvest_qty_kg` | `NUMBER(10,2)` | Yes | `CK` (`ck_harvest_delivery_harvest_qty_kg`) | Delivered weight in kg; when populated, must be `> 0`. |
| `quality_grade` | `VARCHAR2(20)` | Yes | `DEFAULT 'STANDARD'`, `CK` (`ck_harvest_delivery_quality_grade`) | Assessed quality grade defaulting to `'STANDARD'` and restricted to valid grade values when provided. |

---

## 6. `SUPPLIER`
* **Purpose:** Stores vendors/suppliers that provide agricultural inputs.
* **Normalization (3NF):** `supplier_name` depends solely on `supplier_id` with no repeating or transitive attributes.
* **Keys:** `supplier_id` (`NUMBER(10)`) is `PK` (`pk_supplier`); `supplier_name` is `UNIQUE` (`uq_supplier_supplier_name`).

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `supplier_id` | `NUMBER(10)` | No | `PK` (`pk_supplier`, identity) | Uniquely identifies each input supplier. |
| `supplier_name` | `VARCHAR2(120)` | No | `UQ` (`uq_supplier_supplier_name`), `NOT NULL` | Official supplier name; unique to prevent duplicate vendor entries. |

---

## 7. `INPUT_ITEM`
* **Purpose:** Stores catalog details for agricultural inputs (fertilizers, seeds, compost).
* **Normalization (3NF):** `input_name` and `supplier_id` describe the catalog item identified by `input_id`.
* **Keys:** `input_id` (`NUMBER(10)`) is `PK` (`pk_input_item`); `input_name` is `UNIQUE` (`uq_input_item_input_name`), and `supplier_id` is a nullable `FK` (`fk_input_item_supplier`) to `SUPPLIER`.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `input_id` | `NUMBER(10)` | No | `PK` (`pk_input_item`, identity) | Unique identifier for each agricultural input item. |
| `supplier_id` | `NUMBER(10)` | Yes | `FK` (`fk_input_item_supplier`) -> `SUPPLIER(supplier_id)`, `ON DELETE SET NULL` | Optional supplier reference; nullable so input items remain in catalog if a supplier is deleted. |
| `input_name` | `VARCHAR2(100)` | No | `UQ` (`uq_input_item_input_name`), `NOT NULL` | Name of the agricultural input product. |

---

## 8. `DELIVERY_INPUT`
* **Purpose:** Junction table resolving the many-to-many relationship between `HARVEST_DELIVERY` and `INPUT_ITEM` and recording applied input quantities per delivery.
* **Normalization (3NF):** Created to resolve the many-to-many relationship without repeating groups; `applied_qty_kg` depends on the full composite key `(delivery_id, input_id)` rather than a partial key.
* **Keys:** Composite primary key `(delivery_id, input_id)` (`pk_delivery_input`), with foreign keys to `HARVEST_DELIVERY` and `INPUT_ITEM`.

| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `delivery_id` | `NUMBER(10)` | No | `PK`, `FK` (`fk_delivery_input_delivery`) -> `HARVEST_DELIVERY(delivery_id)`, `ON DELETE CASCADE` | Part of composite PK and FK to the harvest delivery; cascades on delivery delete. |
| `input_id` | `NUMBER(10)` | No | `PK`, `FK` (`fk_delivery_input_input`) -> `INPUT_ITEM(input_id)`, `NO ACTION` | Part of composite PK and FK to the input item; protected by `NO ACTION` to preserve historical records. |
| `applied_qty_kg` | `NUMBER(10,2)` | No | `CK` (`ck_delivery_input_applied_qty_kg`), `NOT NULL` | Quantity of input applied for the delivery in kg; must be `> 0`. |

---

## Task 4 — Referential Actions

### Oracle Referential Action Rules
| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
| :--- | :--- | :--- | :--- |
| `ON DELETE CASCADE` | Supported | Deleting a parent row automatically deletes all referencing child rows. | Use when child rows are dependent detail rows that cannot exist meaningfully without the parent (e.g., `DELIVERY_INPUT` rows tied to a deleted `HARVEST_DELIVERY`). |
| `ON DELETE SET NULL` | Supported (FK column must be nullable) | Deleting a parent row sets the child FK column to `NULL` while preserving the child row. | Use when a child record should remain on file after a parent entity is removed (e.g., keeping `INPUT_ITEM` rows with `supplier_id = NULL` when a `SUPPLIER` is removed). |
| `NO ACTION/ RESTRICT` | `NO ACTION` is Oracle's default (no clause written). The `RESTRICT` keyword is not supported in Oracle; it exists in MySQL and PostgreSQL. | Oracle rejects deleting the parent row (or modifying a referenced key) if matching child rows exist (`ORA-02292`). | Use for core master and audit relationships where historical harvest or input records must not be lost or orphaned. |
| `ON UPDATE CASCADE` | Not supported in Oracle (available in MySQL, PostgreSQL, SQL Server) | Oracle does not automatically update child FK values when a parent key changes. | Prefer immutable surrogate keys; if a key must change, update child and parent rows together within a single transaction or controlled procedure. |

### Foreign-Key Decision Table
| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
| :--- | :--- | :--- | :--- | :--- |
| `fk_harvest_delivery_coop` | `HARVEST_DELIVERY` | `COOPERATIVE` | `NO ACTION` | Cooperative harvest records must not be deleted or orphaned while deliveries exist. |
| `fk_harvest_delivery_member` | `HARVEST_DELIVERY` | `MEMBER` | `NO ACTION` | Member harvest delivery history must remain intact and cannot be deleted while referenced. |
| `fk_harvest_delivery_season` | `HARVEST_DELIVERY` | `SEASON` | `NO ACTION` | Seasonal harvest history must stay linked to a valid season and cannot be removed if deliveries exist. |
| `fk_harvest_delivery_crop` | `HARVEST_DELIVERY` | `CROP` | `NO ACTION` | Crop reference and pricing history for recorded deliveries must be protected from deletion. |
| `fk_input_item_supplier` | `INPUT_ITEM` | `SUPPLIER` | `ON DELETE SET NULL` | `supplier_id` is nullable so catalog input items stay available even if a supplier is removed. |
| `fk_delivery_input_delivery` | `DELIVERY_INPUT` | `HARVEST_DELIVERY` | `ON DELETE CASCADE` | Input usage lines belong to a specific delivery and should be deleted when that delivery is deleted. |
| `fk_delivery_input_input` | `DELIVERY_INPUT` | `INPUT_ITEM` | `NO ACTION` | Historical input usage records should block deleting a catalog input item currently referenced. |

Because Oracle does not support `ON UPDATE CASCADE`, `agroLedger` relies on surrogate `NUMBER` primary keys for most entities so descriptive or business attributes can be updated safely without cascading key changes. If `SEASON.season_code` ever needs to be changed, you insert the updated season code, update `HARVEST_DELIVERY.season_code` to reference it, and delete the old season row inside a single transaction.