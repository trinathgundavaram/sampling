SELECT
    retention.Object_Nm AS RETENTION_OBJECT_NM,
    retention.Data_Year AS RETENTION_DATA_YEAR,
    retention.Row_Cnt AS RETENTION_ROW_CNT
FROM (
    SELECT
        retention_rows.Object_Nm,
        retention_rows.Data_Year,
        retention_rows.Row_Cnt
    FROM (
        SELECT
            CAST('Universe ODAG1 (current rows)' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM ETL_LOAD_DT_TM) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1
        WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Sample (current rows)' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM SMPL_CYCLE_DT) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1_Sample
        WHERE UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y'
            AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Sample runs' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM As_Of_Dt_Key) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRun
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Selection rows (candidates)' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM Smpl_Cycle_Dt_Key) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SampleSelection
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Run figures' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM As_Of_Dt_Key) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRunStat
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Revalidations' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM As_Of_Dt_Key) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRevalidation
        GROUP BY 1, 2
        UNION ALL
        SELECT
            CAST('Refinement rows' AS VARCHAR(60)) AS Object_Nm,
            CAST(EXTRACT(YEAR FROM Window_End_Dt) AS INTEGER) AS Data_Year,
            CAST(COUNT(*) AS BIGINT) AS Row_Cnt
        FROM HSLABBOSS.GOVT_RGLTRY_SamplingRefinement
        GROUP BY 1, 2
    ) retention_rows
) retention
