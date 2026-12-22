SELECT
    sample_rows.Smp_SRC_DATA_KEY AS SAMPLE_SRC_DATA_KEY,
    CAST(TRIM(sample_rows.SMPL_RUN_KEY) AS VARCHAR(250)) AS SAMPLE_SMPL_RUN_KEY,
    sample_rows.SMPL_ORDER_NBR AS SAMPLE_SMPL_ORDER_NBR,
    sample_rows.SMPL_STRATUM_PATH AS SAMPLE_SMPL_STRATUM_PATH,
    CAST(sample_rows.Smp_Case_Key AS VARCHAR(1000)) AS SAMPLE_CASE_KEY,
    sample_rows.Smp_Functional_Area AS SAMPLE_FUNCTIONAL_AREA,
    sample_rows.Smp_Area_Group AS SAMPLE_AREA_GROUP,
    sample_rows.Smp_Determination AS SAMPLE_DETERMINATION,
    sample_rows.Smp_Processing AS SAMPLE_PROCESSING,
    sample_rows.Smp_Network AS SAMPLE_NETWORK,
    sample_rows.Smp_OON_Ind AS SAMPLE_OON_IND,
    sample_rows.Smp_CPT_List AS SAMPLE_CPT_LIST,
    sample_rows.Smp_Needs_Clinical_Auditor AS SAMPLE_NEEDS_CLINICAL_AUDITOR,
    sample_rows.Smp_Auditor_Type AS SAMPLE_AUDITOR_TYPE,
    sample_rows.Smp_Case_Cnt AS SAMPLE_CASE_CNT,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(sample_rows.Selection_Stat, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS VARCHAR(100)) AS SAMPLE_CASE_SELECTION_STAT,
    sample_rows.Stat_Rsn_Txt AS SAMPLE_RSN_TXT,
    sample_rows.Smp_Rpt_Start_Dt AS SAMPLE_RPT_START_DT,
    sample_rows.Smp_Rpt_End_Dt AS SAMPLE_RPT_END_DT,
    sample_rows.Smp_Rpt_Run_Ty AS SAMPLE_RPT_RUN_TY,
    sample_rows.Smp_Rpt_Period AS SAMPLE_RPT_PERIOD,
    sample_rows.Smp_Target_Cnt AS SAMPLE_TARGET_CNT,
    sample_rows.Smp_Exception_Cnt AS SAMPLE_EXCEPTION_CNT,
    sample_rows.Smp_Compliance_Cnt AS SAMPLE_COMPLIANCE_CNT,
    sample_rows.Smp_Timeliness_Cnt AS SAMPLE_TIMELINESS_CNT,
    sample_rows.Smp_Validation_Cnt AS SAMPLE_VALIDATION_CNT,
    sample_rows.Smp_Decision_Cnt AS SAMPLE_DECISION_CNT
FROM (
    SELECT
        sample_with_run.BTCH_ID AS Smp_BTCH_ID,
        sample_with_run.SRC_DATA_KEY AS Smp_SRC_DATA_KEY,
        sample_with_run.SMPL_RUN_KEY,
        sample_with_run.SMPL_ORDER_NBR,
        sample_with_run.SMPL_STRATUM_PATH,
        sample_with_run.Case_Key AS Smp_Case_Key,
        sample_with_run.Functional_Area AS Smp_Functional_Area,
        sample_with_run.Area_Group AS Smp_Area_Group,
        sample_with_run.Determination AS Smp_Determination,
        sample_with_run.Processing AS Smp_Processing,
        sample_with_run.Network AS Smp_Network,
        sample_with_run.OON_Ind AS Smp_OON_Ind,
        sample_with_run.CPT_List AS Smp_CPT_List,
        sample_with_run.Needs_Clinical_Auditor AS Smp_Needs_Clinical_Auditor,
        sample_with_run.Auditor_Type AS Smp_Auditor_Type,
        sample_with_run.Case_Cnt AS Smp_Case_Cnt,
        sample_with_run.Selection_Stat,
        sample_with_run.Stat_Rsn_Txt,
        sample_with_run.Rpt_Start_Dt AS Smp_Rpt_Start_Dt,
        sample_with_run.Rpt_End_Dt AS Smp_Rpt_End_Dt,
        sample_with_run.Rpt_Run_Ty AS Smp_Rpt_Run_Ty,
        sample_with_run.Rpt_Period AS Smp_Rpt_Period,
        sample_with_run.Target_Cnt AS Smp_Target_Cnt,
        sample_with_run.Exception_Cnt AS Smp_Exception_Cnt,
        sample_with_run.Compliance_Cnt AS Smp_Compliance_Cnt,
        sample_with_run.Timeliness_Cnt AS Smp_Timeliness_Cnt,
        sample_with_run.Validation_Cnt AS Smp_Validation_Cnt,
        sample_with_run.Decision_Cnt AS Smp_Decision_Cnt
    FROM (
        SELECT
            sample_flags.BTCH_ID,
            sample_flags.AUTHZN_ID,
            sample_flags.SRC_DATA_KEY,
            sample_flags.AUTHZN_REQ_DT,
            sample_flags.DETRMTN_NOTFTN_DT,
            sample_flags.AUTHZN_REQ_DETRMTN_TY,
            sample_flags.AUTHZN_REQ_STD_OR_EXPDT_IND,
            sample_flags.ISS_DESC,
            sample_flags.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            sample_flags.AUTHZN_STAT_RSN,
            sample_flags.SVC_PROV_TY,
            sample_flags.CPT_PROC_CD,
            sample_flags.AUTHZN_REVSN_NUM,
            sample_flags.SMPL_RUN_ID,
            sample_flags.SMPL_RUN_KEY,
            sample_flags.SMPL_ORDER_NBR,
            sample_flags.SMPL_STRATUM_PATH,
            sample_flags.Case_Key,
            sample_flags.Functional_Area,
            sample_flags.Area_Group,
            sample_flags.Determination,
            sample_flags.Processing,
            sample_flags.Network,
            sample_flags.OON_Ind,
            sample_flags.CPT_List,
            sample_flags.Needs_Clinical_Auditor,
            sample_flags.Auditor_Type,
            sample_flags.Request_Dt,
            sample_flags.Determination_Dt,
            sample_flags.Case_Cnt,
            sample_flags.Request_Type,
            sample_flags.Type_Detail,
            COALESCE(sample_selection.Selection_Stat, 'SELECTED') AS Selection_Stat,
            sample_selection.Stat_Rsn_Txt,
            report_period.Rc_Start_Dt AS Rpt_Start_Dt,
            report_period.Rc_End_Dt AS Rpt_End_Dt,
            CAST(COALESCE(report_period.Rc_Run_Ty, REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(sampling_run.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) AS VARCHAR(50)) AS Rpt_Run_Ty,
            CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rpt_Period,
            sampling_run.Target_Cnt,
            CAST(COALESCE(case_exception.Exception_Cnt, 0) AS INTEGER) AS Exception_Cnt,
            CAST(COALESCE(case_exception.Compliance_Cnt, 0) AS INTEGER) AS Compliance_Cnt,
            CAST(COALESCE(case_exception.Timeliness_Cnt, 0) AS INTEGER) AS Timeliness_Cnt,
            CAST(COALESCE(case_exception.Validation_Cnt, 0) AS INTEGER) AS Validation_Cnt,
            CAST(COALESCE(case_exception.Decision_Cnt, 0) AS INTEGER) AS Decision_Cnt
        FROM (
            SELECT
                sample_case.*,
                CASE sample_case.Functional_Area
                    WHEN 'DME' THEN 'OP PAC'
                    WHEN 'HHC' THEN 'OP PAC'
                    WHEN 'OP Medical' THEN 'Medical'
                    WHEN 'IP Medical' THEN 'Medical'
                    ELSE sample_case.Functional_Area
                END AS Area_Group,
                CASE
                    WHEN sample_case.Functional_Area = 'IP PAC' THEN CASE WHEN UPPER(REGEXP_REPLACE(sample_case.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'REHAB' THEN 'IPRF' WHEN UPPER(REGEXP_REPLACE(sample_case.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'LTAC' THEN 'LTAC' ELSE 'SNF' END
                END AS IP_PAC_Type,
                CASE
                    WHEN sample_case.Determination = 'Denied' AND UPPER(TRIM(sample_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND)) = 'Y' THEN 1
                    ELSE 0
                END AS Med_Necessity_Denial_Ind,
                CASE WHEN sample_case.Determination = 'Denied' THEN 'Yes' ELSE 'No' END AS Needs_Clinical_Auditor,
                CASE WHEN sample_case.Determination = 'Denied' THEN 'Clinical' ELSE 'Administrative' END AS Auditor_Type,
                sample_case.Determination_Dt - sample_case.Request_Dt AS Decision_Days,
                1 AS Case_Cnt
            FROM (
                SELECT
                    sample_request_type.*,
                    'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(sample_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(sample_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(sample_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(sample_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(sample_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(sample_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(sample_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(sample_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
                        ELSE 'OTHER'
                    END AS Functional_Area,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
                        WHEN COALESCE(TRIM(sample_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
                        ELSE 'Other'
                    END AS Determination,
                    CASE UPPER(TRIM(sample_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
                        WHEN 'E' THEN 'Expedited'
                        WHEN 'S' THEN 'Standard'
                        ELSE 'Unknown'
                    END AS Processing,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
                        ELSE 'Unknown'
                    END AS Network,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(sample_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 1
                        ELSE 0
                    END AS OON_Ind,
                    NULLIF(OREPLACE(COALESCE(sample_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
                    TRIM(STRTOK(NULLIF(OREPLACE(COALESCE(sample_request_type.CPT_PROC_CD, ''), ' ', ''), ''), ',', 1)) AS CPT_First,
                    CASE
                        WHEN COALESCE(TRIM(sample_request_type.CPT_PROC_CD), '') = '' THEN 0
                        ELSE CHARACTER_LENGTH(OREPLACE(sample_request_type.CPT_PROC_CD, ' ', '')) - CHARACTER_LENGTH(OREPLACE(OREPLACE(sample_request_type.CPT_PROC_CD, ' ', ''), ',', '')) + 1
                    END AS CPT_Cnt,
                    CASE WHEN sample_request_type.AUTHZN_REVSN_NUM = 1 THEN 1 ELSE 0 END AS Initial_Auth_Ind,
                    CASE
                        WHEN NOT (COALESCE(sample_request_type.AUTHZN_REVSN_NUM, 0) = 1) THEN 'REVISION'
                    END AS Expected_Exclusion,
                    TRYCAST(OREPLACE(TRIM(sample_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
                    TRYCAST(OREPLACE(TRIM(sample_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
                FROM (
                    SELECT
                        odag1_sample.BTCH_ID,
                        odag1_sample.AUTHZN_ID,
                        odag1_sample.SRC_DATA_KEY,
                        odag1_sample.AUTHZN_REQ_DT,
                        odag1_sample.DETRMTN_NOTFTN_DT,
                        odag1_sample.AUTHZN_REQ_DETRMTN_TY,
                        odag1_sample.AUTHZN_REQ_STD_OR_EXPDT_IND,
                        odag1_sample.ISS_DESC,
                        odag1_sample.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
                        odag1_sample.AUTHZN_STAT_RSN,
                        odag1_sample.SVC_PROV_TY,
                        odag1_sample.CPT_PROC_CD,
                        odag1_sample.AUTHZN_REVSN_NUM,
                        odag1_sample.SMPL_RUN_ID,
                        odag1_sample.SMPL_RUN_KEY,
                        odag1_sample.SMPL_ORDER_NBR,
                        odag1_sample.SMPL_STRATUM_PATH,
                        TRIM(STRTOK(NULLIF(TRIM(odag1_sample.ISS_DESC), ''), ',', 1)) AS Request_Type,
                        TRIM(STRTOK(NULLIF(TRIM(odag1_sample.ISS_DESC), ''), ',', 2)) AS Type_Detail
                    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1_Sample odag1_sample
                    WHERE UPPER(TRIM(odag1_sample.ETL_IS_CURR_IND)) = 'Y'
                        AND UPPER(TRIM(odag1_sample.ETL_IS_DEL_IND)) = 'N'
                ) sample_request_type
            ) sample_case
        ) sample_flags
        JOIN HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
            ON sampling_run.Smpl_Run_ID = sample_flags.SMPL_RUN_ID
            AND sampling_run.Curr_Ind = 1
        LEFT JOIN HSLABBOSS.GOVT_RGLTRY_SampleSelection sample_selection
            ON sample_selection.Smpl_Run_ID = sample_flags.SMPL_RUN_ID
            AND sample_selection.Case_Key = sample_flags.Case_Key
        LEFT JOIN (
            SELECT
                TRIM(Btch_ID) AS Rc_Btch_ID,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1, 2
        ) report_period
            ON report_period.Rc_Btch_ID = TRIM(sample_flags.BTCH_ID)
            AND report_period.Rc_Run_Ty = REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(sampling_run.Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
        LEFT JOIN (
            SELECT
                exception_row.Exc_Run_Key,
                exception_row.Exc_Record_Key,
                COUNT(*) AS Exception_Cnt,
                SUM(CASE WHEN INDEX(exception_row.Exc_Severity, 'COMPLIANCE') BETWEEN 1 AND 9999 THEN 1 ELSE 0 END) AS Compliance_Cnt,
                SUM(CASE WHEN INDEX(exception_row.Exc_Severity, 'TIMELI') BETWEEN 1 AND 9999 THEN 1 ELSE 0 END) AS Timeliness_Cnt,
                SUM(CASE WHEN INDEX(exception_row.Exc_Severity, 'VALIDATION') BETWEEN 1 AND 9999 THEN 1 ELSE 0 END) AS Validation_Cnt,
                SUM(CASE WHEN INDEX(exception_row.Exc_Rule_Nm, 'DECISION') BETWEEN 1 AND 9999 OR INDEX(exception_row.Exc_Rule_Nm, 'DETERMINATION') BETWEEN 1 AND 9999 OR INDEX(exception_row.Exc_Element, 'DECISION') BETWEEN 1 AND 9999 OR INDEX(exception_row.Exc_Element, 'DETERMINATION') BETWEEN 1 AND 9999 OR INDEX(exception_row.Exc_Element, 'DETRMTN') BETWEEN 1 AND 9999 THEN 1 ELSE 0 END) AS Decision_Cnt
            FROM (
                SELECT
                    TRIM(gre_exception.run_key) AS Exc_Run_Key,
                    CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(SUBSTR(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), INDEX(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=') + 1)), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS Exc_Record_Key,
                    UPPER(gre_rule.severity) AS Exc_Severity,
                    UPPER(gre_exception.rule_nm) AS Exc_Rule_Nm,
                    UPPER(gre_exception.element_name) AS Exc_Element
                FROM HSABC_V.gre_exceptions gre_exception
                LEFT JOIN (
                    SELECT
                        rule_id,
                        severity
                    FROM HSABC_V.gre_rules
                    QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
                ) gre_rule
                    ON gre_rule.rule_id = gre_exception.rule_id
                WHERE gre_exception.etl_is_curr_ind = 'Y'
                    AND UPPER(REGEXP_REPLACE(gre_exception.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                    AND TRIM(gre_exception.run_key) IN (SELECT TRIM(Run_Key) FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun WHERE Curr_Ind = 1)
            ) exception_row
            GROUP BY 1, 2
        ) case_exception
            ON case_exception.Exc_Run_Key = TRIM(sample_flags.SMPL_RUN_KEY)
            AND case_exception.Exc_Record_Key = 'AUTHZN_ID=' || REGEXP_REPLACE(TRIM(CAST(sample_flags.AUTHZN_ID AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(CAST(sample_flags.AUTHZN_REVSN_NUM AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c')
        WHERE COALESCE(report_period.Rc_End_Dt, CAST(sampling_run.Start_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) sample_with_run
) sample_rows
