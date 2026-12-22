SELECT
    CAST(TRIM(universe_case.BTCH_ID) AS VARCHAR(50)) AS UNIVERSE_SAMPLE_ISSUE_BTCH_ID,
    universe_case.AUTHZN_ID AS UNIVERSE_SAMPLE_ISSUE_AUTHZN_ID,
    universe_case.Case_Key AS UNIVERSE_SAMPLE_ISSUE_CASE_KEY,
    universe_case.Functional_Area AS UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA,
    universe_case.Determination AS UNIVERSE_SAMPLE_ISSUE_DETERMINATION,
    CAST(CASE check_list.Check_Nbr
        WHEN 1 THEN 'Determination missing or not a known value'
        WHEN 2 THEN 'Issue description maps to no functional area'
        WHEN 3 THEN 'No procedure code'
        WHEN 4 THEN 'Servicing provider type is not PAR or Non par'
        WHEN 5 THEN 'Standard / expedited indicator is not S or E'
        WHEN 6 THEN 'Request date missing or not a date'
        WHEN 7 THEN 'Determination date missing or not a date'
        WHEN 8 THEN 'Determination date before the request date'
        WHEN 9 THEN 'Denial without the medical necessity indicator'
        WHEN 10 THEN 'Denial without a member written notification date'
    END AS VARCHAR(200)) AS UNIVERSE_SAMPLE_ISSUE_TXT,
    CAST(CASE WHEN check_list.Check_Nbr IN (2, 4, 9, 10) THEN 'Warning' ELSE 'Error' END AS VARCHAR(20)) AS UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT,
    CAST(CASE check_list.Check_Nbr
        WHEN 1 THEN 'AUTHZN_REQ_DETRMTN_TY'
        WHEN 2 THEN 'ISS_DESC'
        WHEN 3 THEN 'CPT_PROC_CD'
        WHEN 4 THEN 'SVC_PROV_TY'
        WHEN 5 THEN 'AUTHZN_REQ_STD_OR_EXPDT_IND'
        WHEN 6 THEN 'AUTHZN_REQ_DT'
        WHEN 7 THEN 'DETRMTN_NOTFTN_DT'
        WHEN 8 THEN 'DETRMTN_NOTFTN_DT'
        WHEN 9 THEN 'REQ_DENY_FOR_LACK_OF_MED_NECTY_IND'
        WHEN 10 THEN 'MBR_WRTN_NOTFTN_DT'
    END AS VARCHAR(60)) AS UNIVERSE_SAMPLE_ISSUE_COLUMN_NM,
    CAST(CASE check_list.Check_Nbr
        WHEN 1 THEN CAST(universe_case.AUTHZN_REQ_DETRMTN_TY AS VARCHAR(500))
        WHEN 2 THEN CAST(universe_case.ISS_DESC AS VARCHAR(500))
        WHEN 3 THEN CAST(universe_case.CPT_PROC_CD AS VARCHAR(500))
        WHEN 4 THEN CAST(universe_case.SVC_PROV_TY AS VARCHAR(500))
        WHEN 5 THEN CAST(universe_case.AUTHZN_REQ_STD_OR_EXPDT_IND AS VARCHAR(500))
        WHEN 6 THEN CAST(universe_case.AUTHZN_REQ_DT AS VARCHAR(500))
        WHEN 7 THEN CAST(universe_case.DETRMTN_NOTFTN_DT AS VARCHAR(500))
        WHEN 8 THEN CAST(universe_case.DETRMTN_NOTFTN_DT AS VARCHAR(500))
        WHEN 9 THEN CAST(universe_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND AS VARCHAR(500))
        WHEN 10 THEN CAST(universe_case.MBR_WRTN_NOTFTN_DT AS VARCHAR(500))
    END AS VARCHAR(500)) AS UNIVERSE_SAMPLE_ISSUE_VALUE_TXT,
    CAST(1 AS INTEGER) AS UNIVERSE_SAMPLE_ISSUE_CNT
FROM (
    SELECT
        odag1_case.*,
        CAST('AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_case.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_case.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_case.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS VARCHAR(1000)) AS Case_Key,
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
        END AS Functional_Area,
        CASE odag1_case.Decision_Txt
            WHEN 'APPROVED' THEN 'Approved'
            WHEN 'DENIED' THEN 'Denied'
            WHEN 'DISMISSED' THEN 'Dismissed'
            WHEN '' THEN 'Missing'
            ELSE 'Other'
        END AS Determination,
        TRYCAST(OREPLACE(TRIM(odag1_case.AUTHZN_REQ_DT), '/', '-') AS DATE) AS Request_Dt,
        TRYCAST(OREPLACE(TRIM(odag1_case.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS Determination_Dt
    FROM (
        SELECT
            odag1.BTCH_ID,
            odag1.AUTHZN_ID,
            odag1.SRC_DATA_KEY,
            odag1.AUTHZN_REVSN_NUM,
            odag1.ISS_DESC,
            odag1.AUTHZN_REQ_DETRMTN_TY,
            odag1.AUTHZN_REQ_STD_OR_EXPDT_IND,
            odag1.SVC_PROV_TY,
            odag1.CPT_PROC_CD,
            odag1.AUTHZN_REQ_DT,
            odag1.DETRMTN_NOTFTN_DT,
            odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
            odag1.MBR_WRTN_NOTFTN_DT,
            CAST(COALESCE(UPPER(OTRANSLATE(odag1.AUTHZN_REQ_DETRMTN_TY, ' -_/&.,()', '')), '') AS VARCHAR(100)) AS Decision_Txt,
            CAST(UPPER(OTRANSLATE(odag1.AUTHZN_STAT_RSN, ' -_/&.,()', '')) AS VARCHAR(200)) AS Status_Txt,
            CAST(UPPER(OTRANSLATE(STRTOK(odag1.ISS_DESC, ',', 1), ' -_/&.,()', '')) AS VARCHAR(200)) AS Request_Txt,
            CAST(UPPER(OTRANSLATE(STRTOK(odag1.ISS_DESC, ',', 2), ' -_/&.,()', '')) AS VARCHAR(200)) AS Detail_Txt,
            CAST(UPPER(OTRANSLATE(odag1.SVC_PROV_TY, ' -_/&.,()', '')) AS VARCHAR(100)) AS Provider_Txt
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
) universe_case
CROSS JOIN (
    SELECT
        day_of_month AS Check_Nbr
    FROM SYS_CALENDAR.CALENDAR
    WHERE calendar_date BETWEEN DATE '2025-01-01' AND DATE '2025-01-10'
) check_list
WHERE (check_list.Check_Nbr = 1 AND universe_case.Determination IN ('Missing', 'Other'))
    OR (check_list.Check_Nbr = 2 AND universe_case.Functional_Area = 'OTHER')
    OR (check_list.Check_Nbr = 3 AND COALESCE(TRIM(universe_case.CPT_PROC_CD), '') = '')
    OR (check_list.Check_Nbr = 4 AND COALESCE(universe_case.Provider_Txt, '') NOT IN ('PAR', 'NONPAR'))
    OR (check_list.Check_Nbr = 5 AND COALESCE(UPPER(TRIM(universe_case.AUTHZN_REQ_STD_OR_EXPDT_IND)), '') NOT IN ('S', 'E'))
    OR (check_list.Check_Nbr = 6 AND universe_case.Request_Dt IS NULL)
    OR (check_list.Check_Nbr = 7 AND universe_case.Determination_Dt IS NULL AND NOT (universe_case.Determination = 'Missing'))
    OR (check_list.Check_Nbr = 8 AND SIGN(universe_case.Determination_Dt - universe_case.Request_Dt) = -1)
    OR (check_list.Check_Nbr = 9 AND universe_case.Determination = 'Denied' AND COALESCE(TRIM(universe_case.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND), '') = '')
    OR (check_list.Check_Nbr = 10 AND universe_case.Determination = 'Denied' AND COALESCE(TRIM(universe_case.MBR_WRTN_NOTFTN_DT), '') = '')
