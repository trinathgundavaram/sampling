SELECT
    CAST(case_row.Smpl_Run_ID AS VARCHAR(250)) AS FIGURE_CASE_SMPL_RUN_ID,
    CAST(run_stat.Stat_Seq_Nbr AS INTEGER) AS FIGURE_CASE_STAT_SEQ_NBR,
    CAST(TRIM(case_row.Run_Key) AS VARCHAR(250)) AS FIGURE_CASE_RUN_KEY,
    CAST(case_row.Case_Key AS VARCHAR(1000)) AS FIGURE_CASE_CASE_KEY,
    CAST(STRTOK(STRTOK(case_row.Case_Key, '|', 1), '=', 2) AS VARCHAR(100)) AS FIGURE_CASE_AUTHZN_ID,
    CAST(STRTOK(STRTOK(case_row.Case_Key, '|', 3), '=', 2) AS VARCHAR(40)) AS FIGURE_CASE_REVSN_NUM,
    CAST(OREPLACE(COALESCE(case_row.Stratum_Path_Txt, '-'), '/', ' / ') AS VARCHAR(1000)) AS FIGURE_CASE_AREA,
    CASE
        WHEN case_row.Selected_Ind = 1 THEN 'Picked'
        WHEN case_row.Excluded_Ind = 1 THEN 'Excluded'
        ELSE 'Not picked'
    END AS FIGURE_CASE_STATUS,
    CAST(CASE
        WHEN case_row.Selected_Ind = 1 THEN 'Picked'
        WHEN case_row.Excluded_Ind = 1 THEN case_row.Exclusion_Rsn_Txt
        ELSE COALESCE(case_row.Not_Selected_Rsn_Txt, 'No reason logged')
    END AS VARCHAR(1000)) AS FIGURE_CASE_REASON,
    case_row.Bucket_Rank_Nbr AS FIGURE_CASE_RANK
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
            WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Over cap %:%' THEN 'cap ' || TRIM(STRTOK(OREPLACE(sample_selection.Not_Selected_Rsn_Txt, 'Over cap ', ''), ':', 1))
            WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Diversity cap: %' THEN 'diversity cap'
            WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % at its most of %' THEN 'bucket at its most'
            WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % is not sampled' THEN 'bucket not sampled'
            WHEN sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % full: %' OR sample_selection.Not_Selected_Rsn_Txt LIKE 'Bucket % gets no slots this run%' THEN 'bucket full'
            ELSE 'sample full'
        END AS Left_Out_Kind
    FROM HSLABBOSS.GOVT_RGLTRY_SampleSelection sample_selection
    WHERE sample_selection.Curr_Ind = 1
        AND sample_selection.Smpl_Run_ID IN (
            SELECT
                Smpl_Run_ID
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                AND Curr_Ind = 1
                AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        )
) case_row
JOIN (
    SELECT
        stat_row.Smpl_Run_ID,
        stat_row.Stat_Seq_Nbr,
        stat_row.Leaf_Ind,
        TRIM(stat_row.Stat_Nm) AS Stat_Nm,
        CAST(UPPER(OTRANSLATE(stat_row.Stat_Ty, ' -_/&.,()', '')) AS VARCHAR(50)) AS Type_Txt,
        CASE
            WHEN POSITION(': ' IN stat_row.Stat_Nm) = 0 THEN 'Over cap ' || TRIM(stat_row.Stat_Nm) || ':%'
            ELSE 'Over cap ' || SUBSTR(stat_row.Stat_Nm, 1, POSITION(': ' IN (stat_row.Stat_Nm || ': ')) - 1) || ': bucket ' || TRIM(SUBSTR(stat_row.Stat_Nm, POSITION(': ' IN stat_row.Stat_Nm) + 2)) || ' already%'
        END AS Cap_Pattern
    FROM HSLABBOSS.GOVT_RGLTRY_SamplingRunStat stat_row
) run_stat
    ON run_stat.Smpl_Run_ID = case_row.Smpl_Run_ID
WHERE (run_stat.Type_Txt = 'BUCKET' AND run_stat.Leaf_Ind = 1 AND case_row.Selected_Ind = 1 AND TRIM(case_row.Stratum_Path_Txt) = run_stat.Stat_Nm)
    OR (run_stat.Type_Txt = 'EXCLUSION' AND case_row.Excluded_Ind = 1 AND TRIM(case_row.Exclusion_Rsn_Txt) = run_stat.Stat_Nm)
    OR (run_stat.Type_Txt = 'NOTPICKED' AND case_row.Selected_Ind = 0 AND case_row.Excluded_Ind = 0 AND case_row.Left_Out_Kind = run_stat.Stat_Nm)
    OR (run_stat.Type_Txt = 'CAP' AND case_row.Selected_Ind = 0 AND case_row.Not_Selected_Rsn_Txt LIKE run_stat.Cap_Pattern)
