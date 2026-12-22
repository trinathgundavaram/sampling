SELECT
    refinement.Finding_Ty AS SAMPLING_REFINEMENT_FINDING_TY,
    refinement.Finding_Nm AS SAMPLING_REFINEMENT_FINDING_NM,
    CAST(refinement.Rule_ID AS INTEGER) AS SAMPLING_REFINEMENT_RULE_ID,
    refinement.Case_Cnt AS SAMPLING_REFINEMENT_CASE_CNT,
    refinement.Finding_Txt AS SAMPLING_REFINEMENT_FINDING_TXT,
    refinement.Threshold_Txt AS SAMPLING_REFINEMENT_THRESHOLD_TXT,
    refinement.Review_Txt AS SAMPLING_REFINEMENT_REVIEW_TXT,
    CAST(CASE WHEN UPPER(OTRANSLATE(refinement.Finding_Ty, ' -_/&.,()', '')) IN ('NOTPICKED', 'TOPUP', 'REPLACED') THEN 'Total' ELSE 'Finding' END AS VARCHAR(20)) AS SAMPLING_REFINEMENT_ROW_KIND,
    CAST(CASE WHEN refinement.Review_By IS NULL THEN 'Open' ELSE 'Reviewed' END AS VARCHAR(20)) AS SAMPLING_REFINEMENT_REVIEW_STATUS
FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement refinement
WHERE UPPER(OTRANSLATE(refinement.Project_Cd, ' -_/&.,()', '')) = 'UMCM'
    AND UPPER(OTRANSLATE(refinement.Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
    AND CAST(refinement.Report_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
UNION ALL
SELECT
    'No records',
    CAST(NULL AS VARCHAR(200)),
    CAST(NULL AS INTEGER),
    CAST(0 AS INTEGER),
    'No refinement findings yet',
    CAST(NULL AS VARCHAR(200)),
    CAST(NULL AS VARCHAR(1000)),
    '-',
    '-'
FROM (
    SELECT
        COUNT(*) AS Row_Cnt
    FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement
    WHERE UPPER(OTRANSLATE(Project_Cd, ' -_/&.,()', '')) = 'UMCM'
        AND UPPER(OTRANSLATE(Table_Nm, ' -_/&.,()', '')) = 'ODAG1'
        AND CAST(Report_Dtts AS DATE) BETWEEN ADD_MONTHS(CURRENT_DATE - (EXTRACT(DAY FROM CURRENT_DATE) - 1), -13) AND DATE '9999-12-31'
) refinement_total
WHERE refinement_total.Row_Cnt = 0
