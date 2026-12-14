SELECT
    refinements.Finding_Ty AS SAMPLING_REFINEMENT_FINDING_TY,
    refinements.Finding_Nm AS SAMPLING_REFINEMENT_FINDING_NM,
    CAST(refinements.Refine_Rule_ID AS INTEGER) AS SAMPLING_REFINEMENT_RULE_ID,
    refinements.Refine_Case_Cnt AS SAMPLING_REFINEMENT_CASE_CNT,
    refinements.Finding_Txt AS SAMPLING_REFINEMENT_FINDING_TXT,
    refinements.Threshold_Txt AS SAMPLING_REFINEMENT_THRESHOLD_TXT,
    refinements.Review_Txt AS SAMPLING_REFINEMENT_REVIEW_TXT,
    refinements.Row_Kind AS SAMPLING_REFINEMENT_ROW_KIND,
    refinements.Review_Status AS SAMPLING_REFINEMENT_REVIEW_STATUS
FROM (
    SELECT
        refinement_rows.Refine_ID,
        refinement_rows.Finding_Ty,
        refinement_rows.Finding_Nm,
        refinement_rows.Rule_ID AS Refine_Rule_ID,
        refinement_rows.Case_Cnt AS Refine_Case_Cnt,
        refinement_rows.Finding_Txt,
        refinement_rows.Threshold_Txt,
        refinement_rows.Review_By,
        refinement_rows.Review_Txt,
        refinement_rows.Row_Kind,
        refinement_rows.Review_Status
    FROM (
        SELECT
            refinement.Refine_ID,
            refinement.Finding_Ty,
            refinement.Finding_Nm,
            refinement.Rule_ID,
            refinement.Case_Cnt,
            refinement.Finding_Txt,
            refinement.Threshold_Txt,
            refinement.Review_By,
            refinement.Review_Txt,
            CASE
                WHEN UPPER(REGEXP_REPLACE(refinement.Finding_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) IN ('NOTPICKED', 'TOPUP', 'REPLACED') THEN 'Total'
                ELSE 'Finding'
            END AS Row_Kind,
            CASE WHEN refinement.Review_By IS NULL THEN 'Open' ELSE 'Reviewed' END AS Review_Status
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement refinement
        WHERE UPPER(REGEXP_REPLACE(refinement.Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(refinement.Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        UNION ALL
        SELECT
            CAST(NULL AS VARCHAR(250)) AS Refine_ID,
            'No records' AS Finding_Ty,
            CAST(NULL AS VARCHAR(200)) AS Finding_Nm,
            CAST(NULL AS INTEGER) AS Rule_ID,
            CAST(0 AS INTEGER) AS Case_Cnt,
            'No refinement findings yet' AS Finding_Txt,
            CAST(NULL AS VARCHAR(200)) AS Threshold_Txt,
            CAST(NULL AS VARCHAR(100)) AS Review_By,
            CAST(NULL AS VARCHAR(1000)) AS Review_Txt,
            '-' AS Row_Kind,
            '-' AS Review_Status
        FROM (
            SELECT COUNT(*) AS Row_Cnt
            FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement
            WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
                AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        ) refinement_total
        WHERE refinement_total.Row_Cnt = 0
    ) refinement_rows
) refinements
