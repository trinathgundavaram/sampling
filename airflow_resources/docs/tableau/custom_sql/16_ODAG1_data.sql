SELECT
    CAST(TRIM(odag1.BTCH_ID) AS VARCHAR(250)) AS UNIVERSE_ODAG1_BTCH_ID,
    odag1.AUTHZN_ID AS UNIVERSE_ODAG1_AUTHZN_ID,
    odag1.SRC_DATA_KEY AS UNIVERSE_ODAG1_SRC_DATA_KEY,
    odag1.MBR_FRST_NM AS UNIVERSE_ODAG1_MBR_FRST_NM,
    odag1.MBR_LAST_NM AS UNIVERSE_ODAG1_MBR_LAST_NM,
    odag1.MBR_ID AS UNIVERSE_ODAG1_MBR_ID,
    odag1.CNTRCT_NUM AS UNIVERSE_ODAG1_CNTRCT_NUM,
    odag1.PBP_NUM AS UNIVERSE_ODAG1_PBP_NUM,
    odag1.FDR_NM AS UNIVERSE_ODAG1_FDR_NM,
    odag1.AUTHZN_REQ_DT AS UNIVERSE_ODAG1_AUTHZN_REQ_DT,
    odag1.AUTHZN_REQ_DT_TM AS UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM,
    odag1.AOR_NOTFTN_RCPT_DT AS UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT,
    odag1.AOR_NOTFTN_RCPT_DT_TM AS UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM,
    odag1.DETRMTN_NOTFTN_DT AS UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT,
    odag1.DETRMTN_NOTFTN_DT_TM AS UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM,
    odag1.MBR_ORAL_NOTFTN_DT AS UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT,
    odag1.MBR_ORAL_NOTFTN_DT_TM AS UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM,
    odag1.MBR_WRTN_NOTFTN_DT AS UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT,
    odag1.MBR_WRTN_NOTFTN_DT_TM AS UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM,
    odag1.PROV_WRTN_NOTFTN_DT AS UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT,
    odag1.EFFUATION_DT AS UNIVERSE_ODAG1_EFFUATION_DT,
    odag1.AUTHZN_REQ_DETRMTN_TY AS UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY,
    odag1.AUTHZN_REQ_STD_OR_EXPDT_IND AS UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND,
    odag1.AUTHZN_REQ_EXPDT_PROCS_STD_IND AS UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND,
    odag1.TIMEFRAME_EXT_IND AS UNIVERSE_ODAG1_TIMEFRAME_EXT_IND,
    odag1.PART_B_DRUG_REQ_IND AS UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND,
    odag1.REQSTR_TY_CD AS UNIVERSE_ODAG1_REQSTR_TY_CD,
    odag1.ISS_DESC AS UNIVERSE_ODAG1_ISS_DESC,
    odag1.REQ_DENY_FOR_LACK_OF_MED_NECTY_IND AS UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND,
    odag1.SVC_CTGRY_CD AS UNIVERSE_ODAG1_SVC_CTGRY_CD,
    odag1.AUTHZN_STAT_RSN_DESC AS UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC,
    odag1.AUTHZN_STAT_RSN AS UNIVERSE_ODAG1_AUTHZN_STAT_RSN,
    odag1.REQ_PROV_TY AS UNIVERSE_ODAG1_REQ_PROV_TY,
    odag1.SVC_PROV_TY AS UNIVERSE_ODAG1_SVC_PROV_TY,
    odag1.CPT_PROC_CD AS UNIVERSE_ODAG1_CPT_PROC_CD,
    odag1.DISCHRG_ICD_DIAG_CD AS UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD,
    odag1.AUTHZN_REVW_TY AS UNIVERSE_ODAG1_AUTHZN_REVW_TY,
    odag1.AUTHZN_REVSN_NUM AS UNIVERSE_ODAG1_AUTHZN_REVSN_NUM,
    odag1.UNVRS_VRSN_CD AS UNIVERSE_ODAG1_UNVRS_VRSN_CD,
    odag1.FILE_NM AS UNIVERSE_ODAG1_FILE_NM,
    odag1.ETL_LOAD_DT_TM AS UNIVERSE_ODAG1_ETL_LOAD_DT_TM,
    odag1.ETL_LAST_UPDT_DT_TM AS UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM,
    CAST(REGEXP_REPLACE(TRIM(CAST(odag1.SRC_DATA_KEY AS VARCHAR(40))), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(40)) AS UNIVERSE_ODAG1_SRC_DATA_KEY_TXT,
    CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS UNIVERSE_ODAG1_RUN_TY,
    TRYCAST(OREPLACE(TRIM(odag1.AUTHZN_REQ_DT), '/', '-') AS DATE) AS UNIVERSE_ODAG1_REQUEST_DT,
    TRYCAST(OREPLACE(TRIM(odag1.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) AS UNIVERSE_ODAG1_DETERMINATION_DT,
    report_period.Rc_Start_Dt AS UNIVERSE_ODAG1_RPT_START_DT,
    report_period.Rc_End_Dt AS UNIVERSE_ODAG1_RPT_END_DT,
    report_period.Rc_Version AS UNIVERSE_ODAG1_RPT_VERSION,
    report_period.Rc_Req_Dt AS UNIVERSE_ODAG1_REQ_DT,
    CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS UNIVERSE_ODAG1_RPT_PERIOD,
    CAST('AUTHZN_ID=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_ID AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') || '|AUTHZN_REVSN_NUM=' || REGEXP_REPLACE(TRIM(CAST(odag1.AUTHZN_REVSN_NUM AS VARCHAR(100))), '[.]0*$', '', 1, 0, 'c') AS VARCHAR(250)) AS UNIVERSE_ODAG1_RECORD_KEY,
    CAST(CASE INDEX('DLY WKLY MNTH', REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')) WHEN 1 THEN '1 ' WHEN 5 THEN '2 ' WHEN 10 THEN '3 ' ELSE '4 ' END || REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS UNIVERSE_ODAG1_RUN_TY_LABEL,
    CASE
        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'APPROVED' THEN 'Approved'
        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DENIED' THEN 'Denied'
        WHEN UPPER(REGEXP_REPLACE(odag1.AUTHZN_REQ_DETRMTN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DISMISSED' THEN 'Dismissed'
        WHEN COALESCE(TRIM(odag1.AUTHZN_REQ_DETRMTN_TY), '') = '' THEN 'Missing'
        ELSE 'Other'
    END AS UNIVERSE_ODAG1_DETERMINATION,
    CASE UPPER(TRIM(odag1.AUTHZN_REQ_STD_OR_EXPDT_IND))
        WHEN 'E' THEN 'Expedited'
        WHEN 'S' THEN 'Standard'
        ELSE 'Unknown'
    END AS UNIVERSE_ODAG1_PROCESSING,
    CASE
        WHEN UPPER(REGEXP_REPLACE(odag1.Issue_Request_Type, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
        ELSE CASE UPPER(TRIM(odag1.AUTHZN_REQ_STD_OR_EXPDT_IND)) WHEN 'E' THEN 'Expedited' WHEN 'S' THEN 'Standard' ELSE 'Unknown' END
    END AS UNIVERSE_ODAG1_REQUEST_TYPE,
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
    END AS UNIVERSE_ODAG1_SERVICE_AREA,
    CASE
        WHEN UPPER(REGEXP_REPLACE(odag1.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'NONPAR' THEN 'Out of network'
        WHEN UPPER(REGEXP_REPLACE(odag1.SVC_PROV_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'PAR' THEN 'In network'
        ELSE 'Unknown'
    END AS UNIVERSE_ODAG1_NETWORK,
    TRYCAST(OREPLACE(TRIM(odag1.DETRMTN_NOTFTN_DT), '/', '-') AS DATE) - TRYCAST(OREPLACE(TRIM(odag1.AUTHZN_REQ_DT), '/', '-') AS DATE) AS UNIVERSE_ODAG1_DECISION_DAYS,
    CAST(CASE INDEX('DLY WKLY MNTH', report_period.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 WHEN 10 THEN 3 ELSE 4 END * 100000 + report_period.Rc_Report_Nbr AS INTEGER) AS UNIVERSE_ODAG1_REPORT_RANK,
    CAST(CASE WHEN report_period.Rc_Load_Nbr = 1 THEN 1 ELSE 0 END AS INTEGER) AS UNIVERSE_ODAG1_NEWEST_LOAD_IND,
    CAST(report_period.Rc_Period_Batches AS INTEGER) AS UNIVERSE_ODAG1_PERIOD_BATCHES,
    CAST(report_period.Rc_Days_Back AS INTEGER) AS UNIVERSE_ODAG1_DAYS_BACK
FROM (
    SELECT
        odag1_source.*,
        TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 1)) AS Issue_Request_Type,
        TRIM(STRTOK(NULLIF(TRIM(odag1_source.ISS_DESC), ''), ',', 2)) AS Issue_Type_Detail
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_source
    WHERE UPPER(TRIM(odag1_source.ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(odag1_source.ETL_IS_DEL_IND)) = 'N'
) odag1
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
            batch_list.Rc_Run_Ty,
            batch_list.Load_Dtts,
            request_period.Rc_Start_Dt,
            request_period.Rc_End_Dt,
            request_period.Rc_Version,
            request_period.Rc_Req_Dt
        FROM (
            SELECT
                TRIM(odag1_batch.BTCH_ID) AS Rc_Btch_ID,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1_batch.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Rc_Run_Ty,
                MAX(odag1_batch.ETL_LOAD_DT_TM) AS Load_Dtts
            FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 odag1_batch
            WHERE UPPER(TRIM(odag1_batch.ETL_IS_CURR_IND)) = 'Y'
                AND UPPER(TRIM(odag1_batch.ETL_IS_DEL_IND)) = 'N'
            GROUP BY 1, 2
        ) batch_list
        LEFT JOIN (
            SELECT
                TRIM(Btch_ID) AS Period_Btch_ID,
                CAST(REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c') AS VARCHAR(50)) AS Period_Run_Ty,
                MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
                MAX(Rpt_End_Dt_Key) AS Rc_End_Dt,
                MAX(Rpt_Version) AS Rc_Version,
                MIN(Req_Dt_Key) AS Rc_Req_Dt
            FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
            GROUP BY 1, 2
        ) request_period
            ON request_period.Period_Btch_ID = batch_list.Rc_Btch_ID
            AND request_period.Period_Run_Ty = batch_list.Rc_Run_Ty
        WHERE COALESCE(request_period.Rc_End_Dt, CAST(batch_list.Load_Dtts AS DATE), CURRENT_DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    ) batch_dates
) report_period
    ON report_period.Rc_Btch_ID = TRIM(odag1.BTCH_ID)
    AND report_period.Rc_Run_Ty = REGEXP_REPLACE(OREPLACE(OREPLACE(OREPLACE(UPPER(REGEXP_REPLACE(odag1.RUN_TY, '[^A-Za-z0-9]', '', 1, 0, 'c')), 'DAI', 'D'), 'WEE', 'W'), 'ADHOC', 'ADH'), '^(MONTHLY|MONTH|MNTHLY|MNT)$', 'MNTH', 1, 0, 'c')
