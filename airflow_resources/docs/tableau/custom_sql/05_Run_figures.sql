SELECT
    CAST(run_stat.Smpl_Run_ID AS VARCHAR(250)) AS SAMPLING_RUN_FIGURE_SMPL_RUN_ID,
    CAST(TRIM(run_stat.Run_Key) AS VARCHAR(250)) AS SAMPLING_RUN_FIGURE_RUN_KEY,
    CAST(run_stat.Rule_ID AS INTEGER) AS SAMPLING_RUN_FIGURE_RULE_ID,
    run_stat.Candidate_Cnt AS SAMPLING_RUN_FIGURE_CANDIDATE_CNT,
    run_stat.Target_Cnt AS SAMPLING_RUN_FIGURE_TARGET_CNT,
    run_stat.Selected_Cnt AS SAMPLING_RUN_FIGURE_SELECTED_CNT,
    run_stat.Limit_Cnt AS SAMPLING_RUN_FIGURE_LIMIT_CNT,
    run_stat.Over_Cnt AS SAMPLING_RUN_FIGURE_OVER_CNT,
    run_stat.Replaced_Cnt AS SAMPLING_RUN_FIGURE_REPLACED_CNT,
    run_stat.Case_Cnt AS SAMPLING_RUN_FIGURE_CASE_CNT,
    CAST(CASE
        WHEN run_stat.Type_Txt IN ('CAP', 'EXCLUSION') THEN COALESCE(NULLIF(TRIM(rule_text.Rule_Desc), ''), run_stat.Stat_Nm)
        WHEN run_stat.Type_Txt = 'NOTPICKED' THEN CASE
            WHEN run_stat.Name_Txt LIKE 'CAP%' THEN 'Over a cap'
            WHEN run_stat.Name_Txt = 'BUCKETFULL' THEN 'Area already had enough cases'
            WHEN run_stat.Name_Txt = 'BUCKETATITSMOST' THEN 'Area at its maximum'
            WHEN run_stat.Name_Txt = 'BUCKETNOTSAMPLED' THEN 'Area not sampled'
            WHEN run_stat.Name_Txt = 'SAMPLEFULL' THEN 'Sample already full'
            WHEN run_stat.Name_Txt = 'DIVERSITYCAP' THEN 'Too many similar cases'
            ELSE run_stat.Stat_Nm
        END
        ELSE OREPLACE(run_stat.Stat_Nm, '/', ' / ')
    END AS VARCHAR(1000)) AS SAMPLING_RUN_FIGURE_LABEL,
    CAST(CASE
        WHEN run_stat.Type_Txt = 'CAP' AND POSITION(': ' IN run_stat.Stat_Nm) = 0 THEN 'Whole sample'
        WHEN run_stat.Type_Txt = 'CAP' THEN OREPLACE(TRIM(SUBSTR(run_stat.Stat_Nm, POSITION(': ' IN run_stat.Stat_Nm) + 2)), '/', ' / ')
    END AS VARCHAR(1000)) AS SAMPLING_RUN_FIGURE_AREA,
    CAST(run_stat.Stat_Seq_Nbr AS INTEGER) AS SAMPLING_RUN_FIGURE_STAT_SEQ_NBR,
    1 AS SAMPLING_RUN_FIGURE_RUN_CURR_IND,
    CASE
        WHEN run_stat.Type_Txt = 'BUCKET' AND run_stat.Leaf_Ind = 1 THEN 'Leaf bucket'
        WHEN run_stat.Type_Txt = 'BUCKET' THEN 'Parent bucket'
        ELSE run_stat.Stat_Ty
    END AS SAMPLING_RUN_FIGURE_KIND,
    CAST(CASE UPPER(OTRANSLATE(run_stat.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(run_stat.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS SAMPLING_RUN_FIGURE_RPT_RUN_TY
FROM (
    SELECT
        stat_row.*,
        CAST(UPPER(OTRANSLATE(stat_row.Stat_Ty, ' -_/&.,()', '')) AS VARCHAR(50)) AS Type_Txt,
        CAST(UPPER(OTRANSLATE(stat_row.Stat_Nm, ' -_/&.,()', '')) AS VARCHAR(1000)) AS Name_Txt
    FROM HSLABBOSS.GOVT_RGLTRY_SamplingRunStat stat_row
    WHERE stat_row.Smpl_Run_ID IN (
            SELECT
                Smpl_Run_ID
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                AND Curr_Ind = 1
                AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        )
) run_stat
LEFT JOIN (
    SELECT
        Rule_ID,
        MAX(Rule_Desc) AS Rule_Desc
    FROM HSLABBOSS.GOVT_RGLTRY_SamplingRule
    GROUP BY 1
) rule_text
    ON rule_text.Rule_ID = run_stat.Rule_ID
