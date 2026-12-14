SELECT
    retention.Run_Ty AS RETENTION_RUN_TY,
    CAST(EXTRACT(YEAR FROM COALESCE(retention.Rpt_Start_Dt, retention.First_Row_Dt)) AS INTEGER) AS RETENTION_DATA_YEAR,
    retention.Rpt_Start_Dt AS RETENTION_RPT_START_DT,
    retention.Rpt_End_Dt AS RETENTION_RPT_END_DT,
    retention.Btch_ID AS RETENTION_BTCH_ID,
    retention.Object_Nm AS RETENTION_OBJECT_NM,
    retention.Row_Cnt AS RETENTION_ROW_CNT
FROM (
    SELECT
        retention_rows.Run_Ty,
        retention_rows.Btch_ID,
        retention_rows.Object_Nm,
        retention_rows.Row_Cnt,
        MIN(retention_rows.Row_Dt) OVER (PARTITION BY retention_rows.Run_Ty, retention_rows.Btch_ID) AS First_Row_Dt,
        report_period.Rc_Start_Dt AS Rpt_Start_Dt,
        report_period.Rc_End_Dt AS Rpt_End_Dt
    FROM (
        SELECT
            CAST('Universe' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(BTCH_ID) AS Btch_ID,
            CAST(MIN(ETL_LOAD_DT_TM) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1
        WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
        GROUP BY 1, 2, 3
        UNION ALL
        SELECT
            CAST('Sample' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(SMPL_RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(SMPL_RUN_KEY) AS Btch_ID,
            CAST(MIN(SMPL_CYCLE_DT) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1_Sample
        WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
        GROUP BY 1, 2, 3
        UNION ALL
        SELECT
            CAST('Sample runs' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(Run_Key) AS Btch_ID,
            CAST(MIN(As_Of_Dt_Key) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2, 3
        UNION ALL
        SELECT
            CAST('Candidates' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(Run_Key) AS Btch_ID,
            CAST(MIN(Smpl_Cycle_Dt_Key) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SampleSelection
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2, 3
        UNION ALL
        SELECT
            CAST('Run figures' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(Run_Key) AS Btch_ID,
            CAST(MIN(As_Of_Dt_Key) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRunStat
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2, 3
        UNION ALL
        SELECT
            CAST('Revalidations' AS VARCHAR(60)) AS Object_Nm,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
            TRIM(Run_Key) AS Btch_ID,
            CAST(MIN(As_Of_Dt_Key) AS DATE) AS Row_Dt,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRevalidation
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2, 3
    ) retention_rows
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
        ON report_period.Rc_Btch_ID = retention_rows.Btch_ID
        AND report_period.Rc_Run_Ty = retention_rows.Run_Ty
) retention
