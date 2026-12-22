SELECT
    CAST(TRIM(odag1_case.BTCH_ID) AS VARCHAR(250)) AS UNIVERSE_SAMPLE_BTCH_ID,
    odag1_case.AUTHZN_ID AS UNIVERSE_SAMPLE_AUTHZN_ID,
    odag1_case.SRC_DATA_KEY AS UNIVERSE_SAMPLE_SRC_DATA_KEY,
    odag1_case.AUTHZN_REVSN_NUM AS UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM,
    CAST('AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_case.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_case.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_case.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS VARCHAR(1000)) AS UNIVERSE_SAMPLE_CASE_KEY,
    CASE
        WHEN odag1_case.Status_Txt = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
        WHEN odag1_case.Request_Txt = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
        WHEN odag1_case.Request_Txt LIKE 'BEHAVIORALHEALTH%' THEN 'BH'
        WHEN odag1_case.Request_Txt = 'OUTPATIENT' THEN CASE
            WHEN odag1_case.Detail_Txt = 'BEHAVIORALHEALTH' THEN 'BH'
            WHEN odag1_case.Detail_Txt LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN odag1_case.Detail_Txt = 'HOMEHEALTHSERVICES' THEN 'HHC'
            ELSE 'OP Medical'
        END
        WHEN odag1_case.Request_Txt = 'INPATIENT' THEN CASE
            WHEN odag1_case.Detail_Txt IN ('REHAB', 'LTAC') OR odag1_case.Detail_Txt LIKE 'SNF%' THEN 'IP PAC'
            ELSE 'IP Medical'
        END
        ELSE 'OTHER'
    END AS UNIVERSE_SAMPLE_FUNCTIONAL_AREA,
    CASE odag1_case.Decision_Txt
        WHEN 'APPROVED' THEN 'Approved'
        WHEN 'DENIED' THEN 'Denied'
        WHEN 'DISMISSED' THEN 'Dismissed'
        WHEN '' THEN 'Missing'
        ELSE 'Other'
    END AS UNIVERSE_SAMPLE_DETERMINATION,
    CASE UPPER(TRIM(odag1_case.AUTHZN_REQ_STD_OR_EXPDT_IND)) WHEN 'E' THEN 'Expedited' WHEN 'S' THEN 'Standard' ELSE 'Unknown' END AS UNIVERSE_SAMPLE_PROCESSING,
    CAST(STRTOK(OREPLACE(odag1_case.CPT_PROC_CD, ' ', ''), ',', 1) AS VARCHAR(100)) AS UNIVERSE_SAMPLE_CPT_FIRST,
    1 AS UNIVERSE_SAMPLE_CASE_CNT,
    odag1_case.Run_Ty AS UNIVERSE_SAMPLE_RUN_TY,
    report_period.Rc_Start_Dt AS UNIVERSE_SAMPLE_RPT_START_DT,
    report_period.Rc_End_Dt AS UNIVERSE_SAMPLE_RPT_END_DT
FROM (
    SELECT
        odag1.BTCH_ID,
        odag1.AUTHZN_ID,
        odag1.SRC_DATA_KEY,
        odag1.AUTHZN_REVSN_NUM,
        odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
        odag1.CPT_PROC_CD,
        CAST(CASE UPPER(OTRANSLATE(odag1.RUN_TY, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(odag1.RUN_TY, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Run_Ty,
        CAST(COALESCE(UPPER(OTRANSLATE(odag1.AUTHZN_REQ_DETRMTN_TY, ' -_/&.,()', '')), '') AS VARCHAR(100)) AS Decision_Txt,
        CAST(UPPER(OTRANSLATE(odag1.AUTHZN_STAT_RSN, ' -_/&.,()', '')) AS VARCHAR(200)) AS Status_Txt,
        CAST(UPPER(OTRANSLATE(STRTOK(odag1.ISS_DESC, ',', 1), ' -_/&.,()', '')) AS VARCHAR(200)) AS Request_Txt,
        CAST(UPPER(OTRANSLATE(STRTOK(odag1.ISS_DESC, ',', 2), ' -_/&.,()', '')) AS VARCHAR(200)) AS Detail_Txt
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1
    WHERE UPPER(TRIM(odag1.ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(odag1.ETL_IS_DEL_IND)) = 'N'
        AND (TRIM(odag1.BTCH_ID), CAST(CASE UPPER(OTRANSLATE(odag1.RUN_TY, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(odag1.RUN_TY, ' -_/&.,()', '')) END AS VARCHAR(50))) IN (
            SELECT
                TRIM(Run_Key),
                CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50))
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        )
) odag1_case
LEFT JOIN (
    SELECT
        TRIM(Btch_ID) AS Rc_Btch_ID,
        CAST(CASE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS Rc_Run_Ty,
        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
        AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
    GROUP BY 1, 2
) report_period
    ON report_period.Rc_Btch_ID = TRIM(odag1_case.BTCH_ID)
    AND report_period.Rc_Run_Ty = odag1_case.Run_Ty
