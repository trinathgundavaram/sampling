SELECT
    CAST(TRIM(sample_case.SMPL_RUN_KEY) AS VARCHAR(250)) AS SAMPLE_SMPL_RUN_KEY,
    sample_case.SMPL_ORDER_NBR AS SAMPLE_SMPL_ORDER_NBR,
    sample_case.SMPL_STRATUM_PATH AS SAMPLE_SMPL_STRATUM_PATH,
    sample_case.Case_Key AS SAMPLE_CASE_KEY,
    CASE
        WHEN sample_case.Status_Txt = 'CONCURRENTREVIEW' THEN 'Concurrent Review'
        WHEN sample_case.Request_Txt = 'DRUGSBIOLOGICSPARTB' THEN 'Part B'
        WHEN sample_case.Request_Txt LIKE 'BEHAVIORALHEALTH%' THEN 'BH'
        WHEN sample_case.Request_Txt = 'OUTPATIENT' THEN CASE
            WHEN sample_case.Detail_Txt = 'BEHAVIORALHEALTH' THEN 'BH'
            WHEN sample_case.Detail_Txt LIKE 'DURABLEMEDICALEQUIPMENT%' THEN 'DME'
            WHEN sample_case.Detail_Txt = 'HOMEHEALTHSERVICES' THEN 'HHC'
            ELSE 'OP Medical'
        END
        WHEN sample_case.Request_Txt = 'INPATIENT' THEN CASE
            WHEN sample_case.Detail_Txt IN ('REHAB', 'LTAC') OR sample_case.Detail_Txt LIKE 'SNF%' THEN 'IP PAC'
            ELSE 'IP Medical'
        END
        ELSE 'OTHER'
    END AS SAMPLE_FUNCTIONAL_AREA,
    CASE sample_case.Decision_Txt
        WHEN 'APPROVED' THEN 'Approved'
        WHEN 'DENIED' THEN 'Denied'
        WHEN 'DISMISSED' THEN 'Dismissed'
        WHEN '' THEN 'Missing'
        ELSE 'Other'
    END AS SAMPLE_DETERMINATION,
    CASE UPPER(TRIM(sample_case.AUTHZN_REQ_STD_OR_EXPDT_IND)) WHEN 'E' THEN 'Expedited' WHEN 'S' THEN 'Standard' ELSE 'Unknown' END AS SAMPLE_PROCESSING,
    CASE sample_case.Provider_Txt WHEN 'NONPAR' THEN 'Out of network' WHEN 'PAR' THEN 'In network' ELSE 'Unknown' END AS SAMPLE_NETWORK,
    NULLIF(OREPLACE(sample_case.CPT_PROC_CD, ' ', ''), '') AS SAMPLE_CPT_LIST,
    1 AS SAMPLE_CASE_CNT,
    CAST(UPPER(TRIM(COALESCE(sample_selection.Selection_Stat, 'SELECTED'))) AS VARCHAR(100)) AS SAMPLE_CASE_SELECTION_STAT,
    sample_selection.Stat_Rsn_Txt AS SAMPLE_RSN_TXT,
    report_period.Rc_Start_Dt AS SAMPLE_RPT_START_DT,
    report_period.Rc_End_Dt AS SAMPLE_RPT_END_DT,
    CAST(CASE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50)) AS SAMPLE_RPT_RUN_TY,
    sampling_run.Target_Cnt AS SAMPLE_TARGET_CNT
FROM (
    SELECT
        odag1_sample.BTCH_ID,
        odag1_sample.SMPL_RUN_ID,
        odag1_sample.SMPL_RUN_KEY,
        odag1_sample.SMPL_ORDER_NBR,
        odag1_sample.SMPL_STRATUM_PATH,
        odag1_sample.AUTHZN_REQ_STD_OR_EXPDT_IND,
        odag1_sample.CPT_PROC_CD,
        CAST('AUTHZN_ID=' || COALESCE(TRIM(TRAILING FROM CAST(odag1_sample.AUTHZN_ID AS VARCHAR(100))), 'NULL') || '|SRC_DATA_KEY=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_sample.SRC_DATA_KEY AS VARCHAR(40)))), 'NULL') || '|AUTHZN_REVSN_NUM=' || COALESCE(TRIM(TRAILING '.' FROM TRIM(CAST(odag1_sample.AUTHZN_REVSN_NUM AS VARCHAR(40)))), 'NULL') AS VARCHAR(1000)) AS Case_Key,
        CAST(COALESCE(UPPER(OTRANSLATE(odag1_sample.AUTHZN_REQ_DETRMTN_TY, ' -_/&.,()', '')), '') AS VARCHAR(100)) AS Decision_Txt,
        CAST(UPPER(OTRANSLATE(odag1_sample.AUTHZN_STAT_RSN, ' -_/&.,()', '')) AS VARCHAR(200)) AS Status_Txt,
        CAST(UPPER(OTRANSLATE(STRTOK(odag1_sample.ISS_DESC, ',', 1), ' -_/&.,()', '')) AS VARCHAR(200)) AS Request_Txt,
        CAST(UPPER(OTRANSLATE(STRTOK(odag1_sample.ISS_DESC, ',', 2), ' -_/&.,()', '')) AS VARCHAR(200)) AS Detail_Txt,
        CAST(UPPER(OTRANSLATE(odag1_sample.SVC_PROV_TY, ' -_/&.,()', '')) AS VARCHAR(100)) AS Provider_Txt
    FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1_Sample odag1_sample
    WHERE UPPER(TRIM(odag1_sample.ETL_IS_CURR_IND)) = 'Y'
        AND UPPER(TRIM(odag1_sample.ETL_IS_DEL_IND)) = 'N'
        AND odag1_sample.SMPL_RUN_ID IN (
            SELECT
                Smpl_Run_ID
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
            WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
                AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
                AND CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
        )
) sample_case
JOIN HSLABBOSS.GOVT_RGLTRY_SamplingRun sampling_run
    ON sampling_run.Smpl_Run_ID = sample_case.SMPL_RUN_ID
    AND sampling_run.Curr_Ind = 1
LEFT JOIN HSLABBOSS.GOVT_RGLTRY_SampleSelection sample_selection
    ON sample_selection.Smpl_Run_ID = sample_case.SMPL_RUN_ID
    AND sample_selection.Case_Key = sample_case.Case_Key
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
    ON report_period.Rc_Btch_ID = TRIM(sample_case.BTCH_ID)
    AND report_period.Rc_Run_Ty = CAST(CASE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' WHEN 'ADHOC' THEN 'ADH' ELSE UPPER(OTRANSLATE(sampling_run.Run_Ty, ' -_/&.,()', '')) END AS VARCHAR(50))
WHERE COALESCE(report_period.Rc_End_Dt, CAST(sampling_run.Start_Dtts AS DATE)) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
