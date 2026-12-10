SELECT
    CAST(rules.Rule_ID AS INTEGER) AS SAMPLING_RULE_ID,
    rules.Rule_Class_Cd AS SAMPLING_RULE_CLASS_CD,
    rules.Seq_Nbr AS SAMPLING_RULE_SEQ_NBR,
    rules.Rule_Nm AS SAMPLING_RULE_NM,
    rules.Rule_Ty AS SAMPLING_RULE_TY,
    rules.Level_Nbr AS SAMPLING_RULE_LEVEL_NBR,
    rules.Parent_Path_Txt AS SAMPLING_RULE_PARENT_PATH_TXT,
    rules.Quota_Cd AS SAMPLING_RULE_QUOTA_CD,
    rules.Quota_Val AS SAMPLING_RULE_QUOTA_VAL,
    rules.Max_Val AS SAMPLING_RULE_MAX_VAL,
    rules.Rule_Desc AS SAMPLING_RULE_DESC,
    rules.Rule_Sql_Txt AS SAMPLING_RULE_SQL_TXT,
    rules.In_Effect AS SAMPLING_RULE_IN_EFFECT
FROM (
    SELECT
        rule_rows.Rule_ID,
        rule_rows.Rule_Class_Cd,
        rule_rows.Seq_Nbr,
        rule_rows.Rule_Nm,
        rule_rows.Rule_Ty,
        rule_rows.Level_Nbr,
        rule_rows.Parent_Path_Txt,
        rule_rows.Quota_Cd,
        rule_rows.Quota_Val,
        rule_rows.Max_Val,
        rule_rows.Rule_Desc,
        rule_rows.Active_Ind,
        rule_rows.Eff_Start_Dt,
        rule_rows.Eff_End_Dt,
        rule_rows.Rule_Sql_Txt,
        rule_rows.In_Effect
    FROM (
        SELECT
            sampling_rule.Rule_ID,
            sampling_rule.Project_Cd,
            sampling_rule.Rule_Class_Cd,
            sampling_rule.Seq_Nbr,
            sampling_rule.Rule_Nm,
            sampling_rule.Rule_Ty,
            sampling_rule.Level_Nbr,
            sampling_rule.Parent_Path_Txt,
            sampling_rule.Quota_Cd,
            sampling_rule.Quota_Val,
            sampling_rule.Max_Val,
            sampling_rule.Rule_Desc,
            sampling_rule.Active_Ind,
            sampling_rule.Eff_Start_Dt,
            sampling_rule.Eff_End_Dt,
            sampling_rule.Rule_Sql_Txt,
            CASE
                WHEN sampling_rule.Active_Ind = 1 AND CURRENT_DATE BETWEEN sampling_rule.Eff_Start_Dt AND sampling_rule.Eff_End_Dt THEN 'In effect'
                ELSE 'Not in effect'
            END AS In_Effect
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRule sampling_rule
        WHERE (UPPER(REGEXP_REPLACE(sampling_rule.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM' OR TRIM(sampling_rule.Project_Cd) = '*')
    ) rule_rows
) rules
