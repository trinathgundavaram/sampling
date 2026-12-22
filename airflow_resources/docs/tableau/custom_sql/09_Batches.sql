SELECT
    CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(batches.Batch_Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS REQUEST_BATCH_RUN_TY,
    CAST(TRIM(batches.Batch_Btch_ID) AS VARCHAR(250)) AS REQUEST_BATCH_BTCH_ID,
    batches.Source_Cnt AS REQUEST_BATCH_SOURCE_CNT,
    batches.Closed_Source_Cnt AS REQUEST_BATCH_CLOSED_SOURCE_CNT,
    batches.Batch_Status AS REQUEST_BATCH_STATUS,
    CAST(batches.Batch_Smpl_Run_ID AS VARCHAR(250)) AS REQUEST_BATCH_SMPL_RUN_ID,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(batches.Batch_Run_Stat, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS REQUEST_BATCH_RUN_STAT,
    batches.Batch_Selected_Cnt AS REQUEST_BATCH_SELECTED_CNT,
    batches.Sampled_Status AS REQUEST_BATCH_SAMPLED_STATUS,
    batches.Batch_Rpt_Start_Dt AS REQUEST_BATCH_RPT_START_DT,
    batches.Batch_Rpt_End_Dt AS REQUEST_BATCH_RPT_END_DT,
    batches.Batch_Rpt_Run_Ty AS REQUEST_BATCH_RPT_RUN_TY,
    batches.Batch_Rpt_Period AS REQUEST_BATCH_RPT_PERIOD
FROM (
    SELECT
        batch_status.Project_Cd AS Batch_Project_Cd,
        batch_status.Run_Ty AS Batch_Run_Ty,
        batch_status.Btch_ID AS Batch_Btch_ID,
        batch_status.Source_Cnt,
        batch_status.Closed_Source_Cnt,
        batch_status.Batch_Status,
        batch_status.Smpl_Run_ID AS Batch_Smpl_Run_ID,
        batch_status.Run_Stat AS Batch_Run_Stat,
        batch_status.Selected_Cnt AS Batch_Selected_Cnt,
        batch_status.Sampled_Status,
        batch_status.Rpt_Start_Dt AS Batch_Rpt_Start_Dt,
        batch_status.Rpt_End_Dt AS Batch_Rpt_End_Dt,
        batch_status.Rpt_Run_Ty AS Batch_Rpt_Run_Ty,
        batch_status.Rpt_Period AS Batch_Rpt_Period
    FROM (
        SELECT
            COALESCE(request_control.Project_Cd, sampling_run.Project_Cd) AS Project_Cd,
            COALESCE(request_control.Table_Nm, sampling_run.Table_Nm) AS Table_Nm,
            COALESCE(request_control.Run_Ty, sampling_run.Run_Ty) AS Run_Ty,
            COALESCE(request_control.Btch_ID, sampling_run.Run_Key) AS Btch_ID,
            request_control.Source_Cnt,
            request_control.Closed_Source_Cnt,
            CASE
                WHEN request_control.Btch_ID IS NULL THEN 'Not in request control'
                WHEN request_control.Closed_Source_Cnt = request_control.Source_Cnt THEN 'Closed'
                ELSE 'Open'
            END AS Batch_Status,
            sampling_run.Smpl_Run_ID,
            sampling_run.Run_Stat,
            sampling_run.Selected_Cnt,
            CASE WHEN sampling_run.Smpl_Run_ID IS NULL THEN 'Not sampled' ELSE 'Sampled' END AS Sampled_Status,
            report_period.Rc_Start_Dt AS Rpt_Start_Dt,
            report_period.Rc_End_Dt AS Rpt_End_Dt,
            CAST(COALESCE(report_period.Rc_Run_Ty, request_control.Run_Ty, sampling_run.Run_Ty) AS VARCHAR(50)) AS Rpt_Run_Ty,
            CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rpt_Period
        FROM (
            SELECT
                CAST(UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS VARCHAR(100)) AS Project_Cd,
                CAST(UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS VARCHAR(100)) AS Table_Nm,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
                TRIM(Btch_ID) AS Btch_ID,
                COUNT(*) AS Source_Cnt,
                SUM(CASE WHEN Batch_Close_Ind = 1 THEN 1 ELSE 0 END) AS Closed_Source_Cnt
            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1, 2, 3, 4
        ) request_control
        FULL OUTER JOIN (
            SELECT
                CAST(UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS VARCHAR(100)) AS Project_Cd,
                CAST(UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS VARCHAR(100)) AS Table_Nm,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
                TRIM(Run_Key) AS Run_Key,
                Smpl_Run_ID,
                Run_Stat,
                Selected_Cnt
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                AND Curr_Ind = 1
        ) sampling_run
            ON sampling_run.Run_Key = request_control.Btch_ID
            AND sampling_run.Run_Ty = request_control.Run_Ty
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
            ON report_period.Rc_Btch_ID = TRIM(COALESCE(request_control.Btch_ID, sampling_run.Run_Key))
            AND report_period.Rc_Run_Ty = COALESCE(request_control.Run_Ty, sampling_run.Run_Ty)
        WHERE COALESCE(report_period.Rc_End_Dt, CURRENT_DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) batch_status
) batches
