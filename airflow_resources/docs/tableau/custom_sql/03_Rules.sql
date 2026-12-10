SELECT CAST(t.Rule_ID AS INTEGER) AS SAMPLING_RULE_ID, t.Rule_Class_Cd AS SAMPLING_RULE_CLASS_CD, t.Seq_Nbr AS SAMPLING_RULE_SEQ_NBR, t.Rule_Nm AS SAMPLING_RULE_NM, t.Rule_Ty AS SAMPLING_RULE_TY, t.Level_Nbr AS SAMPLING_RULE_LEVEL_NBR, t.Parent_Path_Txt AS SAMPLING_RULE_PARENT_PATH_TXT, t.Quota_Cd AS SAMPLING_RULE_QUOTA_CD, t.Quota_Val AS SAMPLING_RULE_QUOTA_VAL, t.Max_Val AS SAMPLING_RULE_MAX_VAL, t.Rule_Desc AS SAMPLING_RULE_DESC, t.Rule_Sql_Txt AS SAMPLING_RULE_SQL_TXT, t.In_Effect AS SAMPLING_RULE_IN_EFFECT
FROM (
SELECT v.Rule_ID, v.Rule_Class_Cd, v.Seq_Nbr, v.Rule_Nm, v.Rule_Ty, v.Level_Nbr, v.Parent_Path_Txt, v.Quota_Cd, v.Quota_Val, v.Max_Val, v.Rule_Desc, v.Active_Ind, v.Eff_Start_Dt, v.Eff_End_Dt, v.Rule_Sql_Txt, v.In_Effect
FROM (
SELECT g.Rule_ID, g.Project_Cd, g.Rule_Class_Cd, g.Seq_Nbr, g.Rule_Nm, g.Rule_Ty, g.Level_Nbr, g.Parent_Path_Txt, g.Quota_Cd, g.Quota_Val, g.Max_Val, g.Rule_Desc, g.Active_Ind, g.Eff_Start_Dt, g.Eff_End_Dt, g.Rule_Sql_Txt, CASE WHEN g.Active_Ind = 1 AND CURRENT_DATE BETWEEN g.Eff_Start_Dt AND g.Eff_End_Dt THEN 'In effect' ELSE 'Not in effect' END AS In_Effect FROM HSLABBOSS.GOVT_RGLTRY_SamplingRule g WHERE (UPPER(REGEXP_REPLACE(g.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM' OR TRIM(g.Project_Cd) = '*')
) v
) t
