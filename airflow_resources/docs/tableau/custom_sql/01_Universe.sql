SELECT
    CAST(TRIM(universe.BTCH_ID) AS VARCHAR(250)) AS UNIVERSE_SAMPLE_BTCH_ID,
    universe.AUTHZN_ID AS UNIVERSE_SAMPLE_AUTHZN_ID,
    universe.SRC_DATA_KEY AS UNIVERSE_SAMPLE_SRC_DATA_KEY,
    universe.AUTHZN_REVSN_NUM AS UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM,
    CAST(universe.Case_Key AS VARCHAR(1000)) AS UNIVERSE_SAMPLE_CASE_KEY,
    universe.Functional_Area AS UNIVERSE_SAMPLE_FUNCTIONAL_AREA,
    universe.Area_Group AS UNIVERSE_SAMPLE_AREA_GROUP,
    universe.Determination AS UNIVERSE_SAMPLE_DETERMINATION,
    universe.Processing AS UNIVERSE_SAMPLE_PROCESSING,
    UPPER(TRIM(universe.TIMEFRAME_EXT_IND)) AS UNIVERSE_SAMPLE_TIMEFRAME_EXT_IND,
    universe.CPT_First AS UNIVERSE_SAMPLE_CPT_FIRST,
    universe.Decision_Days AS UNIVERSE_SAMPLE_DECISION_DAYS,
    universe.Case_Cnt AS UNIVERSE_SAMPLE_CASE_CNT,
    universe.Run_Ty AS UNIVERSE_SAMPLE_RUN_TY,
    report_period.Rc_Start_Dt AS UNIVERSE_SAMPLE_RPT_START_DT,
    report_period.Rc_End_Dt AS UNIVERSE_SAMPLE_RPT_END_DT,
    CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS UNIVERSE_SAMPLE_RPT_PERIOD
FROM (
    SELECT
        universe_flags.*
    FROM (
        SELECT
            universe_case.*,
            CASE universe_case.Functional_Area
                WHEN 'DME' THEN 'OP PAC'
                WHEN 'HHC' THEN 'OP PAC'
                WHEN 'OP Medical' THEN 'Medical'
                WHEN 'IP Medical' THEN 'Medical'
                ELSE universe_case.Functional_Area
            END AS Area_Group,
            CASE
                WHEN universe_case.Functional_Area = 'IP PAC' THEN CASE WHEN UPPER(REGEXP_REPLACE(universe_case.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'REHAB' THEN 'IPRF' WHEN UPPER(REGEXP_REPLACE(universe_case.Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'LTAC' THEN 'LTAC' ELSE 'SNF' END
            END AS IP_PAC_Type,
            CASE
                WHEN universe_case.Determination = 'Denied' AND UPPER(TRIM(universe_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND)) = 'Y' THEN 1
                ELSE 0
            END AS Med_Necessity_Denial_Ind,
            CASE WHEN universe_case.Determination = 'Denied' THEN 'Yes' ELSE 'No' END AS Needs_Clinical_Auditor,
            CASE WHEN universe_case.Determination = 'Denied' THEN 'Clinical' ELSE 'Administrative' END AS Auditor_Type,
            universe_case.Determination_Dt - universe_case.Request_Dt AS Decision_Days,
            1 AS Case_Cnt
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
                CASE
                    WHEN UPPER(REGEXP_REPLACE(odag1_request_type.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 1
                    ELSE 0
                END AS OON_Ind,
                NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), '') AS CPT_List,
                TRIM(STRTOK(NULLIF(OREPLACE(COALESCE(odag1_request_type.CPT_PROC_CD, ''), ' ', ''), ''), ',', 1)) AS CPT_First,
                CASE
                    WHEN COALESCE(TRIM(odag1_request_type.CPT_PROC_CD), '') = '' THEN 0
                    ELSE CHARACTER_LENGTH(OREPLACE(odag1_request_type.CPT_PROC_CD, ' ', '')) - CHARACTER_LENGTH(OREPLACE(OREPLACE(odag1_request_type.CPT_PROC_CD, ' ', ''), ',', '')) + 1
                END AS CPT_Cnt,
                CASE WHEN odag1_request_type.AUTHZN_REVSN_NUM = 1 THEN 1 ELSE 0 END AS Initial_Auth_Ind,
                CASE WHEN NOT (COALESCE(odag1_request_type.AUTHZN_REVSN_NUM, 0) = 1) THEN 'REVISION' END AS Expected_Exclusion,
                TRYCAST(OREPLACE(TRIM(odag1_request_type.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
                TRYCAST(OREPLACE(TRIM(odag1_request_type.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
            FROM (
                SELECT
                    odag1.BTCH_ID,
                    CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Run_Ty,
                    odag1.AUTHZN_ID,
                    odag1.SRC_DATA_KEY,
                    odag1.AUTHZN_REQ_DT,
                    odag1.DETRMTN_NOTFTN_DT,
                    odag1.AUTHZN_REQ_DETRMTN_TY,
                    odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
                    odag1.TIMEFRAME_EXT_IND,
                    odag1.ISS_DESC,
                    odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
                    odag1.AUTHZN_STAT_RSN,
                    odag1.SVC_PROV_TY,
                    odag1.CPT_PROC_CD,
                    odag1.AUTHZN_REVSN_NUM,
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
    ) universe_flags
) universe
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
    ON report_period.Rc_Btch_ID = TRIM(universe.BTCH_ID)
    AND report_period.Rc_Run_Ty = universe.Run_Ty
