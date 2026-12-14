/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/packages/02_pkg_agroledger_body.sql
*/

CREATE OR REPLACE PACKAGE BODY pkg_agroledger AS

    PROCEDURE assert_grade_valid (
        p_grade IN t_quality_grade
    ) IS
        v_clean t_quality_grade;
    BEGIN
        v_clean := UPPER(TRIM(p_grade));
        IF v_clean IS NULL OR v_clean NOT IN ('GRADE_A', 'GRADE_B', 'STANDARD', 'REJECTED') THEN
            RAISE_APPLICATION_ERROR(
                -20201,
                'Invalid quality grade: allowed values are GRADE_A, GRADE_B, STANDARD, REJECTED.'
            );
        END IF;
    END assert_grade_valid;

    FUNCTION calc_net_yield (
        p_gross_qty_kg IN t_harvest_qty,
        p_loss_pct     IN NUMBER DEFAULT gc_default_loss_pct
    ) RETURN NUMBER IS
    BEGIN
        RETURN fnc_calc_net_yield(p_gross_qty_kg, p_loss_pct);
    END calc_net_yield;

    FUNCTION calc_delivery_value (
        p_qty_kg  IN t_harvest_qty,
        p_crop_id IN t_crop_id
    ) RETURN NUMBER IS
    BEGIN
        RETURN fnc_calc_delivery_value(p_qty_kg, p_crop_id);
    END calc_delivery_value;

    FUNCTION get_member_total_yield (
        p_member_id   IN t_member_id,
        p_season_code IN t_season_code DEFAULT NULL
    ) RETURN NUMBER IS
    BEGIN
        RETURN fnc_get_member_total_yield(p_member_id, p_season_code);
    END get_member_total_yield;

    FUNCTION calc_input_intensity (
        p_applied_qty_kg IN t_applied_qty,
        p_harvest_qty_kg IN t_harvest_qty
    ) RETURN NUMBER IS
    BEGIN
        RETURN fnc_calc_input_intensity(p_applied_qty_kg, p_harvest_qty_kg);
    END calc_input_intensity;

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
    ) IS
        v_clean_grade t_quality_grade;
    BEGIN
        v_clean_grade := UPPER(TRIM(NVL(p_quality_grade, 'STANDARD')));
        assert_grade_valid(v_clean_grade);

        prc_record_harvest_delivery(
            p_coop_id         => p_coop_id,
            p_member_id       => p_member_id,
            p_season_code     => p_season_code,
            p_crop_id         => p_crop_id,
            p_harvest_qty_kg  => p_harvest_qty_kg,
            p_quality_grade   => v_clean_grade,
            p_harvest_date    => p_harvest_date,
            p_out_delivery_id => p_out_delivery_id,
            p_out_value_rwf   => p_out_value_rwf
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20210,
                'pkg_agroledger.record_harvest_delivery failed: ' || SQLERRM
            );
    END record_harvest_delivery;

    PROCEDURE attach_delivery_input (
        p_delivery_id       IN  t_delivery_id,
        p_input_id          IN  t_input_id,
        p_applied_qty_kg    IN  t_applied_qty,
        p_out_total_applied OUT t_applied_qty,
        p_out_intensity     OUT NUMBER
    ) IS
    BEGIN
        prc_attach_delivery_input(
            p_delivery_id       => p_delivery_id,
            p_input_id          => p_input_id,
            p_applied_qty_kg    => p_applied_qty_kg,
            p_out_total_applied => p_out_total_applied,
            p_out_intensity     => p_out_intensity
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20211,
                'pkg_agroledger.attach_delivery_input failed: ' || SQLERRM
            );
    END attach_delivery_input;

    PROCEDURE update_delivery_grade (
        p_delivery_id    IN  t_delivery_id,
        p_new_grade      IN  t_quality_grade,
        p_loss_pct       IN  NUMBER DEFAULT gc_default_loss_pct,
        p_out_prev_grade OUT t_quality_grade,
        p_out_net_qty_kg OUT NUMBER
    ) IS
    BEGIN
        assert_grade_valid(p_new_grade);

        prc_update_delivery_grade(
            p_delivery_id    => p_delivery_id,
            p_new_grade      => p_new_grade,
            p_loss_pct       => p_loss_pct,
            p_out_prev_grade => p_out_prev_grade,
            p_out_net_qty_kg => p_out_net_qty_kg
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20212,
                'pkg_agroledger.update_delivery_grade failed: ' || SQLERRM
            );
    END update_delivery_grade;

    PROCEDURE close_season_summary (
        p_season_code        IN  t_season_code,
        p_loss_pct           IN  NUMBER DEFAULT gc_default_loss_pct,
        p_out_delivery_count OUT NUMBER,
        p_out_gross_qty_kg   OUT NUMBER,
        p_out_net_qty_kg     OUT NUMBER,
        p_out_gross_val_rwf  OUT NUMBER
    ) IS
    BEGIN
        prc_close_season_summary(
            p_season_code        => p_season_code,
            p_loss_pct           => p_loss_pct,
            p_out_delivery_count => p_out_delivery_count,
            p_out_gross_qty_kg   => p_out_gross_qty_kg,
            p_out_net_qty_kg     => p_out_net_qty_kg,
            p_out_gross_val_rwf  => p_out_gross_val_rwf
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20213,
                'pkg_agroledger.close_season_summary failed: ' || SQLERRM
            );
    END close_season_summary;

END pkg_agroledger;
/
SHOW ERRORS PACKAGE BODY pkg_agroledger;
