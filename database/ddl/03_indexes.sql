/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/ddl/03_indexes.sql
*/

-- 1. Speeds cooperative joins and protects parent rows during maintenance.
CREATE INDEX idx_harvest_delivery_coop_id
    ON harvest_delivery (coop_id)
    TABLESPACE AGRI_IDX;

-- 2. Speeds member-level harvest lookups and joins.
CREATE INDEX idx_harvest_delivery_member_id
    ON harvest_delivery (member_id)
    TABLESPACE AGRI_IDX;

-- 3. Speeds seasonal filtering and GROUP BY queries on harvest_delivery.
CREATE INDEX idx_harvest_delivery_season_code
    ON harvest_delivery (season_code)
    TABLESPACE AGRI_IDX;

-- 4. Speeds crop joins and harvest quantity/value aggregations.
CREATE INDEX idx_harvest_delivery_crop_id
    ON harvest_delivery (crop_id)
    TABLESPACE AGRI_IDX;

-- 5. Speeds supplier lookups and supports ON DELETE SET NULL on input_item.
CREATE INDEX idx_input_item_supplier_id
    ON input_item (supplier_id)
    TABLESPACE AGRI_IDX;

-- 6. Covers trailing FK input_id on delivery_input since PK starts with delivery_id.
CREATE INDEX idx_delivery_input_input_id
    ON delivery_input (input_id)
    TABLESPACE AGRI_IDX;

-- 7. Composite index for filtering by season and sorting/filtering by harvest_date.
CREATE INDEX idx_harvest_delivery_season_date
    ON harvest_delivery (season_code, harvest_date)
    TABLESPACE AGRI_IDX;

-- 8. Function-based index for case-insensitive cooperative name lookups.
CREATE INDEX idx_cooperative_upper_name
    ON cooperative (UPPER(coop_name))
    TABLESPACE AGRI_IDX;
