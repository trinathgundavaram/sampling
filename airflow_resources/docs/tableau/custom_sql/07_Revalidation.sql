SELECT
    CAST(revalidations.Reval_Smpl_Run_ID AS VARCHAR(250)) AS SAMPLING_REVALIDATION_SMPL_RUN_ID,
    CAST(TRIM(revalidations.Reval_Run_Key) AS VARCHAR(250)) AS SAMPLING_REVALIDATION_RUN_KEY,
    revalidations.Reval_Dtts AS SAMPLING_REVALIDATION_DTTS,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(revalidations.Reval_Stat, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS SAMPLING_REVALIDATION_STAT,
    revalidations.Orig_Selected_Cnt AS SAMPLING_REVALIDATION_ORIG_SELECTED_CNT,
    revalidations.Replay_Selected_Cnt AS SAMPLING_REVALIDATION_REPLAY_SELECTED_CNT,
    revalidations.Same_Cnt AS SAMPLING_REVALIDATION_SAME_CNT,
    revalidations.Only_Orig_Cnt AS SAMPLING_REVALIDATION_ONLY_ORIG_CNT,
    revalidations.Only_Replay_Cnt AS SAMPLING_REVALIDATION_ONLY_REPLAY_CNT,
    revalidations.Missing_Cnt AS SAMPLING_REVALIDATION_MISSING_CNT,
    revalidations.Diff_Txt AS SAMPLING_REVALIDATION_DIFF_TXT,
    revalidations.Reval_Error_Txt AS SAMPLING_REVALIDATION_ERROR_TXT,
    revalidations.Signoff_By AS SAMPLING_REVALIDATION_SIGNOFF_BY,
    revalidations.Signed_Off AS SAMPLING_REVALIDATION_SIGNED_OFF,
    revalidations.Days_To_Signoff AS SAMPLING_REVALIDATION_DAYS_TO_SIGNOFF,
    CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(revalidations.Reval_Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS SAMPLING_REVALIDATION_RUN_TY
FROM (
    SELECT
        revalidation_rows.Reval_ID,
        revalidation_rows.Smpl_Run_ID AS Reval_Smpl_Run_ID,
        revalidation_rows.Run_Key AS Reval_Run_Key,
        revalidation_rows.Run_Ty AS Reval_Run_Ty,
        revalidation_rows.Reval_Dtts,
        revalidation_rows.Reval_Stat,
        revalidation_rows.Orig_Selected_Cnt,
        revalidation_rows.Replay_Selected_Cnt,
        revalidation_rows.Same_Cnt,
        revalidation_rows.Only_Orig_Cnt,
        revalidation_rows.Only_Replay_Cnt,
        revalidation_rows.Missing_Cnt,
        revalidation_rows.Diff_Txt,
        revalidation_rows.Error_Txt AS Reval_Error_Txt,
        revalidation_rows.Signoff_By,
        revalidation_rows.Signoff_Dtts,
        revalidation_rows.Signed_Off,
        revalidation_rows.Days_To_Signoff
    FROM (
        SELECT
            revalidation.Reval_ID,
            revalidation.Smpl_Run_ID,
            revalidation.Run_Key,
            revalidation.Run_Ty,
            revalidation.Reval_Dtts,
            revalidation.Reval_Stat,
            revalidation.Orig_Selected_Cnt,
            revalidation.Replay_Selected_Cnt,
            revalidation.Same_Cnt,
            revalidation.Only_Orig_Cnt,
            revalidation.Only_Replay_Cnt,
            revalidation.Missing_Cnt,
            revalidation.Diff_Txt,
            revalidation.Error_Txt,
            revalidation.Signoff_By,
            revalidation.Signoff_Dtts,
            CASE WHEN revalidation.Signoff_By IS NULL THEN 'Waiting' ELSE 'Signed off' END AS Signed_Off,
            CAST(revalidation.Signoff_Dtts AS DATE) - CAST(revalidation.Reval_Dtts AS DATE) AS Days_To_Signoff
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRevalidation revalidation
        WHERE UPPER(REGEXP_REPLACE(revalidation.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(revalidation.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            AND CAST(revalidation.Reval_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        UNION ALL
        SELECT
            CAST(NULL AS VARCHAR(250)) AS Reval_ID,
            CAST(NULL AS VARCHAR(250)) AS Smpl_Run_ID,
            CAST(NULL AS VARCHAR(250)) AS Run_Key,
            sampled_type.Run_Ty,
            CAST(NULL AS TIMESTAMP(6)) AS Reval_Dtts,
            'No records' AS Reval_Stat,
            CAST(NULL AS INTEGER) AS Orig_Selected_Cnt,
            CAST(NULL AS INTEGER) AS Replay_Selected_Cnt,
            CAST(NULL AS INTEGER) AS Same_Cnt,
            CAST(NULL AS INTEGER) AS Only_Orig_Cnt,
            CAST(NULL AS INTEGER) AS Only_Replay_Cnt,
            CAST(NULL AS INTEGER) AS Missing_Cnt,
            CAST(NULL AS VARCHAR(4000)) AS Diff_Txt,
            CAST(NULL AS VARCHAR(4000)) AS Error_Txt,
            CAST(NULL AS VARCHAR(100)) AS Signoff_By,
            CAST(NULL AS TIMESTAMP(6)) AS Signoff_Dtts,
            '-' AS Signed_Off,
            CAST(NULL AS INTEGER) AS Days_To_Signoff
        FROM (
            SELECT
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1
        ) sampled_type
        LEFT JOIN (
            SELECT
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Checked_Run_Ty
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRevalidation
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1
        ) checked_type
            ON checked_type.Checked_Run_Ty = sampled_type.Run_Ty
        WHERE checked_type.Checked_Run_Ty IS NULL
    ) revalidation_rows
) revalidations
