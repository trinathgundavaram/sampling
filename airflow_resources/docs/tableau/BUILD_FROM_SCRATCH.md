# ODAG1 Sampling dashboard: build it from scratch in Tableau

The workbook `ODAG1_Sampling_Dashboard.twb` (in this folder) is already built: three data sources (**ODAG1 Sampling** with 16 tables, **ODAG1 Retention** with the Retention table and **ODAG1 Report periods**, which fills the report period drop-downs), 13 parameters, 37 calculated fields, 32 worksheets and **7 dashboards**: **0 Start here** plus the 6 dashboards below. Every worksheet is hidden, so only the dashboards show as tabs. The workbook opens on **0 Start here**, which holds only text and runs no queries. This guide is what is inside it, step by step, so you can check it or build the same thing by hand.

**Quick start: use the ready workbook**

1. Pull the repository (Part 1, step 1) and open `ODAG1_Sampling_Dashboard.twb` in Tableau Desktop.
2. Tableau asks you to sign in to Teradata. The file says `TERADATA_SERVER` instead of the real server name: click **Edit connection** (or go to the **Data Source** tab, click the Teradata connection, **Edit Connection...**), type the server, your user name and password, **Sign In**.
3. The workbook opens on **0 Start here**. Stay there and make the extract first: **Data > ODAG1 Sampling > Extract Data...**, **Data Storage: Logical Tables**, **Number of Rows: All rows**, **Extract**, and save the `.hyper` file in your Documents folder. Do the same for **ODAG1 Retention** and **ODAG1 Report periods**. Tableau runs each of the 18 queries once. On a live connection every sheet and filter sends its own query to Teradata, and a dashboard can take 30 minutes or more. If you opened a dashboard by mistake and a **Processing request** box appears, click **Cancel** and go back to **0 Start here**. Then publish it (Part 7).
4. Add the click actions by hand (Part 6). The file has no actions, buttons or dynamic drop-down lists yet: those are easiest to add in Tableau. Make the **Run type**, **Report period**, **Report from** and **Report to** lists read RequestControl as in Part 3.
5. Optional: make the **GRE run** drop-down list the runs (Part 3, *Optional*).
6. Click the **0 Start here** tab, then **File > Save**, so the workbook opens there next time. Before putting it back in git, take the server name out (Part 7, step 11).

If a sheet shows a red error after you sign in, open it (right-click the dashboard item, **Go to Sheet**) and compare its pills with its step in Part 4.

To build it yourself instead, follow every part in order. Part 4 builds the workbook in 17 steps, one table at a time, starting with the dashboard that needs the fewest tables. After each step every sheet you have built works, so a problem shows up in the step that caused it. If the ready workbook gives error 2805CF18 or opens with blank sheets, build it by hand this way. `BUILD_COMPLETE_WORKBOOK.md` builds the same workbook part by part (all tables first, then parameters, fields, sheets, dashboards) and lists every relationship with its join condition in its section 2.3.

Nothing is created in Teradata: Tableau only reads. The sampling tables, the ODAG1 table and GOVT_RGLTRY_RequestControl are read from **HSLABBOSS**; the GRE rules engine tables from **HSABC_V**.

When building by hand, follow the parts in order and type every name exactly as written, because the calculated fields refer to fields and parameters by name.

## Contents

1. Before you start
2. Connect (2.4: if the relationships stay red; 2.5: weekly today, other run types later)
3. The parameters
4. Build it in 17 steps, one table at a time
5. The 0 Start here dashboard
6. The actions (links between sheets)
7. Publish, hide the sheets and check
8. What each requirement uses

The dashboards:

| Dashboard | What it shows | Requirements |
|---|---|---|
| 0 Start here | Text only: how to make and refresh the extract. The workbook opens here and runs no queries | none |
| 1 Overview | Everything together: universe, risk and sample KPIs and their trends; a click opens the detail | Everything together: the universe (requirement 1), its risks and errors (requirement 2) and the weekly sample (requirement 4), with trends. |
| 2 Universe data | Every current ODAG1 row for up to 10 years: KPIs, pulls with report periods, a slice-and-dice table and every row and column | Requirement 1 (1.01 to 1.03): every current ODAG1 row for up to 10 years, by run type and report period, sliced by any two fields. |
| 3 Universe risks and errors | GRE rule results, risks and errors with the full ODAG1 record of whatever you click, GRE runs, errors and rules | Requirement 2 (2.01 to 2.06): GRE rule results, risks and errors by rule, result type, category, risk and priority, the full ODAG1 record, GRE runs, errors and rules. |
| 4 Weekly sample | The weekly sample for one report period: KPIs, mix, targets and caps, the engine's checks, prioritized case list, ODAG1 record | Requirement 4 (4.01, 4.03): the weekly sample, prioritized cases, functional area, clinical auditor, the engine's universe checks and 10.02 targets and caps. |
| 5 Sample metrics and CPT trends | Universe to sample, CPT codes and CPT trends, sample, universe, run and engine check trends with aberration alerts | Requirements 4 and 7 (4.01, 4.02, 7.02 to 7.04): universe to sample, CPT codes and their trends, aberrations over the alert threshold. |
| 6 Operations and configuration | Sampling runs, batches, revalidation, refinement, retention and the sampling configuration | Requirements 3, 6, 8, 9 and 10: runs on schedule, batches, revalidation and sign-off, refinement, 10-year retention and the sampling configuration. |
| 7 Rule exceptions | Every exception of one GRE rule, with every column of its record from ODAG1 data | Opened from a rule on 3 Universe risks and errors |

## Part 1: Before you start

1. Pull the repository on the PC (PowerShell):

   ```
   git -C C:\Script\frameworks\GOV_RGLTRY\Sampling pull
   ```

2. Open `C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\custom_sql\`. Each of the 17 files holds one complete query: open it in Notepad, **Ctrl+A**, **Ctrl+C**, and paste it into Tableau.
3. Your Teradata user needs SELECT on **HSLABBOSS** and **HSABC_V**.
4. Building by hand: start Tableau Desktop, **File > New**, and save straight away (**File > Save As**, type **Tableau Workbook (*.twb)**) as `C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard_v2.twb`. Press **Ctrl+S** often.

**Keep it fast.** Build on the extract, not live: on the Data Source tab the top right must say **Extract**. On a live connection every drag sends a query to Teradata, which re-runs the whole Custom SQL each time. While you drag several pills, press **F10** (**Pause Auto Updates**) and press it again when done, so Tableau runs the query once.

## Part 2: Connect

### 2.1 Connect

1. On the Start page, **Connect > To a Server > Teradata** (under *More...* if not listed).
2. Enter the server, set **Authentication** to **LDAP**, enter your user name and password, **Sign In**. The ready workbook already has LDAP set.
3. On the Data Source page, in **Database**, choose **HSLABBOSS**. Leave the connection **Live** while you add the tables; step 1 of Part 4 turns it into an extract before you build any sheet.

### 2.2 How each table is added

Every table is a Custom SQL query. The queries name their database in full, so the one connection reads HSLABBOSS and HSABC_V. You add them one at a time in Part 4.

Every step that adds a table does it the same way:

1. Drag **New Custom SQL** (bottom of the left pane) onto the canvas. For the first table drop it on the empty canvas; for every other one drop it next to the table named in the step, so Tableau draws a relationship line to it.
2. Paste the file, **OK**.
3. **Rename the table straight away.** Tableau calls every Custom SQL table *Custom SQL Query*, then *Custom SQL Query1*, *Custom SQL Query2*... and those names are what you would see in the Data pane and in every calculated field. Click the table's drop-down arrow on the canvas (or right-click it), **Rename**, type the name the step gives exactly, Enter. The table names in this guide (*Universe*, *Runs*, *ODAG1 data*...) are these names.
4. In **Edit Relationship**, pick the left field and the right field, keep **=**, and close.

Check after each table: its name on the canvas is the name the step gives, not *Custom SQL Query*. Click it and look at the grid at the bottom. No field name may end in brackets (for example `Stat_Run_Key (Runs)`). If one does, that table got the wrong query: its drop-down, **Edit Custom SQL Query**, paste the right file.

Which table holds what:

| Table | Holds |
|---|---|
| Universe | the current weekly ODAG1 universe, one row per case, with derived area, determination, timeliness and the data checks |
| Selection | the sampling outcome of each weekly case: status, exclusion and reason, bucket, priority and run |
| Runs | one row per sampling run: status, counts, timings, reasons, delivery |
| Sample | the selected cases with their bucket, weight and reason |
| Run figures | targets, caps, candidates and selections per bucket and cap |
| Universe risks and errors | one row per data issue found in the weekly universe (10 row-level checks) |
| Revalidation, Refinement, Batches | internal controls and framework batches |
| Retention | rows kept per data year for every table; its own data source, **ODAG1 Retention** |
| Rules | the sampling configuration |
| GRE rules, GRE results, GRE exceptions, GRE rule audit, GRE rule errors | the rules engine: data validation rules for ODAG1 and ODAG1_FILE, results per rule and run, one exception per record per rule, runs, and rules that failed to run |
| ODAG1 data | every row of the ODAG1 table with its report period, for requirement 1, the record drill-through and the universe pulls |

### 2.3 The finished data source

After step 17 the canvas looks like this (Tableau may draw it from a different corner; the lines are what matter):

```
ODAG1 data (all ODAG1 data) ─┬─ GRE exceptions ── GRE rules ─┬─ GRE results ── GRE rule audit
                             │                               └─ GRE rule errors
                             └─ Universe (weekly pull) ─┬─ Selection ── Runs ─┬─ Run figures ── Rules ── Refinement
                                                        │                     ├─ Batches
                                                        │                     └─ Revalidation
                                                        ├─ Sample
                                                        └─ Universe risks and errors
```

Every line is a real key. The left side is all ODAG1 data and the GRE rules engine, which checks all of it. Everything under **Universe** is weekly sampling. A sheet only joins tables when it uses fields from more than one, so a sheet built on ODAG1 data or the GRE tables alone always reads all the data.

Rename the data source in step 1 already: click its name at the top left and type **ODAG1 Sampling**.

### 2.4 If the relationships stay red in the ready workbook

Signed in, but the lines between the tables stay red and say *This relationship references unknown field ...*: Tableau has not read the tables' columns. One query that fails in Teradata is enough to make every line red and stop the sheets opening (error 2805CF18). Find it first: run each file in Teradata SQL Assistant with `SAMPLE 10` added at the end, or in Tableau open each table's **Edit Custom SQL** and click **Preview Results...**. Fix or report the one that fails, then **Data > ODAG1 Sampling > Refresh**. If they are still red, build the data source in Tableau and swap it in. The sheets, calculated fields and parameters stay, because every field name is the same.

1. **Data > New Data Source > Teradata**, sign in.
2. Add the 16 tables of ODAG1 Sampling as in the steps of Part 4: paste each file, rename each table, set each relationship. ODAG1 Retention is a data source of its own and is not affected.
3. Rename the new data source: right-click its name at the top of the Data pane, **Rename**, `ODAG1 Sampling (new)`.
4. Open any sheet, for example **Case list**. **Data > Replace Data Source...**: *Current* **ODAG1 Sampling**, *Replacement* **ODAG1 Sampling (new)**, **OK**. Every sheet now reads the new one; the calculated fields are copied over.
5. Right-click the old **ODAG1 Sampling** in the Data pane, **Close**. Rename the new one to `ODAG1 Sampling`.
6. Set the alias of **Null** on `Sample_Status` to `Not sampled` again (Part 4, step 10).
7. Make the extract (Part 4, step 1) and save.

### 2.5 Weekly today; daily and monthly later

Sampling runs weekly today. Four queries keep the weekly run type, and only these: `01_Universe.sql` and `06_Universe_risks_and_errors.sql` (`RUN_TY = 'WKLY'`, the universe the engine samples), `09_Batches.sql` and `17_Selection.sql` (`Run_Ty = 'WKLY'`, the sampling runs and results). If sampling later runs daily or monthly too, change those four filters to the run types wanted and add a run type filter to the sampling dashboards. The relationships stay as they are: the sampling tables link to Universe by batch id, and every batch belongs to one run type. ODAG1 data and the GRE tables are not filtered by run type at all.

## Part 3: The parameters

### 3.1 The report periods data source

The **Run type**, **Report period**, **Report from** and **Report to** drop-downs read their values from RequestControl, so you can only pick report periods that exist; no date is typed in. Add the small query that lists them as its own data source first:

1. **Data > New Data Source > Teradata**, sign in as in 2.1.
2. Drag **New Custom SQL** onto the empty canvas, paste `18_Report_periods.sql`, **OK**, and rename the table **Report periods**.
3. Rename the data source **ODAG1 Report periods** (top left). It has no relationship and no sheet uses it; it only fills the drop-downs.
4. In this data source create two calculated fields: **First report start** `{ MIN([Rp_Start_Dt]) }` and **Last report end** `{ MAX([Rp_End_Dt]) }`.
5. Make it an extract like the others and publish it with them.

It holds one row per run type and report period (`Rp_Run_Ty`, `Rp_Start_Dt`, `Rp_End_Dt`, and `Rp_Period` such as `WKLY 2026-11-23 to 2026-11-29`), plus two rows with run type `ALL`: **All report periods** and **Latest report period**.

### 3.2 Create the parameters

Create all 14 parameters now, before Part 4; they need only the report periods data source (3.1). Go to **Sheet 1**. In the Data pane click the arrow at the top, **Create Parameter...**, and create these 14.

| Name | Data type | Current value | Allowable values | Settings |
|---|---|---|---|---|
| Alert threshold (% change) | Float | 0.2 | Range | Minimum 0, Maximum 1, Step size 0.05 |
| Standard decision days | Integer | 14 | Range | Minimum 1, Maximum 60, Step size 1 |
| Expedited decision days | Integer | 3 | Range | Minimum 1, Maximum 14, Step size 1 |
| Delivery deadline hour (Friday, CT) | Integer | 15 | Range | Minimum 0, Maximum 23, Step size 1 |
| Weekly target | Integer | 150 | Range | Minimum 1, Maximum 1000, Step size 1 |
| Run type | String | ALL | List | **Add values from** ODAG1 Report periods > `Rp_Run_Ty`; **When workbook opens** refresh from `Rp_Run_Ty` |
| Report period | String | Latest report period | List | **Add values from** `Rp_Period`; **When workbook opens** refresh from `Rp_Period` |
| GRE run | String | (leave empty) | All |  |
| Selected record | String | (leave empty) | All |  |
| High-risk compliance flags | Integer | 3 | Range | Minimum 1, Maximum 20, Step size 1 |
| Report from | Date | First report start | List | **When workbook opens** refresh from `Rp_Start_Dt`; *Value when workbook opens* **First report start** |
| Report to | Date | Last report end | List | **When workbook opens** refresh from `Rp_End_Dt`; *Value when workbook opens* **Last report end** |
| Slice by | String | Run type | List | Type these values, one per row: Run type, Batch ID, Report period, Universe version, File name, Contract, PBP, FDR name, Determination type, Standard or expedited, Expedited processed as standard, Timeframe extension, Part B drug, Requester type, Med necessity denial, Service category, Status reason, Requesting provider type, Servicing provider type, CPT code, Request month, Determination month |
| Then by | String | Report period | List | The same values as **Slice by** |

**Run type** and **Report period** choose what every sampling sheet shows: *Latest report period* (the default) is the latest report period of each run type, *All report periods* is every one, or pick one such as `WKLY 2026-11-23 to 2026-11-29`. **Report from** and **Report to** narrow it to a range of report dates; their lists hold only dates that exist in RequestControl. The batch id stays in the tables as the link between them, but you never pick it. **GRE run** empty means *the latest*: the **In GRE run** fields (Part 4) then show the latest GRE run; click a run in *GRE run log* to show another one.

**Selected record** holds the record you click; the click actions fill it (Part 6). **High-risk compliance flags** is how many Compliance Flags make a record high risk (requirement 2.04 says *high volume* without a number; 3 is a starting value you can change on the dashboard).

**Report from** and **Report to** open on the first and last report dates in RequestControl, so everything loaded shows.

**Optional: a GRE run drop-down.** Once Part 4 has created **Latest GRE run** (step 4), you can edit the parameters (right-click, **Edit...**):

- **GRE run**: *Allowable values* **List**, **When workbook opens** pick `GS_Run_Key`; *Value when workbook opens* **Latest GRE run**.

Then the GRE run control lists every run.

## Part 4: Build it in 17 steps, one table at a time

Each step adds one table to the data source, then the calculated fields and sheets that table makes possible, then any dashboard whose sheets are now all there. Do the steps in order. At the end of each step, open each new sheet and check it shows data before you go on; if it does not, the problem is in that step.

| Step | Adds table | Then build | Dashboard finished |
|---|---|---|---|
| 1 | ODAG1 data | Universe KPIs, Universe pulls, Slice and dice, Every universe row, ODAG1 record | 2 Universe data |
| 2 | GRE exceptions | Risk KPIs, Results by type, Risk and error list, Risk trends |  |
| 3 | GRE rules | GRE rules |  |
| 4 | GRE results | GRE results by rule |  |
| 5 | GRE rule audit | GRE run log |  |
| 6 | GRE rule errors | GRE errors, Rule exceptions | 3 Universe risks and errors, 7 Rule exceptions |
| 7 | Universe | Universe trends |  |
| 8 | Sample | Sample KPIs, Sample mix, Case list, Sample trends | 1 Overview |
| 9 | Universe risks and errors | Engine check trends |  |
| 10 | Selection | Engine checks, Universe funnel, Universe by area, Top CPT codes, CPT trends |  |
| 11 | Runs | Run trends, Run log | 5 Sample metrics and CPT trends |
| 12 | Run figures | Targets and caps | 4 Weekly sample |
| 13 | Batches | Batches |  |
| 14 | Revalidation | Revalidation |  |
| 15 | Rules | Sampling rules |  |
| 16 | Refinement | Refinement |  |
| 17 | Retention | Retention | 6 Operations and configuration |

### 4.1 Rules for every step

**Calculated fields.** A field that uses one table's columns only must stay that way; do not mix tables in one row-level formula. In the Data pane click the arrow at the top, **Create Calculated Field...**, type the name, paste the formula, **OK**.

**Sheets.**

- Drag fields from the **Data** pane; type the name in its search box to find it.
- A plain name means the field as a dimension (blue). `SUM(x)` is the default for a measure. For `AVG`, `MIN`, `MAX`, `COUNTD`, right-click the pill, **Measure**, and pick it. `ATTR(x)`: right-click, **Attribute**.
- `CNT(Odag1_Record_Key)` counts ODAG1 rows: drag `Odag1_Record_Key`, right-click the pill, **Measure > Count**.
- A filter on a calculated True/False field: tick **True** only.
- In lists, **Rows** take many fields; that is intended. Widen columns on the dashboard if text is cut.

**Dashboards.** Each dashboard is **1600** wide and **1000** high, except **3 Universe risks and errors**, which is **1400** high (it scrolls). For each one:

1. Click **New Dashboard** at the bottom and rename the tab.
2. In the **Dashboard** pane, **Size**: **Fixed size**, **1600** x the height.
3. At the bottom of the Dashboard pane click **Floating**, so every item can be placed exactly.
4. Drag each item in, then on the **Layout** tab type its **Position** (x, y) and **Size** (w, h).
5. Each sheet: on its title bar arrow choose **Fit > Entire View** for KPIs and charts, **Fit > Fit Width** for lists.
6. **GRE run** shows as a box you type in until you make it a list (Part 3, *Optional*); empty means the latest. **Run type**, **Report period**, **Report from** and **Report to** are lists filled from ODAG1 Report periods (3.1).
7. A sheet can sit on more than one dashboard (for example **ODAG1 record**, the KPI rows and some trends): drag the same sheet in again.

Every dashboard has the same header: a text object at x **10**, y **0**, w **1580**, h **50** with the dashboard name *(size 16, bold)* on the first line and what it covers *(size 9)* on the second.

### Step 1: ODAG1 data

Add `16_ODAG1_data.sql` as in 2.2: drop it on the empty canvas (no relationship, it is the first table) and rename it **ODAG1 data**. Rename the data source **ODAG1 Sampling** (top left).

**ODAG1 data** is the ODAG1 table itself, every current row that is not deleted, of every pull (daily, weekly, monthly), plus a few helper columns and each pull's report period (`Odag1_Rpt_Start_Dt`, `Odag1_Rpt_End_Dt`, `Odag1_Rpt_Version`, `Odag1_Req_Dt`) from HSLABBOSS.GOVT_RGLTRY_RequestControl, matched on batch id and run type (project UMCM, table ODAG1). A pull with no RequestControl row has no report period. Its own columns start with `Odag1_` (for example `Odag1_BTCH_ID`), so no field name is shared with Universe and Tableau never has to rename one.

Make it an extract now, so the sheets you build read a copy of the data instead of sending a query to Teradata on every click:

1. On the Data Source page, top right, choose **Extract**, then click **Edit** next to it.
2. **Data Storage**: choose **Logical tables**. **Number of Rows**: **All rows**. Leave the filters empty. **OK**.
3. Go to **Sheet 1**. Tableau asks where to save the extract: save it in your Documents folder, not in the repository. Let it finish.

From now on, each step that adds a table changes the data source. When you go back to a sheet, Tableau rebuilds the extract with the new table; let it finish before you build the step's sheets.

#### Calculated field: Ten years ago

```
{ MAX(DATEADD('year', -10, TODAY())) }
```

#### Calculated field: Today

```
{ MAX(TODAY()) }
```

#### Calculated field: Selected record row

Uses ODAG1 data.

```
[Odag1_Record_Key] = [Selected record]
```

#### Calculated field: In report window

Uses ODAG1 data.

```
[Odag1_Rpt_Start_Dt] >= [Report from] AND [Odag1_Rpt_End_Dt] <= [Report to]
```

#### Calculated field: Slice 1

Uses ODAG1 data.

```
CASE [Slice by]
WHEN 'Run type' THEN STR([Odag1_Run_Ty])
WHEN 'Batch ID' THEN STR([Odag1_BTCH_ID])
WHEN 'Report period' THEN STR([Odag1_Rpt_Start_Dt]) + ' to ' + STR([Odag1_Rpt_End_Dt])
WHEN 'Universe version' THEN STR([Odag1_UNVRS_VRSN_CD])
WHEN 'File name' THEN STR([Odag1_FILE_NM])
WHEN 'Contract' THEN STR([Odag1_CNTRCT_NUM])
WHEN 'PBP' THEN STR([Odag1_PBP_NUM])
WHEN 'FDR name' THEN STR([Odag1_FDR_NM])
WHEN 'Determination type' THEN STR([Odag1_AUTHZN_REQ_DETRMTN_TY])
WHEN 'Standard or expedited' THEN STR([Odag1_AUTHZN_REQ_STD_OR_EXPDT_IND])
WHEN 'Expedited processed as standard' THEN STR([Odag1_AUTHZN_REQ_EXPDT_PROCS_STD_IND])
WHEN 'Timeframe extension' THEN STR([Odag1_TIMEFRAME_EXT_IND])
WHEN 'Part B drug' THEN STR([Odag1_PART_B_DRUG_REQ_IND])
WHEN 'Requester type' THEN STR([Odag1_REQSTR_TY_CD])
WHEN 'Med necessity denial' THEN STR([Odag1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND])
WHEN 'Service category' THEN STR([Odag1_SVC_CTGRY_CD])
WHEN 'Status reason' THEN STR([Odag1_AUTHZN_STAT_RSN])
WHEN 'Requesting provider type' THEN STR([Odag1_REQ_PROV_TY])
WHEN 'Servicing provider type' THEN STR([Odag1_SVC_PROV_TY])
WHEN 'CPT code' THEN STR([Odag1_CPT_PROC_CD])
WHEN 'Request month' THEN STR(YEAR([Odag1_Request_Dt])) + '-' + RIGHT('0' + STR(MONTH([Odag1_Request_Dt])), 2)
WHEN 'Determination month' THEN STR(YEAR([Odag1_Determination_Dt])) + '-' + RIGHT('0' + STR(MONTH([Odag1_Determination_Dt])), 2)
END
```

#### Calculated field: Slice 2

Uses ODAG1 data.

```
CASE [Then by]
WHEN 'Run type' THEN STR([Odag1_Run_Ty])
WHEN 'Batch ID' THEN STR([Odag1_BTCH_ID])
WHEN 'Report period' THEN STR([Odag1_Rpt_Start_Dt]) + ' to ' + STR([Odag1_Rpt_End_Dt])
WHEN 'Universe version' THEN STR([Odag1_UNVRS_VRSN_CD])
WHEN 'File name' THEN STR([Odag1_FILE_NM])
WHEN 'Contract' THEN STR([Odag1_CNTRCT_NUM])
WHEN 'PBP' THEN STR([Odag1_PBP_NUM])
WHEN 'FDR name' THEN STR([Odag1_FDR_NM])
WHEN 'Determination type' THEN STR([Odag1_AUTHZN_REQ_DETRMTN_TY])
WHEN 'Standard or expedited' THEN STR([Odag1_AUTHZN_REQ_STD_OR_EXPDT_IND])
WHEN 'Expedited processed as standard' THEN STR([Odag1_AUTHZN_REQ_EXPDT_PROCS_STD_IND])
WHEN 'Timeframe extension' THEN STR([Odag1_TIMEFRAME_EXT_IND])
WHEN 'Part B drug' THEN STR([Odag1_PART_B_DRUG_REQ_IND])
WHEN 'Requester type' THEN STR([Odag1_REQSTR_TY_CD])
WHEN 'Med necessity denial' THEN STR([Odag1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND])
WHEN 'Service category' THEN STR([Odag1_SVC_CTGRY_CD])
WHEN 'Status reason' THEN STR([Odag1_AUTHZN_STAT_RSN])
WHEN 'Requesting provider type' THEN STR([Odag1_REQ_PROV_TY])
WHEN 'Servicing provider type' THEN STR([Odag1_SVC_PROV_TY])
WHEN 'CPT code' THEN STR([Odag1_CPT_PROC_CD])
WHEN 'Request month' THEN STR(YEAR([Odag1_Request_Dt])) + '-' + RIGHT('0' + STR(MONTH([Odag1_Request_Dt])), 2)
WHEN 'Determination month' THEN STR(YEAR([Odag1_Determination_Dt])) + '-' + RIGHT('0' + STR(MONTH([Odag1_Determination_Dt])), 2)
END
```

Notes:

- **In report period (...)** are the filters behind the **Run type**, **Report period**, **Report from** and **Report to** controls. Each table carries its report period from RequestControl, matched on batch id and run type: ODAG1 data in `Odag1_Rpt_*`, Sample in `Smp_Rpt_*`, Run figures in `Stat_Rpt_*`, Runs in `Runs_Rpt_*`, Batches in `Batch_Rpt_*`. Universe, Selection and Universe risks and errors use ODAG1 data's through their relationships. *Latest report period* keeps the latest report end of each run type. **In GRE run (...)** keep the latest GRE run when **GRE run** is empty.
- **Record key (...)**, `GX_Record_Key` and `Odag1_Record_Key` are the same record key, `AUTHZN_ID` and `AUTHZN_REVSN_NUM` joined by `|` (no trailing `.0`), so a click on a case, an engine check or a GRE risk finds that record in ODAG1 data. `SRC_DATA_KEY` is the same for every UMCM row today, so it is only a filter, never a key or a count.
- **In report window** keeps a pull only when its whole report period is inside **Report from** to **Report to**. A pull with no report period in RequestControl is left out.
- **Slice 1** and **Slice 2** turn the field named in **Slice by** / **Then by** into text, so one table can show any two ODAG1 fields. The value list of the parameters must match the WHEN names exactly.
- **Record risk** follows requirement 2.04: **High** when a record has a Data Validation Error or a Timeliness result, or at least *High-risk compliance flags* Compliance Flags; **Medium** when it has any Compliance Flag; **Low** otherwise. **Risk order** only sorts the list: records with errors or timeliness results first, then by number of Compliance Flags.
- The result type comes from the GRE rule's `severity` (Compliance Flag, Data Validation Error, Timeliness) and the category from `issue_category_name`; the exceptions query brings both onto every exception as `GX_Severity` and `GX_Issue_Category`.

#### Sheet: Universe KPIs

Tables: ODAG1 data. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Universe KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `CNT(Odag1_Record_Key)`, `COUNTD(Odag1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**), `COUNTD(Odag1_BTCH_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each column header, **Edit Alias...**, and rename them: **Rows**, **Authorizations**, **Pulls**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `In report window` onto **Filters**, tick only **True**, OK.
1. Drag `Odag1_Run_Ty` onto **Filters**, **All**, OK. Drag `Odag1_BTCH_ID` onto **Filters**, **All**, OK (the dashboard shows these two as drop-downs).
1. Double-click the title and type: **Universe data (requirement 1), current ODAG1 rows**

#### Sheet: Universe pulls

Tables: ODAG1 data.

1. Create a new worksheet and rename its tab **Universe pulls**.
1. **Rows:** drag, in this order, `Odag1_Run_Ty`, `Odag1_BTCH_ID`, `Odag1_FILE_NM`, `Odag1_Rpt_Period`, `Odag1_Rpt_Start_Dt` (right-click the pill: **Exact Date**, then **Discrete**), `Odag1_Rpt_End_Dt` (right-click the pill: **Exact Date**, then **Discrete**), `Odag1_Rpt_Version`, `Odag1_UNVRS_VRSN_CD`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(Odag1_Record_Key)`, `COUNTD(Odag1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**), `MIN(Odag1_Determination_Dt)` (right-click the pill: **Measure > Minimum**), `MAX(Odag1_Determination_Dt)` (right-click the pill: **Measure > Maximum**).
1. Right-click each column header, **Edit Alias...**: **Rows**, **Authorizations**, **First determination**, **Last determination**.
1. Drag `In report window` onto **Filters**, tick only **True**, OK.
1. Drag `Odag1_Run_Ty` onto **Filters**, **All**, OK. Drag `Odag1_BTCH_ID` onto **Filters**, **All**, OK (the dashboard shows these two as drop-downs).
1. Sort `Odag1_BTCH_ID`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **Universe pulls with their report period (click a pull to filter the table and rows)**

#### Sheet: Slice and dice

Tables: ODAG1 data.

1. Create a new worksheet and rename its tab **Slice and dice**.
1. **Columns:** `Slice 2`.
1. **Rows:** drag, in this order, `Slice 1`.
1. On the Marks card choose **Square**.
1. Drag `CNT(Odag1_Record_Key)` onto **Color** on the Marks card.
1. Drag `CNT(Odag1_Record_Key)` onto **Label** on the Marks card.
1. Drag `COUNTD(Odag1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip** on the Marks card.
1. Drag `In report window` onto **Filters**, tick only **True**, OK.
1. Drag `Odag1_Run_Ty` onto **Filters**, **All**, OK. Drag `Odag1_BTCH_ID` onto **Filters**, **All**, OK (the dashboard shows these two as drop-downs).
1. Double-click the title and type: **Rows by the two fields you pick in Slice by and Then by (click a cell to filter the rows below)**

#### Sheet: Every universe row

Tables: ODAG1 data.

1. Create a new worksheet and rename its tab **Every universe row**.
1. In the Data pane, under **ODAG1 data**, click the first column (`Odag1_BTCH_ID`), then **Shift+click** the last original column of the table (the one just above `Src_Data_Key_Txt`). Drag the whole selection onto **Rows**: **Add all members**.
1. Drag `Odag1_Run_Ty`, `Odag1_Rpt_Start_Dt`, `Odag1_Rpt_End_Dt` and `Odag1_Record_Key` to the front of **Rows**, in that order (dates: right-click, **Exact Date**, **Discrete**).
1. Drag `CNT(Odag1_Record_Key)` onto **Text** on the Marks card.
1. Drag `In report window` onto **Filters**, tick only **True**, OK.
1. Drag `Odag1_Run_Ty` onto **Filters**, **All**, OK. Drag `Odag1_BTCH_ID` onto **Filters**, **All**, OK (the dashboard shows these two as drop-downs).
1. Double-click the title and type: **Every current ODAG1 row and column in the report window**

#### Sheet: ODAG1 record

Tables: ODAG1 data. Also used on **4 Weekly sample**.

1. Create a new worksheet and rename its tab **ODAG1 record**.
1. In the Data pane, under **ODAG1 data**, click the first column (`Odag1_BTCH_ID`), then **Shift+click** the last original column of the table (the one just above `Src_Data_Key_Txt`). Drag the whole selection onto **Rows**. Tableau asks whether to add all of them: **Add all members**. These are every column of the ODAG1 table.
1. Drag `Odag1_Record_Key` and `Odag1_Run_Ty` to the front of **Rows** so the key and pull type show first.
1. Drag `CNT(Odag1_Record_Key)` onto **Text** on the Marks card.
1. Drag `Selected record row` onto **Filters**, tick only **True**, OK.
1. Double-click the title, type `ODAG1 record` and a space, then click **Insert > Parameters.Selected record** and type `: every pull`, OK.

#### Dashboard: 2 Universe data

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1000**. Text object (two lines): **2 Universe data** *(size 16, bold)* / *Requirement 1 (1.01 to 1.03): every current ODAG1 row for up to 10 years, by run type and report period, sliced by any two fields.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Report from** (Single value list) | 10 | 55 | 255 | 50 |
| Parameter control **Report to** (Single value list) | 273 | 55 | 255 | 50 |
| Filter card `Odag1_Run_Ty` (Multiple values (dropdown)) | 536 | 55 | 255 | 50 |
| Filter card `Odag1_BTCH_ID` (Multiple values (dropdown)) | 799 | 55 | 255 | 50 |
| Parameter control **Slice by** (Single value list) | 1062 | 55 | 255 | 50 |
| Parameter control **Then by** (Single value list) | 1325 | 55 | 255 | 50 |
| Text object: *Pick the run type and report period, or a range of report dates. Pick Slice by and Then by. Click a pull or a cell to filter the rows.* | 10 | 107 | 1580 | 25 |
| Sheet **Universe KPIs** | 10 | 135 | 1580 | 80 |
| Sheet **Universe pulls** | 10 | 220 | 780 | 300 |
| Sheet **Slice and dice** | 800 | 220 | 790 | 300 |
| Sheet **Every universe row** | 10 | 525 | 1580 | 470 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

Filter card `Odag1_Run_Ty`: select the sheet **Universe KPIs**, its arrow, **Filters**, `Odag1_Run_Ty`. (If it is not in the list, open the sheet, drag `Odag1_Run_Ty` onto **Filters**, **All**, OK, and come back.) On the card's arrow choose **Multiple Values (dropdown)**, rename the card title to **Run type**, and **Apply to Worksheets > Selected Worksheets**: **Universe KPIs**, **Universe pulls**, **Slice and dice**, **Every universe row**.

Filter card `Odag1_BTCH_ID`: select the sheet **Universe pulls**, its arrow, **Filters**, `Odag1_BTCH_ID`. (If it is not in the list, open the sheet, drag `Odag1_BTCH_ID` onto **Filters**, **All**, OK, and come back.) On the card's arrow choose **Multiple Values (dropdown)**, rename the card title to **Batch ID**, and **Apply to Worksheets > Selected Worksheets**: **Universe KPIs**, **Universe pulls**, **Slice and dice**, **Every universe row**.

**Check step 1:** open **Universe KPIs**, **Universe pulls**, **Slice and dice**, **Every universe row**, **ODAG1 record**: each shows data. Open **2 Universe data**: every item shows data. Save (**Ctrl+S**).

### Step 2: GRE exceptions

Add `13_GRE_exceptions.sql` as in 2.2: drop it next to **ODAG1 data** and rename it **GRE exceptions**. Relationship (ODAG1 data field = GRE exceptions field): `Odag1_Record_Key` = `GX_Record_Key`.

**GRE exceptions** is one row per ODAG1 record per GRE rule it failed. The GRE rules engine checks all ODAG1 data, not just the weekly sample, so the GRE tables hang off **ODAG1 data**, linked by the record key: `GX_Record_Key` is the exception's `AUTHZN_ID` and `AUTHZN_REVSN_NUM`, read from its `src_key_value` at the positions its rule lists them in `src_key_cols`, written the same way as `Odag1_Record_Key`. An exception whose rule has no such columns (the ODAG1_FILE rules) simply matches no row.

#### Calculated field: In GRE run (exceptions)

Uses GRE exceptions.

```
IF [GRE run] = '' THEN [GX_Run_Key] = { FIXED : MAX([GX_Run_Key]) } ELSE [GX_Run_Key] = [GRE run] END
```

#### Calculated field: Compliance flags (record)

Uses GRE exceptions.

```
{ FIXED [GX_Run_Key], [GX_Record_Key] : SUM(IF CONTAINS(UPPER([GX_Severity]), 'COMPLIANCE') THEN [GX_Exception_Cnt] ELSE 0 END) }
```

#### Calculated field: Errors and timeliness (record)

Uses GRE exceptions.

```
{ FIXED [GX_Run_Key], [GX_Record_Key] : SUM(IF CONTAINS(UPPER([GX_Severity]), 'VALIDATION') OR CONTAINS(UPPER([GX_Severity]), 'TIMELI') THEN [GX_Exception_Cnt] ELSE 0 END) }
```

#### Calculated field: Record risk

Uses GRE exceptions.

```
IF [Errors and timeliness (record)] >= 1 OR [Compliance flags (record)] >= [High-risk compliance flags] THEN 'High'
ELSEIF [Compliance flags (record)] >= 1 THEN 'Medium'
ELSE 'Low' END
```

#### Calculated field: Risk order

Uses GRE exceptions.

```
[Errors and timeliness (record)] * 1000 + [Compliance flags (record)]
```

#### Calculated field: High-risk records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'High' THEN [GX_Record_Key] END)
```

#### Sheet: Risk KPIs

Tables: GRE exceptions. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Risk KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `SUM(GX_Exception_Cnt)`, `COUNTD(GX_Record_Key)` (right-click the pill: **Measure > Count (Distinct)**), `High-risk records`, `SUM(GX_Open_Ind)`, `COUNTD(GX_Rule_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each column header, **Edit Alias...**, and rename them: **Risks and errors**, **Records**, **High-risk records**, **Open**, **Rules hit**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `In GRE run (exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GX_Batch` onto **Filters**, **All**, OK.
1. Double-click the title, type `Universe risks and errors, GRE run` and a space, then click **Insert > Parameters.GRE run**, OK.

#### Sheet: Results by type

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Results by type**.
1. **Columns:** `SUM(GX_Exception_Cnt)`.
1. **Rows:** drag, in this order, `GX_Severity`, `GX_Issue_Category`.
1. On the Marks card choose **Bar**.
1. Drag `GX_Severity` onto **Color** on the Marks card.
1. Drag `SUM(GX_Exception_Cnt)` onto **Label** on the Marks card.
1. Drag `In GRE run (exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GX_Batch` onto **Filters**, **All**, OK.
1. Double-click the title and type: **By result type (Compliance Flag, Data Validation Error, Timeliness) and category**

#### Sheet: Risk and error list

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Risk and error list**.
1. **Rows:** drag, in this order, `Risk order` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Record risk`, `GX_Record_Key`, `GX_Severity`, `GX_Issue_Category`, `GX_Dgr_Nbr` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GX_Rule_Nm`, `GX_Element_Name`, `GX_Src_Key_Value`, `GX_Exception_Flag`, `GX_Batch`, `GX_Load_Dt` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `SUM(GX_Exception_Cnt)` onto **Text** on the Marks card.
1. Drag `Record risk` onto **Color** on the Marks card.
1. Drag `GX_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `ATTR(GX_Business_Rule)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `In GRE run (exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GX_Batch` onto **Filters**, **All**, OK.
1. Sort `Risk order`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **Risks and errors by record, highest risk first (click a row to open the ODAG1 record)**

#### Sheet: Risk trends

Tables: GRE exceptions. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Risk trends**.
1. **Columns:** `MONTH(Odag1_Rpt_Start_Dt)` (right-click the pill and choose the second **Month** (May 2015)).
1. **Rows:** `SUM(GX_Exception_Cnt)`, then `High-risk records` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `SUM(GX_Exception_Cnt)`, choose **Bar** and drag `GX_Severity` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `GX_Batch` onto **Filters**, **All**, OK (the dashboard shows it as the daily, weekly, monthly choice).
1. Double-click the title and type: **Risks and errors by month and result type, and high-risk records**

**Check step 2:** open **Risk KPIs**, **Results by type**, **Risk and error list**, **Risk trends**: each shows data. Save (**Ctrl+S**).

### Step 3: GRE rules

Add `11_GRE_rules.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE rules**. Relationship (GRE exceptions field = GRE rules field): `GX_Rule_ID` = `GR_Rule_ID`.

#### Sheet: GRE rules

Tables: GRE rules.

1. Create a new worksheet and rename its tab **GRE rules**.
1. **Rows:** drag, in this order, `GR_Rule_Group`, `GR_Seq_No` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GR_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GR_Rule_Nm`, `GR_Dgr_Nbr` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GR_Severity`, `GR_Issue_Category`, `GR_Element_Name`, `GR_Act_Ind`.
1. On the Marks card choose **Text**.
1. Drag `MIN(GR_Threshold_Pct)` (right-click the pill: **Measure > Minimum**) onto **Text** on the Marks card.
1. Drag `ATTR(GR_Business_Rule)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GR_Rule_Description)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GR_Rule_Syntax)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `GR_Seq_No`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Double-click the title and type: **Data validation rules (click a rule to filter its results)**

**Check step 3:** open **GRE rules**: it shows data. Save (**Ctrl+S**).

### Step 4: GRE results

Add `12_GRE_results.sql` as in 2.2: drop it next to **GRE rules** and rename it **GRE results**. Relationship (GRE rules field = GRE results field): `GR_Rule_ID` = `GS_Rule_ID`.

#### Calculated field: Latest GRE run

Uses GRE results.

```
{ MAX([GS_Run_Key]) }
```

#### Calculated field: In GRE run (results)

Uses GRE results.

```
IF [GRE run] = '' THEN [GS_Run_Key] = { FIXED : MAX([GS_Run_Key]) } ELSE [GS_Run_Key] = [GRE run] END
```

#### Sheet: GRE results by rule

Tables: GRE results, GRE rules.

1. Create a new worksheet and rename its tab **GRE results by rule**.
1. **Columns:** `SUM(GS_Failed_Records)`.
1. **Rows:** drag, in this order, `GR_Dgr_Nbr` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GR_Rule_Nm`.
1. On the Marks card choose **Bar**.
1. Drag `GS_Status` onto **Color** on the Marks card.
1. Drag `GR_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `AVG(GS_Failure_Pct)` (right-click the pill: **Measure > Average**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GS_Threshold_Pct_Used)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `SUM(GS_Total_Records)` onto **Tooltip** on the Marks card.
1. Drag `ATTR(GS_Error_Message)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GR_Severity)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GR_Business_Rule)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `In GRE run (results)` onto **Filters**, tick only **True**, OK.
1. Sort `GR_Rule_Nm`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GS_Failed_Records)`, close.
1. Double-click the title and type: **Every rule in the run: pass, warn, fail, error (click a rule to filter the list)**

**Check step 4:** open **GRE results by rule**: it shows data. Save (**Ctrl+S**).

### Step 5: GRE rule audit

Add `14_GRE_rule_audit.sql` as in 2.2: drop it next to **GRE results** and rename it **GRE rule audit**. Relationship (GRE results field = GRE rule audit field): `GS_Run_ID` = `GA_Run_ID`.

#### Sheet: GRE run log

Tables: GRE rule audit.

1. Create a new worksheet and rename its tab **GRE run log**.
1. **Rows:** drag, in this order, `GA_Run_Key`, `GA_Rule_Group`, `GA_Status`, `GA_Started_Dtts` (right-click the pill: **Exact Date**, then **Discrete**), `GA_Triggered_By`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GA_Total_Rules)`, `SUM(GA_Rules_Succeeded)`, `SUM(GA_Rules_Errored)`.
1. Right-click each column header, **Edit Alias...**: **Rules**, **Succeeded**, **Errored**.
1. Drag `ATTR(GA_Run_Params)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `GA_Run_Key`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **GRE rules engine runs (click a run to make it the GRE run)**

**Check step 5:** open **GRE run log**: it shows data. Save (**Ctrl+S**).

### Step 6: GRE rule errors

Add `15_GRE_rule_errors.sql` as in 2.2: drop it next to **GRE rules** and rename it **GRE rule errors**. Relationship (GRE rules field = GRE rule errors field): `GR_Rule_ID` = `GE_Rule_ID`.

#### Sheet: GRE errors

Tables: GRE rule errors.

1. Create a new worksheet and rename its tab **GRE errors**.
1. **Rows:** drag, in this order, `GE_Run_Key`, `GE_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GE_Error_Type`, `GE_Error_Message`, `GE_Occurred_Dtts` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `SUM(GE_Error_Cnt)` onto **Text** on the Marks card.
1. Double-click the title and type: **GRE rules that failed to run**

#### Dashboard: 3 Universe risks and errors

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1400**. Text object (two lines): **3 Universe risks and errors** *(size 16, bold)* / *Requirement 2 (2.01 to 2.06): GRE rule results, risks and errors by rule, result type, category, risk and priority, the full ODAG1 record, GRE runs, errors and rules.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **GRE run** (Single value list) | 10 | 55 | 300 | 50 |
| Filter card `GX_Batch` (Multiple values (dropdown)) | 320 | 55 | 300 | 50 |
| Parameter control **High-risk compliance flags** (Slider) | 630 | 55 | 300 | 50 |
| Text object: *Pick a GRE run. Click a risk to show its ODAG1 record. Click a rule or type to filter the list.* | 940 | 55 | 650 | 50 |
| Sheet **Risk KPIs** | 10 | 110 | 780 | 90 |
| Sheet **Results by type** | 10 | 205 | 380 | 260 |
| Sheet **GRE results by rule** | 400 | 205 | 390 | 260 |
| Sheet **Risk trends** | 10 | 470 | 780 | 220 |
| Sheet **Risk and error list** | 800 | 110 | 790 | 580 |
| Sheet **ODAG1 record** | 10 | 695 | 1580 | 250 |
| Sheet **GRE run log** | 10 | 950 | 780 | 220 |
| Sheet **GRE errors** | 800 | 950 | 790 | 220 |
| Sheet **GRE rules** | 10 | 1175 | 1580 | 215 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

Filter card `GX_Batch`: select the sheet **Risk trends**, its arrow, **Filters**, `GX_Batch`. (If it is not in the list, open the sheet, drag `GX_Batch` onto **Filters**, **All**, OK, and come back.) On the card's arrow choose **Multiple Values (dropdown)**, rename the card title to **Schedule (daily, weekly, monthly)**, and **Apply to Worksheets > Selected Worksheets**: **Risk KPIs**, **Results by type**, **Risk and error list**, **Risk trends**.

**Check step 6:** open **GRE errors**: it shows data. Open **3 Universe risks and errors**: every item shows data. Save (**Ctrl+S**).

#### Sheet: Rule exceptions

Tables: GRE exceptions and ODAG1 data. Opened from **3 Universe risks and errors** with a click on a rule.

1. Create a new worksheet and rename its tab **Rule exceptions**.
1. **Rows:** drag, in this order, `GX_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GX_Rule_Nm`, `GX_Severity`, `GX_Record_Key`, `GX_Src_Key_Value`, `GX_Exception_Flag`, `GX_Load_Dtts` (right-click the pill: **Exact Date**, then **Discrete**).
1. In the Data pane, under **ODAG1 data**, click the first column (`Odag1_BTCH_ID`), then **Shift+click** the last original column of the table (the one just above `Src_Data_Key_Txt`). Drag the whole selection onto **Rows**, after the GRE fields: **Add all members**. These are every column of the record in ODAG1 data.
1. Drag `CNT(Odag1_Record_Key)` onto **Text** on the Marks card.
1. Double-click the title and type: **Every exception of the rule, with its ODAG1 record**

#### Dashboard: 7 Rule exceptions

Size **1600 x 1000**. Text object (two lines): **7 Rule exceptions** *(size 16, bold)* / *Every exception of the GRE rule you clicked on 3 Universe risks and errors, with all columns of its ODAG1 record.* *(size 9)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Sheet **Rule exceptions** | 10 | 60 | 1580 | 935 |

Open it from a rule on **3 Universe risks and errors** (actions 26 and 27). Opened on its own it lists the exceptions of every rule.

### Step 7: Universe

Add `01_Universe.sql` as in 2.2: drop it next to **ODAG1 data** and rename it **Universe**. Relationship (ODAG1 data field = Universe field): `Odag1_BTCH_ID` = `BTCH_ID` and `Odag1_AUTHZN_ID` = `AUTHZN_ID` and `Odag1_SRC_DATA_KEY` = `SRC_DATA_KEY` and `Odag1_AUTHZN_REVSN_NUM` = `AUTHZN_REVSN_NUM`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Universe** is the current weekly pull only: the sampling engine's input. From here on every table is about weekly sampling and hangs off Universe.

#### Calculated field: Denial rate

```
SUM(IF [Determination] = 'Denied' THEN 1 ELSE 0 END) / SUM([Case_Cnt])
```

#### Calculated field: Late decision

```
IF [Processing] = 'Expedited' AND [Decision_Days] > [Expedited decision days] THEN 'Late' ELSEIF [Processing] = 'Standard' AND [Decision_Days] > [Standard decision days] THEN 'Late' ELSEIF ISNULL([Decision_Days]) THEN 'No dates' ELSE 'On time' END
```

#### Calculated field: Late decision rate

```
SUM(IF [Late decision] = 'Late' THEN 1 ELSE 0 END) / SUM([Case_Cnt])
```

#### Calculated field: Universe change vs prior month

```
(SUM([Case_Cnt]) - LOOKUP(SUM([Case_Cnt]), -1)) / LOOKUP(SUM([Case_Cnt]), -1)
```

#### Calculated field: Aberration (Universe)

```
IF ABS([Universe change vs prior month]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Sheet: Universe trends

Tables: Universe. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Universe trends**.
1. **Columns:** `MONTH(Odag1_Rpt_Start_Dt)` (right-click the pill and choose the second **Month** (May 2015)).
1. **Rows:** `SUM(Case_Cnt)`, then `Universe change vs prior month`, then `Denial rate`, then `Late decision rate` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `Universe change vs prior month`, choose **Bar** and drag `Aberration (Universe)` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Double-click the title and type: **Universe volume, change vs prior month, denial and late decision rates**

**Check step 7:** open **Universe trends**: it shows data. Save (**Ctrl+S**).

### Step 8: Sample

Add `04_Sample.sql` as in 2.2: drop it next to **Universe** and rename it **Sample**. Relationship (Universe field = Sample field): `Case_Key` = `Smp_Case_Key`.

#### Calculated field: Clinical auditor cases

```
SUM(IF [Smp_Needs_Clinical_Auditor] = 'Yes' THEN 1 ELSE 0 END)
```

#### Calculated field: Expedited cases

```
SUM(IF [Smp_Processing] = 'Expedited' THEN 1 ELSE 0 END)
```

#### Calculated field: Selected vs target

```
SUM([Smp_Case_Cnt]) - [Weekly target]
```

#### Calculated field: Out-of-network denials

```
SUM(IF [Smp_Determination] = 'Denied' AND [Smp_OON_Ind] = 1 THEN 1 ELSE 0 END)
```

#### Calculated field: In report period (Sample)

Uses Sample.

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Smp_Rpt_End_Dt] = { FIXED [Smp_Rpt_Run_Ty] : MAX([Smp_Rpt_End_Dt]) })
 OR [Smp_Rpt_Period] = [Report period])
AND [Smp_Rpt_Start_Dt] >= [Report from] AND [Smp_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Smp_Rpt_Run_Ty] = [Run type])
```

#### Calculated field: Record key (Sample)

Uses Sample.

```
REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([Smp_Case_Key], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([Smp_Case_Key], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

#### Sheet: Sample KPIs

Tables: Sample. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Sample KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `SUM(Smp_Case_Cnt)`, `Selected vs target`, `Clinical auditor cases`, `Expedited cases`, `Out-of-network denials`, `SUM(Smp_OON_Ind)`.
1. Right-click each column header, **Edit Alias...**, and rename them: **Selected**, **Vs weekly target**, **Need clinical auditor**, **Expedited**, **OON denials**, **Out of network**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `In report period (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title, type `Weekly sample, report period` and a space, then click **Insert > Parameters.Report period**, OK.

#### Sheet: Sample mix

Tables: Sample.

1. Create a new worksheet and rename its tab **Sample mix**.
1. **Columns:** `SUM(Smp_Case_Cnt)`.
1. **Rows:** drag, in this order, `Smp_Functional_Area`.
1. On the Marks card choose **Bar**.
1. Drag `Smp_Determination` onto **Color** on the Marks card.
1. Drag `Expedited cases` onto **Tooltip** on the Marks card.
1. Drag `Out-of-network denials` onto **Tooltip** on the Marks card.
1. Drag `Clinical auditor cases` onto **Tooltip** on the Marks card.
1. Drag `In report period (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `Smp_Functional_Area`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(Smp_Case_Cnt)`, close.
1. Double-click the title and type: **Sample by functional area and determination (click a bar to filter the case list)**

#### Sheet: Case list

Tables: Sample.

1. Create a new worksheet and rename its tab **Case list**.
1. **Rows:** drag, in this order, `SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Smp_Case_Key`, `Smp_Functional_Area`, `Smp_Determination`, `Smp_Processing`, `Smp_Network`, `Smp_Auditor_Type`, `Smp_CPT_List`, `SMPL_STRATUM_PATH`, `Selection_Stat`, `Stat_Rsn_Txt`.
1. On the Marks card choose **Text**.
1. Drag `AVG(Design_Weight)` (right-click the pill: **Measure > Average**) onto **Text** on the Marks card.
1. Drag `Record key (Sample)` onto **Detail** on the Marks card.
1. Drag `In report period (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Double-click the title and type: **Cases to audit, in priority order (click a case to open its ODAG1 record below)**

#### Sheet: Sample trends

Tables: Sample. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Sample trends**.
1. **Columns:** `MONTH(Smp_Rpt_Start_Dt)` (right-click the pill and choose the second **Month** (May 2015)).
1. **Rows:** `SUM(Smp_Case_Cnt)`, then `Out-of-network denials`, then `Clinical auditor cases` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `SUM(Smp_Case_Cnt)`, choose **Area** and drag `Smp_Area_Group` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Double-click the title and type: **Sample size by area, OON denials, clinical auditor cases**

#### Dashboard: 1 Overview

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1000**. Text object (two lines): **1 Overview** *(size 16, bold)* / *Everything together: the universe (requirement 1), its risks and errors (requirement 2) and the weekly sample (requirement 4), with trends.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Run type** (Single value list) | 10 | 55 | 145 | 50 |
| Parameter control **Report period** (Single value list) | 160 | 55 | 150 | 50 |
| Parameter control **GRE run** (Single value list) | 320 | 55 | 300 | 50 |
| Parameter control **Report from** (Single value list) | 630 | 55 | 300 | 50 |
| Parameter control **Report to** (Single value list) | 940 | 55 | 300 | 50 |
| Text object: *Click a KPI row or a trend to open its dashboard.* | 1250 | 55 | 340 | 50 |
| Sheet **Universe KPIs** | 10 | 110 | 1580 | 90 |
| Sheet **Risk KPIs** | 10 | 205 | 1580 | 90 |
| Sheet **Sample KPIs** | 10 | 300 | 1580 | 90 |
| Sheet **Universe trends** | 10 | 395 | 520 | 600 |
| Sheet **Risk trends** | 540 | 395 | 520 | 600 |
| Sheet **Sample trends** | 1070 | 395 | 520 | 600 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

**Check step 8:** open **Sample KPIs**, **Sample mix**, **Case list**, **Sample trends**: each shows data. Open **1 Overview**: every item shows data. Save (**Ctrl+S**).

### Step 9: Universe risks and errors

Add `06_Universe_risks_and_errors.sql` as in 2.2: drop it next to **Universe** and rename it **Universe risks and errors**. Relationship (Universe field = Universe risks and errors field): `Case_Key` = `DQ_Case_Key`.

#### Sheet: Engine check trends

Tables: Universe risks and errors.

1. Create a new worksheet and rename its tab **Engine check trends**.
1. **Columns:** `WEEK(Odag1_Rpt_Start_Dt)` (right-click the pill and choose the second **Week Number** (Week 5, 2015)).
1. **Rows:** `SUM(Issue_Cnt)`.
1. On the Marks card choose **Bar** and drag `Severity_Txt` onto **Color**.
1. Double-click the title and type: **Engine checks by week**

**Check step 9:** open **Engine check trends**: it shows data. Save (**Ctrl+S**).

### Step 10: Selection

Add `17_Selection.sql` as in 2.2: drop it next to **Universe** and rename it **Selection**. Relationship (Universe field = Selection field): `BTCH_ID` = `Sel_Run_Key` and `Case_Key` = `Sel_Case_Key`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Selection** is the sampling engine's result for each weekly case: status, reason, bucket and run. Tableau links it to Universe by batch and case key, so Teradata never has to join the two big tables. In **Edit Relationship** click **Add more fields** to add the second pair. A universe case the engine did not look at has no Selection row; its `Sample_Status` shows as **Null**. To show it as *Not sampled*, right-click `Sample_Status` in the Data pane, **Aliases...**, set the alias of **Null** to `Not sampled`, OK. If Null is not listed there, right-click **Null** in any sheet's color legend instead, **Edit Alias...**, and type `Not sampled`.

#### Calculated field: Candidates

```
SUM(IF [Sample_Status] = 'Selected' OR [Sample_Status] = 'Not selected' OR [Sample_Status] = 'Replaced' THEN 1 ELSE 0 END)
```

#### Calculated field: Universe share (candidates)

```
[Candidates] / TOTAL([Candidates])
```

#### Calculated field: Sample share

```
SUM([Selected_Ind]) / TOTAL(SUM([Selected_Ind]))
```

#### Calculated field: In report period (ODAG1)

Uses ODAG1 data (Universe and Selection sheets reach it through their relationships).

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Odag1_Rpt_End_Dt] = { FIXED [Odag1_Run_Ty] : MAX([Odag1_Rpt_End_Dt]) })
 OR [Odag1_Rpt_Period] = [Report period])
AND [Odag1_Rpt_Start_Dt] >= [Report from] AND [Odag1_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Odag1_Run_Ty] = [Run type])
```

#### Calculated field: In report period (Issues)

Uses ODAG1 data (Universe risks and errors reaches it through Universe).

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Odag1_Rpt_End_Dt] = { FIXED [Odag1_Run_Ty] : MAX([Odag1_Rpt_End_Dt]) })
 OR [Odag1_Rpt_Period] = [Report period])
AND [Odag1_Rpt_Start_Dt] >= [Report from] AND [Odag1_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Odag1_Run_Ty] = [Run type])
```

#### Calculated field: Record key (Issues)

Uses Universe risks and errors.

```
REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([DQ_Case_Key], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([DQ_Case_Key], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

#### Sheet: Engine checks

Tables: Universe risks and errors, Selection.

1. Create a new worksheet and rename its tab **Engine checks**.
1. **Rows:** drag, in this order, `Severity_Txt`, `Issue_Txt`, `Record key (Issues)`, `DQ_AUTHZN_ID`, `Column_Nm`, `Value_Txt`, `DQ_Functional_Area`, `DQ_Determination`, `Sample_Status`.
1. On the Marks card choose **Text**.
1. Drag `SUM(Issue_Cnt)` onto **Text** on the Marks card.
1. Drag `In report period (Issues)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Checks the sampling engine ran on the weekly universe (click a row to open its ODAG1 record below)**

#### Sheet: Universe funnel

Tables: Universe, Selection.

1. Create a new worksheet and rename its tab **Universe funnel**.
1. **Columns:** `SUM(Case_Cnt)`.
1. **Rows:** drag, in this order, `Sample_Status`, `Exclusion_Rsn_Txt`.
1. On the Marks card choose **Bar**.
1. Drag `Exclusion_Check` onto **Color** on the Marks card.
1. Drag `SUM(Case_Cnt)` onto **Label** on the Marks card.
1. Drag `In report period (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Universe to sample: in scope, excluded, candidates, selected**

#### Sheet: Universe by area

Tables: Universe, Selection.

1. Create a new worksheet and rename its tab **Universe by area**.
1. **Columns:** `Determination`.
1. **Rows:** drag, in this order, `Functional_Area`.
1. On the Marks card choose **Square**.
1. Drag `SUM(Case_Cnt)` onto **Color** on the Marks card.
1. Drag `SUM(Case_Cnt)` onto **Label** on the Marks card.
1. Drag `Universe share (candidates)` onto **Tooltip** on the Marks card.
1. Drag `Sample share` onto **Tooltip** on the Marks card.
1. Drag `AVG(Decision_Days)` (right-click the pill: **Measure > Average**) onto **Tooltip** on the Marks card.
1. Drag `Late decision rate` onto **Tooltip** on the Marks card.
1. Drag `Denial rate` onto **Tooltip** on the Marks card.
1. Drag `In report period (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Universe by functional area and determination (click to filter the funnel and CPT codes)**

#### Sheet: Top CPT codes

Tables: Universe, Selection.

1. Create a new worksheet and rename its tab **Top CPT codes**.
1. **Columns:** `SUM(Case_Cnt)`.
1. **Rows:** drag, in this order, `CPT_First`.
1. On the Marks card choose **Bar**.
1. Drag `Sample_Status` onto **Color** on the Marks card.
1. Drag `In report period (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `CPT_First` onto **Filters**, open the **Top** tab, **By field**: Top **15** by **Case_Cnt**, **Sum**, OK. Then right-click the **In report period (ODAG1)** filter pill and choose **Add to Context** so the top 15 is within the report period.
1. Sort `CPT_First`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(Case_Cnt)`, close.
1. Double-click the title and type: **Top 15 CPT codes in the universe (click a code to filter CPT trends)**

#### Sheet: CPT trends

Tables: Universe.

1. Create a new worksheet and rename its tab **CPT trends**.
1. **Columns:** `MONTH(Odag1_Rpt_Start_Dt)` (right-click the pill and choose the second **Month** (May 2015)).
1. **Rows:** drag, in this order, `CPT_First`.
1. On the Marks card choose **Square**.
1. Drag `SUM(Case_Cnt)` onto **Color** on the Marks card.
1. Drag `SUM(Case_Cnt)` onto **Label** on the Marks card.
1. Drag `Sample share` onto **Tooltip** on the Marks card.
1. Drag `Denial rate` onto **Tooltip** on the Marks card.
1. Drag `CPT_First` onto **Filters**, open the **Top** tab, **By field**: Top **15** by **Case_Cnt**, **Sum**, OK.
1. Sort `CPT_First`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(Case_Cnt)`, close.
1. Double-click the title and type: **Cases by CPT code and month, top 15 codes**

**Check step 10:** open **Engine checks**, **Universe funnel**, **Universe by area**, **Top CPT codes**, **CPT trends**: each shows data. Save (**Ctrl+S**).

### Step 11: Runs

Add `02_Runs.sql` as in 2.2: drop it next to **Selection** and rename it **Runs**. Relationship (Selection field = Runs field): `Smpl_Run_ID` = `Runs_Smpl_Run_ID`.

#### Calculated field: Latest report end

Uses ODAG1 data.

```
{ MAX([Odag1_Rpt_End_Dt]) }
```

#### Calculated field: In report period (Runs)

Uses Runs.

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Runs_Rpt_End_Dt] = { FIXED [Runs_Rpt_Run_Ty] : MAX([Runs_Rpt_End_Dt]) })
 OR [Runs_Rpt_Period] = [Report period])
AND [Runs_Rpt_Start_Dt] >= [Report from] AND [Runs_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Runs_Rpt_Run_Ty] = [Run type])
```

#### Calculated field: Delivery deadline

```
DATEADD('hour', [Delivery deadline hour (Friday, CT)], DATETIME(DATEADD('day', 6 - DATEPART('weekday', [As_Of_Dt_Key]), [As_Of_Dt_Key])))
```

#### Calculated field: Delivery

```
IF [Run_Stat] <> 'COMPLETED' AND [Run_Stat] <> 'FINAL' THEN 'Not delivered' ELSEIF [End_Dtts] <= [Delivery deadline] THEN 'On time' ELSE 'Late' END
```

#### Calculated field: In-scope change vs prior month

```
(SUM([In_Scope_Cnt]) - LOOKUP(SUM([In_Scope_Cnt]), -1)) / LOOKUP(SUM([In_Scope_Cnt]), -1)
```

#### Calculated field: Aberration (Runs)

```
IF ABS([In-scope change vs prior month]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Sheet: Run trends

Tables: Runs.

1. Create a new worksheet and rename its tab **Run trends**.
1. **Columns:** `MONTH(As_Of_Dt_Key)` (right-click the pill and choose the second **Month** (May 2015)).
1. **Rows:** `SUM(In_Scope_Cnt)`, then `In-scope change vs prior month`, then `SUM(Shortfall_Cnt)` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `In-scope change vs prior month`, choose **Bar** and drag `Aberration (Runs)` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `Curr_Ind` onto **Filters**, tick only **1**, OK.
1. Double-click the title and type: **In-scope volume, change vs prior month and shortfall**

#### Sheet: Run log

Tables: Runs.

1. Create a new worksheet and rename its tab **Run log**.
1. **Rows:** drag, in this order, `Runs_Rpt_Period`, `Run_Key`, `Run_Ty`, `Run_Kind`, `Run_Stat`, `Delivery`, `Start_Dtts` (right-click the pill: **Exact Date**, then **Discrete**), `Triggered_By`, `Run_Weekday`, `Error_Txt`, `Rerun_Rsn_Txt`, `Override_Rsn_Txt`, `Finalized_By`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(Selected_Cnt)`, `SUM(Target_Cnt)`, `SUM(Shortfall_Cnt)`, `SUM(Duration_Min)`, `SUM(Config_Changed_Ind)`.
1. Right-click each column header, **Edit Alias...**: **Selected**, **Target**, **Shortfall**, **Minutes**, **Config changed**.
1. Sort `Run_Key`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **Sampling runs and their report periods**

#### Dashboard: 5 Sample metrics and CPT trends

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1000**. Text object (two lines): **5 Sample metrics and CPT trends** *(size 16, bold)* / *Requirements 4 and 7 (4.01, 4.02, 7.02 to 7.04): universe to sample, CPT codes and their trends, aberrations over the alert threshold.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Run type** (Single value list) | 10 | 55 | 145 | 50 |
| Parameter control **Report period** (Single value list) | 160 | 55 | 150 | 50 |
| Parameter control **Alert threshold (% change)** (Slider) | 320 | 55 | 300 | 50 |
| Parameter control **Standard decision days** (Slider) | 630 | 55 | 300 | 50 |
| Parameter control **Expedited decision days** (Slider) | 940 | 55 | 300 | 50 |
| Text object: *Pick the run type and report period. Click an area to filter the funnel and CPT codes; click a code to filter CPT trends.* | 1250 | 55 | 340 | 50 |
| Sheet **Universe funnel** | 10 | 110 | 520 | 260 |
| Sheet **Universe by area** | 540 | 110 | 620 | 260 |
| Sheet **Top CPT codes** | 1170 | 110 | 420 | 260 |
| Sheet **CPT trends** | 10 | 375 | 780 | 300 |
| Sheet **Sample trends** | 800 | 375 | 790 | 300 |
| Sheet **Universe trends** | 10 | 680 | 520 | 315 |
| Sheet **Run trends** | 540 | 680 | 520 | 315 |
| Sheet **Engine check trends** | 1070 | 680 | 520 | 315 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

**Check step 11:** open **Run trends**, **Run log**: each shows data. Open **5 Sample metrics and CPT trends**: every item shows data. Save (**Ctrl+S**).

### Step 12: Run figures

Add `05_Run_figures.sql` as in 2.2: drop it next to **Runs** and rename it **Run figures**. Relationship (Runs field = Run figures field): `Runs_Smpl_Run_ID` = `Stat_Smpl_Run_ID`.

#### Calculated field: In report period (Run figures)

Uses Run figures.

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Stat_Rpt_End_Dt] = { FIXED [Stat_Rpt_Run_Ty] : MAX([Stat_Rpt_End_Dt]) })
 OR [Stat_Rpt_Period] = [Report period])
AND [Stat_Rpt_Start_Dt] >= [Report from] AND [Stat_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Stat_Rpt_Run_Ty] = [Run type])
```

#### Sheet: Targets and caps

Tables: Run figures.

1. Create a new worksheet and rename its tab **Targets and caps**.
1. **Rows:** drag, in this order, `Stat_Kind`, `Stat_Nm`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(Stat_Target_Cnt)`, `SUM(Stat_Selected_Cnt)`, `SUM(Stat_Candidate_Cnt)`, `SUM(Limit_Cnt)`, `SUM(Over_Cnt)`, `SUM(Replaced_Cnt)`, `SUM(Stat_Case_Cnt)`, `AVG(Stat_Sampling_Fraction)` (right-click the pill: **Measure > Average**).
1. Right-click each column header, **Edit Alias...**: **Target**, **Selected**, **Candidates**, **Cap limit**, **Over cap**, **Replaced**, **Cases**, **Sampling fraction**.
1. Drag `ATTR(Stat_Txt)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `Stat_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `In report period (Run figures)` onto **Filters**, tick only **True**, OK.
1. Drag `Run_Curr_Ind` onto **Filters**, tick only **1**, OK.
1. Drag `Stat_Kind` onto **Filters**, tick every value except **Parent bucket**, OK.
1. Double-click the title and type: **Targets, caps and what was picked (click a bucket to filter the case list)**

#### Dashboard: 4 Weekly sample

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1000**. Text object (two lines): **4 Weekly sample** *(size 16, bold)* / *Requirement 4 (4.01, 4.03): the weekly sample, prioritized cases, functional area, clinical auditor, the engine's universe checks and 10.02 targets and caps.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Run type** (Single value list) | 10 | 55 | 145 | 50 |
| Parameter control **Report period** (Single value list) | 160 | 55 | 150 | 50 |
| Parameter control **Weekly target** (Slider) | 320 | 55 | 300 | 50 |
| Text object: *Pick the run type and report period. Click a bar or bucket to filter the cases; click a case or check to show its ODAG1 record.* | 630 | 55 | 960 | 50 |
| Sheet **Sample KPIs** | 10 | 110 | 1580 | 90 |
| Sheet **Sample mix** | 10 | 205 | 520 | 300 |
| Sheet **Targets and caps** | 540 | 205 | 1050 | 300 |
| Sheet **Case list** | 10 | 510 | 1050 | 250 |
| Sheet **Engine checks** | 1070 | 510 | 520 | 250 |
| Sheet **ODAG1 record** | 10 | 765 | 1580 | 230 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

**Check step 12:** open **Targets and caps**: it shows data. Open **4 Weekly sample**: every item shows data. Save (**Ctrl+S**).

### Step 13: Batches

Add `09_Batches.sql` as in 2.2: drop it next to **Runs** and rename it **Batches**. Relationship (Runs field = Batches field): `Runs_Smpl_Run_ID` = `Batch_Smpl_Run_ID`.

#### Calculated field: In report period (Batches)

Uses Batches.

```
([Report period] = 'All report periods'
 OR ([Report period] = 'Latest report period' AND [Batch_Rpt_End_Dt] = { FIXED [Batch_Rpt_Run_Ty] : MAX([Batch_Rpt_End_Dt]) })
 OR [Batch_Rpt_Period] = [Report period])
AND [Batch_Rpt_Start_Dt] >= [Report from] AND [Batch_Rpt_End_Dt] <= [Report to]
AND ([Run type] = 'ALL' OR [Batch_Rpt_Run_Ty] = [Run type])
```

#### Sheet: Batches

Tables: Batches.

1. Create a new worksheet and rename its tab **Batches**.
1. **Rows:** drag, in this order, `Batch_Rpt_Period`, `Batch_Btch_ID`, `Batch_Run_Ty`, `Batch_Status`, `Sampled_Status`, `Batch_Run_Stat`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(Source_Cnt)`, `SUM(Closed_Source_Cnt)`, `SUM(Batch_Selected_Cnt)`.
1. Right-click each column header, **Edit Alias...**: **Sources**, **Sources closed**, **Selected**.
1. Sort `Batch_Btch_ID`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **Framework batches and whether each was sampled**

**Check step 13:** open **Batches**: it shows data. Save (**Ctrl+S**).

### Step 14: Revalidation

Add `07_Revalidation.sql` as in 2.2: drop it next to **Runs** and rename it **Revalidation**. Relationship (Runs field = Revalidation field): `Runs_Smpl_Run_ID` = `Reval_Smpl_Run_ID`.

#### Sheet: Revalidation

Tables: Revalidation.

1. Create a new worksheet and rename its tab **Revalidation**.
1. **Rows:** drag, in this order, `Reval_Run_Key`, `Reval_Dtts` (right-click the pill: **Exact Date**, then **Discrete**), `Reval_Stat`, `Signed_Off`, `Signoff_By`, `Reval_Error_Txt`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(Orig_Selected_Cnt)`, `SUM(Replay_Selected_Cnt)`, `SUM(Same_Cnt)`, `SUM(Only_Orig_Cnt)`, `SUM(Only_Replay_Cnt)`, `SUM(Missing_Cnt)`, `SUM(Days_To_Signoff)`.
1. Right-click each column header, **Edit Alias...**: **Original**, **Replay**, **Same**, **Only original**, **Only replay**, **Missing**, **Days to sign-off**.
1. Drag `ATTR(Diff_Txt)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Double-click the title and type: **Six-monthly revalidation against history and sign-off**

**Check step 14:** open **Revalidation**: it shows data. Save (**Ctrl+S**).

### Step 15: Rules

Add `03_Rules.sql` as in 2.2: drop it next to **Run figures** and rename it **Rules**. Relationship (Run figures field = Rules field): `Stat_Rule_ID` = `Rule_ID`.

#### Sheet: Sampling rules

Tables: Rules.

1. Create a new worksheet and rename its tab **Sampling rules**.
1. **Rows:** drag, in this order, `Seq_Nbr` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Rule_Class_Cd`, `Rule_Nm`, `Rule_Ty`, `Level_Nbr` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Parent_Path_Txt`, `Quota_Cd`, `In_Effect`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `MIN(Quota_Val)` (right-click the pill: **Measure > Minimum**), `MIN(Max_Val)` (right-click the pill: **Measure > Minimum**).
1. Right-click each column header, **Edit Alias...**: **Quota**, **Cap**.
1. Drag `ATTR(Rule_Desc)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(Rule_Sql_Txt)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `Seq_Nbr`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Double-click the title and type: **Sampling configuration: levels, buckets, quotas and caps (right-click a rule to see its run figures on 4 Weekly sample)**

**Check step 15:** open **Sampling rules**: it shows data. Save (**Ctrl+S**).

### Step 16: Refinement

Add `08_Refinement.sql` as in 2.2: drop it next to **Rules** and rename it **Refinement**. Relationship (Rules field = Refinement field): `Rule_ID` = `Refine_Rule_ID`.

#### Sheet: Refinement

Tables: Refinement.

1. Create a new worksheet and rename its tab **Refinement**.
1. **Rows:** drag, in this order, `Row_Kind`, `Finding_Ty`, `Finding_Nm`, `Refine_Rule_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Review_Status`, `Finding_Txt`.
1. On the Marks card choose **Text**.
1. Drag `SUM(Refine_Case_Cnt)` onto **Text** on the Marks card.
1. Drag `ATTR(Review_Txt)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(Threshold_Txt)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Double-click the title and type: **Opportunities to refine the rules and their human review**

**Check step 16:** open **Refinement**: it shows data. Save (**Ctrl+S**).

### Step 17: Retention

Retention goes in **its own data source**, not in ODAG1 Sampling. It counts the rows kept per data year for every table (ODAG1, the universe, the sample and the sampling tables), so it shares no key with any of them, and linking it to one would only confuse. **Data > New Data Source > Teradata**, sign in as in 2.1, drag **New Custom SQL** onto the empty canvas, paste `10_Retention.sql`, **OK**, rename the table **Retention** and the data source **ODAG1 Retention** (top left). Make it an extract the same way as in step 1. Each sheet reads one data source: pick **ODAG1 Retention** at the top of the Data pane before you build the Retention sheet.

#### Sheet: Retention

Tables: Retention.

1. Create a new worksheet and rename its tab **Retention**.
1. **Columns:** `Data_Year` (if it turns green, right-click it: **Dimension**, then **Discrete**).
1. **Rows:** drag, in this order, `Object_Nm`.
1. On the Marks card choose **Text**.
1. Drag `SUM(Row_Cnt)` onto **Text** on the Marks card.
1. Double-click the title and type: **Inputs and outputs kept, rows by data year (10-year retention)**

#### Dashboard: 6 Operations and configuration

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1000**. Text object (two lines): **6 Operations and configuration** *(size 16, bold)* / *Requirements 3, 6, 8, 9 and 10: runs on schedule, batches, revalidation and sign-off, refinement, 10-year retention and the sampling configuration.* *(size 9)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Run type** (Single value list) | 10 | 55 | 145 | 50 |
| Parameter control **Report period** (Single value list) | 160 | 55 | 150 | 50 |
| Parameter control **Delivery deadline hour (Friday, CT)** (Slider) | 320 | 55 | 300 | 50 |
| Text object: *Click a run or batch to filter the other views (right-click a run: open its weekly sample).* | 630 | 55 | 960 | 50 |
| Sheet **Run log** | 10 | 110 | 780 | 220 |
| Sheet **Batches** | 800 | 110 | 790 | 220 |
| Sheet **Revalidation** | 10 | 335 | 780 | 200 |
| Sheet **Refinement** | 800 | 335 | 790 | 200 |
| Sheet **Retention** | 10 | 540 | 520 | 455 |
| Sheet **Sampling rules** | 540 | 540 | 1050 | 455 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown. The parameter controls work for every sheet because the sheets filter on the **In report period** / **In GRE run** / **In report window** fields.

**Check step 17:** open **Retention**: it shows data. Open **6 Operations and configuration**: every item shows data. Save (**Ctrl+S**).

## Part 5: The 0 Start here dashboard

Size **1600 x 1000**. Header text object (two lines): **0 Start here** *(size 16, bold)* / *Read this first. This page runs no queries, so the workbook opens at once.* *(size 9)*. Then three text objects *(size 9)*, nothing else, so the page sends no query:

| Item | x | y | w | h |
|---|---|---|---|---|
| Text: *1. Make the extract before opening any other dashboard: Data menu > ODAG1 Sampling > Extract Data... > Data Storage: Logical Tables, Number of Rows: All rows > Extract. Save the .hyper file. Then do the same for ODAG1 Retention. Tableau runs each of the 18 queries once.* | 10 | 70 | 1580 | 60 |
| Text: *2. Without the extract, every sheet and every filter sends its own query to Teradata, and a dashboard can take 30 minutes or more to open.* | 10 | 140 | 1580 | 60 |
| Text: *3. When the extract has finished, open 1 Overview. After each weekly run, refresh it: Data menu > ODAG1 Sampling > Extract > Refresh. Once published, Tableau Server refreshes it on a schedule (guide Part 7).* | 10 | 210 | 1580 | 60 |

Drag the **0 Start here** tab to the far left and save the workbook while it is the open tab: Tableau opens a workbook on the tab it was saved on.

You move between dashboards with the tabs at the top (in Desktop, and on Tableau Server when you publish with **Show Sheets as Tabs** ticked). If you want buttons as well, drag **Navigation** from *Objects* into the header, **Edit Button...**, *Navigate to* the dashboard; the ready workbook has none.

## Part 6: The actions (links between sheets)

The ready workbook has no actions yet: add them by hand. Open each dashboard, **Dashboard > Actions...**, **Add Action**, and create the actions listed for it. *Run on* **Select** fires on a click; **Menu** puts a link in the tooltip menu (right-click or hover a mark).

- **Change Parameter**: *Source sheets* the sheet, *Target parameter*, *Source field*, *Aggregation* **None**, *Clearing the selection will* **Keep current value**.
- **Go to Sheet**: *Source sheets* the sheet, *Target sheet* the dashboard.
- **Filter**: *Source sheets* the sheet, *Target sheets* (pick the dashboard first, then the sheet), *Clearing the selection will* **Show all values**, *Filter* as listed. For **Selected fields**, add the source field and the target field as a pair.
- An action whose source field is not on Rows uses the copy on **Detail** that its sheet step added.

| # | Dashboard | Type | Source sheet | Run on | Target | Field | Name |
|---|---|---|---|---|---|---|---|
| 1 | 1 Overview | Go to Sheet | Universe KPIs | Select | 2 Universe data |  | Open universe data |
| 2 | 1 Overview | Go to Sheet | Risk KPIs | Select | 3 Universe risks and errors |  | Open risks and errors |
| 3 | 1 Overview | Go to Sheet | Sample KPIs | Select | 4 Weekly sample |  | Open the weekly sample |
| 4 | 1 Overview | Go to Sheet | Universe trends | Select | 5 Sample metrics and CPT trends |  | Open sample metrics (universe trends) |
| 5 | 1 Overview | Go to Sheet | Risk trends | Select | 3 Universe risks and errors |  | Open risks and errors (trends) |
| 6 | 1 Overview | Go to Sheet | Sample trends | Select | 5 Sample metrics and CPT trends |  | Open sample metrics (sample trends) |
| 7 | 2 Universe data | Filter | Universe pulls | Select | Slice and dice, Every universe row | Selected fields: Odag1_BTCH_ID = Odag1_BTCH_ID | Filter by pull |
| 8 | 2 Universe data | Filter | Slice and dice | Select | Every universe row | Selected fields: Slice 1 = Slice 1, Slice 2 = Slice 2 | Filter rows by cell |
| 9 | 2 Universe data | Change Parameter | Universe pulls | Menu | Report period | Odag1_Rpt_Period | Make this pull's report period current |
| 10 | 3 Universe risks and errors | Change Parameter | Risk and error list | Select | Selected record | GX_Record_Key | Show ODAG1 record (risk) |
| 11 | 3 Universe risks and errors | Filter | GRE results by rule | Select | Risk and error list | Selected fields: GR_Rule_ID = GX_Rule_ID | Filter risks by rule |
| 12 | 3 Universe risks and errors | Filter | Results by type | Select | Risk and error list | All fields | Filter risks by type |
| 13 | 3 Universe risks and errors | Filter | GRE rules | Select | GRE results by rule | Selected fields: GR_Rule_ID = GR_Rule_ID | Filter results by rule |
| 14 | 3 Universe risks and errors | Change Parameter | GRE run log | Select | GRE run | GA_Run_Key | Make GRE run current |
| 15 | 4 Weekly sample | Change Parameter | Case list | Select | Selected record | Record key (Sample) | Show ODAG1 record (case) |
| 16 | 4 Weekly sample | Change Parameter | Engine checks | Select | Selected record | Record key (Issues) | Show ODAG1 record (engine check) |
| 17 | 4 Weekly sample | Filter | Sample mix | Select | Case list | All fields | Filter cases by area |
| 18 | 4 Weekly sample | Filter | Targets and caps | Select | Case list | Selected fields: Stat_Nm = SMPL_STRATUM_PATH | Filter cases by bucket |
| 19 | 5 Sample metrics and CPT trends | Filter | Universe by area | Select | Universe funnel, Top CPT codes, CPT trends | All fields | Filter by area |
| 20 | 5 Sample metrics and CPT trends | Filter | Top CPT codes | Select | CPT trends | Selected fields: CPT_First = CPT_First | Filter CPT trends |
| 21 | 6 Operations and configuration | Change Parameter | Run log | Select | Report period | Runs_Rpt_Period | Make this run's report period current |
| 22 | 6 Operations and configuration | Change Parameter | Batches | Select | Report period | Batch_Rpt_Period | Make this batch's report period current |
| 23 | 6 Operations and configuration | Go to Sheet | Run log | Menu | 4 Weekly sample |  | Open the weekly sample for this run |
| 24 | 6 Operations and configuration | Filter | Refinement | Select | Sampling rules | Selected fields: Refine_Rule_ID = Rule_ID | Show this rule |
| 25 | 6 Operations and configuration | Filter | Sampling rules | Menu | Targets and caps (on 4 Weekly sample) | Selected fields: Rule_ID = Stat_Rule_ID | Show run figures for this rule |
| 26 | 3 Universe risks and errors | Filter | GRE results by rule | Menu | Rule exceptions (on 7 Rule exceptions) | Selected fields: GR_Rule_ID = GX_Rule_ID | Show this rule's exceptions |
| 27 | 3 Universe risks and errors | Filter | GRE rules | Menu | Rule exceptions (on 7 Rule exceptions) | Selected fields: GR_Rule_ID = GX_Rule_ID | Show this rule's exceptions |

How you use them:

- **Overview to detail.** On **1 Overview**, click a KPI row or a trend: Tableau opens its dashboard.
- **Exception to actual data.** On **3 Universe risks and errors**, click a row in *Risk and error list*: *ODAG1 record* below shows every column of that record, for every pull. On **4 Weekly sample**, click a case in *Case list* or a row in *Engine checks*: the same *ODAG1 record* sheet on that dashboard shows it.
- **Universe data.** On **2 Universe data**, set the run type and report period or report dates, pick **Slice by** and **Then by**; click a pull or a table cell to list just those rows.
- **Report period everywhere.** Pick a run type and report period on any dashboard, or click a run or batch on **6 Operations and configuration**: every sampling sheet follows, because the parameters are shared.
- **Rule to its exceptions.** On **3 Universe risks and errors**, right-click (or hover) a rule in *GRE results by rule* or *GRE rules* and choose **Show this rule's exceptions**: **7 Rule exceptions** opens with every exception of that rule and every column of each record from ODAG1 data.
- **GRE run everywhere.** Pick a GRE run, or click one in *GRE run log* on **3 Universe risks and errors**.
- **Rules.** Right-click a sampling rule (6 Operations and configuration) to see its targets and caps on 4 Weekly sample; click a GRE rule to filter its results; click a refinement finding to show its rule.

The drill-through reads the record key from each exception: `13_GRE_exceptions.sql` finds `AUTHZN_ID` and `AUTHZN_REVSN_NUM` in the rule's `src_key_cols` (columns separated by `|`) and takes the value at the same position of the exception's `src_key_value`. A rule whose `src_key_cols` lacks either column (for example the ODAG1_FILE rules on the NAS file) has no record key and shows no ODAG1 record. `SRC_DATA_KEY` is the same for every UMCM row today, so it is only a filter, never a key.

## Part 7: Publish, hide the sheets and check

Publish the data source so Tableau Server refreshes it:

1. Publish the three data sources, **ODAG1 Sampling**, **ODAG1 Retention** and **ODAG1 Report periods**, the same way: **Server > Publish Data Source > ODAG1 Sampling**. Choose the project; under **Authentication** choose **Embedded password**; tick **Update workbook to use the published data source**; **Publish**.
2. On Tableau Server, open the published data source, **Extract Refreshes** tab, **New Extract Refresh**: **Full refresh**, the schedule you want (for example daily at 6 AM and 2 PM), **Create**.

Why this does not run out of spool:

- Every query reads one table, with no window functions, no cross join and no join between two big tables. The joins that used to run in Teradata (Universe to SampleSelection, Universe to the issue list) are now relationships, and Tableau does them inside the extract.
- **Logical tables** makes Tableau pull each table with its own query, so no query joins the tables.
- 10 years of ODAG1 is about 110 million rows (daily, weekly and monthly pulls). If the refresh of **ODAG1 data** alone still reports *No more spool space*, the query itself is fine but the answer is bigger than your Teradata user's spool limit: ask the DBA to raise spool for the account that refreshes the extract.

Then hide the sheets and check:

1. Right-click each dashboard tab, **Hide All Sheets** (already done in the ready workbook). Only the 8 dashboards remain as tabs; the sheets are still in the workbook (right-click a dashboard item, **Go to Sheet** to edit one).
2. Drag the dashboard tabs into the order 0 to 7 and save.
3. Open **1 Overview**: the three KPI rows and trends show data. Click a KPI row: its dashboard opens (once the Part 6 actions are added).
4. Open **2 Universe data**: the KPIs show the last 10 years of current rows. Change **Run type** and the report dates: every sheet changes. Change **Slice by** and **Then by**: the table changes. Click a cell: the rows below filter.
5. Open **3 Universe risks and errors**, pick a GRE run, click a risk: the ODAG1 record changes. Click a rule in *GRE results by rule*: the list filters to it. Right-click it and choose **Show this rule's exceptions**: **7 Rule exceptions** opens with its exceptions and their ODAG1 records.
6. Open **4 Weekly sample**: the KPIs show the latest report period. Click a case: its ODAG1 rows show at the bottom.
7. Open **5 Sample metrics and CPT trends**, move **Alert threshold (% change)**: the aberration colours change. Click a CPT code: CPT trends filters.
8. Open **6 Operations and configuration**, click a run in the run log, then open **4 Weekly sample**: it shows that report period.
9. If a sheet shows a red error, open it (**Go to Sheet**) and check its pills against its step in Part 4. If the GRE sheets are empty, check that HSABC_V has rows whose rule_group starts with ODAG1, and that the GRE run drop-down holds a run. If the universe tab is empty, check that RequestControl has rows for project UMCM, table ODAG1, with report dates in the window.
10. **File > Save**, close Tableau, and open the file again to make sure it opens cleanly.
11. Before putting the workbook in git, save it over `ODAG1_Sampling_Dashboard.twb` and take the server name out (PowerShell):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace "server='[^']*'", "server='TERADATA_SERVER'" -replace 'server="[^"]*"', 'server="TERADATA_SERVER"' | Set-Content $f -Encoding utf8
    ```

## Part 8: What each requirement uses

From *Clinical Audit Sample Optimization* (Phase 1, HealthSpring UM).

| Requirement | Where | Sheets |
|---|---|---|
| 1.01 to 1.03 Universe pull, frequency, fields | 2 Universe data | Universe KPIs, Universe pulls (run type, report period, batch, file, version), Slice and dice, Every universe row (every field) |
| 2.01 Review the daily, weekly, monthly universe | 3 Universe risks and errors | Risk KPIs, Risk and error list, Schedule filter |
| 2.02 Cases in error or at risk, by rule | 3 Universe risks and errors | Risk and error list, GRE results by rule, GRE rules |
| 2.03 One-year look back | 3 Universe risks and errors | Risk trends (monthly, by result type) |
| 2.04 Dashboard summary and detail: rule, result type, category, risk scoring, priority | 3 Universe risks and errors | Risk KPIs, Results by type, Risk and error list (Record risk, sorted by risk), ODAG1 record |
| 2.05 Notify teams | not a dashboard item | done by the Airflow jobs; the dashboard shows the same output |
| 2.06 Runs every day, many users | 3 Universe risks and errors | GRE run log, GRE errors |
| 3.01, 3.02, 6.01, 6.02 Store inputs and outputs 10 years | 6 Operations and configuration, 2 Universe data | Retention (rows kept by data year), Universe data (10-year window) |
| 4.01 Weekly sample criteria and mix | 4 Weekly sample, 5 Sample metrics and CPT trends | Sample mix, Targets and caps, Universe funnel, Universe by area, Top CPT codes, CPT trends |
| 4.02 Validate against history | 6 Operations and configuration, 5 Sample metrics and CPT trends | Revalidation, trends |
| 4.03 Sample output by Friday 3pm CT: prioritized cases, functional area, clinical auditor, universe risks | 4 Weekly sample, 6 Operations and configuration | Case list (priority order), Sample KPIs, Engine checks, ODAG1 record, Run log (Delivery on time or late) |
| 4.04 Runs every Friday | 6 Operations and configuration | Run log, Batches |
| 5 Queue in the audit tool | not a dashboard item | stretch requirement, outside Tableau |
| 7.01 Shared dashboards | all | the 6 dashboards, with 1 Overview showing everything together |
| 7.02 Aberrations over x% vs prior month | 5 Sample metrics and CPT trends | Run trends, Universe trends (Alert threshold slider) |
| 7.03, 7.04 Trends and frequency of high-risk errors | 5 Sample metrics and CPT trends, 3 Universe risks and errors | CPT trends, Sample trends, Engine check trends, Risk trends |
| 8.01 to 8.03 Revalidation, human checkpoints, refinement | 6 Operations and configuration | Revalidation, Run log (finalized by, overrides), Refinement |
| 9 Scalable | 6 Operations and configuration, 3 Universe risks and errors | Sampling rules, GRE rules (configuration, not code) |
| 10.01, 10.02 Configurable frequency and case mix | 6 Operations and configuration, 4 Weekly sample | Run log (run type), Sampling rules, Targets and caps |

Not covered by the data yet: 2.04 *results that would invalidate the CMS submission* needs a marker on the GRE rule (for example a category value); once the rules carry it, add it as a filter on *Risk and error list*.
