SELECT
    rule_error.Err_Rule_ID AS GRE_RULE_ERROR_RULE_ID,
    rule_error.Err_Run_Key AS GRE_RULE_ERROR_RUN_KEY,
    rule_error.Err_Type AS GRE_RULE_ERROR_TYPE,
    rule_error.Err_Message AS GRE_RULE_ERROR_MESSAGE,
    rule_error.Err_Occurred_Dtts AS GRE_RULE_ERROR_OCCURRED_DTTS,
    rule_error.Err_Cnt AS GRE_RULE_ERROR_CNT,
    CAST(COALESCE(report_period.Rc_Run_Ty, 'No run type') AS VARCHAR(50)) AS GRE_RULE_ERROR_RPT_RUN_TY,
    CAST(COALESCE(report_period.Rc_Run_Ty_Label, '4 No run type') AS VARCHAR(50)) AS GRE_RULE_ERROR_RUN_TY_LABEL,
    report_period.Rc_Start_Dt AS GRE_RULE_ERROR_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_RULE_ERROR_RPT_END_DT
FROM (
    SELECT
        CAST(gre_error.rule_id AS INTEGER) AS Err_Rule_ID,
        CAST(TRIM(gre_error.run_key) AS VARCHAR(200)) AS Err_Run_Key,
        CAST(gre_error.error_type AS VARCHAR(200)) AS Err_Type,
        CAST(SUBSTR(gre_error.error_message, 1, 2000) AS VARCHAR(2000)) AS Err_Message,
        CAST(gre_error.occurred_at AS TIMESTAMP(6)) AS Err_Occurred_Dtts,
        CAST(1 AS INTEGER) AS Err_Cnt
    FROM HSABC_V.gre_rule_errors gre_error
    WHERE gre_error.active_ind = 'Y'
        AND UPPER(REGEXP_REPLACE(gre_error.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
    UNION ALL
    SELECT
        CAST(NULL AS INTEGER) AS Err_Rule_ID,
        CAST(TRIM(latest_run.run_key) AS VARCHAR(200)) AS Err_Run_Key,
        CAST(CASE WHEN COALESCE(latest_run.rules_errored, 0) = 0 AND latest_run.rules_succeeded = latest_run.total_rules THEN 'No records' ELSE 'Check this run' END AS VARCHAR(200)) AS Err_Type,
        CAST(CASE
            WHEN COALESCE(latest_run.total_rules, 0) = 0 THEN 'No rule count was logged for this run'
            WHEN COALESCE(latest_run.rules_errored, 0) = 0 AND latest_run.rules_succeeded = latest_run.total_rules THEN 'All ' || CAST(CAST(latest_run.total_rules AS INTEGER) AS VARCHAR(11)) || ' rules ran'
            WHEN COALESCE(latest_run.rules_errored, 0) = 0 THEN CAST(CAST(COALESCE(latest_run.rules_succeeded, 0) AS INTEGER) AS VARCHAR(11)) || ' of ' || CAST(CAST(latest_run.total_rules AS INTEGER) AS VARCHAR(11)) || ' rules finished, no error was logged'
            ELSE CAST(CAST(latest_run.rules_errored AS INTEGER) AS VARCHAR(11)) || ' of ' || CAST(CAST(latest_run.total_rules AS INTEGER) AS VARCHAR(11)) || ' rules did not run, no error detail was logged'
        END AS VARCHAR(2000)) AS Err_Message,
        CAST(latest_run.started_at AS TIMESTAMP(6)) AS Err_Occurred_Dtts,
        CAST(0 AS INTEGER) AS Err_Cnt
    FROM (
        SELECT
            gre_audit.run_key,
            gre_audit.started_at,
            gre_audit.total_rules,
            gre_audit.rules_succeeded,
            gre_audit.rules_errored
        FROM HSABC_V.gre_rule_audit gre_audit
        WHERE UPPER(REGEXP_REPLACE(gre_audit.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
        QUALIFY ROW_NUMBER() OVER (PARTITION BY TRIM(gre_audit.run_key), gre_audit.rule_group ORDER BY gre_audit.started_at DESC) = 1
    ) latest_run
    LEFT JOIN (
        SELECT TRIM(run_key) AS Logged_Run_Key
        FROM HSABC_V.gre_rule_errors
        WHERE active_ind = 'Y'
            AND UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
        GROUP BY 1
    ) logged_error
        ON logged_error.Logged_Run_Key = TRIM(latest_run.run_key)
    WHERE logged_error.Logged_Run_Key IS NULL
) rule_error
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
            CAST(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS VARCHAR(50)) AS Rc_Run_Ty,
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
    ON report_period.Rc_Btch_ID = rule_error.Err_Run_Key
