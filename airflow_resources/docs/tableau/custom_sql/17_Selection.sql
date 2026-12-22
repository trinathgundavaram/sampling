SELECT
    CAST(TRIM(sample_selection.Run_Key) AS VARCHAR(250)) AS SAMPLE_SELECTION_RUN_KEY,
    CAST(sample_selection.Case_Key AS VARCHAR(1000)) AS SAMPLE_SELECTION_CASE_KEY,
    CAST(sample_selection.Smpl_Run_ID AS VARCHAR(250)) AS SAMPLE_SELECTION_SMPL_RUN_ID,
    sample_selection.Exclusion_Rsn_Txt AS SAMPLE_SELECTION_EXCLUSION_RSN_TXT,
    sample_selection.Selected_Ind AS SAMPLE_SELECTION_SELECTED_IND,
    CASE
        WHEN sample_selection.Excluded_Ind = 1 THEN 'Excluded'
        WHEN sample_selection.Selected_Ind = 1 THEN 'Selected'
        WHEN UPPER(REGEXP_REPLACE(sample_selection.Selection_Stat, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'REPLACED' THEN 'Replaced'
        WHEN UPPER(REGEXP_REPLACE(sample_selection.Selection_Stat, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'SKIPPED' THEN 'Skipped'
        ELSE 'Not selected'
    END AS SAMPLE_SELECTION_SAMPLE_STATUS,
    CASE
        WHEN UPPER(REGEXP_REPLACE(sample_selection.Exclusion_Rsn_Txt, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'SELECTEDINLAST90DAYS' THEN 'Prior selection'
        WHEN COALESCE(sample_selection.Exclusion_Rsn_Txt, '-') = CASE WHEN TRYCAST(SUBSTR(sample_selection.Case_Key, INDEX(sample_selection.Case_Key, '|AUTHZN_REVSN_NUM=') + 18) AS DECIMAL(18,4)) = 1 THEN '-' ELSE 'REVISION' END THEN 'Agrees'
        ELSE 'Differs'
    END AS SAMPLE_SELECTION_EXCLUSION_CHECK,
    CAST(CASE
        WHEN sample_selection.Selected_Ind = 1 THEN 'Selected'
        ELSE COALESCE(sample_selection.Not_Selected_Rsn_Txt, sample_selection.Stat_Rsn_Txt, sample_selection.Exclusion_Rsn_Txt, 'No reason logged')
    END AS VARCHAR(1000)) AS SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT
FROM HSLABBOSS.GOVT_RGLTRY_SampleSelection sample_selection
WHERE UPPER(REGEXP_REPLACE(sample_selection.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
    AND UPPER(REGEXP_REPLACE(sample_selection.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
    AND sample_selection.Curr_Ind = 1
    AND sample_selection.Smpl_Run_ID IN (
        SELECT
            Smpl_Run_ID
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
        WHERE CAST(Start_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    )
