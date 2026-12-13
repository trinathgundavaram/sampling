SELECT
    CAST(gre_error.rule_id AS INTEGER) AS GRE_RULE_ERROR_RULE_ID,
    gre_error.run_key AS GRE_RULE_ERROR_RUN_KEY,
    gre_error.error_type AS GRE_RULE_ERROR_TYPE,
    gre_error.error_message AS GRE_RULE_ERROR_MESSAGE,
    gre_error.occurred_at AS GRE_RULE_ERROR_OCCURRED_DTTS,
    CAST(1 AS INTEGER) AS GRE_RULE_ERROR_CNT,
    COALESCE(report_period.Rc_Run_Ty, 'No run type') AS GRE_RULE_ERROR_RPT_RUN_TY,
    COALESCE(report_period.Rc_Run_Ty_Label, '4 No run type') AS GRE_RULE_ERROR_RUN_TY_LABEL
FROM HSABC_V.gre_rule_errors gre_error
LEFT JOIN (
    SELECT
        batch_run_type.Rc_Btch_ID,
        batch_run_type.Rc_Run_Ty,
        CASE INDEX('DLY WKLY MNTH', batch_run_type.Rc_Run_Ty) WHEN 1 THEN '1 ' WHEN 5 THEN '2 ' WHEN 10 THEN '3 ' ELSE '4 ' END || batch_run_type.Rc_Run_Ty AS Rc_Run_Ty_Label
    FROM (
        SELECT
            TRIM(Btch_ID) AS Rc_Btch_ID,
            UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS Rc_Run_Ty
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2
    ) batch_run_type
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY batch_run_type.Rc_Btch_ID
        ORDER BY CASE INDEX('DLY WKLY MNTH', batch_run_type.Rc_Run_Ty) WHEN 1 THEN 1 WHEN 5 THEN 2 WHEN 10 THEN 3 ELSE 4 END, batch_run_type.Rc_Run_Ty
    ) = 1
) report_period
    ON report_period.Rc_Btch_ID = TRIM(gre_error.run_key)
WHERE gre_error.active_ind = 'Y'
    AND UPPER(REGEXP_REPLACE(gre_error.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
