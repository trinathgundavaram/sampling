SELECT
    gre_exception.run_key AS GRE_EXCEPTION_RUN_KEY,
    CAST(gre_exception.rule_id AS INTEGER) AS GRE_EXCEPTION_RULE_ID,
    gre_exception.rule_nm AS GRE_EXCEPTION_RULE_NM,
    gre_exception.element_name AS GRE_EXCEPTION_ELEMENT_NAME,
    gre_exception.src_key_value AS GRE_EXCEPTION_SRC_KEY_VALUE,
    CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS GRE_EXCEPTION_RECORD_KEY,
    gre_exception.dgr_nbr AS GRE_EXCEPTION_DGR_NBR,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(gre_rule.severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS GRE_EXCEPTION_SEVERITY,
    gre_rule.business_rule AS GRE_EXCEPTION_BUSINESS_RULE,
    gre_exception.etl_load_dt AS GRE_EXCEPTION_LOAD_DT,
    gre_exception.load_datetime AS GRE_EXCEPTION_LOAD_DTTS,
    CAST(1 AS INTEGER) AS GRE_EXCEPTION_CNT,
    CAST(COALESCE(report_period.Rc_Run_Ty, 'No run type') AS VARCHAR(50)) AS GRE_EXCEPTION_RPT_RUN_TY,
    report_period.Rc_Start_Dt AS GRE_EXCEPTION_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_EXCEPTION_RPT_END_DT,
    CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS GRE_EXCEPTION_RPT_PERIOD,
    CAST(COALESCE(report_period.Rc_Run_Ty_Label, '4 No run type') AS VARCHAR(50)) AS GRE_EXCEPTION_RUN_TY_LABEL,
    CAST(batch_total.Batch_Records AS INTEGER) AS GRE_EXCEPTION_BATCH_RECORDS
FROM HSABC_V.gre_exceptions gre_exception
LEFT JOIN (
    SELECT
        rule_id,
        severity,
        business_rule
    FROM HSABC_V.gre_rules
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
) gre_rule
    ON gre_rule.rule_id = gre_exception.rule_id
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
    ON report_period.Rc_Btch_ID = TRIM(gre_exception.run_key)
LEFT JOIN (
    SELECT
        TRIM(BTCH_ID) AS Batch_Run_Key,
        COUNT(DISTINCT TRIM(CAST(AUTHZN_ID AS VARCHAR(100))) || '|' || TRIM(CAST(AUTHZN_REVSN_NUM AS VARCHAR(100)))) AS Batch_Records
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1
    WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
    GROUP BY 1
) batch_total
    ON batch_total.Batch_Run_Key = TRIM(gre_exception.run_key)
WHERE gre_exception.etl_is_curr_ind = 'Y'
    AND UPPER(REGEXP_REPLACE(gre_exception.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
