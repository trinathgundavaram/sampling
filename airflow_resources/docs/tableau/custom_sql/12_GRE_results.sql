SELECT
    gre_result.run_id AS GRE_RESULT_RUN_ID,
    CAST(gre_result.rule_id AS INTEGER) AS GRE_RESULT_RULE_ID,
    gre_rule.dgr_nbr AS GRE_RESULT_DGR_NBR,
    gre_rule.Severity_Txt AS GRE_RESULT_SEVERITY,
    gre_rule.business_rule AS GRE_RESULT_BUSINESS_RULE,
    CAST(TRIM(gre_result.run_key) AS VARCHAR(250)) AS GRE_RESULT_RUN_KEY,
    gre_result.total_records AS GRE_RESULT_TOTAL_RECORDS,
    gre_result.failed_records AS GRE_RESULT_FAILED_RECORDS,
    gre_result.failure_pct AS GRE_RESULT_FAILURE_PCT,
    gre_result.threshold_pct_used AS GRE_RESULT_THRESHOLD_PCT_USED,
    CAST(UPPER(TRIM(gre_result.status)) AS VARCHAR(100)) AS GRE_RESULT_STATUS,
    gre_result.error_message AS GRE_RESULT_ERROR_MESSAGE,
    COALESCE(report_period.Rc_Run_Ty, 'No run type') AS GRE_RESULT_RPT_RUN_TY
FROM HSABC_V.gre_results gre_result
LEFT JOIN (
    SELECT
        rule_id,
        dgr_nbr,
        business_rule,
        CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS Severity_Txt
    FROM HSABC_V.gre_rules
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
) gre_rule
    ON gre_rule.rule_id = gre_result.rule_id
LEFT JOIN (
    SELECT
        run_id,
        MAX(started_at) AS Started_Dtts
    FROM HSABC_V.gre_rule_audit
    GROUP BY 1
) gre_run
    ON gre_run.run_id = gre_result.run_id
LEFT JOIN (
    SELECT
        batch_run_type.*
    FROM (
        SELECT
            TRIM(Btch_ID) AS Rc_Btch_ID,
            CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Rc_Run_Ty,
            MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
            AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
        GROUP BY 1, 2
    ) batch_run_type
    QUALIFY ROW_NUMBER() OVER (PARTITION BY batch_run_type.Rc_Btch_ID ORDER BY CASE batch_run_type.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END, batch_run_type.Rc_Run_Ty) = 1
) report_period
    ON report_period.Rc_Btch_ID = TRIM(gre_result.run_key)
WHERE gre_result.active_ind = 'Y'
    AND UPPER(OTRANSLATE(gre_result.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
    AND COALESCE(report_period.Rc_End_Dt, CAST(gre_run.Started_Dtts AS DATE), CURRENT_DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
