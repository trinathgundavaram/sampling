SELECT
    CAST(exception_row.Run_Key AS VARCHAR(250)) AS GRE_EXCEPTION_RUN_KEY,
    CAST(exception_row.rule_id AS INTEGER) AS GRE_EXCEPTION_RULE_ID,
    exception_row.rule_nm AS GRE_EXCEPTION_RULE_NM,
    exception_row.element_name AS GRE_EXCEPTION_ELEMENT_NAME,
    exception_row.src_key_value AS GRE_EXCEPTION_SRC_KEY_VALUE,
    exception_row.Record_Key AS GRE_EXCEPTION_RECORD_KEY,
    exception_row.dgr_nbr AS GRE_EXCEPTION_DGR_NBR,
    gre_rule.Severity_Txt AS GRE_EXCEPTION_SEVERITY,
    gre_rule.business_rule AS GRE_EXCEPTION_BUSINESS_RULE,
    exception_row.etl_load_dt AS GRE_EXCEPTION_LOAD_DT,
    CAST(1 AS INTEGER) AS GRE_EXCEPTION_CNT,
    CAST(SUM(COALESCE(gre_rule.Timeliness_Ind, 0)) OVER (PARTITION BY exception_row.Run_Key, exception_row.Record_Key) AS INTEGER) AS GRE_EXCEPTION_RECORD_TIMELINESS_CNT,
    CAST(SUM(COALESCE(exception_row.Decision_Ind, 0)) OVER (PARTITION BY exception_row.Run_Key, exception_row.Record_Key) AS INTEGER) AS GRE_EXCEPTION_RECORD_DECISION_CNT,
    CAST(SUM(COALESCE(gre_rule.Validation_Ind, 0)) OVER (PARTITION BY exception_row.Run_Key, exception_row.Record_Key) AS INTEGER) AS GRE_EXCEPTION_RECORD_VALIDATION_CNT,
    CAST(SUM(COALESCE(gre_rule.Compliance_Ind, 0)) OVER (PARTITION BY exception_row.Run_Key, exception_row.Record_Key) AS INTEGER) AS GRE_EXCEPTION_RECORD_COMPLIANCE_CNT
FROM (
    SELECT
        TRIM(gre_exception.run_key) AS Run_Key,
        gre_exception.rule_id,
        gre_exception.rule_nm,
        gre_exception.element_name,
        gre_exception.src_key_value,
        gre_exception.dgr_nbr,
        gre_exception.etl_load_dt,
        CAST('AUTHZN_ID=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) AS VARCHAR(250)) AS Record_Key,
        CASE WHEN UPPER(gre_exception.rule_nm) LIKE '%DECISION%' OR UPPER(gre_exception.rule_nm) LIKE '%DETERMINATION%' OR UPPER(gre_exception.element_name) LIKE '%DECISION%' OR UPPER(gre_exception.element_name) LIKE '%DETERMINATION%' OR UPPER(gre_exception.element_name) LIKE '%DETRMTN%' THEN 1 ELSE 0 END AS Decision_Ind
    FROM HSABC_V.gre_exceptions gre_exception
    WHERE gre_exception.etl_is_curr_ind = 'Y'
        AND UPPER(OTRANSLATE(gre_exception.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
        AND CAST(gre_exception.load_datetime AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
) exception_row
LEFT JOIN (
    SELECT
        rule_id,
        business_rule,
        CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS Severity_Txt,
        CASE WHEN UPPER(severity) LIKE '%TIMELI%' THEN 1 ELSE 0 END AS Timeliness_Ind,
        CASE WHEN UPPER(severity) LIKE '%VALIDATION%' THEN 1 ELSE 0 END AS Validation_Ind,
        CASE WHEN UPPER(severity) LIKE '%COMPLIANCE%' THEN 1 ELSE 0 END AS Compliance_Ind
    FROM HSABC_V.gre_rules
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
) gre_rule
    ON gre_rule.rule_id = exception_row.rule_id
LEFT JOIN (
    SELECT
        batch_run_type.Rc_Btch_ID
    FROM (
        SELECT
            TRIM(Btch_ID) AS Rc_Btch_ID,
            CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Rc_Run_Ty,
            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
            AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
            AND TRIM(Btch_ID) IS NOT NULL
        GROUP BY 1, 2
    ) batch_run_type
    QUALIFY batch_run_type.Rc_End_Dt NOT BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        AND ROW_NUMBER() OVER (PARTITION BY batch_run_type.Rc_Btch_ID ORDER BY CASE batch_run_type.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END, batch_run_type.Rc_Run_Ty) = 1
) older_report
    ON older_report.Rc_Btch_ID = exception_row.Run_Key
WHERE exception_row.Run_Key IS NOT NULL
    AND older_report.Rc_Btch_ID IS NULL
