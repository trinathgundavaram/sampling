SELECT
    gre_result.run_id AS GRE_RESULT_RUN_ID,
    CAST(gre_result.rule_id AS INTEGER) AS GRE_RESULT_RULE_ID,
    gre_rule.rule_nm AS GRE_RESULT_RULE_NM,
    gre_rule.dgr_nbr AS GRE_RESULT_DGR_NBR,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(gre_rule.severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS GRE_RESULT_SEVERITY,
    gre_rule.business_rule AS GRE_RESULT_BUSINESS_RULE,
    CAST(TRIM(gre_result.run_key) AS VARCHAR(250)) AS GRE_RESULT_RUN_KEY,
    gre_result.total_records AS GRE_RESULT_TOTAL_RECORDS,
    gre_result.failed_records AS GRE_RESULT_FAILED_RECORDS,
    gre_result.failure_pct AS GRE_RESULT_FAILURE_PCT,
    gre_result.threshold_pct_used AS GRE_RESULT_THRESHOLD_PCT_USED,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(gre_result.status, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS GRE_RESULT_STATUS,
    gre_result.error_message AS GRE_RESULT_ERROR_MESSAGE,
    CAST(COALESCE(report_period.Rc_Run_Ty, 'No run type') AS VARCHAR(50)) AS GRE_RESULT_RPT_RUN_TY,
    report_period.Rc_End_Dt AS GRE_RESULT_RPT_END_DT,
    CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS GRE_RESULT_RPT_PERIOD,
    CAST(COALESCE(report_period.Rc_Run_Ty_Label, '4 No run type') AS VARCHAR(50)) AS GRE_RESULT_RUN_TY_LABEL,
    gre_run.Run_Started_Dtts AS GRE_RESULT_RUN_STARTED_DTTS
FROM HSABC_V.gre_results gre_result
LEFT JOIN (
    SELECT
        rule_id,
        rule_nm,
        dgr_nbr,
        severity,
        business_rule
    FROM HSABC_V.gre_rules
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
) gre_rule
    ON gre_rule.rule_id = gre_result.rule_id
LEFT JOIN (
    SELECT
        run_id AS Run_ID,
        MAX(started_at) AS Run_Started_Dtts
    FROM HSABC_V.gre_rule_audit
    GROUP BY 1
) gre_run
    ON gre_run.Run_ID = gre_result.run_id
LEFT JOIN (
    SELECT
        batch_run_type.Rc_Btch_ID,
        batch_run_type.Rc_Run_Ty,
        batch_run_type.Rc_Start_Dt,
        batch_run_type.Rc_End_Dt,
        CAST(CASE INDEX('DLY WKLY MNTH', batch_run_type.Rc_Run_Ty) WHEN 1 THEN '1 ' WHEN 5 THEN '2 ' WHEN 10 THEN '3 ' ELSE '4 ' END || batch_run_type.Rc_Run_Ty AS VARCHAR(50)) AS Rc_Run_Ty_Label
    FROM (
        SELECT
            TRIM(Btch_ID) AS Rc_Btch_ID,
            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
            MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2
    ) batch_run_type
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY batch_run_type.Rc_Btch_ID
        ORDER BY CASE INDEX('DLY WKLY MNTH', batch_run_type.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 WHEN 10 THEN 3 ELSE 4 END, batch_run_type.Rc_Run_Ty
    ) = 1
) report_period
    ON report_period.Rc_Btch_ID = TRIM(gre_result.run_key)
WHERE gre_result.active_ind = 'Y'
    AND UPPER(REGEXP_REPLACE(gre_result.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
    AND COALESCE(report_period.Rc_End_Dt, CAST(gre_run.Run_Started_Dtts AS DATE), CURRENT_DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
