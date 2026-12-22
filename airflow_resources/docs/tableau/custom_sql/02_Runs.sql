SELECT
    CAST(runs.Runs_Smpl_Run_ID AS VARCHAR(250)) AS SAMPLING_RUN_SMPL_RUN_ID,
    CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(runs.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS SAMPLING_RUN_TY,
    CAST(TRIM(runs.Run_Key) AS VARCHAR(250)) AS SAMPLING_RUN_KEY,
    runs.As_Of_Dt_Key AS SAMPLING_RUN_AS_OF_DT_KEY,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(runs.Run_Stat, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS SAMPLING_RUN_STAT,
    runs.Curr_Ind AS SAMPLING_RUN_CURR_IND,
    runs.In_Scope_Cnt AS SAMPLING_RUN_IN_SCOPE_CNT,
    runs.Selected_Cnt AS SAMPLING_RUN_SELECTED_CNT,
    runs.Shortfall_Cnt AS SAMPLING_RUN_SHORTFALL_CNT,
    runs.Target_Cnt AS SAMPLING_RUN_TARGET_CNT,
    runs.Error_Txt AS SAMPLING_RUN_ERROR_TXT,
    runs.Override_Rsn_Txt AS SAMPLING_RUN_OVERRIDE_RSN_TXT,
    runs.Rerun_Rsn_Txt AS SAMPLING_RUN_RERUN_RSN_TXT,
    runs.Finalized_By AS SAMPLING_RUN_FINALIZED_BY,
    runs.Triggered_By AS SAMPLING_RUN_TRIGGERED_BY,
    runs.Start_Dtts AS SAMPLING_RUN_START_DTTS,
    runs.End_Dtts AS SAMPLING_RUN_END_DTTS,
    runs.Duration_Min AS SAMPLING_RUN_DURATION_MIN,
    runs.Run_Weekday AS SAMPLING_RUN_WEEKDAY,
    runs.Run_Kind AS SAMPLING_RUN_KIND,
    runs.Config_Changed_Ind AS SAMPLING_RUN_CONFIG_CHANGED_IND,
    runs.Runs_Rpt_Start_Dt AS SAMPLING_RUN_RPT_START_DT,
    runs.Runs_Rpt_End_Dt AS SAMPLING_RUN_RPT_END_DT,
    runs.Runs_Rpt_Run_Ty AS SAMPLING_RUN_RPT_RUN_TY,
    runs.Runs_Rpt_Period AS SAMPLING_RUN_RPT_PERIOD
FROM (
    SELECT
        run_with_period.Smpl_Run_ID AS Runs_Smpl_Run_ID,
        run_with_period.Project_Cd,
        run_with_period.Table_Nm,
        run_with_period.Run_Ty,
        run_with_period.Run_Key,
        run_with_period.As_Of_Dt_Key,
        run_with_period.Run_Stat,
        run_with_period.Curr_Ind,
        run_with_period.In_Scope_Cnt,
        run_with_period.Selected_Cnt,
        run_with_period.Shortfall_Cnt,
        run_with_period.Target_Cnt,
        run_with_period.Error_Txt,
        run_with_period.Override_Rsn_Txt,
        run_with_period.Rerun_Rsn_Txt,
        run_with_period.Finalized_By,
        run_with_period.Triggered_By,
        run_with_period.Start_Dtts,
        run_with_period.End_Dtts,
        run_with_period.Config_Hash,
        run_with_period.Duration_Min,
        run_with_period.Run_Weekday,
        run_with_period.Run_Kind,
        run_with_period.Config_Changed_Ind,
        run_with_period.Rpt_Start_Dt AS Runs_Rpt_Start_Dt,
        run_with_period.Rpt_End_Dt AS Runs_Rpt_End_Dt,
        run_with_period.Rpt_Run_Ty AS Runs_Rpt_Run_Ty,
        run_with_period.Rpt_Period AS Runs_Rpt_Period
    FROM (
        SELECT
            sampling_run.Smpl_Run_ID,
            sampling_run.Project_Cd,
            sampling_run.Table_Nm,
            sampling_run.Run_Ty,
            sampling_run.Run_Key,
            sampling_run.As_Of_Dt_Key,
            sampling_run.Run_Stat,
            sampling_run.Curr_Ind,
            sampling_run.In_Scope_Cnt,
            sampling_run.Selected_Cnt,
            sampling_run.Shortfall_Cnt,
            sampling_run.Target_Cnt,
            sampling_run.Error_Txt,
            sampling_run.Override_Rsn_Txt,
            sampling_run.Rerun_Rsn_Txt,
            sampling_run.Finalized_By,
            sampling_run.Triggered_By,
            sampling_run.Start_Dtts,
            sampling_run.End_Dtts,
            sampling_run.Config_Hash,
            CAST(((CAST(sampling_run.End_Dtts AS DATE) - DATE '2000-01-01') * 86400 + EXTRACT(HOUR FROM sampling_run.End_Dtts) * 3600 + EXTRACT(MINUTE FROM sampling_run.End_Dtts) * 60 + EXTRACT(SECOND FROM sampling_run.End_Dtts) - ((CAST(sampling_run.Start_Dtts AS DATE) - DATE '2000-01-01') * 86400 + EXTRACT(HOUR FROM sampling_run.Start_Dtts) * 3600 + EXTRACT(MINUTE FROM sampling_run.Start_Dtts) * 60 + EXTRACT(SECOND FROM sampling_run.Start_Dtts))) / 60.0 AS DECIMAL(12,2)) AS Duration_Min,
            CASE TD_DAY_OF_WEEK(CAST(sampling_run.Start_Dtts AS DATE))
                WHEN 1 THEN 'Sun'
                WHEN 2 THEN 'Mon'
                WHEN 3 THEN 'Tue'
                WHEN 4 THEN 'Wed'
                WHEN 5 THEN 'Thu'
                WHEN 6 THEN 'Fri'
                ELSE 'Sat'
            END AS Run_Weekday,
            CASE
                WHEN sampling_run.Override_Rsn_Txt IS NOT NULL THEN 'Override'
                WHEN sampling_run.Rerun_Rsn_Txt IS NOT NULL THEN 'Rerun'
                ELSE 'First run'
            END AS Run_Kind,
            CASE
                WHEN NOT (sampling_run.Config_Hash = MAX(sampling_run.Config_Hash) OVER (PARTITION BY sampling_run.Project_Cd, sampling_run.Table_Nm, sampling_run.Run_Ty ORDER BY sampling_run.Start_Dtts ROWS BETWEEN 1 PRECEDING AND 1 PRECEDING)) THEN 1
                ELSE 0
            END AS Config_Changed_Ind,
            report_period.Rc_Start_Dt AS Rpt_Start_Dt,
            report_period.Rc_End_Dt AS Rpt_End_Dt,
            CAST(COALESCE(report_period.Rc_Run_Ty, REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(sampling_run.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) AS VARCHAR(50)) AS Rpt_Run_Ty,
            CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rpt_Period
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
        LEFT JOIN (
            SELECT
                TRIM(Btch_ID) AS Rc_Btch_ID,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1, 2
        ) report_period
            ON report_period.Rc_Btch_ID = TRIM(sampling_run.Run_Key)
            AND report_period.Rc_Run_Ty = REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(sampling_run.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
        WHERE UPPER(REGEXP_REPLACE(sampling_run.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(sampling_run.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            AND COALESCE(report_period.Rc_End_Dt, CAST(sampling_run.Start_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) run_with_period
) runs
