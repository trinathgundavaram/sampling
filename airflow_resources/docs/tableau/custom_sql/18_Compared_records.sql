SELECT
    compared.Pair_Nm AS RUN_TYPE_COMPARE_PAIR,
    CAST(compared.Later_Btch_ID AS VARCHAR(250)) AS RUN_TYPE_COMPARE_LATER_BTCH_ID,
    compared.Period_Start_Dt AS RUN_TYPE_COMPARE_START_DT,
    compared.Period_End_Dt AS RUN_TYPE_COMPARE_END_DT,
    compared.Record_Key AS RUN_TYPE_COMPARE_RECORD_KEY,
    CAST(STRTOK(STRTOK(compared.Record_Key, '|', 1), '=', 2) AS VARCHAR(100)) AS RUN_TYPE_COMPARE_AUTHZN_ID,
    CAST(STRTOK(STRTOK(compared.Record_Key, '|', 2), '=', 2) AS VARCHAR(40)) AS RUN_TYPE_COMPARE_REVSN_NUM,
    COALESCE(compared.Service_Area, 'Unknown') AS RUN_TYPE_COMPARE_SERVICE_AREA,
    CAST(COALESCE(STRTOK(compared.Earlier_Txt, '|', 2), 'Not in report') AS VARCHAR(30)) AS RUN_TYPE_COMPARE_EARLIER_DETERMINATION,
    COALESCE(compared.Later_Txt, 'Not in report') AS RUN_TYPE_COMPARE_LATER_DETERMINATION,
    CASE WHEN compared.Compared_Ind = 1 AND compared.Earlier_Txt IS NOT NULL THEN 1 ELSE 0 END AS RUN_TYPE_COMPARE_EARLIER_RECORD_CNT,
    CASE WHEN compared.Later_Txt IS NOT NULL THEN 1 ELSE 0 END AS RUN_TYPE_COMPARE_LATER_RECORD_CNT
FROM (
    SELECT
        report_pair.Pair_Nm,
        report_pair.Later_Btch_ID,
        report_pair.Period_Start_Dt,
        report_pair.Period_End_Dt,
        seen.Record_Key,
        MAX(seen.Service_Area) AS Service_Area,
        MAX(CASE WHEN report_pair.Side_Nbr = 1 THEN CAST(CAST(report_pair.Seen_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || '|' || seen.Determination END) AS Earlier_Txt,
        MAX(CASE WHEN report_pair.Side_Nbr = 2 THEN seen.Determination END) AS Later_Txt,
        MAX(CASE WHEN seen.Determination IS NOT NULL THEN report_pair.Inside_Ind ELSE 0 END) AS Compared_Ind
    FROM (
        SELECT
            TRIM(odag1.BTCH_ID) AS Btch_ID,
            CAST(COALESCE('AUTHZN_ID=' || STRTOK(TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100))), '.', 1), 'Unknown') AS VARCHAR(250)) AS Record_Key,
            CAST(CASE odag1.Decision_Txt WHEN 'APPROVED' THEN 'Approved' WHEN 'DENIED' THEN 'Denied' WHEN 'DISMISSED' THEN 'Dismissed' WHEN '' THEN 'Missing' ELSE 'Other' END AS VARCHAR(30)) AS Determination,
            CAST(CASE
                WHEN odag1.Status_Txt = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
                WHEN odag1.Request_Txt = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
                WHEN odag1.Request_Txt LIKE 'BEHAVIORALHEALTH%' THEN 'BH'
                WHEN odag1.Request_Txt = 'OUTPATIENT' THEN CASE
                    WHEN odag1.Detail_Txt = 'BEHAVIORALHEALTH' THEN 'BH'
                    WHEN odag1.Detail_Txt LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
                    WHEN odag1.Detail_Txt = 'HOMEHEALTHSERVICES' THEN 'HHC'
                    ELSE 'OP Medical'
                END
                WHEN odag1.Request_Txt = 'INPATIENT' THEN CASE
                    WHEN odag1.Detail_Txt IN ('REHAB', 'LTAC') OR odag1.Detail_Txt LIKE 'SNF%' THEN 'IP PAC'
                    ELSE 'IP Medical'
                END
                ELSE 'OTHER'
            END AS VARCHAR(30)) AS Service_Area
        FROM (
            SELECT
                BTCH_ID,
                AUTHZN_ID,
                AUTHZN_REVSN_NUM,
                CAST(COALESCE(UPPER(OTRANSLATE(AUTHZN_REQ_DETRMTN_TY, ' -_/&.,()', '')), '') AS VARCHAR(100)) AS Decision_Txt,
                CAST(UPPER(OTRANSLATE(AUTHZN_STAT_RSN, ' -_/&.,()', '')) AS VARCHAR(200)) AS Status_Txt,
                CAST(UPPER(OTRANSLATE(STRTOK(ISS_DESC, ',', 1), ' -_/&.,()', '')) AS VARCHAR(200)) AS Request_Txt,
                CAST(UPPER(OTRANSLATE(STRTOK(ISS_DESC, ',', 2), ' -_/&.,()', '')) AS VARCHAR(200)) AS Detail_Txt
            FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1
            WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
                AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
        ) odag1
        UNION ALL
        SELECT
            TRIM(gre_exception.run_key),
            CAST(COALESCE('AUTHZN_ID=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1), 'Unknown') AS VARCHAR(250)),
            CAST(NULL AS VARCHAR(30)),
            CAST(NULL AS VARCHAR(30))
        FROM HSABC_V.gre_exceptions gre_exception
        WHERE gre_exception.etl_is_curr_ind = 'Y'
            AND UPPER(OTRANSLATE(gre_exception.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
    ) seen
    JOIN (
        SELECT
            CASE later.Run_Ord * 10 + earlier.Run_Ord WHEN 21 THEN 'Daily to weekly' WHEN 31 THEN 'Daily to monthly' ELSE 'Weekly to monthly' END AS Pair_Nm,
            later.Btch_ID AS Later_Btch_ID,
            later.Start_Dt AS Period_Start_Dt,
            later.End_Dt AS Period_End_Dt,
            side.Side_Nbr,
            CASE side.Side_Nbr WHEN 1 THEN earlier.Btch_ID ELSE later.Btch_ID END AS Btch_ID,
            MAX(CASE side.Side_Nbr WHEN 1 THEN earlier.End_Dt ELSE later.End_Dt END) AS Seen_Dt,
            MAX(CASE WHEN side.Side_Nbr = 2 THEN 1 WHEN earlier.Start_Dt BETWEEN later.Start_Dt AND later.End_Dt AND earlier.End_Dt BETWEEN later.Start_Dt AND later.End_Dt THEN 1 ELSE 0 END) AS Inside_Ind
        FROM (
            SELECT
                report_batch.*
            FROM (
                SELECT
                    TRIM(request_control.Btch_ID) AS Btch_ID,
                    CASE UPPER(OTRANSLATE(request_control.Run_Ty, ' -_/&.,()', '')) WHEN 'DLY' THEN 1 WHEN 'DAILY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'WEEKLY' THEN 2 WHEN 'MNTH' THEN 3 WHEN 'MONTHLY' THEN 3 WHEN 'MONTH' THEN 3 WHEN 'MNTHLY' THEN 3 WHEN 'MNT' THEN 3 END AS Run_Ord,
                    MIN(request_control.Rpt_Start_Dt_Key) AS Start_Dt,
                    MAX(request_control.Rpt_End_Dt_Key) AS End_Dt,
                    MAX(gre_run.Checked_Dtts) AS Checked_Dtts
                FROM HSLABBOSS.GOVT_RGLTRY_RequestControl request_control
                JOIN (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(OTRANSLATE(rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                        AND CAST(started_at AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    GROUP BY 1
                ) gre_run
                    ON gre_run.Btch_ID = TRIM(request_control.Btch_ID)
                WHERE UPPER(OTRANSLATE(request_control.Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                    AND UPPER(OTRANSLATE(request_control.Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                GROUP BY 1, 2
            ) report_batch
            WHERE report_batch.Run_Ord IS NOT NULL
                AND report_batch.End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            QUALIFY ROW_NUMBER() OVER (PARTITION BY report_batch.Run_Ord, report_batch.Start_Dt, report_batch.End_Dt ORDER BY report_batch.Checked_Dtts DESC, report_batch.Btch_ID DESC) = 1
        ) later
        JOIN (
            SELECT
                report_batch.*
            FROM (
                SELECT
                    TRIM(request_control.Btch_ID) AS Btch_ID,
                    CASE UPPER(OTRANSLATE(request_control.Run_Ty, ' -_/&.,()', '')) WHEN 'DLY' THEN 1 WHEN 'DAILY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'WEEKLY' THEN 2 WHEN 'MNTH' THEN 3 WHEN 'MONTHLY' THEN 3 WHEN 'MONTH' THEN 3 WHEN 'MNTHLY' THEN 3 WHEN 'MNT' THEN 3 END AS Run_Ord,
                    MIN(request_control.Rpt_Start_Dt_Key) AS Start_Dt,
                    MAX(request_control.Rpt_End_Dt_Key) AS End_Dt,
                    MAX(gre_run.Checked_Dtts) AS Checked_Dtts
                FROM HSLABBOSS.GOVT_RGLTRY_RequestControl request_control
                JOIN (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(OTRANSLATE(rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                        AND CAST(started_at AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    GROUP BY 1
                ) gre_run
                    ON gre_run.Btch_ID = TRIM(request_control.Btch_ID)
                WHERE UPPER(OTRANSLATE(request_control.Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                    AND UPPER(OTRANSLATE(request_control.Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                GROUP BY 1, 2
            ) report_batch
            WHERE report_batch.Run_Ord IS NOT NULL
                AND report_batch.End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            QUALIFY ROW_NUMBER() OVER (PARTITION BY report_batch.Run_Ord, report_batch.Start_Dt, report_batch.End_Dt ORDER BY report_batch.Checked_Dtts DESC, report_batch.Btch_ID DESC) = 1
        ) earlier
            ON earlier.Run_Ord BETWEEN 1 AND later.Run_Ord - 1
            AND (earlier.Start_Dt BETWEEN later.Start_Dt AND later.End_Dt OR earlier.End_Dt BETWEEN later.Start_Dt AND later.End_Dt)
        CROSS JOIN (
            SELECT
                day_of_month AS Side_Nbr
            FROM SYS_CALENDAR.CALENDAR
            WHERE calendar_date BETWEEN DATE '2025-01-01' AND DATE '2025-01-02'
        ) side
        GROUP BY 1, 2, 3, 4, 5, 6
    ) report_pair
        ON report_pair.Btch_ID = seen.Btch_ID
    GROUP BY 1, 2, 3, 4, 5
    HAVING MAX(report_pair.Inside_Ind) = 1
) compared
