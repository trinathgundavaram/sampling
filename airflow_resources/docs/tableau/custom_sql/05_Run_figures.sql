SELECT
    CAST(run_figures.Stat_Smpl_Run_ID AS VARCHAR(250)) AS SAMPLING_RUN_FIGURE_SMPL_RUN_ID,
    CAST(TRIM(run_figures.Stat_Run_Key) AS VARCHAR(250)) AS SAMPLING_RUN_FIGURE_RUN_KEY,
    run_figures.Stat_Nm AS SAMPLING_RUN_FIGURE_NM,
    CAST(run_figures.Stat_Rule_ID AS INTEGER) AS SAMPLING_RUN_FIGURE_RULE_ID,
    run_figures.Stat_Candidate_Cnt AS SAMPLING_RUN_FIGURE_CANDIDATE_CNT,
    run_figures.Stat_Target_Cnt AS SAMPLING_RUN_FIGURE_TARGET_CNT,
    run_figures.Stat_Selected_Cnt AS SAMPLING_RUN_FIGURE_SELECTED_CNT,
    run_figures.Limit_Cnt AS SAMPLING_RUN_FIGURE_LIMIT_CNT,
    run_figures.Over_Cnt AS SAMPLING_RUN_FIGURE_OVER_CNT,
    run_figures.Replaced_Cnt AS SAMPLING_RUN_FIGURE_REPLACED_CNT,
    run_figures.Stat_Case_Cnt AS SAMPLING_RUN_FIGURE_CASE_CNT,
    run_figures.Stat_Txt AS SAMPLING_RUN_FIGURE_TXT,
    run_figures.Stat_Label AS SAMPLING_RUN_FIGURE_LABEL,
    run_figures.Stat_Area AS SAMPLING_RUN_FIGURE_AREA,
    run_figures.Stat_Seq AS SAMPLING_RUN_FIGURE_STAT_SEQ_NBR,
    run_figures.Run_Curr_Ind AS SAMPLING_RUN_FIGURE_RUN_CURR_IND,
    run_figures.Stat_Sampling_Fraction AS SAMPLING_RUN_FIGURE_SAMPLING_FRACTION,
    run_figures.Stat_Kind AS SAMPLING_RUN_FIGURE_KIND,
    run_figures.Stat_Rpt_Start_Dt AS SAMPLING_RUN_FIGURE_RPT_START_DT,
    run_figures.Stat_Rpt_End_Dt AS SAMPLING_RUN_FIGURE_RPT_END_DT,
    run_figures.Stat_Rpt_Run_Ty AS SAMPLING_RUN_FIGURE_RPT_RUN_TY,
    run_figures.Stat_Rpt_Period AS SAMPLING_RUN_FIGURE_RPT_PERIOD
FROM (
    SELECT
        figure_with_period.Smpl_Run_ID AS Stat_Smpl_Run_ID,
        figure_with_period.Run_Key AS Stat_Run_Key,
        figure_with_period.Stat_Ty,
        figure_with_period.Stat_Nm,
        figure_with_period.Rule_ID AS Stat_Rule_ID,
        figure_with_period.Leaf_Ind,
        figure_with_period.Candidate_Cnt AS Stat_Candidate_Cnt,
        figure_with_period.Target_Cnt AS Stat_Target_Cnt,
        figure_with_period.Selected_Cnt AS Stat_Selected_Cnt,
        figure_with_period.Limit_Cnt,
        figure_with_period.Over_Cnt,
        figure_with_period.Replaced_Cnt,
        figure_with_period.Case_Cnt AS Stat_Case_Cnt,
        figure_with_period.Stat_Txt,
        figure_with_period.Stat_Label,
        figure_with_period.Stat_Area,
        figure_with_period.Stat_Seq,
        figure_with_period.Run_Curr_Ind,
        figure_with_period.Sampling_Fraction AS Stat_Sampling_Fraction,
        figure_with_period.Stat_Kind,
        figure_with_period.Rpt_Start_Dt AS Stat_Rpt_Start_Dt,
        figure_with_period.Rpt_End_Dt AS Stat_Rpt_End_Dt,
        figure_with_period.Rpt_Run_Ty AS Stat_Rpt_Run_Ty,
        figure_with_period.Rpt_Period AS Stat_Rpt_Period
    FROM (
        SELECT
            run_stat.Smpl_Run_ID,
            run_stat.Project_Cd,
            run_stat.Table_Nm,
            run_stat.Run_Ty,
            run_stat.Run_Key,
            run_stat.Stat_Ty,
            run_stat.Stat_Nm,
            run_stat.Rule_ID,
            run_stat.Leaf_Ind,
            run_stat.Candidate_Cnt,
            run_stat.Target_Cnt,
            run_stat.Selected_Cnt,
            run_stat.Limit_Cnt,
            run_stat.Over_Cnt,
            run_stat.Replaced_Cnt,
            run_stat.Case_Cnt,
            run_stat.Stat_Txt,
            CAST(CASE
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('CAP', 'EXCLUSION') THEN COALESCE(NULLIF(TRIM(rule_text.Rule_Desc), ''), run_stat.Stat_Nm)
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NOTPICKED' THEN CASE
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'CAP%' THEN 'Over a cap'
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKETFULL' THEN 'Area already had enough cases'
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKETATITSMOST' THEN 'Area at its maximum'
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKETNOTSAMPLED' THEN 'Area not sampled'
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'SAMPLEFULL' THEN 'Sample already full'
                    WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DIVERSITYCAP' THEN 'Too many similar cases'
                    ELSE run_stat.Stat_Nm
                END
                ELSE OREPLACE(run_stat.Stat_Nm, '/', ' / ')
            END AS VARCHAR(1000)) AS Stat_Label,
            CAST(CASE
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CAP' AND POSITION(': ' IN run_stat.Stat_Nm) = 0 THEN 'Whole sample'
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CAP' THEN OREPLACE(TRIM(SUBSTR(run_stat.Stat_Nm, POSITION(': ' IN run_stat.Stat_Nm) + 2)), '/', ' / ')
            END AS VARCHAR(1000)) AS Stat_Area,
            CAST(run_stat.Stat_Seq_Nbr AS INTEGER) AS Stat_Seq,
            sampling_run.Curr_Ind AS Run_Curr_Ind,
            sampling_run.Run_Stat AS Run_Stat,
            CASE
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKET' AND SIGN(run_stat.Candidate_Cnt) = 1 THEN CAST(run_stat.Selected_Cnt AS DECIMAL(18,4)) / run_stat.Candidate_Cnt
            END AS Sampling_Fraction,
            CASE
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKET' AND run_stat.Leaf_Ind = 1 THEN 'Leaf bucket'
                WHEN UPPER(REGEXP_REPLACE(run_stat.Stat_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BUCKET' THEN 'Parent bucket'
                ELSE run_stat.Stat_Ty
            END AS Stat_Kind,
            report_period.Rc_Start_Dt AS Rpt_Start_Dt,
            report_period.Rc_End_Dt AS Rpt_End_Dt,
            CAST(COALESCE(report_period.Rc_Run_Ty, REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(run_stat.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) AS VARCHAR(50)) AS Rpt_Run_Ty,
            CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rpt_Period
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRunStat run_stat
        JOIN HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
            ON sampling_run.Smpl_Run_ID = run_stat.Smpl_Run_ID
            AND sampling_run.Curr_Ind = 1
        LEFT JOIN (
            SELECT
                Rule_ID AS Rule_ID,
                MAX(Rule_Desc) AS Rule_Desc
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRule
            GROUP BY 1
        ) rule_text
            ON rule_text.Rule_ID = run_stat.Rule_ID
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
            ON report_period.Rc_Btch_ID = TRIM(run_stat.Run_Key)
            AND report_period.Rc_Run_Ty = REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(run_stat.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
        WHERE UPPER(REGEXP_REPLACE(run_stat.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(run_stat.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            AND COALESCE(report_period.Rc_End_Dt, CAST(sampling_run.Start_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) figure_with_period
) run_figures
