SELECT a.run_id AS GRE_RUN_ID, a.rule_group AS GRE_RUN_RULE_GROUP, a.run_key AS GRE_RUN_KEY, CAST(SUBSTR(a.run_params, 1, 2000) AS VARCHAR(2000)) AS GRE_RUN_PARAMS, a.started_at AS GRE_RUN_STARTED_DTTS, a.status AS GRE_RUN_STATUS, a.total_rules AS GRE_RUN_TOTAL_RULES, a.rules_succeeded AS GRE_RUN_RULES_SUCCEEDED, a.rules_errored AS GRE_RUN_RULES_ERRORED, a.triggered_by AS GRE_RUN_TRIGGERED_BY
FROM HSABC_V.gre_rule_audit a
WHERE UPPER(TRIM(a.rule_group)) LIKE 'ODAG1%'
