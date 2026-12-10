SELECT p.Rp_Run_Ty AS REPORT_PERIOD_RUN_TY, p.Rp_Start_Dt AS REPORT_PERIOD_START_DT, p.Rp_End_Dt AS REPORT_PERIOD_END_DT, p.Rp_Period AS REPORT_PERIOD_LABEL
FROM (
SELECT CAST(rp.Rc_Run_Ty AS VARCHAR(20)) AS Rp_Run_Ty, rp.Rc_Start_Dt AS Rp_Start_Dt, rp.Rc_End_Dt AS Rp_End_Dt, CAST(rp.Rc_Run_Ty || ' ' || CAST(CAST(rp.Rc_Start_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) || ' to ' || CAST(CAST(rp.Rc_End_Dt AS FORMAT 'YYYY-MM-DD') AS CHAR(10)) AS VARCHAR(60)) AS Rp_Period, CAST(COUNT(*) AS INTEGER) AS Rp_Batch_Cnt
FROM (SELECT TRIM(Btch_ID) AS Rc_Btch_ID, UPPER(TRIM(Run_Ty)) AS Rc_Run_Ty, MIN(Rpt_Start_Dt_Key) AS Rc_Start_Dt, MAX(Rpt_End_Dt_Key) AS Rc_End_Dt FROM HSLABBOSS.GOVT_RGLTRY_RequestControl WHERE UPPER(TRIM(Project_Cd)) = 'UMCM' AND UPPER(TRIM(Table_Nm)) = 'ODAG1' GROUP BY 1, 2) rp
GROUP BY 1, 2, 3, 4
UNION ALL
SELECT 'ALL', MIN(Rpt_Start_Dt_Key), MAX(Rpt_End_Dt_Key), 'All report periods', CAST(COUNT(DISTINCT Btch_ID) AS INTEGER)
FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
WHERE UPPER(TRIM(Project_Cd)) = 'UMCM' AND UPPER(TRIM(Table_Nm)) = 'ODAG1'
UNION ALL
SELECT 'ALL', MIN(Rpt_Start_Dt_Key), MAX(Rpt_End_Dt_Key), 'Latest report period', CAST(0 AS INTEGER)
FROM HSLABBOSS.GOVT_RGLTRY_RequestControl
WHERE UPPER(TRIM(Project_Cd)) = 'UMCM' AND UPPER(TRIM(Table_Nm)) = 'ODAG1'
) p
