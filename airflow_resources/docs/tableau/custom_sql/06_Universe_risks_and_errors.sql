SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS UNIVERSE_SAMPLE_ISSUE_BTCH_ID,
    universe_case.AUTHZN_ID AS UNIVERSE_SAMPLE_ISSUE_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS UNIVERSE_SAMPLE_ISSUE_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS UNIVERSE_SAMPLE_ISSUE_CASE_KEY,
    universe_case.Functional_Area AS UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA,
    universe_case.Determination AS UNIVERSE_SAMPLE_ISSUE_DETERMINATION,
    CAST('Determination missing or not a known value' AS VARCHAR(200)) AS UNIVERSE_SAMPLE_ISSUE_TXT,
    CAST('Error' AS VARCHAR(20)) AS UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT,
    CAST('AUTHZN_REQ_DETRMTN_TY' AS VARCHAR(60)) AS UNIVERSE_SAMPLE_ISSUE_COLUMN_NM,
    CAST(universe_case.AUTHZN_REQ_DETRMTN_TY AS VARCHAR(500)) AS UNIVERSE_SAMPLE_ISSUE_VALUE_TXT,
    CAST(1 AS INTEGER) AS UNIVERSE_SAMPLE_ISSUE_CNT
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Determination IN ('Missing', 'Other')
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Issue description maps to no functional area' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Warning' AS VARCHAR(20)) AS Severity_Txt,
    CAST('ISS_DESC' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.ISS_DESC AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Functional_Area = 'OTHER'
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('No procedure code' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Error' AS VARCHAR(20)) AS Severity_Txt,
    CAST('CPT_PROC_CD' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.CPT_PROC_CD AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.CPT_List IS NULL
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Servicing provider type is not PAR or Non par' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Warning' AS VARCHAR(20)) AS Severity_Txt,
    CAST('SVC_PROV_TY' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.SVC_PROV_TY AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Network = 'Unknown'
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Standard / expedited indicator is not S or E' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Error' AS VARCHAR(20)) AS Severity_Txt,
    CAST('AUTHZN_REQ_STD_OR_EXPDT_IND' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.AUTHZN_REQ_STD_OR_EXPDT_IND AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Processing = 'Unknown'
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Request date missing or not a date' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Error' AS VARCHAR(20)) AS Severity_Txt,
    CAST('AUTHZN_REQ_DT' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.AUTHZN_REQ_DT AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Request_Dt IS NULL
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Determination date missing or not a date' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Error' AS VARCHAR(20)) AS Severity_Txt,
    CAST('DETRMTN_NOTFTN_DT' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.DETRMTN_NOTFTN_DT AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Determination_Dt IS NULL
    AND NOT (universe_case.Determination = 'Missing')
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Determination date before the request date' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Error' AS VARCHAR(20)) AS Severity_Txt,
    CAST('DETRMTN_NOTFTN_DT' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.DETRMTN_NOTFTN_DT AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE SIGN(universe_case.Determination_Dt - universe_case.Request_Dt) = -1
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Denial without the medical necessity indicator' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Warning' AS VARCHAR(20)) AS Severity_Txt,
    CAST('REQ_DENY_FOR_LACK_OF_MED_NECTY_IND' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Determination = 'Denied'
    AND COALESCE(TRIM(universe_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND), '') = ''
UNION ALL
SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS DQ_BTCH_ID,
    universe_case.AUTHZN_ID AS DQ_AUTHZN_ID,
    universe_case.SRC_DATA_KEY AS DQ_SRC_DATA_KEY,
    CAST(universe_case.Case_Key AS VARCHAR(1000)) AS DQ_Case_Key,
    universe_case.Functional_Area AS DQ_Functional_Area,
    universe_case.Determination AS DQ_Determination,
    CAST('Denial without a member written notification date' AS VARCHAR(200)) AS Issue_Txt,
    CAST('Warning' AS VARCHAR(20)) AS Severity_Txt,
    CAST('MBR_WRTN_NOTFTN_DT' AS VARCHAR(60)) AS Column_Nm,
    CAST(universe_case.MBR_WRTN_NOTFTN_DT AS VARCHAR(500)) AS Value_Txt,
    CAST(1 AS INTEGER) AS Issue_Cnt
FROM (
    SELECT
        odag1_request_type.*,
        'AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_request_type.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_request_type.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS Case_Key,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1_request_type.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
            ELSE 'OTHER'
        END AS Functional_Area,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
            WHEN COALESCE(TRIM(odag1_request_type.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        CASE UPPER(TRIM(odag1_request_type.AUTHZN_REQ_STD_OR_EXPDT_IND))
            WHEN 'E' THEN 'Expedited'
            WHEN 'S' THEN 'Standard'
            ELSE 'Unknown'
        END AS Processing,
        CASE
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
            WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
            ELSE 'Unknown'
        END AS Network,
        NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            odag1.AUTHZN_REVSN_NUM,
            odag1.AUTHZN_STAT_RSN,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 1)) AS Request_Type,
            TRIM(STRTOK(NULLIF(TRIM(odag1.ISS_DESC), ''), ',', 2)) AS Type_Detail
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
        WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
            AND (TRIM(odag1.BTCH_ID), REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) IN (
                SELECT
                    TRIM(Run_Key),
                    REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
                FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
                WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                    AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
    ) odag1_request_type
) universe_case
WHERE universe_case.Determination = 'Denied'
    AND COALESCE(TRIM(universe_case.MBR_WRTN_NOTFTN_DT), '') = ''
