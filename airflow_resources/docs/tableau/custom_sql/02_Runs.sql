SELECT
    CAST(sampling_run.Smpl_Run_ID AS VARCHAR(250)) AS SAMPLING_RUN_SMPL_RUN_ID,
    CAST(CASE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS SAMPLING_RUN_TY,
    CAST(TRIM(sampling_run.Run_Key) AS VARCHAR(250)) AS SAMPLING_RUN_KEY,
    sampling_run.As_Of_Dt_Key AS SAMPLING_RUN_AS_OF_DT_KEY,
    CAST(UPPER(TRIM(sampling_run.Run_Stat)) AS VARCHAR(100)) AS SAMPLING_RUN_STAT,
    sampling_run.Curr_Ind AS SAMPLING_RUN_CURR_IND,
    sampling_run.In_Scope_Cnt AS SAMPLING_RUN_IN_SCOPE_CNT,
    sampling_run.Selected_Cnt AS SAMPLING_RUN_SELECTED_CNT,
    sampling_run.Shortfall_Cnt AS SAMPLING_RUN_SHORTFALL_CNT,
    sampling_run.Target_Cnt AS SAMPLING_RUN_TARGET_CNT,
    sampling_run.Error_Txt AS SAMPLING_RUN_ERROR_TXT,
    sampling_run.Override_Rsn_Txt AS SAMPLING_RUN_OVERRIDE_RSN_TXT,
    sampling_run.Rerun_Rsn_Txt AS SAMPLING_RUN_RERUN_RSN_TXT,
    sampling_run.Finalized_By AS SAMPLING_RUN_FINALIZED_BY,
    sampling_run.Triggered_By AS SAMPLING_RUN_TRIGGERED_BY,
    sampling_run.Start_Dtts AS SAMPLING_RUN_START_DTTS,
    sampling_run.End_Dtts AS SAMPLING_RUN_END_DTTS,
    CASE
        WHEN sampling_run.Override_Rsn_Txt IS NOT NULL THEN 'Override'
        WHEN sampling_run.Rerun_Rsn_Txt IS NOT NULL THEN 'Rerun'
        ELSE 'First run'
    END AS SAMPLING_RUN_KIND,
    CASE
        WHEN NOT (sampling_run.Config_Hash = MAX(sampling_run.Config_Hash) OVER (PARTITION BY sampling_run.Run_Ty ORDER BY sampling_run.Start_Dtts ROWS BETWEEN 1 PRECEDING AND 1 PRECEDING)) THEN 1
        ELSE 0
    END AS SAMPLING_RUN_CONFIG_CHANGED_IND,
    report_period.Rc_Start_Dt AS SAMPLING_RUN_RPT_START_DT,
    report_period.Rc_End_Dt AS SAMPLING_RUN_RPT_END_DT,
    CAST(CASE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS SAMPLING_RUN_RPT_RUN_TY
FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
LEFT JOIN (
    SELECT
        TRIM(Btch_ID) AS Rc_Btch_ID,
        CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Rc_Run_Ty,
        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
        AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
    GROUP BY 1, 2
) report_period
    ON report_period.Rc_Btch_ID = TRIM(sampling_run.Run_Key)
    AND report_period.Rc_Run_Ty = CAST(CASE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50))
WHERE UPPER(OTRANSLATE(sampling_run.Project_Cd, ' -_/&.,()', '')) = 'UMCM'
    AND UPPER(OTRANSLATE(sampling_run.Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
    AND CAST(sampling_run.Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    AND COALESCE(report_period.Rc_End_Dt, CAST(sampling_run.Start_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
