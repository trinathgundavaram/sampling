SELECT
    CAST(sampling_rule.Rule_ID AS INTEGER) AS SAMPLING_RULE_ID,
    sampling_rule.Rule_Class_Cd AS SAMPLING_RULE_CLASS_CD,
    sampling_rule.Seq_Nbr AS SAMPLING_RULE_SEQ_NBR,
    sampling_rule.Rule_Nm AS SAMPLING_RULE_NM,
    sampling_rule.Rule_Ty AS SAMPLING_RULE_TY,
    sampling_rule.Level_Nbr AS SAMPLING_RULE_LEVEL_NBR,
    sampling_rule.Parent_Path_Txt AS SAMPLING_RULE_PARENT_PATH_TXT,
    sampling_rule.Quota_Cd AS SAMPLING_RULE_QUOTA_CD,
    sampling_rule.Quota_Val AS SAMPLING_RULE_QUOTA_VAL,
    sampling_rule.Max_Val AS SAMPLING_RULE_MAX_VAL,
    sampling_rule.Rule_Desc AS SAMPLING_RULE_DESC,
    sampling_rule.Rule_Sql_Txt AS SAMPLING_RULE_SQL_TXT,
    CASE
        WHEN sampling_rule.Active_Ind = 1 AND CURRENT_DATE BETWEEN sampling_rule.Eff_Start_Dt AND sampling_rule.Eff_End_Dt THEN 'In effect'
        ELSE 'Not in effect'
    END AS SAMPLING_RULE_IN_EFFECT
FROM HSLABBOSS.GOVT_RGLTRY_SamplingRule sampling_rule
WHERE UPPER(OTRANSLATE(sampling_rule.Project_Cd, ' -_/&.,()', '')) = 'UMCM'
    OR TRIM(sampling_rule.Project_Cd) = '*'
