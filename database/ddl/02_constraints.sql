/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: database/ddl/02_constraints.sql
*/

-- PRIMARY KEYS
ALTER TABLE cooperative
    ADD CONSTRAINT pk_cooperative PRIMARY KEY (coop_id) ENABLE VALIDATE;

ALTER TABLE member
    ADD CONSTRAINT pk_member PRIMARY KEY (member_id) ENABLE VALIDATE;

ALTER TABLE season
    ADD CONSTRAINT pk_season PRIMARY KEY (season_code) ENABLE VALIDATE;

ALTER TABLE crop
    ADD CONSTRAINT pk_crop PRIMARY KEY (crop_id) ENABLE VALIDATE;

ALTER TABLE supplier
    ADD CONSTRAINT pk_supplier PRIMARY KEY (supplier_id) ENABLE VALIDATE;

ALTER TABLE input_item
    ADD CONSTRAINT pk_input_item PRIMARY KEY (input_id) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT pk_harvest_delivery PRIMARY KEY (delivery_id) ENABLE VALIDATE;

ALTER TABLE delivery_input
    ADD CONSTRAINT pk_delivery_input PRIMARY KEY (delivery_id, input_id) ENABLE VALIDATE;

-- UNIQUE CONSTRAINTS
ALTER TABLE cooperative
    ADD CONSTRAINT uq_cooperative_coop_name UNIQUE (coop_name) ENABLE VALIDATE;

ALTER TABLE member
    ADD CONSTRAINT uq_member_member_alias UNIQUE (member_alias) ENABLE VALIDATE;

ALTER TABLE season
    ADD CONSTRAINT uq_season_season_name UNIQUE (season_name) ENABLE VALIDATE;

ALTER TABLE crop
    ADD CONSTRAINT uq_crop_crop_name UNIQUE (crop_name) ENABLE VALIDATE;

ALTER TABLE supplier
    ADD CONSTRAINT uq_supplier_supplier_name UNIQUE (supplier_name) ENABLE VALIDATE;

ALTER TABLE input_item
    ADD CONSTRAINT uq_input_item_input_name UNIQUE (input_name) ENABLE VALIDATE;

-- CHECK CONSTRAINTS
ALTER TABLE member
    ADD CONSTRAINT ck_member_member_gender
    CHECK (member_gender IS NULL OR UPPER(member_gender) IN ('M', 'F', 'MALE', 'FEMALE', 'OTHER')) ENABLE VALIDATE;

ALTER TABLE crop
    ADD CONSTRAINT ck_crop_crop_category
    CHECK (UPPER(crop_category) IN ('GRAIN', 'LEGUME', 'TUBER', 'VEGETABLE', 'FRUIT', 'OTHER')) ENABLE VALIDATE;

ALTER TABLE crop
    ADD CONSTRAINT ck_crop_unit_price_rwf
    CHECK (unit_price_rwf > 0) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT ck_harvest_delivery_harvest_qty_kg
    CHECK (harvest_qty_kg IS NULL OR harvest_qty_kg > 0) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT ck_harvest_delivery_quality_grade
    CHECK (quality_grade IS NULL OR UPPER(quality_grade) IN ('GRADE_A', 'GRADE_B', 'GRADE_C', 'STANDARD')) ENABLE VALIDATE;

ALTER TABLE delivery_input
    ADD CONSTRAINT ck_delivery_input_applied_qty_kg
    CHECK (applied_qty_kg > 0) ENABLE VALIDATE;

-- FOREIGN KEYS
ALTER TABLE input_item
    ADD CONSTRAINT fk_input_item_supplier
    FOREIGN KEY (supplier_id) REFERENCES supplier (supplier_id)
    ON DELETE SET NULL ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT fk_harvest_delivery_coop
    FOREIGN KEY (coop_id) REFERENCES cooperative (coop_id) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT fk_harvest_delivery_member
    FOREIGN KEY (member_id) REFERENCES member (member_id) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT fk_harvest_delivery_season
    FOREIGN KEY (season_code) REFERENCES season (season_code) ENABLE VALIDATE;

ALTER TABLE harvest_delivery
    ADD CONSTRAINT fk_harvest_delivery_crop
    FOREIGN KEY (crop_id) REFERENCES crop (crop_id) ENABLE VALIDATE;

ALTER TABLE delivery_input
    ADD CONSTRAINT fk_delivery_input_delivery
    FOREIGN KEY (delivery_id) REFERENCES harvest_delivery (delivery_id)
    ON DELETE CASCADE ENABLE VALIDATE;

ALTER TABLE delivery_input
    ADD CONSTRAINT fk_delivery_input_input
    FOREIGN KEY (input_id) REFERENCES input_item (input_id) ENABLE VALIDATE;
