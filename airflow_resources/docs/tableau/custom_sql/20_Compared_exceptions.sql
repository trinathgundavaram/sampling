SELECT
    report_pair.Pair_Nm AS RUN_TYPE_COMPARE_EXC_PAIR,
    CAST(report_pair.Later_Btch_ID AS VARCHAR(250)) AS RUN_TYPE_COMPARE_EXC_LATER_BTCH_ID,
    seen.Record_Key AS RUN_TYPE_COMPARE_EXC_RECORD_KEY,
    seen.Rule_ID AS RUN_TYPE_COMPARE_RULE_ID,
    MAX(seen.Rule_Nm) AS RUN_TYPE_COMPARE_RULE_NM,
    MAX(seen.Element_Nm) AS RUN_TYPE_COMPARE_ELEMENT_NAME,
    MAX(CASE report_pair.Side_Nbr WHEN 1 THEN 1 ELSE 0 END) AS RUN_TYPE_COMPARE_EXC_EARLIER_IND,
    MAX(CASE report_pair.Side_Nbr WHEN 2 THEN 1 ELSE 0 END) AS RUN_TYPE_COMPARE_EXC_LATER_IND,
    MAX(report_pair.Inside_Ind) AS RUN_TYPE_COMPARE_EXC_INSIDE_IND,
    COALESCE(MAX(rule_run.Rule_Run_Ind), 0) AS RUN_TYPE_COMPARE_RULE_RUN_IND
FROM (
    SELECT
        TRIM(gre_exception.run_key) AS Btch_ID,
        CAST(COALESCE('AUTHZN_ID=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1), 'Unknown') AS VARCHAR(250)) AS Record_Key,
        TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(gre_exception.rule_id AS VARCHAR(50)))) AS INTEGER) AS Rule_ID,
        CAST(gre_exception.rule_nm AS VARCHAR(500)) AS Rule_Nm,
        CAST(gre_exception.element_name AS VARCHAR(200)) AS Element_Nm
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
LEFT JOIN (
    SELECT
        TRIM(gre_result.run_key) AS Btch_ID,
        TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(gre_result.rule_id AS VARCHAR(50)))) AS INTEGER) AS Rule_ID,
        1 AS Rule_Run_Ind
    FROM HSABC_V.gre_results gre_result
    WHERE gre_result.active_ind = 'Y'
        AND UPPER(OTRANSLATE(gre_result.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
    GROUP BY 1, 2
) rule_run
    ON rule_run.Btch_ID = report_pair.Later_Btch_ID
    AND rule_run.Rule_ID = seen.Rule_ID
GROUP BY 1, 2, 3, 4
