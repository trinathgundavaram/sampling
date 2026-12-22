SELECT
    COALESCE(request_control.Run_Ty, sampling_run.Run_Ty) AS REQUEST_BATCH_RUN_TY,
    CAST(COALESCE(request_control.Btch_ID, sampling_run.Run_Key) AS VARCHAR(250)) AS REQUEST_BATCH_BTCH_ID,
    request_control.Source_Cnt AS REQUEST_BATCH_SOURCE_CNT,
    request_control.Closed_Source_Cnt AS REQUEST_BATCH_CLOSED_SOURCE_CNT,
    CASE
        WHEN request_control.Btch_ID IS NULL THEN 'Not in request control'
        WHEN request_control.Closed_Source_Cnt = request_control.Source_Cnt THEN 'Closed'
        ELSE 'Open'
    END AS REQUEST_BATCH_STATUS,
    CAST(sampling_run.Smpl_Run_ID AS VARCHAR(250)) AS REQUEST_BATCH_SMPL_RUN_ID,
    CAST(UPPER(TRIM(sampling_run.Run_Stat)) AS VARCHAR(100)) AS REQUEST_BATCH_RUN_STAT,
    sampling_run.Selected_Cnt AS REQUEST_BATCH_SELECTED_CNT,
    CASE WHEN sampling_run.Smpl_Run_ID IS NULL THEN 'Not sampled' ELSE 'Sampled' END AS REQUEST_BATCH_SAMPLED_STATUS,
    request_control.Rpt_Start_Dt AS REQUEST_BATCH_RPT_START_DT,
    request_control.Rpt_End_Dt AS REQUEST_BATCH_RPT_END_DT,
    COALESCE(request_control.Run_Ty, sampling_run.Run_Ty) AS REQUEST_BATCH_RPT_RUN_TY
FROM (
    SELECT
        TRIM(Btch_ID) AS Btch_ID,
        CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Run_Ty,
        COUNT(*) AS Source_Cnt,
        SUM(CASE WHEN Batch_Close_Ind = 1 THEN 1 ELSE 0 END) AS Closed_Source_Cnt,
        MIN(Rpt_Start_Dt_Key) AS Rpt_Start_Dt,
        MAX(Rpt_End_Dt_Key) AS Rpt_End_Dt
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
        AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
    GROUP BY 1, 2
) request_control
FULL OUTER JOIN (
    SELECT
        TRIM(Run_Key) AS Run_Key,
        CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Run_Ty,
        Smpl_Run_ID,
        Run_Stat,
        Selected_Cnt
    FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
    WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
        AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
        AND Curr_Ind = 1
        AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
) sampling_run
    ON sampling_run.Run_Key = request_control.Btch_ID
    AND sampling_run.Run_Ty = request_control.Run_Ty
WHERE COALESCE(request_control.Rpt_End_Dt, CURRENT_DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
