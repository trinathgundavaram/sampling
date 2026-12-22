SELECT
    figure_cases.Fc_Smpl_Run_ID AS FIGURE_CASE_SMPL_RUN_ID,
    figure_cases.Fc_Stat_Seq_Nbr AS FIGURE_CASE_STAT_SEQ_NBR,
    figure_cases.Fc_Run_Key AS FIGURE_CASE_RUN_KEY,
    figure_cases.Fc_Case_Key AS FIGURE_CASE_CASE_KEY,
    figure_cases.Fc_Authzn_ID AS FIGURE_CASE_AUTHZN_ID,
    figure_cases.Fc_Revsn_Num AS FIGURE_CASE_REVSN_NUM,
    figure_cases.Fc_Area AS FIGURE_CASE_AREA,
    figure_cases.Fc_Status AS FIGURE_CASE_STATUS,
    figure_cases.Fc_Reason AS FIGURE_CASE_REASON,
    figure_cases.Fc_Rank AS FIGURE_CASE_RANK
FROM (
    SELECT
        CAST(case_rows.Smpl_Run_ID AS VARCHAR(250)) AS Fc_Smpl_Run_ID,
        CAST(run_stat.Stat_Seq_Nbr AS INTEGER) AS Fc_Stat_Seq_Nbr,
        CAST(TRIM(case_rows.Run_Key) AS VARCHAR(250)) AS Fc_Run_Key,
        CAST(case_rows.Case_Key AS VARCHAR(1000)) AS Fc_Case_Key,
        CAST(SUBSTR(REGEXP_SUBSTR(case_rows.Case_Key, '[^|]*', 1, 1), 11) AS VARCHAR(100)) AS Fc_Authzn_ID,
        CAST(SUBSTR(case_rows.Case_Key, INDEX(case_rows.Case_Key, '|AUTHZN_REVSN_NUM=') + 18) AS VARCHAR(40)) AS Fc_Revsn_Num,
        CAST(OREPLACE(COALESCE(case_rows.Stratum_Path_Txt, '-'), '/', ' / ') AS VARCHAR(1000)) AS Fc_Area,
        CAST(CASE
            WHEN case_rows.Selected_Ind = 1 THEN 'Picked'
            WHEN case_rows.Excluded_Ind = 1 THEN 'Excluded'
            ELSE 'Not picked'
        END AS VARCHAR(20)) AS Fc_Status,
        CAST(CASE
            WHEN case_rows.Selected_Ind = 1 THEN 'Picked'
            WHEN case_rows.Excluded_Ind = 1 THEN case_rows.Exclusion_Rsn_Txt
            ELSE COALESCE(case_rows.Not_Selected_Rsn_Txt, 'No reason logged')
        END AS VARCHAR(1000)) AS Fc_Reason,
        case_rows.Bucket_Rank_Nbr AS Fc_Rank
    FROM (
        SELECT
            sample_selection.Smpl_Run_ID,
            sample_selection.Run_Key,
            sample_selection.Case_Key,
            sample_selection.Stratum_Path_Txt,
            sample_selection.Selected_Ind,
            COALESCE(sample_selection.Excluded_Ind, 0) AS Excluded_Ind,
            sample_selection.Exclusion_Rsn_Txt,
            sample_selection.Not_Selected_Rsn_Txt,
            sample_selection.Bucket_Rank_Nbr,
            CASE
                WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Over cap %:%' THEN 'cap ' || TRIM(SUBSTR(sample_selection.Not_Selected_Rsn_Txt, 10, POSITION(':' IN sample_selection.Not_Selected_Rsn_Txt) - 10))
                WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Diversity cap: %' THEN 'diversity cap'
                WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % at its most of %' THEN 'bucket at its most'
                WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % is not sampled' THEN 'bucket not sampled'
                WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % full: %' OR sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % gets no slots this run%' THEN 'bucket full'
                ELSE 'sample full'
            END AS Left_Out_Kind
        FROM HSLABBOSS.GOVT_RGLTRY_SampleSelection sample_selection
        JOIN HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
            ON sampling_run.Smpl_Run_ID = sample_selection.Smpl_Run_ID
            AND sampling_run.Curr_Ind = 1
        WHERE UPPER(REGEXP_REPLACE(sample_selection.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(sample_selection.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            AND sample_selection.Curr_Ind = 1
            AND CAST(sampling_run.Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) case_rows
    JOIN HSLABBOSS.GOVT_RGLTRY_SamplingRunStat run_stat
        ON run_stat.Smpl_Run_ID = case_rows.Smpl_Run_ID
    WHERE (UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKET'
            AND run_stat.Leaf_Ind = 1
            AND case_rows.Selected_Ind = 1
            AND TRIM(case_rows.Stratum_Path_Txt) = TRIM(run_stat.Stat_Nm))
        OR (UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'EXCLUSION'
            AND case_rows.Excluded_Ind = 1
            AND TRIM(case_rows.Exclusion_Rsn_Txt) = TRIM(run_stat.Stat_Nm))
        OR (UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NOTPICKED'
            AND case_rows.Selected_Ind = 0
            AND case_rows.Excluded_Ind = 0
            AND case_rows.Left_Out_Kind = TRIM(run_stat.Stat_Nm))
        OR (UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CAP'
            AND case_rows.Selected_Ind = 0
            AND POSITION(': ' IN run_stat.Stat_Nm) = 0
            AND case_rows.Not_Selected_Rsn_Txt LIKE 'Over cap ' || TRIM(run_stat.Stat_Nm) || ':%')
        OR (UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CAP'
            AND case_rows.Selected_Ind = 0
            AND SIGN(POSITION(': ' IN run_stat.Stat_Nm)) = 1
            AND case_rows.Not_Selected_Rsn_Txt LIKE 'Over cap ' || SUBSTR(run_stat.Stat_Nm, 1, POSITION(': ' IN run_stat.Stat_Nm) - 1) || ': bucket ' || TRIM(SUBSTR(run_stat.Stat_Nm, POSITION(': ' IN run_stat.Stat_Nm) + 2)) || ' already%')
) figure_cases
