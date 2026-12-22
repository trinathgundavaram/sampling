SELECT
    gre_audit.run_id AS GRE_RUN_ID,
    gre_audit.rule_group AS GRE_RUN_RULE_GROUP,
    CAST(TRIM(gre_audit.run_key) AS VARCHAR(250)) AS GRE_RUN_KEY,
    CAST(SUBSTR(gre_audit.run_params, 1, 2000) AS VARCHAR(2000)) AS GRE_RUN_PARAMS,
    gre_audit.started_at AS GRE_RUN_STARTED_DTTS,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(gre_audit.status, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS GRE_RUN_STATUS,
    gre_audit.total_rules AS GRE_RUN_TOTAL_RULES,
    gre_audit.rules_succeeded AS GRE_RUN_RULES_SUCCEEDED,
    gre_audit.rules_errored AS GRE_RUN_RULES_ERRORED,
    gre_audit.triggered_by AS GRE_RUN_TRIGGERED_BY,
    CAST(COALESCE(report_period.Rc_Run_Ty, 'No run type') AS VARCHAR(50)) AS GRE_RUN_RPT_RUN_TY,
    CAST(COALESCE(report_period.Rc_Run_Ty_Label, '4 No run type') AS VARCHAR(50)) AS GRE_RUN_RUN_TY_LABEL,
    report_period.Rc_Start_Dt AS GRE_RUN_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_RUN_RPT_END_DT
FROM HSABC_V.gre_rule_audit gre_audit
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
    ON report_period.Rc_Btch_ID = TRIM(gre_audit.run_key)
WHERE UPPER(REGEXP_REPLACE(gre_audit.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
    AND COALESCE(report_period.Rc_End_Dt, CAST(gre_audit.started_at AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
