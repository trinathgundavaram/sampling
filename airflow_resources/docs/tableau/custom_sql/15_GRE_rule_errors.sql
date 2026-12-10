SELECT
    CAST(gre_error.rule_id AS INTEGER) AS GRE_RULE_ERROR_RULE_ID,
    gre_error.run_key AS GRE_RULE_ERROR_RUN_KEY,
    gre_error.error_type AS GRE_RULE_ERROR_TYPE,
    gre_error.error_message AS GRE_RULE_ERROR_MESSAGE,
    gre_error.occurred_at AS GRE_RULE_ERROR_OCCURRED_DTTS,
    CAST(1 AS INTEGER) AS GRE_RULE_ERROR_CNT
FROM HSABC_V.gre_rule_errors gre_error
WHERE gre_error.active_ind = 'Y'
    AND UPPER(REGEXP_REPLACE(gre_error.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
