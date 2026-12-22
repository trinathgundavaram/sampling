SELECT
    CAST(sample_case.Sample_Run_Key AS VARCHAR(250)) AS SAMPLE_CHECKED_RUN_KEY,
    sample_case.Case_Key AS SAMPLE_CHECKED_CASE_KEY,
    CAST(COALESCE(case_exception.Exception_Cnt, 0) AS INTEGER) AS SAMPLE_EXCEPTION_CNT,
    CAST(COALESCE(case_exception.Compliance_Cnt, 0) AS INTEGER) AS SAMPLE_COMPLIANCE_CNT,
    CAST(COALESCE(case_exception.Timeliness_Cnt, 0) AS INTEGER) AS SAMPLE_TIMELINESS_CNT,
    CAST(COALESCE(case_exception.Validation_Cnt, 0) AS INTEGER) AS SAMPLE_VALIDATION_CNT,
    CAST(COALESCE(case_exception.Decision_Cnt, 0) AS INTEGER) AS SAMPLE_DECISION_CNT
FROM (
    SELECT
        TRIM(odag1_sample.SMPL_RUN_KEY) AS Sample_Run_Key,
        CAST('AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_sample.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_sample.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_sample.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS VARCHAR(1000)) AS Case_Key,
        CAST('AUTHZN_ID=' || STRTOK(TRIM(CAST(odag1_sample.AUTHZN_ID AS VARCHAR(100))), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(CAST(odag1_sample.AUTHZN_REVSN_NUM AS VARCHAR(100))), '.', 1) AS VARCHAR(250)) AS Record_Key
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1_Sample odag1_sample
    WHERE UPPER(TRIM(odag1_sample.ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(odag1_sample.ETL_IS_DEL_IND)) = 'N'
        AND odag1_sample.SMPL_RUN_ID IN (
            SELECT
                Smpl_Run_ID
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                AND Curr_Ind = 1
                AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        )
    GROUP BY 1, 2, 3
) sample_case
LEFT JOIN (
    SELECT
        exception_row.Exc_Run_Key,
        exception_row.Exc_Record_Key,
        COUNT(*) AS Exception_Cnt,
        SUM(gre_rule.Compliance_Ind) AS Compliance_Cnt,
        SUM(gre_rule.Timeliness_Ind) AS Timeliness_Cnt,
        SUM(gre_rule.Validation_Ind) AS Validation_Cnt,
        SUM(exception_row.Decision_Ind) AS Decision_Cnt
    FROM (
        SELECT
            gre_exception.rule_id,
            TRIM(gre_exception.run_key) AS Exc_Run_Key,
            CAST('AUTHZN_ID=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) AS VARCHAR(250)) AS Exc_Record_Key,
            CASE WHEN UPPER(gre_exception.rule_nm) LIKE '%DECISION%' OR UPPER(gre_exception.rule_nm) LIKE '%DETERMINATION%' OR UPPER(gre_exception.element_name) LIKE '%DECISION%' OR UPPER(gre_exception.element_name) LIKE '%DETERMINATION%' OR UPPER(gre_exception.element_name) LIKE '%DETRMTN%' THEN 1 ELSE 0 END AS Decision_Ind
        FROM HSABC_V.gre_exceptions gre_exception
        WHERE gre_exception.etl_is_curr_ind = 'Y'
            AND UPPER(OTRANSLATE(gre_exception.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
            AND CAST(gre_exception.load_datetime AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            AND TRIM(gre_exception.run_key) IN (
                SELECT
                    TRIM(Run_Key)
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                    AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                    AND Curr_Ind = 1
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) exception_row
    LEFT JOIN (
        SELECT
            rule_id,
            CASE WHEN UPPER(severity) LIKE '%TIMELI%' THEN 1 ELSE 0 END AS Timeliness_Ind,
            CASE WHEN UPPER(severity) LIKE '%VALIDATION%' THEN 1 ELSE 0 END AS Validation_Ind,
            CASE WHEN UPPER(severity) LIKE '%COMPLIANCE%' THEN 1 ELSE 0 END AS Compliance_Ind
        FROM HSABC_V.gre_rules
        QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
    ) gre_rule
        ON gre_rule.rule_id = exception_row.rule_id
    GROUP BY 1, 2
) case_exception
    ON case_exception.Exc_Run_Key = sample_case.Sample_Run_Key
    AND case_exception.Exc_Record_Key = sample_case.Record_Key
