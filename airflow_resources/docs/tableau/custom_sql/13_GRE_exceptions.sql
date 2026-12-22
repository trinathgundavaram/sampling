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
    COALESCE(report_period.Rc_Run_Ty, 'No run type') AS GRE_EXCEPTION_RPT_RUN_TY,
    report_period.Rc_Start_Dt AS GRE_EXCEPTION_RPT_START_DT,
    report_period.Rc_End_Dt AS GRE_EXCEPTION_RPT_END_DT,
    CAST(batch_total.Batch_Records AS INTEGER) AS GRE_EXCEPTION_BATCH_RECORDS,
    CAST(CASE WHEN report_period.Rc_Run_Ty IS NULL THEN 5 ELSE CASE report_period.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END END * 100000 + report_period.Rc_Report_Nbr AS INTEGER) AS GRE_EXCEPTION_REPORT_RANK,
    CASE WHEN report_period.Rc_Load_Nbr = 1 THEN 1 ELSE 0 END AS GRE_EXCEPTION_NEWEST_LOAD_IND,
    CAST(report_period.Rc_Period_Batches AS INTEGER) AS GRE_EXCEPTION_PERIOD_BATCHES,
    CAST(report_period.Rc_Days_Back AS INTEGER) AS GRE_EXCEPTION_DAYS_BACK,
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
JOIN (
    SELECT
        batch_dates.*,
        ROW_NUMBER() OVER (PARTITION BY batch_dates.Rc_Run_Ty ORDER BY CASE WHEN batch_dates.Rc_End_Dt IS NULL THEN 1 ELSE 0 END, batch_dates.Rc_End_Dt DESC, batch_dates.Load_Dtts DESC, batch_dates.Rc_Btch_ID DESC) AS Rc_Report_Nbr,
        ROW_NUMBER() OVER (PARTITION BY batch_dates.Rc_Run_Ty, batch_dates.Rc_Start_Dt, batch_dates.Rc_End_Dt ORDER BY batch_dates.Load_Dtts DESC, batch_dates.Rc_Btch_ID DESC) AS Rc_Load_Nbr,
        COUNT(*) OVER (PARTITION BY batch_dates.Rc_Run_Ty, batch_dates.Rc_Start_Dt, batch_dates.Rc_End_Dt) AS Rc_Period_Batches,
        MAX(batch_dates.Rc_End_Dt) OVER (PARTITION BY batch_dates.Rc_Run_Ty) - batch_dates.Rc_End_Dt AS Rc_Days_Back
    FROM (
        SELECT
            batch_list.Rc_Btch_ID,
            batch_list.Load_Dtts,
            request_period.Rc_Run_Ty,
            request_period.Rc_Start_Dt,
            request_period.Rc_End_Dt
        FROM (
            SELECT
                TRIM(gre_batch.run_key) AS Rc_Btch_ID,
                MAX(gre_batch.load_datetime) AS Load_Dtts
            FROM HSABC_V.gre_exceptions gre_batch
            WHERE gre_batch.etl_is_curr_ind = 'Y'
                AND UPPER(OTRANSLATE(gre_batch.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                AND CAST(gre_batch.load_datetime AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            GROUP BY 1
        ) batch_list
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
        ) request_period
            ON request_period.Rc_Btch_ID = batch_list.Rc_Btch_ID
        WHERE COALESCE(request_period.Rc_End_Dt, CAST(batch_list.Load_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) batch_dates
) report_period
    ON report_period.Rc_Btch_ID = exception_row.Run_Key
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
        TRIM(odag1.BTCH_ID) AS Batch_Run_Key,
        COUNT(DISTINCT TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))) || '|' || TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100)))) AS Batch_Records
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
    WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
        AND CAST(odag1.ETL_LOAD_DT_TM AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    GROUP BY 1
) batch_total
    ON batch_total.Batch_Run_Key = exception_row.Run_Key
