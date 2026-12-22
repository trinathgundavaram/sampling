SELECT
    CAST(outcome.Row_Kind AS VARCHAR(20)) AS RUN_TYPE_COMPARE_ROW_KIND,
    CASE outcome.Compare_Nbr WHEN 21 THEN 'Daily to weekly' WHEN 31 THEN 'Daily to monthly' ELSE 'Weekly to monthly' END AS RUN_TYPE_COMPARE_PAIR,
    CAST(outcome.Later_Btch_ID AS VARCHAR(250)) AS RUN_TYPE_COMPARE_LATER_BTCH_ID,
    outcome.Period_Start_Dt AS RUN_TYPE_COMPARE_START_DT,
    outcome.Period_End_Dt AS RUN_TYPE_COMPARE_END_DT,
    CASE WHEN outcome.Record_Outcome = 'Same decision' THEN NULL ELSE outcome.Record_Key END AS RUN_TYPE_COMPARE_RECORD_KEY,
    CAST(STRTOK(STRTOK(CASE WHEN outcome.Record_Outcome = 'Same decision' THEN NULL ELSE outcome.Record_Key END, '|', 1), '=', 2) AS VARCHAR(100)) AS RUN_TYPE_COMPARE_AUTHZN_ID,
    CAST(STRTOK(STRTOK(CASE WHEN outcome.Record_Outcome = 'Same decision' THEN NULL ELSE outcome.Record_Key END, '|', 2), '=', 2) AS VARCHAR(40)) AS RUN_TYPE_COMPARE_REVSN_NUM,
    COALESCE(outcome.Service_Area, 'Unknown') AS RUN_TYPE_COMPARE_SERVICE_AREA,
    CAST(COALESCE(outcome.Earlier_Determination, 'Not in report') AS VARCHAR(30)) AS RUN_TYPE_COMPARE_EARLIER_DETERMINATION,
    COALESCE(outcome.Later_Determination, 'Not in report') AS RUN_TYPE_COMPARE_LATER_DETERMINATION,
    outcome.Record_Outcome AS RUN_TYPE_COMPARE_RECORD_OUTCOME,
    outcome.Exception_Outcome AS RUN_TYPE_COMPARE_EXCEPTION_OUTCOME,
    CASE WHEN outcome.Row_Kind = 'Exception' THEN outcome.Rule_ID END AS RUN_TYPE_COMPARE_RULE_ID,
    outcome.Rule_Nm AS RUN_TYPE_COMPARE_RULE_NM,
    outcome.Element_Nm AS RUN_TYPE_COMPARE_ELEMENT_NAME,
    outcome.Dgr_Nbr AS RUN_TYPE_COMPARE_DGR_NBR,
    outcome.Risk_Category AS RUN_TYPE_COMPARE_RISK_CATEGORY,
    CAST(SUM(CASE WHEN outcome.Row_Kind = 'Record' THEN outcome.Earlier_Ind ELSE 0 END) AS INTEGER) AS RUN_TYPE_COMPARE_EARLIER_RECORD_CNT,
    CAST(SUM(CASE WHEN outcome.Row_Kind = 'Record' THEN outcome.Later_Ind ELSE 0 END) AS INTEGER) AS RUN_TYPE_COMPARE_LATER_RECORD_CNT,
    CAST(SUM(CASE WHEN outcome.Row_Kind = 'Exception' THEN outcome.Earlier_Ind ELSE 0 END) AS INTEGER) AS RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT,
    CAST(SUM(CASE WHEN outcome.Row_Kind = 'Exception' THEN outcome.Later_Ind ELSE 0 END) AS INTEGER) AS RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT
FROM (
    SELECT
        compared.*,
        CASE
            WHEN compared.Row_Kind = 'Exception' THEN NULL
            WHEN compared.Later_Ind = 0 THEN 'Not in later report'
            WHEN compared.Earlier_Ind = 0 THEN 'Added in later report'
            WHEN compared.Earlier_Determination = compared.Later_Determination THEN 'Same decision'
            ELSE 'Decision changed'
        END AS Record_Outcome,
        CASE
            WHEN compared.Row_Kind = 'Record' THEN NULL
            WHEN compared.Earlier_Ind = 1 AND compared.Later_Ind = 1 THEN 'Still open'
            WHEN compared.Later_Ind = 1 THEN 'New in later report'
            WHEN compared.Record_Later_Ind = 0 THEN 'Not in later report'
            WHEN rule_run.Rule_ID IS NULL THEN 'Rule not run'
            ELSE 'Fixed'
        END AS Exception_Outcome,
        gre_rule.Dgr_Nbr,
        CASE
            WHEN compared.Row_Kind = 'Record' THEN NULL
            WHEN gre_rule.Timeliness_Ind = 1 THEN 'Timeliness'
            WHEN UPPER(compared.Rule_Nm) LIKE '%DECISION%' OR UPPER(compared.Rule_Nm) LIKE '%DETERMINATION%' OR UPPER(compared.Element_Nm) LIKE '%DECISION%' OR UPPER(compared.Element_Nm) LIKE '%DETERMINATION%' OR UPPER(compared.Element_Nm) LIKE '%DETRMTN%' THEN 'Decision Making Error'
            WHEN gre_rule.Validation_Ind = 1 THEN 'Data Validation Error'
            WHEN gre_rule.Compliance_Ind = 1 THEN 'Compliance Flag'
            ELSE 'Other'
        END AS Risk_Category
    FROM (
        SELECT
            seen_row.*,
            STRTOK(MAX(seen_row.Earlier_Txt) OVER (PARTITION BY seen_row.Compare_Nbr, seen_row.Later_Btch_ID, seen_row.Record_Key), '|', 2) AS Earlier_Determination,
            MAX(seen_row.Later_Txt) OVER (PARTITION BY seen_row.Compare_Nbr, seen_row.Later_Btch_ID, seen_row.Record_Key) AS Later_Determination,
            MAX(seen_row.Area_Txt) OVER (PARTITION BY seen_row.Compare_Nbr, seen_row.Later_Btch_ID, seen_row.Record_Key) AS Service_Area,
            MAX(CASE WHEN seen_row.Row_Kind = 'Record' THEN seen_row.Later_Ind ELSE 0 END) OVER (PARTITION BY seen_row.Compare_Nbr, seen_row.Later_Btch_ID, seen_row.Record_Key) AS Record_Later_Ind
        FROM (
            SELECT
                batch_role.Compare_Nbr,
                batch_role.Later_Btch_ID,
                batch_role.Period_Start_Dt,
                batch_role.Period_End_Dt,
                seen.Row_Kind,
                seen.Record_Key,
                seen.Rule_ID,
                MAX(seen.Rule_Nm) AS Rule_Nm,
                MAX(seen.Element_Nm) AS Element_Nm,
                MAX(batch_role.Earlier_Ind) AS Earlier_Ind,
                MAX(batch_role.Later_Ind) AS Later_Ind,
                MAX(batch_role.Inside_Ind) AS Inside_Ind,
                MAX(CASE WHEN batch_role.Earlier_Ind = 1 THEN CAST(CAST(batch_role.Seen_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || '|' || seen.Determination END) AS Earlier_Txt,
                MAX(CASE WHEN batch_role.Later_Ind = 1 THEN seen.Determination END) AS Later_Txt,
                MAX(seen.Service_Area) AS Area_Txt
            FROM (
                SELECT
                    TRIM(odag1.BTCH_ID) AS Btch_ID,
                    CAST('Record' AS VARCHAR(20)) AS Row_Kind,
                    CAST('AUTHZN_ID=' || STRTOK(TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100))), '.', 1) AS VARCHAR(250)) AS Record_Key,
                    CAST(0 AS INTEGER) AS Rule_ID,
                    CAST(NULL AS VARCHAR(500)) AS Rule_Nm,
                    CAST(NULL AS VARCHAR(200)) AS Element_Nm,
                    CAST(CASE odag1.Decision_Txt
                        WHEN 'APPROVED' THEN 'Approved'
                        WHEN 'DENIED' THEN 'Denied'
                        WHEN 'DISMISSED' THEN 'Dismissed'
                        WHEN '' THEN 'Missing'
                        ELSE 'Other'
                    END AS VARCHAR(30)) AS Determination,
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
                        odag1_source.BTCH_ID,
                        odag1_source.AUTHZN_ID,
                        odag1_source.AUTHZN_REVSN_NUM,
                        CAST(COALESCE(UPPER(OTRANSLATE(odag1_source.AUTHZN_REQ_DETRMTN_TY, ' -_/&.,()', '')), '') AS VARCHAR(100)) AS Decision_Txt,
                        CAST(UPPER(OTRANSLATE(odag1_source.AUTHZN_STAT_RSN, ' -_/&.,()', '')) AS VARCHAR(200)) AS Status_Txt,
                        CAST(UPPER(OTRANSLATE(STRTOK(odag1_source.ISS_DESC, ',', 1), ' -_/&.,()', '')) AS VARCHAR(200)) AS Request_Txt,
                        CAST(UPPER(OTRANSLATE(STRTOK(odag1_source.ISS_DESC, ',', 2), ' -_/&.,()', '')) AS VARCHAR(200)) AS Detail_Txt
                    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_source
                    WHERE UPPER(TRIM(odag1_source.ETL_IS_CURR_IND)) = 'Y'
                        AND UPPER(TRIM(odag1_source.ETL_IS_DEL_IND)) = 'N'
                        AND TRIM(odag1_source.BTCH_ID) IN (
                            SELECT
                                TRIM(Btch_ID)
                            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                                AND Rpt_End_Dt_Key BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                        )
                ) odag1
                UNION ALL
                SELECT
                    TRIM(gre_exception.run_key),
                    'Exception',
                    CAST('AUTHZN_ID=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) || '|AUTHZN_REVSN_NUM=' || STRTOK(TRIM(STRTOK(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '=', 2)), '.', 1) AS VARCHAR(250)),
                    TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(gre_exception.rule_id AS VARCHAR(50)))) AS INTEGER),
                    CAST(gre_exception.rule_nm AS VARCHAR(500)),
                    CAST(gre_exception.element_name AS VARCHAR(200)),
                    CAST(NULL AS VARCHAR(30)),
                    CAST(NULL AS VARCHAR(30))
                FROM HSABC_V.gre_exceptions gre_exception
                WHERE gre_exception.etl_is_curr_ind = 'Y'
                    AND UPPER(OTRANSLATE(gre_exception.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                    AND TRIM(gre_exception.run_key) IN (
                        SELECT
                            TRIM(Btch_ID)
                        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                        WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                            AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                            AND Rpt_End_Dt_Key BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    )
            ) seen
            JOIN (
                SELECT
                    later_batch.Run_Ord * 10 + earlier_batch.Run_Ord AS Compare_Nbr,
                    later_batch.Btch_ID AS Later_Btch_ID,
                    later_batch.Start_Dt AS Period_Start_Dt,
                    later_batch.End_Dt AS Period_End_Dt,
                    CASE WHEN side.Side_Nbr = 1 THEN earlier_batch.Btch_ID ELSE later_batch.Btch_ID END AS Btch_ID,
                    CASE WHEN side.Side_Nbr = 1 THEN 1 ELSE 0 END AS Earlier_Ind,
                    CASE WHEN side.Side_Nbr = 2 THEN 1 ELSE 0 END AS Later_Ind,
                    MAX(CASE WHEN side.Side_Nbr = 1 AND earlier_batch.Start_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt AND earlier_batch.End_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt THEN 1 ELSE 0 END) AS Inside_Ind,
                    MAX(CASE WHEN side.Side_Nbr = 1 THEN earlier_batch.End_Dt ELSE later_batch.End_Dt END) AS Seen_Dt
                FROM (
                    SELECT
                        request_period.Rc_Btch_ID AS Btch_ID,
                        CASE request_period.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END AS Run_Ord,
                        request_period.Rc_Start_Dt AS Start_Dt,
                        request_period.Rc_End_Dt AS End_Dt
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
                    ) request_period
                    JOIN (
                        SELECT
                            TRIM(run_key) AS Btch_ID,
                            MAX(started_at) AS Checked_Dtts
                        FROM HSABC_V.gre_rule_audit
                        WHERE UPPER(OTRANSLATE(rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                            AND CAST(started_at AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                        GROUP BY 1
                    ) checked_batch
                        ON checked_batch.Btch_ID = request_period.Rc_Btch_ID
                    WHERE request_period.Rc_Run_Ty IN ('DLY', 'WKLY', 'MNTH')
                        AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    QUALIFY ROW_NUMBER() OVER (PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC) = 1
                ) later_batch
                JOIN (
                    SELECT
                        request_period.Rc_Btch_ID AS Btch_ID,
                        CASE request_period.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END AS Run_Ord,
                        request_period.Rc_Start_Dt AS Start_Dt,
                        request_period.Rc_End_Dt AS End_Dt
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
                    ) request_period
                    JOIN (
                        SELECT
                            TRIM(run_key) AS Btch_ID,
                            MAX(started_at) AS Checked_Dtts
                        FROM HSABC_V.gre_rule_audit
                        WHERE UPPER(OTRANSLATE(rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
                            AND CAST(started_at AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                        GROUP BY 1
                    ) checked_batch
                        ON checked_batch.Btch_ID = request_period.Rc_Btch_ID
                    WHERE request_period.Rc_Run_Ty IN ('DLY', 'WKLY', 'MNTH')
                        AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    QUALIFY ROW_NUMBER() OVER (PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC) = 1
                ) earlier_batch
                    ON earlier_batch.Run_Ord BETWEEN 1 AND later_batch.Run_Ord - 1
                    AND (earlier_batch.Start_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt OR earlier_batch.End_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt)
                CROSS JOIN (
                    SELECT
                        day_of_month AS Side_Nbr
                    FROM SYS_CALENDAR.CALENDAR
                    WHERE calendar_date BETWEEN DATE '2025-01-01' AND DATE '2025-01-02'
                ) side
                GROUP BY 1, 2, 3, 4, 5, 6, 7
            ) batch_role
                ON batch_role.Btch_ID = seen.Btch_ID
            GROUP BY 1, 2, 3, 4, 5, 6, 7
        ) seen_row
    ) compared
    LEFT JOIN (
        SELECT
            TRIM(run_key) AS Btch_ID,
            TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(rule_id AS VARCHAR(50)))) AS INTEGER) AS Rule_ID
        FROM HSABC_V.gre_results
        WHERE active_ind = 'Y'
            AND UPPER(OTRANSLATE(rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
            AND TRIM(run_key) IN (
                SELECT
                    TRIM(Btch_ID)
                FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                    AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                    AND Rpt_End_Dt_Key BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
            )
        GROUP BY 1, 2
    ) rule_run
        ON rule_run.Btch_ID = compared.Later_Btch_ID
        AND rule_run.Rule_ID = compared.Rule_ID
    LEFT JOIN (
        SELECT
            TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(rule_id AS VARCHAR(50)))) AS INTEGER) AS Rule_Nbr,
            CAST(TRIM(TRAILING '.' FROM TRIM(CAST(dgr_nbr AS VARCHAR(50)))) AS VARCHAR(50)) AS Dgr_Nbr,
            CASE WHEN UPPER(severity) LIKE '%TIMELI%' THEN 1 ELSE 0 END AS Timeliness_Ind,
            CASE WHEN UPPER(severity) LIKE '%VALIDATION%' THEN 1 ELSE 0 END AS Validation_Ind,
            CASE WHEN UPPER(severity) LIKE '%COMPLIANCE%' THEN 1 ELSE 0 END AS Compliance_Ind
        FROM HSABC_V.gre_rules
        QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
    ) gre_rule
        ON gre_rule.Rule_Nbr = compared.Rule_ID
        AND compared.Row_Kind = 'Exception'
    WHERE compared.Later_Ind = 1
        OR compared.Inside_Ind = 1
        OR (compared.Row_Kind = 'Exception' AND compared.Record_Later_Ind = 1)
) outcome
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18
