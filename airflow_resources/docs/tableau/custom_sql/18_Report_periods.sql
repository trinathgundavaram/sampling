SELECT
    periods.Rp_Run_Ty AS REPORT_PERIOD_RUN_TY,
    periods.Rp_Start_Dt AS REPORT_PERIOD_START_DT,
    periods.Rp_End_Dt AS REPORT_PERIOD_END_DT,
    periods.Rp_Period AS REPORT_PERIOD_LABEL
FROM (
    SELECT
        CAST(report_period.Rc_Run_Ty AS VARCHAR(20)) AS Rp_Run_Ty,
        report_period.Rc_Start_Dt AS Rp_Start_Dt,
        report_period.Rc_End_Dt AS Rp_End_Dt,
        CAST(report_period.Rc_Run_Ty || ' ' || CAST(CAST(report_period.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(report_period.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rp_Period
    FROM (
        SELECT
            TRIM(Btch_ID) AS Rc_Btch_ID,
            UPPER(REGEXP_REPLACE(Run_Ty, '[^A-Za-z0-9]', '', 1, 0, 'c')) AS Rc_Run_Ty,
            MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt,
            MAX(Rpt_End_Dt_Key) AS Rc_End_Dt
        FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
        WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
            AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
        GROUP BY 1, 2
    ) report_period
    GROUP BY 1, 2, 3, 4
    UNION ALL
    SELECT
        'ALL',
        MIN(Rpt_Start_Dt_Key),
        MAX(Rpt_End_Dt_Key),
        'All report periods'
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
    UNION ALL
    SELECT
        'ALL',
        MIN(Rpt_Start_Dt_Key),
        MAX(Rpt_End_Dt_Key),
        'Latest report period'
    FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
    WHERE UPPER(REGEXP_REPLACE(Project_Cd, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'UMCM'
        AND UPPER(REGEXP_REPLACE(Table_Nm, '[^A-Za-z0-9]', '', 1, 0, 'c')) = 'ODAG1'
) periods
