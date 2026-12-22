SELECT
    CAST(TRIM(gre_result.run_key) AS VARCHAR(250)) AS RUN_TYPE_COMPARE_RUN_BTCH_ID,
    TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(gre_result.rule_id AS VARCHAR(50)))) AS INTEGER) AS RUN_TYPE_COMPARE_RUN_RULE_ID,
    1 AS RUN_TYPE_COMPARE_RULE_RUN_IND
FROM HSABC_V.gre_results gre_result
WHERE gre_result.active_ind = 'Y'
    AND UPPER(OTRANSLATE(gre_result.rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'
    AND TRIM(gre_result.run_key) IN (
        SELECT
            TRIM(Btch_ID)
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
            AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
            AND Rpt_End_Dt_Key BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
    )
GROUP BY 1, 2
