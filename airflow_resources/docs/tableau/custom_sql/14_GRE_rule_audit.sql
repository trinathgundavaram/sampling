SELECT
    gre_audit.run_id AS GRE_RUN_ID,
    gre_audit.rule_group AS GRE_RUN_RULE_GROUP,
    CAST(TRIM(gre_audit.run_key) AS VARCHAR(250)) AS GRE_RUN_KEY,
    CAST(SUBSTR(gre_audit.run_params, 1, 2000) AS VARCHAR(2000)) AS GRE_RUN_PARAMS,
    gre_audit.started_at AS GRE_RUN_STARTED_DTTS,
    CAST(UPPER(TRIM(gre_audit.status)) AS VARCHAR(100)) AS GRE_RUN_STATUS,
    gre_audit.total_rules AS GRE_RUN_TOTAL_RULES,
    gre_audit.rules_succeeded AS GRE_RUN_RULES_SUCCEEDED,
    gre_audit.rules_errored AS GRE_RUN_RULES_ERRORED,
    gre_audit.triggered_by AS GRE_RUN_TRIGGERED_BY,
    COALESCE(report_period.Rc_Run_Ty, 'No run type') AS GRE_RUN_RPT_RUN_TY,
    report_period.Rc_Start_Dt AS GRE_RUN_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_RUN_RPT_END_DT
FROM HSABC_V.gre_rule_audit gre_audit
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
    ON report_period.Rc_Btch_ID = TRIM(gre_audit.run_key)
WHERE UPPER(OTRANSLATE(gre_audit.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
    AND CAST(gre_audit.started_at AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    AND COALESCE(report_period.Rc_End_Dt, CAST(gre_audit.started_at AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
