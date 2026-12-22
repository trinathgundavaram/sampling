SELECT
    CAST(compared.Row_Kind AS VARCHAR(20)) AS RUN_TYPE_COMPARE_ROW_KIND,
    CAST(CASE compared.Compare_Nbr WHEN 21 THEN 'Daily to weekly' WHEN 31 THEN 'Daily to monthly' ELSE 'Weekly to monthly' END AS VARCHAR(30)) AS RUN_TYPE_COMPARE_PAIR,
    CAST(compared.Later_Btch_ID AS VARCHAR(250)) AS RUN_TYPE_COMPARE_LATER_BTCH_ID,
    compared.Period_Start_Dt AS RUN_TYPE_COMPARE_START_DT,
    compared.Period_End_Dt AS RUN_TYPE_COMPARE_END_DT,
    CAST(CAST(CAST(compared.Period_Start_Dt AS FORMAT 'MM/DD/YYYY') AS CHAR(10)) || ' to ' || CAST(CAST(compared.Period_End_Dt AS FORMAT 'MM/DD/YYYY') AS CHAR(10)) AS VARCHAR(40)) AS RUN_TYPE_COMPARE_PERIOD,
    CAST(compared.Record_Key AS VARCHAR(250)) AS RUN_TYPE_COMPARE_RECORD_KEY,
    CAST(REGEXP_REPLACE(STRTOK(compared.Record_Key, '|', 1), '^[^=]*=', '', 1, 1, 'c') AS VARCHAR(100)) AS RUN_TYPE_COMPARE_AUTHZN_ID,
    CAST(REGEXP_REPLACE(STRTOK(compared.Record_Key, '|', 2), '^[^=]*=', '', 1, 1, 'c') AS VARCHAR(40)) AS RUN_TYPE_COMPARE_REVSN_NUM,
    CAST(COALESCE(compared.Service_Area, 'Unknown') AS VARCHAR(30)) AS RUN_TYPE_COMPARE_SERVICE_AREA,
    CAST(COALESCE(compared.Earlier_Determination, 'Not in report') AS VARCHAR(30)) AS RUN_TYPE_COMPARE_EARLIER_DETERMINATION,
    CAST(COALESCE(compared.Later_Determination, 'Not in report') AS VARCHAR(30)) AS RUN_TYPE_COMPARE_LATER_DETERMINATION,
    compared.Record_Outcome AS RUN_TYPE_COMPARE_RECORD_OUTCOME,
    compared.Exception_Outcome AS RUN_TYPE_COMPARE_EXCEPTION_OUTCOME,
    compared.Rule_ID AS RUN_TYPE_COMPARE_RULE_ID,
    compared.Rule_Nm AS RUN_TYPE_COMPARE_RULE_NM,
    compared.Element_Nm AS RUN_TYPE_COMPARE_ELEMENT_NAME,
    compared.Dgr_Nbr AS RUN_TYPE_COMPARE_DGR_NBR,
    compared.Risk_Category AS RUN_TYPE_COMPARE_RISK_CATEGORY,
    CAST(CASE compared.Risk_Category WHEN 'Timeliness' THEN 'Critical' WHEN 'Decision Making Error' THEN 'Critical' WHEN 'Data Validation Error' THEN 'High' WHEN 'Compliance Flag' THEN 'Medium' WHEN 'Other' THEN 'Low' END AS VARCHAR(20)) AS RUN_TYPE_COMPARE_RISK_LEVEL,
    CAST(compared.Earlier_Record_Cnt AS INTEGER) AS RUN_TYPE_COMPARE_EARLIER_RECORD_CNT,
    CAST(compared.Later_Record_Cnt AS INTEGER) AS RUN_TYPE_COMPARE_LATER_RECORD_CNT,
    CAST(compared.Earlier_Exception_Cnt AS INTEGER) AS RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT,
    CAST(compared.Later_Exception_Cnt AS INTEGER) AS RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT
FROM (
    SELECT
        CAST('Record' AS VARCHAR(20)) AS Row_Kind,
        record_seen.Compare_Nbr,
        record_seen.Later_Btch_ID,
        record_seen.Period_Start_Dt,
        record_seen.Period_End_Dt,
        CASE WHEN record_seen.Record_Outcome = 'Same decision' THEN NULL ELSE record_seen.Record_Key END AS Record_Key,
        record_seen.Service_Area,
        record_seen.Earlier_Determination,
        record_seen.Later_Determination,
        record_seen.Record_Outcome,
        CAST(NULL AS VARCHAR(30)) AS Exception_Outcome,
        CAST(NULL AS INTEGER) AS Rule_ID,
        CAST(NULL AS VARCHAR(500)) AS Rule_Nm,
        CAST(NULL AS VARCHAR(200)) AS Element_Nm,
        CAST(NULL AS INTEGER) AS Dgr_Nbr,
        CAST(NULL AS VARCHAR(30)) AS Risk_Category,
        SUM(record_seen.Earlier_Ind) AS Earlier_Record_Cnt,
        SUM(record_seen.Later_Ind) AS Later_Record_Cnt,
        CAST(0 AS INTEGER) AS Earlier_Exception_Cnt,
        CAST(0 AS INTEGER) AS Later_Exception_Cnt
    FROM (
        SELECT
            record_list.*,
            CAST(CASE
                WHEN record_list.Later_Ind = 0 THEN 'Not in later report'
                WHEN record_list.Earlier_Ind = 0 THEN 'Added in later report'
                WHEN COALESCE(record_list.Earlier_Determination, '-') = COALESCE(record_list.Later_Determination, '-') THEN 'Same decision'
                ELSE 'Decision changed'
            END AS VARCHAR(30)) AS Record_Outcome
        FROM (
            SELECT
                batch_role.Compare_Nbr,
                batch_role.Later_Btch_ID,
                batch_role.Period_Start_Dt,
                batch_role.Period_End_Dt,
                odag1_row.Record_Key,
                MAX(batch_role.Earlier_Ind) AS Earlier_Ind,
                MAX(batch_role.Later_Ind) AS Later_Ind,
                MAX(batch_role.Inside_Ind) AS Inside_Ind,
                CAST(REGEXP_REPLACE(MAX(CASE WHEN batch_role.Earlier_Ind = 1 THEN batch_role.Seen_Txt || odag1_row.Determination END), '^[0-9]+-[0-9]+-[0-9][0-9]', '', 1, 1, 'c') AS VARCHAR(30)) AS Earlier_Determination,
                MAX(CASE WHEN batch_role.Later_Ind = 1 THEN odag1_row.Determination END) AS Later_Determination,
                MAX(odag1_row.Service_Area) AS Service_Area
            FROM (
                SELECT
                    TRIM(odag1.BTCH_ID) AS Btch_ID,
                    CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS Record_Key,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
                        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
                        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
                        WHEN COALESCE(TRIM(odag1.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
                        ELSE 'Other'
                    END AS Determination,
                    CASE
                        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
                        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
                        ELSE 'OTHER'
                    END AS Service_Area
                FROM (
                    SELECT
                        odag1_source.BTCH_ID,
                        odag1_source.AUTHZN_ID,
                        odag1_source.AUTHZN_REVSN_NUM,
                        odag1_source.AUTHZN_REQ_DETRMTN_TY,
                        odag1_source.AUTHZN_STAT_RSN,
                        TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 1)) AS Issue_Request_Type,
                        TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 2)) AS Issue_Type_Detail
                    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_source
                    WHERE UPPER(TRIM(odag1_source.ETL_IS_CURR_IND)) = 'Y'
                        AND UPPER(TRIM(odag1_source.ETL_IS_DEL_IND)) = 'N'
                ) odag1
            ) odag1_row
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
                    CAST(CAST(MAX(CASE WHEN side.Side_Nbr = 1 THEN earlier_batch.End_Dt ELSE later_batch.End_Dt END) AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS Seen_Txt
                FROM (
                    SELECT
                        checked_batch.Btch_ID,
                        CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                        request_period.Rc_Start_Dt AS Start_Dt,
                        request_period.Rc_End_Dt AS End_Dt
                    FROM (
                        SELECT
                            TRIM(run_key) AS Btch_ID,
                            MAX(started_at) AS Checked_Dtts
                        FROM HSABC_V.gre_rule_audit
                        WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                        GROUP BY 1
                    ) checked_batch
                    JOIN (
                        SELECT
                            TRIM(Btch_ID) AS Rc_Btch_ID,
                            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                            MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                        GROUP BY 1, 2
                    ) request_period
                        ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                    WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                        AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    QUALIFY ROW_NUMBER() OVER (
                        PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                        ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                    ) = 1
                ) later_batch
                JOIN (
                    SELECT
                        checked_batch.Btch_ID,
                        CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                        request_period.Rc_Start_Dt AS Start_Dt,
                        request_period.Rc_End_Dt AS End_Dt
                    FROM (
                        SELECT
                            TRIM(run_key) AS Btch_ID,
                            MAX(started_at) AS Checked_Dtts
                        FROM HSABC_V.gre_rule_audit
                        WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                        GROUP BY 1
                    ) checked_batch
                    JOIN (
                        SELECT
                            TRIM(Btch_ID) AS Rc_Btch_ID,
                            CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                            MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                        GROUP BY 1, 2
                    ) request_period
                        ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                    WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                        AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                    QUALIFY ROW_NUMBER() OVER (
                        PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                        ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                    ) = 1
                ) earlier_batch
                    ON earlier_batch.Run_Ord BETWEEN 1 AND later_batch.Run_Ord - 1
                    AND (earlier_batch.Start_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt OR earlier_batch.End_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt)
                CROSS JOIN (
                    SELECT
                        CASE INDEX('DLY WKLY MNTH', CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50))) WHEN 1 THEN 1 ELSE 2 END AS Side_Nbr
                    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                    GROUP BY 1
                ) side
                GROUP BY 1, 2, 3, 4, 5, 6, 7
            ) batch_role
                ON batch_role.Btch_ID = odag1_row.Btch_ID
            GROUP BY 1, 2, 3, 4, 5
        ) record_list
        WHERE record_list.Later_Ind = 1
            OR record_list.Inside_Ind = 1
    ) record_seen
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    UNION ALL
    SELECT
        CAST('Exception' AS VARCHAR(20)) AS Row_Kind,
        failed_rule.Compare_Nbr,
        failed_rule.Later_Btch_ID,
        failed_rule.Period_Start_Dt,
        failed_rule.Period_End_Dt,
        failed_rule.Record_Key,
        record_seen.Service_Area,
        record_seen.Earlier_Determination,
        record_seen.Later_Determination,
        CAST(NULL AS VARCHAR(30)) AS Record_Outcome,
        CAST(CASE
            WHEN failed_rule.Earlier_Ind = 1 AND failed_rule.Later_Ind = 1 THEN 'Still open'
            WHEN failed_rule.Later_Ind = 1 THEN 'New in later report'
            WHEN COALESCE(record_seen.Later_Ind, 0) = 0 THEN 'Not in later report'
            WHEN rule_run.Rule_ID IS NULL THEN 'Rule not run'
            ELSE 'Fixed'
        END AS VARCHAR(30)) AS Exception_Outcome,
        failed_rule.Rule_ID,
        CAST(failed_rule.Rule_Nm AS VARCHAR(500)) AS Rule_Nm,
        CAST(failed_rule.Element_Nm AS VARCHAR(200)) AS Element_Nm,
        CAST(gre_rule.dgr_nbr AS INTEGER) AS Dgr_Nbr,
        CAST(CASE
            WHEN INDEX(UPPER(gre_rule.severity), 'TIMELI') BETWEEN 1 AND 9999 THEN 'Timeliness'
            WHEN INDEX(UPPER(failed_rule.Rule_Nm), 'DECISION') BETWEEN 1 AND 9999 OR INDEX(UPPER(failed_rule.Rule_Nm), 'DETERMINATION') BETWEEN 1 AND 9999 OR INDEX(UPPER(failed_rule.Element_Nm), 'DECISION') BETWEEN 1 AND 9999 OR INDEX(UPPER(failed_rule.Element_Nm), 'DETERMINATION') BETWEEN 1 AND 9999 OR INDEX(UPPER(failed_rule.Element_Nm), 'DETRMTN') BETWEEN 1 AND 9999 THEN 'Decision Making Error'
            WHEN INDEX(UPPER(gre_rule.severity), 'VALIDATION') BETWEEN 1 AND 9999 THEN 'Data Validation Error'
            WHEN INDEX(UPPER(gre_rule.severity), 'COMPLIANCE') BETWEEN 1 AND 9999 THEN 'Compliance Flag'
            ELSE 'Other'
        END AS VARCHAR(30)) AS Risk_Category,
        CAST(0 AS INTEGER) AS Earlier_Record_Cnt,
        CAST(0 AS INTEGER) AS Later_Record_Cnt,
        failed_rule.Earlier_Ind AS Earlier_Exception_Cnt,
        failed_rule.Later_Ind AS Later_Exception_Cnt
    FROM (
        SELECT
            batch_role.Compare_Nbr,
            batch_role.Later_Btch_ID,
            batch_role.Period_Start_Dt,
            batch_role.Period_End_Dt,
            exception_row.Record_Key,
            exception_row.Rule_ID,
            MAX(exception_row.Rule_Nm) AS Rule_Nm,
            MAX(exception_row.Element_Nm) AS Element_Nm,
            MAX(batch_role.Earlier_Ind) AS Earlier_Ind,
            MAX(batch_role.Later_Ind) AS Later_Ind,
            MAX(batch_role.Inside_Ind) AS Inside_Ind
        FROM (
            SELECT
                TRIM(gre_exception.run_key) AS Btch_ID,
                CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(REGEXP_REPLACE(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_ID *=[^|]*', 1, 1, 'i'), '^[^=]*=', '', 1, 1, 'c')), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(REGEXP_REPLACE(REGEXP_SUBSTR(gre_exception.src_key_value, 'AUTHZN_REVSN_NUM *=[^|]*', 1, 1, 'i'), '^[^=]*=', '', 1, 1, 'c')), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS Record_Key,
                CAST(gre_exception.rule_id AS INTEGER) AS Rule_ID,
                gre_exception.rule_nm AS Rule_Nm,
                gre_exception.element_name AS Element_Nm
            FROM HSABC_V.gre_exceptions gre_exception
            WHERE gre_exception.etl_is_curr_ind = 'Y'
                AND UPPER(REGEXP_REPLACE(gre_exception.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
        ) exception_row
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
                CAST(CAST(MAX(CASE WHEN side.Side_Nbr = 1 THEN earlier_batch.End_Dt ELSE later_batch.End_Dt END) AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS Seen_Txt
            FROM (
                SELECT
                    checked_batch.Btch_ID,
                    CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                    request_period.Rc_Start_Dt AS Start_Dt,
                    request_period.Rc_End_Dt AS End_Dt
                FROM (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                    GROUP BY 1
                ) checked_batch
                JOIN (
                    SELECT
                        TRIM(Btch_ID) AS Rc_Btch_ID,
                        CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    GROUP BY 1, 2
                ) request_period
                    ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                    AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                QUALIFY ROW_NUMBER() OVER (
                    PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                    ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                ) = 1
            ) later_batch
            JOIN (
                SELECT
                    checked_batch.Btch_ID,
                    CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                    request_period.Rc_Start_Dt AS Start_Dt,
                    request_period.Rc_End_Dt AS End_Dt
                FROM (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                    GROUP BY 1
                ) checked_batch
                JOIN (
                    SELECT
                        TRIM(Btch_ID) AS Rc_Btch_ID,
                        CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    GROUP BY 1, 2
                ) request_period
                    ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                    AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                QUALIFY ROW_NUMBER() OVER (
                    PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                    ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                ) = 1
            ) earlier_batch
                ON earlier_batch.Run_Ord BETWEEN 1 AND later_batch.Run_Ord - 1
                AND (earlier_batch.Start_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt OR earlier_batch.End_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt)
            CROSS JOIN (
                SELECT
                    CASE INDEX('DLY WKLY MNTH', CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50))) WHEN 1 THEN 1 ELSE 2 END AS Side_Nbr
                FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                GROUP BY 1
            ) side
            GROUP BY 1, 2, 3, 4, 5, 6, 7
        ) batch_role
            ON batch_role.Btch_ID = exception_row.Btch_ID
        GROUP BY 1, 2, 3, 4, 5, 6
    ) failed_rule
    LEFT JOIN (
        SELECT
            batch_role.Compare_Nbr,
            batch_role.Later_Btch_ID,
            batch_role.Period_Start_Dt,
            batch_role.Period_End_Dt,
            odag1_row.Record_Key,
            MAX(batch_role.Earlier_Ind) AS Earlier_Ind,
            MAX(batch_role.Later_Ind) AS Later_Ind,
            MAX(batch_role.Inside_Ind) AS Inside_Ind,
            CAST(REGEXP_REPLACE(MAX(CASE WHEN batch_role.Earlier_Ind = 1 THEN batch_role.Seen_Txt || odag1_row.Determination END), '^[0-9]+-[0-9]+-[0-9][0-9]', '', 1, 1, 'c') AS VARCHAR(30)) AS Earlier_Determination,
            MAX(CASE WHEN batch_role.Later_Ind = 1 THEN odag1_row.Determination END) AS Later_Determination,
            MAX(odag1_row.Service_Area) AS Service_Area
        FROM (
            SELECT
                TRIM(odag1.BTCH_ID) AS Btch_ID,
                CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS Record_Key,
                CASE
                    WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
                    WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
                    WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
                    WHEN COALESCE(TRIM(odag1.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
                    ELSE 'Other'
                END AS Determination,
                CASE
                    WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_STAT_RSN, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'BEHAVIORALHEALTH%' OR (UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'BEHAVIORALHEALTH') THEN 'BH'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' AND UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'HOMEHEALTHSERVICES' THEN 'HHC'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' AND (UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('REHAB', 'LTAC') OR UPPER(REGEXP_REPLACE(odag1.Issue_Type_Detail, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'SNF%') THEN 'IP PAC'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'OUTPATIENT' THEN 'OP Medical'
                    WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'INPATIENT' THEN 'IP Medical'
                    ELSE 'OTHER'
                END AS Service_Area
            FROM (
                SELECT
                    odag1_source.BTCH_ID,
                    odag1_source.AUTHZN_ID,
                    odag1_source.AUTHZN_REVSN_NUM,
                    odag1_source.AUTHZN_REQ_DETRMTN_TY,
                    odag1_source.AUTHZN_STAT_RSN,
                    TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 1)) AS Issue_Request_Type,
                    TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 2)) AS Issue_Type_Detail
                FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_source
                WHERE UPPER(TRIM(odag1_source.ETL_IS_CURR_IND)) = 'Y'
                    AND UPPER(TRIM(odag1_source.ETL_IS_DEL_IND)) = 'N'
            ) odag1
        ) odag1_row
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
                CAST(CAST(MAX(CASE WHEN side.Side_Nbr = 1 THEN earlier_batch.End_Dt ELSE later_batch.End_Dt END) AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS Seen_Txt
            FROM (
                SELECT
                    checked_batch.Btch_ID,
                    CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                    request_period.Rc_Start_Dt AS Start_Dt,
                    request_period.Rc_End_Dt AS End_Dt
                FROM (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                    GROUP BY 1
                ) checked_batch
                JOIN (
                    SELECT
                        TRIM(Btch_ID) AS Rc_Btch_ID,
                        CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    GROUP BY 1, 2
                ) request_period
                    ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                    AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                QUALIFY ROW_NUMBER() OVER (
                    PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                    ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                ) = 1
            ) later_batch
            JOIN (
                SELECT
                    checked_batch.Btch_ID,
                    CASE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 ELSE 3 END AS Run_Ord,
                    request_period.Rc_Start_Dt AS Start_Dt,
                    request_period.Rc_End_Dt AS End_Dt
                FROM (
                    SELECT
                        TRIM(run_key) AS Btch_ID,
                        MAX(started_at) AS Checked_Dtts
                    FROM HSABC_V.gre_rule_audit
                    WHERE UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
                    GROUP BY 1
                ) checked_batch
                JOIN (
                    SELECT
                        TRIM(Btch_ID) AS Rc_Btch_ID,
                        CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                        MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                        MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
                    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
                    GROUP BY 1, 2
                ) request_period
                    ON request_period.Rc_Btch_ID = checked_batch.Btch_ID
                WHERE INDEX('DLY WKLY MNTH', request_period.Rc_Run_Ty) IN (1, 5, 10)
                    AND request_period.Rc_End_Dt BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
                QUALIFY ROW_NUMBER() OVER (
                    PARTITION BY request_period.Rc_Run_Ty, request_period.Rc_Start_Dt, request_period.Rc_End_Dt
                    ORDER BY checked_batch.Checked_Dtts DESC, checked_batch.Btch_ID DESC
                ) = 1
            ) earlier_batch
                ON earlier_batch.Run_Ord BETWEEN 1 AND later_batch.Run_Ord - 1
                AND (earlier_batch.Start_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt OR earlier_batch.End_Dt BETWEEN later_batch.Start_Dt AND later_batch.End_Dt)
            CROSS JOIN (
                SELECT
                    CASE INDEX('DLY WKLY MNTH', CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50))) WHEN 1 THEN 1 ELSE 2 END AS Side_Nbr
                FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
                GROUP BY 1
            ) side
            GROUP BY 1, 2, 3, 4, 5, 6, 7
        ) batch_role
            ON batch_role.Btch_ID = odag1_row.Btch_ID
        GROUP BY 1, 2, 3, 4, 5
    ) record_seen
        ON record_seen.Compare_Nbr = failed_rule.Compare_Nbr
        AND record_seen.Later_Btch_ID = failed_rule.Later_Btch_ID
        AND record_seen.Record_Key = failed_rule.Record_Key
    LEFT JOIN (
        SELECT
            TRIM(run_key) AS Btch_ID,
            CAST(rule_id AS INTEGER) AS Rule_ID
        FROM HSABC_V.gre_results
        WHERE active_ind = 'Y'
            AND UPPER(REGEXP_REPLACE(rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
        GROUP BY 1, 2
    ) rule_run
        ON rule_run.Btch_ID = failed_rule.Later_Btch_ID
        AND rule_run.Rule_ID = failed_rule.Rule_ID
    LEFT JOIN (
        SELECT
            rule_id,
            severity,
            dgr_nbr
        FROM HSABC_V.gre_rules
        QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1
    ) gre_rule
        ON gre_rule.rule_id = failed_rule.Rule_ID
    WHERE failed_rule.Later_Ind = 1
        OR failed_rule.Inside_Ind = 1
        OR record_seen.Later_Ind = 1
) compared
