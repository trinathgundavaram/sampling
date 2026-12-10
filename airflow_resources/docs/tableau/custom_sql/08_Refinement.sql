SELECT t.Finding_Ty AS SAMPLING_REFINEMENT_FINDING_TY, t.Finding_Nm AS SAMPLING_REFINEMENT_FINDING_NM, CAST(t.Refine_Rule_ID AS INTEGER) AS SAMPLING_REFINEMENT_RULE_ID, t.Refine_Case_Cnt AS SAMPLING_REFINEMENT_CASE_CNT, t.Finding_Txt AS SAMPLING_REFINEMENT_FINDING_TXT, t.Threshold_Txt AS SAMPLING_REFINEMENT_THRESHOLD_TXT, t.Review_Txt AS SAMPLING_REFINEMENT_REVIEW_TXT, t.Row_Kind AS SAMPLING_REFINEMENT_ROW_KIND, t.Review_Status AS SAMPLING_REFINEMENT_REVIEW_STATUS
FROM (
SELECT v.Refine_ID, v.Finding_Ty, v.Finding_Nm, v.Rule_ID AS Refine_Rule_ID, v.Case_Cnt AS Refine_Case_Cnt, v.Finding_Txt, v.Threshold_Txt, v.Review_By, v.Review_Txt, v.Row_Kind, v.Review_Status
FROM (
SELECT f.Refine_ID, f.Finding_Ty, f.Finding_Nm, f.Rule_ID, f.Case_Cnt, f.Finding_Txt, f.Threshold_Txt, f.Review_By, f.Review_Txt, CASE WHEN UPPER(REGEXP_REPLACE(f.Finding_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('NOTPICKED', 'TOPUP', 'REPLACED') THEN 'Total' ELSE 'Finding' END AS Row_Kind, CASE WHEN f.Review_By IS NULL THEN 'Open' ELSE 'Reviewed' END AS Review_Status FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement f
) v
) t
