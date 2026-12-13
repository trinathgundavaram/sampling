SELECT
    gre_exception.run_key AS GRE_EXCEPTION_RUN_KEY,
    CAST(gre_exception.rule_id AS INTEGER) AS GRE_EXCEPTION_RULE_ID,
    gre_exception.rule_nm AS GRE_EXCEPTION_RULE_NM,
    gre_exception.element_name AS GRE_EXCEPTION_ELEMENT_NAME,
    gre_exception.src_key_value AS GRE_EXCEPTION_SRC_KEY_VALUE,
    'AUTHZN_ID=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') AS GRE_EXCEPTION_RECORD_KEY,
    gre_exception.dgr_nbr AS GRE_EXCEPTION_DGR_NBR,
    UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(gre_rule.severity, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS GRE_EXCEPTION_SEVERITY,
    NULLIF(TRIM(gre_rule.issue_category_name), '') AS GRE_EXCEPTION_ISSUE_CATEGORY,
    gre_rule.business_rule AS GRE_EXCEPTION_BUSINESS_RULE,
    gre_exception.etl_load_dt AS GRE_EXCEPTION_LOAD_DT,
    gre_exception.load_datetime AS GRE_EXCEPTION_LOAD_DTTS,
    CASE WHEN gre_exception.etl_is_curr_ind = 'Y' THEN 1 ELSE 0 END AS GRE_EXCEPTION_CNT,
    CASE WHEN gre_exception.etl_is_curr_ind = 'Y' THEN 'Open' ELSE 'Corrected' END AS GRE_EXCEPTION_STATUS,
    CASE WHEN gre_exception.etl_is_curr_ind = 'Y' THEN 0 ELSE 1 END AS GRE_EXCEPTION_CORRECTED_CNT,
    CASE WHEN gre_exception.etl_is_curr_ind = 'Y' THEN NULL ELSE gre_exception.last_updated_datetime END AS GRE_EXCEPTION_CORRECTED_DTTS,
    report_period.Rc_Run_Ty AS GRE_EXCEPTION_RPT_RUN_TY,
    report_period.Rc_Start_Dt AS GRE_EXCEPTION_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_EXCEPTION_RPT_END_DT,
    CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS GRE_EXCEPTION_RPT_PERIOD
FROM HSABC_V.gre_exceptions gre_exception
LEFT JOIN HSABC_V.gre_rules gre_rule
    ON gre_rule.rule_id = gre_exception.rule_id
    AND gre_rule.act_ind = 1
LEFT JOIN (
    SELECT
        TRIM(Btch_ID) AS Rc_Btch_ID,
        MAX(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c'))) AS Rc_Run_Ty,
        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
    GROUP BY 1
) report_period
    ON report_period.Rc_Btch_ID = TRIM(gre_exception.run_key)
LEFT JOIN (
    SELECT
        gre_result.rule_id AS Cg_Rule_ID,
        TRIM(gre_result.run_key) AS Cg_Run_Key
    FROM HSABC_V.gre_results gre_result
    WHERE gre_result.active_ind = 'Y'
        AND UPPER(REGEXP_REPLACE(gre_result.status, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('PASS', 'WARN', 'FAIL')
    GROUP BY 1, 2
) checked_again
    ON checked_again.Cg_Rule_ID = gre_exception.rule_id
    AND checked_again.Cg_Run_Key = TRIM(gre_exception.run_key)
WHERE (gre_exception.etl_is_curr_ind = 'Y' OR checked_again.Cg_Rule_ID IS NOT NULL)
    AND UPPER(REGEXP_REPLACE(gre_exception.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
