SELECT
    gre_result.run_id AS GRE_RESULT_RUN_ID,
    CAST(gre_result.rule_id AS INTEGER) AS GRE_RESULT_RULE_ID,
    gre_result.run_key AS GRE_RESULT_RUN_KEY,
    gre_result.total_records AS GRE_RESULT_TOTAL_RECORDS,
    gre_result.failed_records AS GRE_RESULT_FAILED_RECORDS,
    gre_result.failure_pct AS GRE_RESULT_FAILURE_PCT,
    gre_result.threshold_pct_used AS GRE_RESULT_THRESHOLD_PCT_USED,
    UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(gre_result.status, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS GRE_RESULT_STATUS,
    gre_result.error_message AS GRE_RESULT_ERROR_MESSAGE
FROM HSABC_V.gre_results gre_result
WHERE gre_result.active_ind = 'Y'
    AND UPPER(REGEXP_REPLACE(gre_result.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
