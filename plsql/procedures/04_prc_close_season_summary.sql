/*
  Name: IYEZE Bruno
  Student ID: 20251SEN229
  Group: I
  Project: AgroLedger (iyeze_20251SEN229_agroLedger)
  Container: I_20251SEN229_BRUNO_AGRO_DB
  Script: plsql/procedures/04_prc_close_season_summary.sql
*/

CREATE OR REPLACE PROCEDURE prc_close_season_summary (
    p_season_code        IN  season.season_code%TYPE,
    p_loss_pct           IN  NUMBER DEFAULT 5,
    p_out_delivery_count OUT NUMBER,
    p_out_gross_qty_kg   OUT NUMBER,
    p_out_net_qty_kg     OUT NUMBER,
    p_out_gross_val_rwf  OUT NUMBER
) IS
    v_season_count    NUMBER;
    v_row_gross_kg    harvest_delivery.harvest_qty_kg%TYPE;
    v_row_crop_id     harvest_delivery.crop_id%TYPE;
    e_missing_season  EXCEPTION;
    e_invalid_loss    EXCEPTION;

    CURSOR c_season_deliveries IS
        SELECT harvest_qty_kg,
               crop_id
        FROM   harvest_delivery
        WHERE  season_code = p_season_code;
BEGIN
    IF p_season_code IS NULL OR TRIM(p_season_code) IS NULL THEN
        RAISE e_missing_season;
    END IF;

    IF p_loss_pct IS NULL OR p_loss_pct < 0 OR p_loss_pct >= 100 THEN
        RAISE e_invalid_loss;
    END IF;

    SELECT COUNT(*)
    INTO   v_season_count
    FROM   season
    WHERE  season_code = TRIM(p_season_code);

    IF v_season_count = 0 THEN
        RAISE e_missing_season;
    END IF;

    p_out_delivery_count := 0;
    p_out_gross_qty_kg   := 0;
    p_out_net_qty_kg     := 0;
    p_out_gross_val_rwf  := 0;

    OPEN c_season_deliveries;
    LOOP
        FETCH c_season_deliveries
        INTO  v_row_gross_kg,
              v_row_crop_id;
        EXIT WHEN c_season_deliveries%NOTFOUND;

        p_out_delivery_count := p_out_delivery_count + 1;
        p_out_gross_qty_kg   := p_out_gross_qty_kg + NVL(v_row_gross_kg, 0);
        p_out_net_qty_kg     := p_out_net_qty_kg + fnc_calc_net_yield(NVL(v_row_gross_kg, 0), p_loss_pct);
        p_out_gross_val_rwf  := p_out_gross_val_rwf + fnc_calc_delivery_value(NVL(v_row_gross_kg, 0), v_row_crop_id);
    END LOOP;
    CLOSE c_season_deliveries;

    p_out_gross_qty_kg  := ROUND(p_out_gross_qty_kg, 2);
    p_out_net_qty_kg    := ROUND(p_out_net_qty_kg, 2);
    p_out_gross_val_rwf := ROUND(p_out_gross_val_rwf, 2);

EXCEPTION
    WHEN e_missing_season THEN
        IF c_season_deliveries%ISOPEN THEN
            CLOSE c_season_deliveries;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20131,
            'Season not found or invalid season_code: ' || NVL(p_season_code, 'NULL') || '.'
        );
    WHEN e_invalid_loss THEN
        IF c_season_deliveries%ISOPEN THEN
            CLOSE c_season_deliveries;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20132,
            'Invalid loss percentage: p_loss_pct must be between 0 (inclusive) and 100 (exclusive).'
        );
    WHEN VALUE_ERROR THEN
        IF c_season_deliveries%ISOPEN THEN
            CLOSE c_season_deliveries;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20133,
            'Numeric or data conversion error in prc_close_season_summary.'
        );
    WHEN OTHERS THEN
        IF c_season_deliveries%ISOPEN THEN
            CLOSE c_season_deliveries;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20199,
            'Unexpected error in prc_close_season_summary: ' || SQLERRM
        );
END prc_close_season_summary;
/
SHOW ERRORS PROCEDURE prc_close_season_summary;
