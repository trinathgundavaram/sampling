SELECT
    gre_audit.run_id AS GRE_RUN_ID,
    gre_audit.rule_group AS GRE_RUN_RULE_GROUP,
    gre_audit.run_key AS GRE_RUN_KEY,
    CAST(SUBSTR(gre_audit.run_params, 1, 2000) AS VARCHAR(2000)) AS GRE_RUN_PARAMS,
    gre_audit.started_at AS GRE_RUN_STARTED_DTTS,
    UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(gre_audit.status, ' *- *', ' - ', 1, 0, 'c'), ' +', ' ', 1, 0, 'c'))) AS GRE_RUN_STATUS,
    gre_audit.total_rules AS GRE_RUN_TOTAL_RULES,
    gre_audit.rules_succeeded AS GRE_RUN_RULES_SUCCEEDED,
    gre_audit.rules_errored AS GRE_RUN_RULES_ERRORED,
    gre_audit.triggered_by AS GRE_RUN_TRIGGERED_BY
FROM HSABC_V.gre_rule_audit gre_audit
WHERE UPPER(REGEXP_REPLACE(gre_audit.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
