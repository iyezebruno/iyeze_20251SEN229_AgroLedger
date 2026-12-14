/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/packages/01_pkg_agroledger_spec.sql
*/

CREATE OR REPLACE PACKAGE pkg_agroledger AS
    gc_default_loss_pct CONSTANT NUMBER(5, 2) := 5.00;
    gc_max_loss_pct     CONSTANT NUMBER(5, 2) := 99.99;

    SUBTYPE t_delivery_id   IS harvest_delivery.delivery_id%TYPE;
    SUBTYPE t_coop_id       IS harvest_delivery.coop_id%TYPE;
    SUBTYPE t_member_id     IS harvest_delivery.member_id%TYPE;
    SUBTYPE t_season_code   IS harvest_delivery.season_code%TYPE;
    SUBTYPE t_crop_id       IS harvest_delivery.crop_id%TYPE;
    SUBTYPE t_input_id      IS delivery_input.input_id%TYPE;
    SUBTYPE t_harvest_qty   IS harvest_delivery.harvest_qty_kg%TYPE;
    SUBTYPE t_applied_qty   IS delivery_input.applied_qty_kg%TYPE;
    SUBTYPE t_quality_grade IS harvest_delivery.quality_grade%TYPE;

    FUNCTION calc_net_yield (
        p_gross_qty_kg IN t_harvest_qty,
        p_loss_pct     IN NUMBER DEFAULT gc_default_loss_pct
    ) RETURN NUMBER;

    FUNCTION calc_delivery_value (
        p_qty_kg  IN t_harvest_qty,
        p_crop_id IN t_crop_id
    ) RETURN NUMBER;

    FUNCTION get_member_total_yield (
        p_member_id   IN t_member_id,
        p_season_code IN t_season_code DEFAULT NULL
    ) RETURN NUMBER;

    FUNCTION calc_input_intensity (
        p_applied_qty_kg IN t_applied_qty,
        p_harvest_qty_kg IN t_harvest_qty
    ) RETURN NUMBER;

    PROCEDURE record_harvest_delivery (
        p_coop_id         IN  t_coop_id,
        p_member_id       IN  t_member_id,
        p_season_code     IN  t_season_code,
        p_crop_id         IN  t_crop_id,
        p_harvest_qty_kg  IN  t_harvest_qty,
        p_quality_grade   IN  t_quality_grade DEFAULT 'STANDARD',
        p_harvest_date    IN  harvest_delivery.harvest_date%TYPE DEFAULT SYSDATE,
        p_out_delivery_id OUT t_delivery_id,
        p_out_value_rwf   OUT NUMBER
    );

    PROCEDURE attach_delivery_input (
        p_delivery_id       IN  t_delivery_id,
        p_input_id          IN  t_input_id,
        p_applied_qty_kg    IN  t_applied_qty,
        p_out_total_applied OUT t_applied_qty,
        p_out_intensity     OUT NUMBER
    );

    PROCEDURE update_delivery_grade (
        p_delivery_id    IN  t_delivery_id,
        p_new_grade      IN  t_quality_grade,
        p_loss_pct       IN  NUMBER DEFAULT gc_default_loss_pct,
        p_out_prev_grade OUT t_quality_grade,
        p_out_net_qty_kg OUT NUMBER
    );

    PROCEDURE close_season_summary (
        p_season_code        IN  t_season_code,
        p_loss_pct           IN  NUMBER DEFAULT gc_default_loss_pct,
        p_out_delivery_count OUT NUMBER,
        p_out_gross_qty_kg   OUT NUMBER,
        p_out_net_qty_kg     OUT NUMBER,
        p_out_gross_val_rwf  OUT NUMBER
    );
END pkg_agroledger;
/
SHOW ERRORS PACKAGE pkg_agroledger;
