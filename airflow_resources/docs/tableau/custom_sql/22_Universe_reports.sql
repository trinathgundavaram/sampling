SELECT
    CAST(report_period.Rc_Btch_ID AS VARCHAR(250)) AS UNIVERSE_ODAG1_REPORT_BTCH_ID,
    report_period.Rc_Run_Ty AS UNIVERSE_ODAG1_REPORT_RUN_TY,
    report_period.Rc_Start_Dt AS UNIVERSE_ODAG1_RPT_START_DT,
    report_period.Rc_End_Dt AS UNIVERSE_ODAG1_RPT_END_DT,
    report_period.Rc_Version AS UNIVERSE_ODAG1_RPT_VERSION,
    report_period.Rc_Req_Dt AS UNIVERSE_ODAG1_REQ_DT,
    CAST(CASE report_period.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END * 100000 + report_period.Rc_Report_Nbr AS INTEGER) AS UNIVERSE_ODAG1_REPORT_RANK,
    CASE WHEN report_period.Rc_Load_Nbr = 1 THEN 1 ELSE 0 END AS UNIVERSE_ODAG1_NEWEST_LOAD_IND,
    CAST(report_period.Rc_Period_Batches AS INTEGER) AS UNIVERSE_ODAG1_PERIOD_BATCHES,
    CAST(report_period.Rc_Days_Back AS INTEGER) AS UNIVERSE_ODAG1_DAYS_BACK
FROM (
    SELECT
        batch_dates.*,
        ROW_NUMBER() OVER (PARTITION BY batch_dates.Rc_Run_Ty ORDER BY CASE WHEN batch_dates.Rc_End_Dt IS NULL THEN 1 ELSE 0 END, batch_dates.Rc_End_Dt DESC, batch_dates.Load_Dtts DESC, batch_dates.Rc_Btch_ID DESC) AS Rc_Report_Nbr,
        ROW_NUMBER() OVER (PARTITION BY batch_dates.Rc_Run_Ty, batch_dates.Rc_Start_Dt, batch_dates.Rc_End_Dt ORDER BY batch_dates.Load_Dtts DESC, batch_dates.Rc_Btch_ID DESC) AS Rc_Load_Nbr,
        COUNT(*) OVER (PARTITION BY batch_dates.Rc_Run_Ty, batch_dates.Rc_Start_Dt, batch_dates.Rc_End_Dt) AS Rc_Period_Batches,
        MAX(batch_dates.Rc_End_Dt) OVER (PARTITION BY batch_dates.Rc_Run_Ty) - batch_dates.Rc_End_Dt AS Rc_Days_Back
    FROM (
        SELECT
            batch_list.*,
            request_period.Rc_Start_Dt,
            request_period.Rc_End_Dt,
            request_period.Rc_Version,
            request_period.Rc_Req_Dt
        FROM (
            SELECT
                TRIM(odag1_batch.BTCH_ID) AS Rc_Btch_ID,
                CAST(CASE UPPER(OTRANSLATE(odag1_batch.RUN_TY, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(odag1_batch.RUN_TY, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Rc_Run_Ty,
                MAX(odag1_batch.ETL_LOAD_DT_TM) AS Load_Dtts
            FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_batch
            WHERE UPPER(TRIM(odag1_batch.ETL_IS_CURR_IND)) = 'Y'
                AND UPPER(TRIM(odag1_batch.ETL_IS_DEL_IND)) = 'N'
                AND CAST(odag1_batch.ETL_LOAD_DT_TM AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            GROUP BY 1, 2
        ) batch_list
        LEFT JOIN (
            SELECT
                TRIM(Btch_ID) AS Period_Btch_ID,
                CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Period_Run_Ty,
                MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                MAX(Rpt_End_Dt_Key) AS Rc_End_Dt,
                MAX(Rpt_Version) AS Rc_Version,
                MIN(Req_Dt_Key) AS Rc_Req_Dt
            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
            GROUP BY 1, 2
        ) request_period
            ON request_period.Period_Btch_ID = batch_list.Rc_Btch_ID
            AND request_period.Period_Run_Ty = batch_list.Rc_Run_Ty
        WHERE COALESCE(request_period.Rc_End_Dt, CAST(batch_list.Load_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) batch_dates
) report_period
WHERE report_period.Rc_Btch_ID IS NOT NULL
    AND report_period.Rc_Run_Ty IS NOT NULL
