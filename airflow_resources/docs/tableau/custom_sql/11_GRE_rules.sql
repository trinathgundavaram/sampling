SELECT CAST(r.rule_id AS INTEGER) AS GRE_RULE_ID, r.rule_nm AS GRE_RULE_NM, r.act_ind AS GRE_RULE_ACT_IND, r.rule_group AS GRE_RULE_GROUP, r.seq_no AS GRE_RULE_SEQ_NO, CAST(SUBSTR(r.rule_syntax, 1, 4000) AS VARCHAR(4000)) AS GRE_RULE_SYNTAX, r.element_name AS GRE_RULE_ELEMENT_NAME, r.threshold_pct AS GRE_RULE_THRESHOLD_PCT, r.severity AS GRE_RULE_SEVERITY, r.dgr_nbr AS GRE_RULE_DGR_NBR, r.issue_category_name AS GRE_RULE_ISSUE_CATEGORY, r.business_rule AS GRE_RULE_BUSINESS_RULE, r.rule_description AS GRE_RULE_DESCRIPTION
FROM HSABC_V.gre_rules r
WHERE UPPER(TRIM(r.rule_group)) LIKE 'UMCM1%'
