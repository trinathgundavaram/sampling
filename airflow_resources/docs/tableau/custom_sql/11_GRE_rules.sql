SELECT
    CAST(gre_rule.rule_id AS INTEGER) AS GRE_RULE_ID,
    gre_rule.rule_nm AS GRE_RULE_NM,
    gre_rule.act_ind AS GRE_RULE_ACT_IND,
    gre_rule.rule_group AS GRE_RULE_GROUP,
    gre_rule.seq_no AS GRE_RULE_SEQ_NO,
    CAST(SUBSTR(gre_rule.rule_syntax, 1, 4000) AS VARCHAR(4000)) AS GRE_RULE_SYNTAX,
    gre_rule.element_name AS GRE_RULE_ELEMENT_NAME,
    gre_rule.threshold_pct AS GRE_RULE_THRESHOLD_PCT,
    CAST(UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(gre_rule.severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS GRE_RULE_SEVERITY,
    gre_rule.dgr_nbr AS GRE_RULE_DGR_NBR,
    gre_rule.business_rule AS GRE_RULE_BUSINESS_RULE,
    gre_rule.rule_description AS GRE_RULE_DESCRIPTION
FROM HSABC_V.gre_rules gre_rule
WHERE gre_rule.act_ind = 1
    AND UPPER(REGEXP_REPLACE(gre_rule.rule_group, '[^A-Za-z0-9]', '', 1, 0, 'c')) LIKE 'UMCM1%'
QUALIFY ROW_NUMBER() OVER (PARTITION BY gre_rule.rule_id ORDER BY gre_rule.seq_no DESC) = 1
