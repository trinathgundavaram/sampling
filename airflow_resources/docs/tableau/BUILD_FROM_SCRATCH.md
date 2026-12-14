# ODAG1 Sampling dashboard: build it from scratch in Tableau

The workbook `ODAG1_Sampling_Dashboard.twb` (in this folder) is already built: two data sources (**ODAG1 Sampling** with 16 tables and **ODAG1 Retention** with the Retention table), 9 parameters, 88 calculated fields, 40 worksheets and **8 dashboards**: **0 Start here** plus the 7 dashboards below. Every worksheet is hidden, so only the dashboards show as tabs. The workbook opens on **0 Start here**, which holds only text and runs no queries. This guide is what is inside it, step by step, so you can check it or build the same thing by hand.

**Quick start: use the ready workbook**

1. Pull the repository (Part 1, step 1).
2. Put the server name in before you open the file, so Tableau asks only for your user name and password. The file says `TERADATA_SERVER` instead of the real server name, and each of its two data sources (**ODAG1 Sampling**, **ODAG1 Retention**) has its own connection, so without this Tableau asks for the server twice, and every sheet of a data source you skip stays empty. In PowerShell, with your server in place of `YOUR_SERVER`, make your own copy in Documents and open that copy (run it again after each pull):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace 'server="TERADATA_SERVER"', 'server="YOUR_SERVER"' | Set-Content "$env:USERPROFILE\Documents\ODAG1_Sampling_Dashboard.twb" -Encoding utf8
    ```

   Sign in once for each data source when Tableau asks. If you cancel one, its sheets stay empty and the **Data Source** tab lists only the data sources that signed in: close the workbook without saving and open it again.
3. The workbook opens on **0 Start here**. Stay there and make the extract first: **Data > ODAG1 Sampling > Extract Data...**, **Data Storage: Logical Tables**, **Number of Rows: All rows**, **Extract**, and save the `.hyper` file in your Documents folder. Do the same for **ODAG1 Retention**. Tableau runs each of the 17 queries once. On a live connection every sheet and filter sends its own query to Teradata, and a dashboard can take 30 minutes or more. If you opened a dashboard by mistake and a **Processing request** box appears, click **Cancel** and go back to **0 Start here**. Then publish it (Part 7).
4. Add the click actions by hand (Part 6). The file has no actions or buttons yet: those are easiest to add in Tableau. On the **Run type** cards that open on **Weekly**, untick **Customize > Show "All" Value**; leave it ticked on the others. On **Every universe row**, **ODAG1 record** and **Authorization records**, set **Analysis > Table Layout > Advanced > Rows** to **50** levels, so every column gets its own place. On **Severity trends by run type**, right-click the exceptions axis, **Edit Axis**, and choose **Independent axis ranges for each row or column**.
5. Click the **0 Start here** tab, then **File > Save**, so the workbook opens there next time. Before putting it back in git, take the server name out (Part 7, step 11).

If a sheet shows a red error after you sign in, open it (right-click the dashboard item, **Go to Sheet**) and compare its pills with its step in Part 4.

To build it yourself instead, follow every part in order. Part 4 builds the workbook in 17 steps, one table at a time, starting with the dashboard that needs the fewest tables. After each step every sheet you have built works, so a problem shows up in the step that caused it. If the ready workbook gives error 2805CF18 or opens with blank sheets, build it by hand this way. `BUILD_COMPLETE_WORKBOOK.md` builds the same workbook part by part (all tables first, then parameters, fields, sheets, dashboards) and lists every relationship with its join condition in its section 2.3.

Nothing is created in Teradata: Tableau only reads. The sampling tables, the ODAG1 table and GOVT_RGLTRY_RequestControl are read from **HSLABBOSS**; the GRE rules engine tables from **HSABC_V**.

When building by hand, follow the parts in order and type every name exactly as written, because the calculated fields refer to fields and parameters by name.

## Contents

1. Before you start
2. Connect (2.4: if the relationships stay red; 2.5: every run type)
3. The parameters
4. Build it in 17 steps, one table at a time
5. The 0 Start here dashboard
6. The actions (links between sheets)
7. Publish, hide the sheets and check
8. What each requirement uses
9. Export the data
10. The look: colors and short field names

The dashboards:

| Dashboard | What it shows | Requirements |
|---|---|---|
| 0 Start here | Text only: how to make and refresh the extract. The workbook opens here and runs no queries | none |
| 1 Overview | Everything together: universe, risk and sample KPIs and their trends; a click opens the detail | Everything together: the universe (requirement 1), its risks and errors (requirement 2) and the weekly sample (requirement 4), with trends. |
| 2 Universe data | Every current ODAG1 row for up to 10 years: KPIs, determinations by request type, days to decision, every pull with its report period, and every row and column | Requirement 1 (1.01 to 1.03): every current ODAG1 row for up to 10 years, by run type and report period, with the determination, request type and decision time mix. |
| 3 Universe risks and errors | GRE rule results, exception rate, rules that fail most by period, exceptions by service type, and risks and errors with the full ODAG1 record of whatever you click, GRE runs, errors and rules | Requirement 2 (2.01 to 2.06): GRE rule results, risks and errors by rule, result type, category, risk and priority, the full ODAG1 record, GRE runs, errors and rules. |
| 4 Weekly sample | The weekly sample for one report period: KPIs, mix, targets and caps, prioritized case list with risk, GRE exceptions on the cases, sample against universe, the engine's checks, ODAG1 record | Requirement 4 (4.01, 4.03): the weekly sample, prioritized cases, functional area, clinical auditor, GRE exceptions on the sampled cases, sample against universe, the engine's universe checks and 10.02 targets and caps. |
| 5 Sample metrics and CPT trends | Universe to sample, CPT codes and CPT trends, sample, universe and run trends with aberration flags | Requirements 4 and 7 (4.01, 4.02, 7.02 to 7.04): universe to sample, CPT codes and their trends, aberrations over the alert threshold. |
| 6 Operations and configuration | Sampling runs, batches, revalidation, refinement, retention and the sampling configuration | Requirements 3, 6, 8, 9 and 10: runs on schedule, batches, revalidation and sign-off, refinement, 10-year retention and the sampling configuration. |
| 7 Records behind a number | Every ODAG1 record behind a number you click, with every column | Opened from dashboards 1 to 5 |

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

Check after each table: its name on the canvas is the name the step gives, not *Custom SQL Query*. Click it and look at the grid at the bottom. No field name may end in brackets (for example `SAMPLING_RUN_FIGURE_RUN_KEY (Runs)`). If one does, that table got the wrong query: its drop-down, **Edit Custom SQL Query**, paste the right file.

Which table holds what:

| Table | Holds |
|---|---|
| Universe sample | the ODAG1 universe of every sampled batch, one row per case, with derived area, determination, timeliness and the data checks |
| Selection | the sampling outcome of each case: status, exclusion and reason, bucket, priority and run |
| Sampling runs | one row per sampling run: status, counts, timings, reasons, delivery |
| Sample | the selected cases with their bucket, weight and reason |
| Sampling run figures | targets, caps, candidates and selections per bucket and cap |
| Universe sample issues | one row per data issue found in the universe (10 row-level checks) |
| Sampling revalidation, Sampling refinement, Request batches | internal controls and framework batches |
| Retention | rows kept per run type and batch for every table; its own data source, **ODAG1 Retention** |
| Sampling rules | the sampling configuration |
| GRE rules, GRE results, GRE exceptions, GRE rule audit, GRE rule errors | the rules engine: data validation rules of rule group UMCM1 (the ODAG1 table and file), results per rule and run, one exception per record per rule, runs, and rules that failed to run |
| Universe ODAG1 | every row of the ODAG1 table with its report period, for requirement 1, the record drill-through and the universe pulls |

### 2.3 The finished data source

After step 17 the canvas looks like this (Tableau may draw it from a different corner; the lines are what matter):

```
Universe ODAG1 (all ODAG1 data) ─┬─ GRE exceptions ─┬─ GRE results ── GRE rule audit
                                 │                  └─ GRE rules ── GRE rule errors
                                 └─ Universe sample (sampled batches) ─┬─ Selection ───────── Sampling runs ─┬─ Sampling run figures ── Sampling rules ── Sampling refinement
                                                                   │                                     ├─ Request batches
                                                                   │                                     └─ Sampling revalidation
                                                                   ├─ Sample
                                                                   └─ Universe sample issues
```

Every line is a real key. The left side is all ODAG1 data and the GRE rules engine, which checks all of it. Everything under **Universe sample** is weekly sampling. A sheet only joins tables when it uses fields from more than one, so a sheet built on ODAG1 data or the GRE tables alone always reads all the data.

Rename the data source in step 1 already: click its name at the top left and type **ODAG1 Sampling**.

### 2.4 If the relationships stay red in the ready workbook

Signed in, but the lines between the tables stay red and say *This relationship references unknown field ...*: Tableau has not read the tables' columns. One query that fails in Teradata is enough to make every line red and stop the sheets opening (error 2805CF18). Find it first: run each file in Teradata SQL Assistant with `SAMPLE 10` added at the end, or in Tableau open each table's **Edit Custom SQL** and click **Preview Results...**. Fix or report the one that fails, then **Data > ODAG1 Sampling > Refresh**. If they are still red, build the data source in Tableau and swap it in. The sheets, calculated fields and parameters stay, because every field name is the same.

1. **Data > New Data Source > Teradata**, sign in.
2. Add the 16 tables of ODAG1 Sampling as in the steps of Part 4: paste each file, rename each table, set each relationship. ODAG1 Retention is a data source of its own and is not affected.
3. Rename the new data source: right-click its name at the top of the Data pane, **Rename**, `ODAG1 Sampling (new)`.
4. Open any sheet, for example **Case list**. **Data > Replace Data Source...**: *Current* **ODAG1 Sampling**, *Replacement* **ODAG1 Sampling (new)**, **OK**. Every sheet now reads the new one; the calculated fields are copied over.
5. Right-click the old **ODAG1 Sampling** in the Data pane, **Close**. Rename the new one to `ODAG1 Sampling`.
6. Set the alias of **Null** on `SAMPLE_SELECTION_SAMPLE_STATUS` to `Not sampled` again (Part 4, step 10).
7. Make the extract (Part 4, step 1) and save.

### 2.5 Every run type

Sampling may run for any run type. No query is limited to one run type. `01_Universe.sql` and `06_Universe_risks_and_errors.sql` read the current ODAG1 rows of every batch the sampling engine ran on: the batch and run type of each row must have a run in `GOVT_RGLTRY_SamplingRun` (an `IN (SELECT ...)` on that small table, not a join, so the big ODAG1 read stays one table). `17_Selection.sql` and `09_Batches.sql` read every run type; in 09 a batch's request control rows and its run are matched on batch and run type. The relationships stay as they are: the sampling tables link to Universe by batch id. `01_Universe.sql` also reads the run type of each row and its report dates from RequestControl (a small lookup join), so the sampling sheets pick run types and dates from the sampled batches only.

**Run type, report start and report end per section.** ODAG1 data, the GRE rule exceptions, the GRE results and the sampling tables each carry their own run type and report period from RequestControl, so each section has its own three drop-downs, read from its own table's columns:

1. **Run type**: **Daily**, **Weekly**, **Monthly** or **Ad hoc**. The all-records and GRE cards open on **(All)**, which shows one run type only: the first that has data, in the order daily, weekly, monthly, ad hoc. The sampling cards open on **Weekly**. Every count, comparison and trend is for one run type, and the sheets show which. Each card lists only the run types its own table has rows for: if no monthly run was ever sampled, the sampling cards do not list Monthly, even when the all-records card does. A new run type shows on the card after the next extract refresh. When one batch ID was used by more than one run type, its GRE rows count under the first of them in the same order.

   The tables store codes (`DLY`, `WKLY`, `MNTH`). The GRE and ODAG1 cards turn them into names with the **Run type (...)** fields. On the sampling fields the names are aliases: right-click each field ending in `RUN_TY` (not the ones ending in `LABEL`), **Aliases...**, and give `DLY`, `WKLY`, `MNTH` and the ad hoc code the names **Daily**, **Weekly**, **Monthly** and **Ad hoc**. Then **Default Properties > Sort > Manual**, in that order. The formulas keep using the codes.
2. **Report start**: the report start dates, as `10/01/2026`. The newest batch of each run type has **(Latest Batch)** after its date: the batch with the latest report end and, when that period was run again, the one loaded last (all-records data and exceptions: load time; GRE results: start time of the GRE run; sampling tables: last batch ID). The card opens on **(All)**, which shows the newest batch only, never several added together. While **Run type** is on **(All)**, the list can show one **(Latest Batch)** date for each run type; pick a run type and one is left. **No report period** holds batches RequestControl has no dates for. Sampling batches like that keep the run type of their own sampling run, so they stay under the right run type.
3. **Report end**: the report end dates that go with the start picked. When one period has several batches, each is listed with its batch ID and the newest one is shown: pick another to see that batch alone.

If you change the run type while a date is picked, set **Report start** back to **(All)** or pick a date of the new run type. The KPI rows show the report start and end dates next to the numbers. **1 Overview** shows the three sections side by side, so the ODAG1 counts, the exception counts and the sample counts are never added together.

**Logs with one row per batch.** **GRE run log**, **GRE errors**, **Revalidation** and **Retention** have a **Run type** card of their own and list every batch of the run type picked, so they have no report start or end. Name these cards **Run type (GRE runs)**, **Run type (GRE errors)**, **Run type (Revalidation)** and **Run type (Retention)**. A GRE run, result, exception or error whose batch is not in RequestControl shows under **No run type** on its card, never under a run type it does not have; check that value so no failed rule or exception is missed.

**Scheduled and ad hoc runs.** DLY (daily), WKLY (weekly) and MNTH (monthly) are scheduled; every other run type (ADH, IN1, IN2, CMS or any added later) is ad hoc. The trends compare a period with the one before of the same run type: they show the run type picked on the card, never two together, and the date axis is by day, so daily runs show daily points, weekly runs weekly and monthly runs monthly. Ad hoc runs are left off the trends (the **Scheduled run type (...)** filters), because a change against the previous ad hoc run means nothing; they still show in every KPI, list, record and exception when picked on the cards. To make a new run type scheduled, add it to the three values in each **Scheduled run type (...)** field.

## Part 3: The parameters

### 3.1 Create the parameters

Create all 9 parameters now, before Part 4. Go to **Sheet 1**. In the Data pane click the arrow at the top, **Create Parameter...**, and create these.

| Name | Data type | Current value | Allowable values | Settings |
|---|---|---|---|---|
| Alert threshold (% change) | Float | 0.2 | Range | Minimum 0, Maximum 1, Step size 0.05 |
| Standard decision days | Integer | 7 | Range | Minimum 1, Maximum 60, Step size 1 |
| Expedited decision days | Integer | 3 | Range | Minimum 1, Maximum 14, Step size 1 |
| Delivery deadline hour (Friday, CT) | Integer | 15 | Range | Minimum 0, Maximum 23, Step size 1 |
| Selected record | String | (leave empty) | All |  |
| Show records | String | No | List | No, Yes |
| Color bars by | String | Approved or denied | List | Type these values, one per row: Approved or denied, Standard or expedited |
| High-risk compliance flags | Integer | 3 | Range | Minimum 1, Maximum 20, Step size 1 |
| Trend by | String | Report period | List | Type these values, one per row: Report period, Month, Quarter, Year |

The run type, report start and report end are not parameters: each section picks them on its own drop-down cards (2.5), filled from the data.

**Selected record** holds the record you click; the click actions fill it (Part 6). **Trend by** adds the batches of the run type picked up into months, quarters or years, so every trend and change can be read per report period, month, quarter or year (requirements 7.02 and 7.03). **Standard decision days** is 7, the limit since 1/1/2026, and 14 more days count when the timeframe extension is `Y` (21 standard, 17 expedited); Part B drugs always use 72 hours (3 days), expedited Part B 24 hours (1 day). **High-risk compliance flags** is how many Compliance Flags make a record high risk (requirement 2.04 says *high volume* without a number; 3 is a starting value you can change on the dashboard).

## Part 4: Build it in 17 steps, one table at a time

Each step adds one table to the data source, then the calculated fields and sheets that table makes possible, then any dashboard whose sheets are now all there. Do the steps in order. At the end of each step, open each new sheet and check it shows data before you go on; if it does not, the problem is in that step.

| Step | Adds table | Then build | Dashboard finished |
|---|---|---|---|
| 1 | Universe ODAG1 | Universe KPIs, Authorization KPIs, Determination by request type, Universe pulls, Every universe row, ODAG1 record, Authorization records | 7 Records behind a number |
| 2 | GRE exceptions | Risk KPIs, Results by type, Risk and error list, Risk trends, Severity trends by run type, Exceptions by service type, Top failing rules by period, Days to decision | 2 Universe data |
| 3 | GRE rules | GRE rules |  |
| 4 | GRE results | GRE results by rule |  |
| 5 | GRE rule audit | GRE run log |  |
| 6 | GRE rule errors | GRE errors | 3 Universe risks and errors |
| 7 | Universe sample | Universe trends |  |
| 8 | Sample | Sample KPIs, Sample mix, Case list, Exceptions on sampled cases, Sample trends | 1 Overview |
| 9 | Universe sample issues | (its sheet, Engine checks, comes in step 10) |  |
| 10 | Selection | Engine checks, Universe funnel, Universe by area, Sample vs universe, Top CPT codes, CPT trends |  |
| 11 | Sampling runs | Run trends, Run log | 5 Sample metrics and CPT trends |
| 12 | Sampling run figures | Targets and caps | 4 Weekly sample |
| 13 | Request batches | Request batches |  |
| 14 | Sampling revalidation | Sampling revalidation |  |
| 15 | Sampling rules | Sampling rules |  |
| 16 | Sampling refinement | Sampling refinement |  |
| 17 | Retention | Retention | 6 Operations and configuration |

### 4.1 Rules for every step

**Calculated fields.** A field that uses one table's columns only must stay that way; do not mix tables in one row-level formula. In the Data pane click the arrow at the top, **Create Calculated Field...**, type the name, paste the formula, **OK**.

**Sheets.**

- Drag fields from the **Data** pane; type the name in its search box to find it.
- A plain name means the field as a dimension (blue). `SUM(x)` is the default for a measure. For `AVG`, `MIN`, `MAX`, `COUNTD`, right-click the pill, **Measure**, and pick it. `ATTR(x)`: right-click, **Attribute**.
- `CNT(UNIVERSE_ODAG1_RECORD_KEY)` counts ODAG1 rows: drag `UNIVERSE_ODAG1_RECORD_KEY`, right-click the pill, **Measure > Count**.
- A filter on a calculated True/False field: tick **True** only.
- In lists, **Rows** take many fields; that is intended. If a heading or value is cut, drag the right edge of its heading on the sheet to widen it.

**Dashboards.** Each dashboard is **1600** wide and scrolls: **0 Start here** (**830** high), **1 Overview** (**1616** high), **2 Universe data** (**2050** high), **3 Universe risks and errors** (**5054** high), **4 Weekly sample** (**3626** high), **5 Sample metrics and CPT trends** (**1812** high), **6 Operations and configuration** (**3504** high), **7 Records behind a number** (**1076** high). For each one:

1. Click **New Dashboard** at the bottom and rename the tab.
2. In the **Dashboard** pane, **Size**: **Fixed size**, **1600** x the height.
3. At the bottom of the Dashboard pane click **Floating**, so every item can be placed exactly.
4. Drag each item in, then on the **Layout** tab type its **Position** (x, y) and **Size** (w, h).
5. Each sheet: on its title bar arrow choose the **Fit** named in the table. **Entire View** squeezes every row into the box, so use it only for KPIs and charts: a long list turns into a grey block or overlapping text. **Standard** is for every list: it keeps the rows and columns at their own size and scrolls down and sideways, so the numbers never turn into `###` and the list never shows blank. **Fit Width** is only for short bar lists.
    - If a heading is cut (`UNIVERS..`), drag the right edge of that heading on the sheet itself until it shows. If a KPI shows `####`, its box is too narrow: widen it.
6. The **Run type**, **Report start** and **Report end** filter cards list the values of each section's own table.
7. A sheet can sit on more than one dashboard (for example **ODAG1 record**, the KPI rows and some trends): drag the same sheet in again.

Every dashboard has the same header: a text object at x **0**, y **0**, w **1600**, h **56** with a dark background (`#17233f`), the page name *(size 18, bold, white)* and what it covers *(size 10)* on the same line. Items start 24 pixels from the left and have 20 pixels between them. The right end of the header is for the **Download** button (the part on exporting).

Every colored sheet has its **color legend** right below it, touching it. If a legend is not on the dashboard, select the sheet, click its arrow (**More options**), **Legends**, and pick the color legend; then make it **Floating** and type the position from the table. Trends with two legends show the severity legend on the left and the alert legend on the right. Legends list only the values in the data shown.

### Step 1: Universe ODAG1

Add `16_ODAG1_data.sql` as in 2.2: drop it on the empty canvas (no relationship, it is the first table) and rename it **Universe ODAG1**. Rename the data source **ODAG1 Sampling** (top left).

**Universe ODAG1** is the ODAG1 table itself, every current row that is not deleted, of every pull (daily, weekly, monthly), plus a few helper columns and each pull's report period (`UNIVERSE_ODAG1_RPT_START_DT`, `UNIVERSE_ODAG1_RPT_END_DT`, `UNIVERSE_ODAG1_RPT_VERSION`, `UNIVERSE_ODAG1_REQ_DT`) from HSLABBOSS.GOVT_RGLTRY_RequestControl, matched on batch id and run type (project UMCM, table ODAG1). A pull with no RequestControl row has no report period. Its own columns start with `Odag1_` (for example `UNIVERSE_ODAG1_BTCH_ID`), so no field name is shared with Universe and Tableau never has to rename one.

Make it an extract now, so the sheets you build read a copy of the data instead of sending a query to Teradata on every click:

1. On the Data Source page, top right, choose **Extract**, then click **Edit** next to it.
2. **Data Storage**: choose **Logical tables**. **Number of Rows**: **All rows**. Leave the filters empty. **OK**.
3. Go to **Sheet 1**. Tableau asks where to save the extract: save it in your Documents folder, not in the repository. Let it finish.

From now on, each step that adds a table changes the data source. When you go back to a sheet, Tableau rebuilds the extract with the new table; let it finish before you build the step's sheets.

#### Calculated field: Denied %

Uses Universe ODAG1. Share of the ODAG1 rows that were denied. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Denied' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Expedited %

Uses Universe ODAG1. Share of the ODAG1 rows requested as expedited (Part B included). Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_PROCESSING] = 'Expedited' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Part B %

Uses Universe ODAG1. Share of the ODAG1 rows for Part B drugs (the same test on the request type text as the sampling engine). Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_REQUEST_TYPE] = 'Part B' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Extension %

Uses Universe ODAG1. Share of the ODAG1 rows whose timeframe was extended. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF UPPER(TRIM([UNIVERSE_ODAG1_TIMEFRAME_EXT_IND])) = 'Y' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Out-of-network %

Uses Universe ODAG1. Share of the ODAG1 rows whose servicing provider is NONPAR. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_NETWORK] = 'Out of network' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Medical necessity denials

Uses Universe ODAG1. Denied rows marked as denied for lack of medical necessity.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Denied' AND UPPER(TRIM([UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND])) = 'Y' THEN 1 ELSE 0 END)
```

#### Calculated field: Record heading

The title of **ODAG1 record**: it changes when a record is clicked.

```
IF IFNULL([Selected record], '') = '' THEN 'Top 100 ODAG1 records of the newest report, most exceptions first (click a record to see only that one)' ELSE 'ODAG1 record ' + [Selected record] + ': every pull' END
```

#### Calculated field: Run type (ODAG1)

Uses Universe ODAG1. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: First run type (ODAG1)

Uses Universe ODAG1. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) END) = { MIN((IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Report start (ODAG1)

Uses Universe ODAG1. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_BTCH_ID] : MAX(IF [UNIVERSE_ODAG1_RPT_END_DT] = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) }) THEN IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#) END) } = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX(IF [UNIVERSE_ODAG1_RPT_END_DT] = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) }) THEN IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#) END) } THEN IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (ODAG1)

Uses Universe ODAG1. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (ODAG1)], '(Latest Batch)')
```

#### Calculated field: Selected record row

Uses Universe ODAG1.

```
IF IFNULL([Selected record], '') = '' THEN [First run type (ODAG1)] AND [Newest report (ODAG1)] ELSE IFNULL([UNIVERSE_ODAG1_RECORD_KEY] = [Selected record], FALSE) END
```

Before any click it keeps the newest batch (daily first); after a click, only that record.

#### Calculated field: Report end (ODAG1)

Uses Universe ODAG1. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([UNIVERSE_ODAG1_RPT_END_DT]) THEN 'No report period, batch ' + [UNIVERSE_ODAG1_BTCH_ID] ELSEIF { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_PERIOD] : COUNTD([UNIVERSE_ODAG1_BTCH_ID]) } > 1 THEN MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) + ', batch ' + [UNIVERSE_ODAG1_BTCH_ID] ELSE MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) END
```

Notes:

- **Report start (...)**, **Report end (...)** and the `..._RUN_TY` fields are the three cards of each section, and **Scheduled run type (...)** keeps ad hoc runs off the trends (2.5). Each table carries its run type and report period from RequestControl, matched on its batch.
- **Record key (...)**, `GRE_EXCEPTION_RECORD_KEY` and `UNIVERSE_ODAG1_RECORD_KEY` are the same record key, `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...` (no trailing `.0`), so a click on a case, an engine check or a GRE risk finds that record in ODAG1 data. `SRC_DATA_KEY` is the same for every UMCM row today, so it is only a filter, never a key or a count.
- **Record risk** follows requirement 2.04: **High** when a record has a Data Validation Error or a Timeliness result, a result about the decision (the rule name or element name contains *decision*, *determination* or *DETRMTN*), or at least *High-risk compliance flags* Compliance Flags; **Medium** when it has any Compliance Flag; **Low** otherwise. **Risk order** only sorts the list: records with errors or timeliness results first, then results about the decision, then by number of Compliance Flags.
- **Text written different ways.** Source text such as request type can arrive as `DRUGS-BIOLOGICS PART B`, `DRUGS - Biologics Part B` or `Drugs -Biologics Part B`. Every query compares text with case, spaces and punctuation ignored (both sides reduced to letters and digits, for example `DRUGSBIOLOGICSPARTB`), so these all count as the same value. Run type is stored the same way (`WKLY`). Statuses and GRE severity are shown in one form: upper case, single spaces, ` - ` around a hyphen, `, ` after a comma. A rule tagged with two severities (`compliance flag ,Timeliness`) is one group, `COMPLIANCE FLAG, TIMELINESS`, so its exceptions are counted once; for **Record risk** and **Late %** it counts as both. Tableau, unlike Teradata, treats `Denied` and `DENIED` as different values, so the queries bring determination, request type, service type and network to one fixed wording.
- The result type comes from the GRE rule's `severity` (Compliance Flag, Data Validation Error, Timeliness); the exceptions query brings it onto every exception as `GRE_EXCEPTION_SEVERITY`. The severity is also the error category of requirement 2.04. Only active rules (`act_ind = 1`) and current exceptions (`etl_is_curr_ind = 'Y'`) are read.

#### Sheet: Universe KPIs

Tables: Universe ODAG1. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Universe KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each column header, **Edit Alias...**, and rename them: **ODAG1 rows**, **Authorizations**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK.
1. Drag `Report start (ODAG1)` and `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_ODAG1_RPT_START_DT` and `UNIVERSE_ODAG1_RPT_END_DT` onto **Rows** (each: right-click the pill, **Exact Date**, then **Discrete**), so each line of numbers shows its report period. Then drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail** on the Marks card: it stays out of sight, and a click still opens the records of the right batch.
1. Double-click the title and type: **Universe** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Sheet: Authorization KPIs

Tables: Universe ODAG1.

1. Create a new worksheet and rename its tab **Authorization KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `Denied %`, `Expedited %`, `Part B %`, `Extension %`, `Out-of-network %`, `Medical necessity denials`.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK.
1. Drag `Report start (ODAG1)` and `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_ODAG1_RPT_START_DT` and `UNIVERSE_ODAG1_RPT_END_DT` onto **Rows** (each: right-click the pill, **Exact Date**, then **Discrete**), so each line of numbers shows its report period. Then drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail** on the Marks card: it stays out of sight, and a click still opens the records of the right batch.
1. Double-click the title and type: **Authorization mix** *(bold, 12)*, then on the same line *share of this report* *(size 9, grey)*

#### Sheet: Determination by request type

Tables: Universe ODAG1.

1. Create a new worksheet and rename its tab **Determination by request type**.
1. **Columns:** `UNIVERSE_ODAG1_DETERMINATION`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_REQUEST_TYPE`.
1. On the Marks card choose **Square**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Color** on the Marks card.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Label** on the Marks card.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK.
1. Drag `Report start (ODAG1)` and `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Determination by request type** *(bold, 12)*, then on the same line *click a cell to filter the records* *(size 9, grey)*

#### Sheet: Universe pulls

Tables: Universe ODAG1.

1. Create a new worksheet and rename its tab **Universe pulls**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_PERIOD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_REQ_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_VERSION`, `UNIVERSE_ODAG1_UNVRS_VRSN_CD`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**), `Denied %`.
1. Right-click each column header, **Edit Alias...**: **ODAG1 rows**, **Authorizations**.
1. Drag `UNIVERSE_ODAG1_DETERMINATION_DT` to the end of **Rows** twice. First pill: right-click, **Measure > Minimum**, then **Discrete**. Second pill: **Measure > Maximum**, then **Discrete**. Never put a date on the **Measure Values** card: Tableau cannot mix dates and numbers there, and the sheet turns red.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Add no batch or report date filter: this sheet always lists every batch of the run type.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail** on the Marks card.
1. Sort `UNIVERSE_ODAG1_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Double-click the title and type: **Reports received** *(bold, 12)*, then on the same line *pick an older report start above to open one* *(size 9, grey)*

#### Sheet: Every universe row

Tables: Universe ODAG1.

1. Create a new worksheet and rename its tab **Every universe row**.
1. In the Data pane, under **Universe ODAG1**, click the first column (`UNIVERSE_ODAG1_BTCH_ID`), then **Shift+click** the last original column of the table (the one just above `UNIVERSE_ODAG1_SRC_DATA_KEY_TXT`). Drag the whole selection onto **Rows**: **Add all members**. Then drag the `UNIVERSE_ODAG1_BTCH_ID` pill from **Rows** to **Detail** on the Marks card: the report dates take its place.
1. Drag `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT`, `UNIVERSE_ODAG1_RPT_END_DT` and `UNIVERSE_ODAG1_RECORD_KEY` to the front of **Rows**, in that order (dates: right-click, **Exact Date**, **Discrete**).
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text** on the Marks card.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK.
1. Drag `Report start (ODAG1)` and `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (ODAG1)` onto **Filters**, tick only **True**, OK.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **All authorization records** *(bold, 12)*, then on the same line *scroll right for every column* *(size 9, grey)*

#### Sheet: ODAG1 record

Tables: Universe ODAG1. Also used on **4 Weekly sample**.

1. Create a new worksheet and rename its tab **ODAG1 record**.
1. In the Data pane, under **Universe ODAG1**, click the first column (`UNIVERSE_ODAG1_BTCH_ID`), then **Shift+click** the last original column of the table (the one just above `UNIVERSE_ODAG1_SRC_DATA_KEY_TXT`). Drag the whole selection onto **Rows**. Tableau asks whether to add all of them: **Add all members**. These are every column of the ODAG1 table. Then drag the `UNIVERSE_ODAG1_BTCH_ID` pill from **Rows** to **Detail** on the Marks card: the report dates take its place.
1. Drag `UNIVERSE_ODAG1_RECORD_KEY`, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` and `UNIVERSE_ODAG1_RPT_END_DT` to the front of **Rows**, in that order (dates: right-click, **Exact Date**, **Discrete**), so the key, run type and report period show first.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text** on the Marks card.
1. Drag `Selected record row` onto **Filters**, tick only **True**, OK. Keep **Selected record** empty while you do it. Then click its arrow on the Filters card and choose **Add to Context**, so the top 100 is taken after it.
1. Drag `UNIVERSE_ODAG1_RECORD_KEY` onto **Filters**, **Top** tab, **By field**, **Top**, **100**, `UNIVERSE_ODAG1_RECORD_KEY`, **Count**, OK. Step 2 changes this to the records with the most exceptions.
1. Drag `Record heading` onto **Detail** on the Marks card.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title, delete what is there, then click **Insert > Record heading**, OK. The title now reads *Top 100 ODAG1 records...* and changes to the record key after a click.

**Check step 1:** open **Universe KPIs**, **Authorization KPIs**, **Determination by request type**, **Universe pulls**, **Every universe row**, **ODAG1 record**: each shows data. Save (**Ctrl+S**).

#### Calculated field: Records page is on

True when **Show records** is Yes. It keeps the records page from loading every ODAG1 record when nothing has been clicked.

```
[Show records] = 'Yes'
```

#### Sheet: Authorization records

Tables: Universe ODAG1. Opened from the numbers on dashboards 1 to 5.

1. Right-click **Every universe row**, **Duplicate**, and rename the copy **Authorization records**.
1. Drag every pill off **Filters** (run type, batch, report start and report end): the number you click decides them. Do it on the copy only; if Tableau asks whether to change other sheets too, choose this sheet only.
1. With **Show records** on **No**, drag `Records page is on` onto **Filters**. The list shows only **False**: tick **False**, tick **Exclude** (top right of the list), OK.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK.
1. Double-click the title and type: **Authorization records** *(bold, 12)*, then on the same line *behind the number you clicked* *(size 9, grey)*

#### Dashboard: 7 Records behind a number

Size **1600 x 1076**. Header text: **Records behind a number** *(size 18, bold, white)*, then on the same line *Opens when you click a number on pages 1 to 5* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Show records** (Compact list) | 24 | 76 | 240 | 56 |
| Sheet **Authorization records** (Standard) | 24 | 152 | 1552 | 900 |

Leave **Show records** on **No** until the actions are in (Part 6, actions 23 to 28). Then set it to **Yes**, click one number on another dashboard, clear that selection, and save. From then on the page stays empty until a number is clicked. If **Show records** is **Yes** before that, the page tries to list every ODAG1 record.

### Step 2: GRE exceptions

Add `13_GRE_exceptions.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **GRE exceptions**. Relationship (Universe ODAG1 field = GRE exceptions field), 2 pairs: `UNIVERSE_ODAG1_RECORD_KEY` = `GRE_EXCEPTION_RECORD_KEY`, then **Add more fields**: `UNIVERSE_ODAG1_BTCH_ID` = `GRE_EXCEPTION_RUN_KEY` (the GRE `run_key` is the batch ID).

**GRE exceptions** is one row per ODAG1 record per GRE rule it failed. The GRE rules engine checks all ODAG1 data, not just the weekly sample, so the GRE tables hang off **Universe ODAG1**, linked by the record key: `GRE_EXCEPTION_RECORD_KEY` is the exception's `AUTHZN_ID` and `AUTHZN_REVSN_NUM`, read by name from its `src_key_value` and written the same way as `UNIVERSE_ODAG1_RECORD_KEY`: `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...`. An exception whose rule has no such columns (the rules on the NAS file) simply matches no row.

#### Calculated field: Run type (Exceptions)

Uses GRE exceptions. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: First run type (Exceptions)

Uses GRE exceptions. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) END) = { MIN((IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Report start (Exceptions)

Uses GRE exceptions. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RUN_KEY] : MAX(IF [GRE_EXCEPTION_RPT_END_DT] = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) }) THEN IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#) END) } = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX(IF [GRE_EXCEPTION_RPT_END_DT] = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) }) THEN IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#) END) } THEN IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Exceptions)

Uses GRE exceptions. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Exceptions)], '(Latest Batch)')
```

#### Calculated field: Report end (Exceptions)

Uses GRE exceptions. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([GRE_EXCEPTION_RPT_END_DT]) THEN 'No report period, batch ' + [GRE_EXCEPTION_RUN_KEY] ELSEIF { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD] : COUNTD([GRE_EXCEPTION_RUN_KEY]) } > 1 THEN MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) + ', batch ' + [GRE_EXCEPTION_RUN_KEY] ELSE MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Scheduled run type (Exceptions)

Uses GRE exceptions. True for the scheduled run types (daily, weekly, monthly) of each exception's batch; ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([GRE_EXCEPTION_RPT_RUN_TY] = 'DLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'WKLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNTH' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNT') AND { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD], [GRE_EXCEPTION_RUN_KEY] : MAX(IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#)) } = { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD] : MAX(IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#)) }
```

#### Calculated field: Trend date (Exceptions)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [GRE_EXCEPTION_RPT_START_DT])) ELSE [GRE_EXCEPTION_RPT_START_DT] END
```

#### Calculated field: Compliance flags (record)

Uses GRE exceptions.

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'COMPLIANCE') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Errors and timeliness (record)

Uses GRE exceptions.

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'VALIDATION') OR CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Decision results (record)

Uses GRE exceptions. Counts the results of the record whose rule name or element name is about the decision (requirement 2.04).

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETRMTN') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Record risk

Uses GRE exceptions.

```
IF [Errors and timeliness (record)] >= 1 OR [Decision results (record)] >= 1 OR [Compliance flags (record)] >= [High-risk compliance flags] THEN 'High'
ELSEIF [Compliance flags (record)] >= 1 THEN 'Medium'
ELSE 'Low' END
```

#### Calculated field: Risk order

Uses GRE exceptions.

```
[Errors and timeliness (record)] * 1000 + [Decision results (record)] * 100 + [Compliance flags (record)]
```

#### Calculated field: High-risk records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'High' THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: Risk change vs prior period

Uses GRE exceptions.

```
(SUM([GRE_EXCEPTION_CNT]) - LOOKUP(SUM([GRE_EXCEPTION_CNT]), -1)) / LOOKUP(SUM([GRE_EXCEPTION_CNT]), -1)
```

#### Calculated field: Exception rate

Uses GRE exceptions only. Records with at least one exception, as a share of the records the rules checked in that batch (`GRE_EXCEPTION_BATCH_RECORDS`, the largest `total_records` in `gre_results` for the batch). Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
COUNTD([GRE_EXCEPTION_RECORD_KEY]) / MAX([GRE_EXCEPTION_BATCH_RECORDS])
```

#### Calculated field: Late (GRE timeliness rules)

Uses GRE exceptions. Records that failed a GRE rule of severity Timeliness. The late count comes from the rules, so no second late test can disagree with them.

```
COUNTD(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: Late %

Uses GRE exceptions and Universe ODAG1, each added up on its own. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
[Late (GRE timeliness rules)] / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Aberration (Exceptions)

Flags a period whose exceptions changed more than the alert threshold against the period before.

```
IF ABS([Risk change vs prior period]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Calculated field: Record rank

Uses Universe ODAG1 and GRE exceptions. It ranks records by their number of exceptions.

```
ZN(SUM([GRE_EXCEPTION_CNT])) + COUNT([UNIVERSE_ODAG1_RECORD_KEY]) / 1000000
```

Open **ODAG1 record** and put the records with the most exceptions first:

1. Click the arrow of the `UNIVERSE_ODAG1_RECORD_KEY` filter, **Edit Filter...**, **Top** tab, **By formula**, **Top**, **100**, and the formula below, OK:

    ```
    ZN(SUM([GRE_EXCEPTION_CNT])) + COUNT([UNIVERSE_ODAG1_RECORD_KEY]) / 1000000
    ```

1. Click the arrow of `UNIVERSE_ODAG1_RECORD_KEY` on **Rows**, **Sort...**, **Sort By** **Field**, **Descending**, **Field Name** `Record rank`.

#### Sheet: Risk KPIs

Tables: GRE exceptions. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Risk KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**), `Exception rate`, `High-risk records`, `COUNTD(GRE_EXCEPTION_RULE_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each column header, **Edit Alias...**, and rename them: **Risks and errors**, **Records**, **Exception rate**, **High-risk records**, **Rules with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Report start (Exceptions)` and `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GRE_EXCEPTION_RPT_START_DT` and `GRE_EXCEPTION_RPT_END_DT` onto **Rows** (each: right-click the pill, **Exact Date**, then **Discrete**), so each line of numbers shows its report period. Then drag `GRE_EXCEPTION_RUN_KEY` onto **Detail** on the Marks card: it stays out of sight, and a click still opens the records of the right batch.
1. Double-click the title and type: **Exceptions** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Sheet: Results by type

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Results by type**.
1. **Columns:** `SUM(GRE_EXCEPTION_CNT)`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `GRE_EXCEPTION_SEVERITY`.
1. On the Marks card choose **Bar**.
1. Drag `GRE_EXCEPTION_SEVERITY` onto **Color** on the Marks card.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Label** on the Marks card.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Report start (Exceptions)` and `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Exceptions by severity** *(bold, 12)*, then on the same line *click to filter the list* *(size 9, grey)*

#### Sheet: Risk and error list

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Risk and error list**.
1. **Rows:** drag, in this order, `Risk order` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Record risk`, `GRE_EXCEPTION_RECORD_KEY`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`, `GRE_EXCEPTION_SRC_KEY_VALUE`, `GRE_EXCEPTION_LOAD_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text** on the Marks card.
1. Drag `Record risk` onto **Color** on the Marks card.
1. Drag `GRE_EXCEPTION_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `Risk order`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Report start (Exceptions)` and `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` and `GRE_EXCEPTION_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Records with exceptions** *(bold, 12)*, then on the same line *highest risk first; click to open the record* *(size 9, grey)*

#### Sheet: Risk trends

Tables: GRE exceptions. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Risk trends**.
1. **Columns:** `DAY(Trend date (Exceptions))` (right-click the pill and choose the second **Day** (May 8, 2015)), so the axis shows each report period, month, quarter or year, as picked in **Trend by**.
1. **Rows:** `SUM(GRE_EXCEPTION_CNT)`, then `High-risk records`, then `Risk change vs prior period` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `SUM(GRE_EXCEPTION_CNT)`, choose **Bar** and drag `GRE_EXCEPTION_SEVERITY` onto **Color**.
1. On the Marks tab for `Risk change vs prior period`, choose **Bar** and drag `Aberration (Exceptions)` onto **Color**: it marks the periods over **Alert threshold (% change)**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail** on the Marks card (the **All** tab), so each run type is its own line and a change compares a period with the one before of the same run type.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. On each Marks tab that draws a line: **Color > Effects > Markers**, pick the one with dots (All), so a single report period still shows as a point.
1. Double-click the title and type: **Exception trend** *(bold, 12)*, then on the same line *red = change over the alert threshold* *(size 9, grey)*

#### Sheet: Severity trends by run type

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Severity trends by run type**.
1. **Columns:** `DAY(Trend date (Exceptions))` (right-click the pill and choose the second **Day** (May 8, 2015)).
1. **Rows:** `GRE_EXCEPTION_RPT_RUN_TY`, then `SUM(GRE_EXCEPTION_CNT)` and `Risk change vs prior period` (one below the other).
1. On the Marks card choose **Line** on the **All** tab, and drag `GRE_EXCEPTION_SEVERITY` onto **Color** there.
1. On the Marks tab for `Risk change vs prior period`, choose **Bar**, move `GRE_EXCEPTION_SEVERITY` to **Detail** and drag `Aberration (Exceptions)` onto **Color**.
1. `Risk change vs prior period` computes **Table (across)**, which is the default; leave it, so each severity type is compared with itself.
1. Do not add `GRE_EXCEPTION_RPT_RUN_TY` to **Filters**: this sheet always shows every scheduled run type.
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK (ad hoc runs have no regular period to compare, so they are left off the trends).
1. Right-click the number axis of `SUM(GRE_EXCEPTION_CNT)`, **Edit Axis...**, choose **Independent axis ranges for each row or column**, close. Without this a small group is drawn flat next to a big one.
1. Drag `Scheduled run type (Exceptions)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. On each Marks tab that draws a line: **Color > Effects > Markers**, pick the one with dots (All), so a single report period still shows as a point.
1. Double-click the title and type: **Severity by run type** *(bold, 12)*, then on the same line *daily, weekly and monthly* *(size 9, grey)*

#### Sheet: Exceptions by service type

Tables: GRE exceptions and Universe ODAG1.

1. Create a new worksheet and rename its tab **Exceptions by service type**.
1. **Columns:** `UNIVERSE_ODAG1_DETERMINATION`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `UNIVERSE_ODAG1_SERVICE_AREA`.
1. On the Marks card choose **Square**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Color** on the Marks card.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Label** on the Marks card.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip** on the Marks card.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Report start (Exceptions)` and `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Exceptions)` onto **Filters**, tick only **True**, OK.
1. A **Null** row or column is an exception whose record key is not in ODAG1 data for that batch.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Exceptions by service type** *(bold, 12)*, then on the same line *click to filter the list* *(size 9, grey)*

#### Sheet: Top failing rules by period

Tables: GRE exceptions.

1. Create a new worksheet and rename its tab **Top failing rules by period**.
1. **Columns:** `Trend date (Exceptions)` (right-click the pill: **Exact Date**, then **Discrete**), so there is one column for each report period, month, quarter or year, as picked in **Trend by**.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_SEVERITY`.
1. On the Marks card choose **Square**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Color** on the Marks card.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Label** on the Marks card.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip** on the Marks card.
1. Drag `GRE_EXCEPTION_RULE_NM` onto **Filters**, open the **Top** tab, **By field**: Top **15** by `GRE_EXCEPTION_CNT`, **Sum**, OK.
1. Sort `GRE_EXCEPTION_RULE_NM`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_EXCEPTION_CNT)`, close.
1. Drag `Run type (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. Right-click the `Scheduled run type (Exceptions)` filter, **Add to Context**. Then right-click `GRE_EXCEPTION_RULE_NM` on Filters, **Edit Filter > Top > By formula**, Top 15 by `SUM(IF [First run type (Exceptions)] THEN [GRE_EXCEPTION_CNT] END)`, so the top 15 is worked out within the run type shown.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` and `Scheduled run type (Exceptions)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Top 15 failing rules** *(bold, 12)*, then on the same line *exceptions per period* *(size 9, grey)*

#### Sheet: Days to decision

Tables: Universe ODAG1 and GRE exceptions.

1. Create a new worksheet and rename its tab **Days to decision**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_REQUEST_TYPE`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**), `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Maximum**), `Late (GRE timeliness rules)`, `Late %`.
1. Right-click the first three column headers, **Edit Alias...**: **ODAG1 rows**, **Average days**, **Longest days**.
1. Drag `Run type (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (ODAG1)` onto **Filters**, tick only **True**, OK. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK.
1. Drag `Report start (ODAG1)` and `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Days to decision** *(bold, 12)*, then on the same line *late = failed a GRE timeliness rule* *(size 9, grey)*

#### Dashboard: 2 Universe data

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 2050**. Header text: **Universe data** *(size 18, bold, white)*, then on the same line *Authorizations received, decisions and timing* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 544 | 76 | 240 | 56 |
| Text object: *The date marked (Latest Batch) is the newest report.* | 804 | 76 | 772 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 152 | 1552 | 130 |
| Sheet **Authorization KPIs** (Entire View) | 24 | 302 | 1552 | 130 |
| Sheet **Determination by request type** (Entire View) | 24 | 452 | 766 | 360 |
| Sheet **Days to decision** (Entire View) | 810 | 452 | 766 | 414 |
| Color legend **Record key** of **Determination by request type** | 24 | 812 | 766 | 54 |
| Sheet **Universe pulls** (Standard) | 24 | 886 | 1552 | 420 |
| Sheet **Every universe row** (Standard) | 24 | 1326 | 1552 | 700 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown.

Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.

**Check step 2:** open **Risk KPIs**, **Results by type**, **Risk and error list**, **Risk trends**, **Severity trends by run type**, **Exceptions by service type**, **Top failing rules by period**, **Days to decision**: each shows data. Open **2 Universe data**: every item shows data. Save (**Ctrl+S**).

### Step 3: GRE rules

Add `11_GRE_rules.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE rules**. Relationship (GRE exceptions field = GRE rules field): `GRE_EXCEPTION_RULE_ID` = `GRE_RULE_ID`.

#### Sheet: GRE rules

Tables: GRE rules.

1. Create a new worksheet and rename its tab **GRE rules**.
1. **Rows:** drag, in this order, `GRE_RULE_GROUP`, `GRE_RULE_SEQ_NO` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_RULE_NM`, `GRE_RULE_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_RULE_SEVERITY`, `GRE_RULE_ELEMENT_NAME`, `GRE_RULE_ACT_IND`.
1. On the Marks card choose **Text**.
1. Drag `MIN(GRE_RULE_THRESHOLD_PCT)` (right-click the pill: **Measure > Minimum**) onto **Text** on the Marks card.
1. Drag `ATTR(GRE_RULE_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GRE_RULE_DESCRIPTION)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `GRE_RULE_SEQ_NO`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Double-click the title and type: **Rule library** *(bold, 12)*, then on the same line *click a rule to see its results* *(size 9, grey)*

**Check step 3:** open **GRE rules**: it shows data. Save (**Ctrl+S**).

### Step 4: GRE results

Add `12_GRE_results.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE results**. Relationship (GRE exceptions field = GRE results field), 2 pairs: `GRE_EXCEPTION_RULE_ID` = `GRE_RESULT_RULE_ID`, then **Add more fields**: `GRE_EXCEPTION_RUN_KEY` = `GRE_RESULT_RUN_KEY`, so a result belongs to the run (batch) that raised the exception, not to every run of the rule.

#### Calculated field: Run type (Results)

Uses GRE results. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_RESULT_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_RESULT_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: First run type (Results)

Uses GRE results. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [GRE_RESULT_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RESULT_RUN_TY_LABEL], 1) END) = { MIN((IF [GRE_RESULT_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RESULT_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Report start (Results)

Uses GRE results. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF { FIXED [GRE_RESULT_RPT_RUN_TY], [GRE_RESULT_RUN_KEY] : MAX(IF [GRE_RESULT_RPT_END_DT] = { FIXED [GRE_RESULT_RPT_RUN_TY] : MAX([GRE_RESULT_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_RESULT_RPT_RUN_TY] : MAX([GRE_RESULT_RPT_END_DT]) }) THEN IFNULL([GRE_RESULT_RUN_STARTED_DTTS], #1900-01-01#) END) } = { FIXED [GRE_RESULT_RPT_RUN_TY] : MAX(IF [GRE_RESULT_RPT_END_DT] = { FIXED [GRE_RESULT_RPT_RUN_TY] : MAX([GRE_RESULT_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_RESULT_RPT_RUN_TY] : MAX([GRE_RESULT_RPT_END_DT]) }) THEN IFNULL([GRE_RESULT_RUN_STARTED_DTTS], #1900-01-01#) END) } THEN IFNULL(MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Results)

Uses GRE results. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Results)], '(Latest Batch)')
```

#### Calculated field: Report end (Results)

Uses GRE results. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([GRE_RESULT_RPT_END_DT]) THEN 'No report period, batch ' + [GRE_RESULT_RUN_KEY] ELSEIF { FIXED [GRE_RESULT_RPT_RUN_TY], [GRE_RESULT_RPT_PERIOD] : COUNTD([GRE_RESULT_RUN_KEY]) } > 1 THEN MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_RESULT_RPT_PERIOD], 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 9, 4) + ', batch ' + [GRE_RESULT_RUN_KEY] ELSE MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_RESULT_RPT_PERIOD], 2) + '/' + MID([GRE_RESULT_RPT_PERIOD], LEN([GRE_RESULT_RPT_PERIOD]) - 9, 4) END
```

#### Sheet: GRE results by rule

Tables: GRE results.

1. Create a new worksheet and rename its tab **GRE results by rule**.
1. **Columns:** `SUM(GRE_RESULT_FAILED_RECORDS)`.
1. **Rows:** drag, in this order, `GRE_RESULT_RPT_RUN_TY`, `GRE_RESULT_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_RESULT_RULE_NM`.
1. On the Marks card choose **Bar**.
1. Drag `GRE_RESULT_STATUS` onto **Color** on the Marks card.
1. Drag `GRE_RESULT_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `AVG(GRE_RESULT_FAILURE_PCT)` (right-click the pill: **Measure > Average**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GRE_RESULT_THRESHOLD_PCT_USED)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `SUM(GRE_RESULT_TOTAL_RECORDS)` onto **Tooltip** on the Marks card.
1. Drag `ATTR(GRE_RESULT_ERROR_MESSAGE)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GRE_RESULT_SEVERITY)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(GRE_RESULT_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `GRE_RESULT_RULE_NM`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_RESULT_FAILED_RECORDS)`, close.
1. Drag `Run type (Results)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (Results)` onto **Filters**, tick only **True**, OK.
1. Drag `Report start (Results)` and `Report end (Results)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Results)` onto **Filters**, tick only **True**, OK.
1. Drag `GRE_RESULT_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Results by rule** *(bold, 12)*, then on the same line *click a rule to filter the list* *(size 9, grey)*

**Check step 4:** open **GRE results by rule**: it shows data. Save (**Ctrl+S**).

### Step 5: GRE rule audit

Add `14_GRE_rule_audit.sql` as in 2.2: drop it next to **GRE results** and rename it **GRE rule audit**. Relationship (GRE results field = GRE rule audit field): `GRE_RESULT_RUN_ID` = `GRE_RUN_ID`.

#### Calculated field: Run type (GRE runs)

Uses GRE rule audit. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_RUN_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_RUN_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: First run type (GRE runs)

Uses GRE rule audit. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [GRE_RUN_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RUN_RUN_TY_LABEL], 1) END) = { MIN((IF [GRE_RUN_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RUN_RUN_TY_LABEL], 1) END)) }
```

#### Sheet: GRE run log

Tables: GRE rule audit.

1. Create a new worksheet and rename its tab **GRE run log**.
1. **Rows:** drag, in this order, `GRE_RUN_RPT_RUN_TY`, `GRE_RUN_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_RULE_GROUP`, `GRE_RUN_STATUS`, `GRE_RUN_STARTED_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_TRIGGERED_BY`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_RUN_TOTAL_RULES)`, `SUM(GRE_RUN_RULES_SUCCEEDED)`, `SUM(GRE_RUN_RULES_ERRORED)`.
1. Right-click each column header, **Edit Alias...**: **Sampling rules**, **Succeeded**, **Errored**.
1. Drag `ATTR(GRE_RUN_PARAMS)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `GRE_RUN_KEY` onto **Detail** on the Marks card.
1. Sort `GRE_RUN_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Drag `Run type (GRE runs)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (GRE runs)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **GRE runs** *(bold, 12)*

**Check step 5:** open **GRE run log**: it shows data. Save (**Ctrl+S**).

### Step 6: GRE rule errors

Add `15_GRE_rule_errors.sql` as in 2.2: drop it next to **GRE rules** and rename it **GRE rule errors**. Relationship (GRE rules field = GRE rule errors field): `GRE_RULE_ID` = `GRE_RULE_ERROR_RULE_ID`.

#### Calculated field: Run type (GRE errors)

Uses GRE rule errors. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_RULE_ERROR_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_RULE_ERROR_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: First run type (GRE errors)

Uses GRE rule errors. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [GRE_RULE_ERROR_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RULE_ERROR_RUN_TY_LABEL], 1) END) = { MIN((IF [GRE_RULE_ERROR_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_RULE_ERROR_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Rule

Uses GRE rule errors. The rule that did not run, or `None` when every rule of the run ran.

```
IFNULL(STR([GRE_RULE_ERROR_RULE_ID]), 'None')
```

#### Sheet: GRE errors

Tables: GRE rule errors.

1. Create a new worksheet and rename its tab **GRE errors**.
1. **Rows:** drag, in this order, `GRE_RULE_ERROR_RPT_RUN_TY`, `GRE_RULE_ERROR_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RULE_ERROR_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `Rule`, `GRE_RULE_ERROR_TYPE`, `GRE_RULE_ERROR_MESSAGE`, `GRE_RULE_ERROR_OCCURRED_DTTS` (right-click the pill: **Exact Date**, then **Discrete**).
1. Drag `GRE_RULE_ERROR_RUN_KEY` onto **Detail** on the Marks card.
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_RULE_ERROR_CNT)` onto **Text** on the Marks card.
1. Sort `GRE_RULE_ERROR_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. The list is never empty for a run that was logged: a run where every rule ran shows **No records** and "All N rules ran", with 0. A run whose counts do not add up shows **Check this run**.
1. Drag `Run type (GRE errors)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**. Drag `First run type (GRE errors)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Rules that did not run** *(bold, 12)*, then on the same line *No records = every rule of that run ran* *(size 9, grey)*

#### Dashboard: 3 Universe risks and errors

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 5054**. Header text: **Universe risks and errors** *(size 18, bold, white)*, then on the same line *What failed, where and why* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report end** | 544 | 76 | 240 | 56 |
| Text object: *Rule results, GRE runs and rule errors have their own filters further down.* | 804 | 76 | 772 | 56 |
| Sheet **Risk KPIs** (Entire View) | 24 | 152 | 1552 | 130 |
| Sheet **Results by type** (Entire View) | 24 | 302 | 766 | 420 |
| Sheet **Exceptions by service type** (Fit Width) | 810 | 302 | 766 | 420 |
| Color legend **Exception severity** of **Results by type** | 24 | 722 | 766 | 72 |
| Color legend **Exception count** of **Exceptions by service type** | 810 | 722 | 766 | 72 |
| Parameter control **Trend by** (Single value list) | 24 | 814 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 284 | 814 | 240 | 56 |
| Parameter control **High-risk compliance flags** (Slider) | 544 | 814 | 240 | 56 |
| Sheet **Risk trends** (Entire View) | 24 | 890 | 766 | 480 |
| Sheet **Severity trends by run type** (Entire View) | 810 | 890 | 766 | 480 |
| Color legend **Exception severity** of **Risk trends** | 24 | 1370 | 459 | 90 |
| Color legend **Aberration (Exceptions)** of **Risk trends** | 483 | 1370 | 307 | 90 |
| Color legend **Exception severity** of **Severity trends by run type** | 810 | 1370 | 459 | 90 |
| Color legend **Aberration (Exceptions)** of **Severity trends by run type** | 1269 | 1370 | 307 | 90 |
| Sheet **Top failing rules by period** (Fit Width) | 24 | 1480 | 1552 | 440 |
| Color legend **Exception count** of **Top failing rules by period** | 24 | 1920 | 1552 | 54 |
| Filter card `Run type (Results)` (Single value (dropdown)) on **GRE results by rule**, titled **Results run type** | 24 | 1994 | 240 | 56 |
| Filter card `Report start (Results)` (Single value (dropdown)) on **GRE results by rule**, titled **Results report start** | 284 | 1994 | 240 | 56 |
| Filter card `Report end (Results)` (Single value (dropdown)) on **GRE results by rule**, titled **Results report end** | 544 | 1994 | 240 | 56 |
| Sheet **GRE results by rule** (Standard) | 24 | 2070 | 1552 | 480 |
| Color legend **Result status** of **GRE results by rule** | 24 | 2550 | 1552 | 54 |
| Sheet **Risk and error list** (Standard) | 24 | 2624 | 1552 | 480 |
| Color legend **Record risk** of **Risk and error list** | 24 | 3104 | 1552 | 54 |
| Sheet **ODAG1 record** (Standard) | 24 | 3178 | 1552 | 420 |
| Filter card `Run type (GRE runs)` (Single value (dropdown)) on **GRE run log**, titled **GRE runs** | 24 | 3618 | 240 | 56 |
| Sheet **GRE run log** (Standard) | 24 | 3694 | 1552 | 360 |
| Filter card `Run type (GRE errors)` (Single value (dropdown)) on **GRE errors**, titled **Rule errors** | 24 | 4074 | 240 | 56 |
| Sheet **GRE errors** (Standard) | 24 | 4150 | 1552 | 380 |
| Sheet **GRE rules** (Standard) | 24 | 4550 | 1552 | 480 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown.

Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.


**Check step 6:** open **GRE errors**: it shows data. Open **3 Universe risks and errors**: every item shows data. Save (**Ctrl+S**).

### Step 7: Universe sample

Add `01_Universe.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **Universe sample**. Relationship (Universe ODAG1 field = Universe sample field): `UNIVERSE_ODAG1_BTCH_ID` = `UNIVERSE_SAMPLE_BTCH_ID` and `UNIVERSE_ODAG1_AUTHZN_ID` = `UNIVERSE_SAMPLE_AUTHZN_ID` and `UNIVERSE_ODAG1_SRC_DATA_KEY` = `UNIVERSE_SAMPLE_SRC_DATA_KEY` and `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` = `UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Universe sample** is the current ODAG1 rows of every batch the sampling engine ran on, of any run type: the engine's input. From here on every table is about sampling and hangs off Universe.

#### Calculated field: Report start (Universe sample)

Uses Universe sample. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [UNIVERSE_SAMPLE_BTCH_ID] = { FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX(IF [UNIVERSE_SAMPLE_RPT_END_DT] = { FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX([UNIVERSE_SAMPLE_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX([UNIVERSE_SAMPLE_RPT_END_DT]) }) THEN [UNIVERSE_SAMPLE_BTCH_ID] END) } THEN IFNULL(MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Universe sample)

Uses Universe sample. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Universe sample)], '(Latest Batch)')
```

#### Calculated field: Report end (Universe sample)

Uses Universe sample. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([UNIVERSE_SAMPLE_RPT_END_DT]) THEN 'No report period, batch ' + [UNIVERSE_SAMPLE_BTCH_ID] ELSEIF { FIXED [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_PERIOD] : COUNTD([UNIVERSE_SAMPLE_BTCH_ID]) } > 1 THEN MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_SAMPLE_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 9, 4) + ', batch ' + [UNIVERSE_SAMPLE_BTCH_ID] ELSE MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_SAMPLE_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Scheduled run type (Universe sample)

Uses Universe sample. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([UNIVERSE_SAMPLE_RUN_TY] = 'DLY' OR [UNIVERSE_SAMPLE_RUN_TY] = 'WKLY' OR [UNIVERSE_SAMPLE_RUN_TY] = 'MNTH' OR [UNIVERSE_SAMPLE_RUN_TY] = 'MNT') AND [UNIVERSE_SAMPLE_BTCH_ID] = { FIXED [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_PERIOD] : MAX([UNIVERSE_SAMPLE_BTCH_ID]) }
```

#### Calculated field: Trend date (Universe sample)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [UNIVERSE_SAMPLE_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [UNIVERSE_SAMPLE_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [UNIVERSE_SAMPLE_RPT_START_DT])) ELSE [UNIVERSE_SAMPLE_RPT_START_DT] END
```

#### Calculated field: Denial rate

```
SUM(IF [UNIVERSE_SAMPLE_DETERMINATION] = 'Denied' THEN 1 ELSE 0 END) / SUM([UNIVERSE_SAMPLE_CASE_CNT])
```

#### Calculated field: Late decision

```
IF ISNULL([UNIVERSE_SAMPLE_DECISION_DAYS]) THEN 'No dates' ELSEIF [UNIVERSE_SAMPLE_FUNCTIONAL_AREA] = 'Part B' AND [UNIVERSE_SAMPLE_PROCESSING] = 'Expedited' THEN (IF [UNIVERSE_SAMPLE_DECISION_DAYS] > 1 THEN 'Late' ELSE 'On time' END) ELSEIF [UNIVERSE_SAMPLE_FUNCTIONAL_AREA] = 'Part B' AND [UNIVERSE_SAMPLE_PROCESSING] = 'Standard' THEN (IF [UNIVERSE_SAMPLE_DECISION_DAYS] > 3 THEN 'Late' ELSE 'On time' END) ELSEIF [UNIVERSE_SAMPLE_PROCESSING] = 'Expedited' AND [UNIVERSE_SAMPLE_DECISION_DAYS] > [Expedited decision days] + (IF [UNIVERSE_SAMPLE_TIMEFRAME_EXT_IND] = 'Y' THEN 14 ELSE 0 END) THEN 'Late' ELSEIF [UNIVERSE_SAMPLE_PROCESSING] = 'Standard' AND [UNIVERSE_SAMPLE_DECISION_DAYS] > [Standard decision days] + (IF [UNIVERSE_SAMPLE_TIMEFRAME_EXT_IND] = 'Y' THEN 14 ELSE 0 END) THEN 'Late' ELSE 'On time' END
```

#### Calculated field: Late decision rate

```
SUM(IF [Late decision] = 'Late' THEN 1 ELSE 0 END) / SUM([UNIVERSE_SAMPLE_CASE_CNT])
```

#### Calculated field: Universe change vs prior period

```
(SUM([UNIVERSE_SAMPLE_CASE_CNT]) - LOOKUP(SUM([UNIVERSE_SAMPLE_CASE_CNT]), -1)) / LOOKUP(SUM([UNIVERSE_SAMPLE_CASE_CNT]), -1)
```

#### Calculated field: Aberration (Universe)

```
IF ABS([Universe change vs prior period]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Sheet: Universe trends

Tables: Universe sample. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Universe trends**.
1. **Columns:** `DAY(Trend date (Universe sample))` (right-click the pill and choose the second **Day** (May 8, 2015)), so the axis shows each report period, month, quarter or year, as picked in **Trend by**.
1. **Rows:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, then `Universe change vs prior period`, then `Denial rate`, then `Late decision rate` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `Universe change vs prior period`, choose **Bar** and drag `Aberration (Universe)` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** on the Marks card (the **All** tab), so each run type is its own line and a change compares a period with the one before of the same run type.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Universe sample)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. Drag `Scheduled run type (Universe sample)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. On each Marks tab that draws a line: **Color > Effects > Markers**, pick the one with dots (All), so a single report period still shows as a point.
1. Double-click the title and type: **Universe trend** *(bold, 12)*, then on the same line *volume, change, denial and late rates* *(size 9, grey)*

**Check step 7:** open **Universe trends**: it shows data. Save (**Ctrl+S**).

### Step 8: Sample

Add `04_Sample.sql` as in 2.2: drop it next to **Universe sample** and rename it **Sample**. Relationship (Universe sample field = Sample field): `UNIVERSE_SAMPLE_BTCH_ID` = `SAMPLE_SMPL_RUN_KEY` and `UNIVERSE_SAMPLE_CASE_KEY` = `SAMPLE_CASE_KEY`. In **Edit Relationship** click **Add more fields** until both pairs are there: without the batch pair a case that is in several batches is counted once for each.

#### Calculated field: Clinical auditor cases

```
SUM(IF [SAMPLE_NEEDS_CLINICAL_AUDITOR] = 'Yes' THEN 1 ELSE 0 END)
```

#### Calculated field: Expedited cases

```
SUM(IF [SAMPLE_PROCESSING] = 'Expedited' THEN 1 ELSE 0 END)
```

#### Calculated field: Selected vs target

Uses Sample. Selected cases minus the target the sampling run really had (`Target_Cnt` in `GOVT_RGLTRY_SamplingRun`). Above zero: more cases than the target. Below zero: short.

```
SUM([SAMPLE_CASE_CNT]) - MAX([SAMPLE_TARGET_CNT])
```

#### Calculated field: Out-of-network denials

```
SUM(IF [SAMPLE_DETERMINATION] = 'Denied' AND [SAMPLE_OON_IND] = 1 THEN 1 ELSE 0 END)
```

#### Calculated field: Report start (Sample)

Uses Sample. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [SAMPLE_SMPL_RUN_KEY] = { FIXED [SAMPLE_RPT_RUN_TY] : MAX(IF [SAMPLE_RPT_END_DT] = { FIXED [SAMPLE_RPT_RUN_TY] : MAX([SAMPLE_RPT_END_DT]) } OR ISNULL({ FIXED [SAMPLE_RPT_RUN_TY] : MAX([SAMPLE_RPT_END_DT]) }) THEN [SAMPLE_SMPL_RUN_KEY] END) } THEN IFNULL(MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Sample)

Uses Sample. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Sample)], '(Latest Batch)')
```

#### Calculated field: Report end (Sample)

Uses Sample. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([SAMPLE_RPT_END_DT]) THEN 'No report period, batch ' + [SAMPLE_SMPL_RUN_KEY] ELSEIF { FIXED [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_PERIOD] : COUNTD([SAMPLE_SMPL_RUN_KEY]) } > 1 THEN MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLE_RPT_PERIOD], 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 9, 4) + ', batch ' + [SAMPLE_SMPL_RUN_KEY] ELSE MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLE_RPT_PERIOD], 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Scheduled run type (Sample)

Uses Sample. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([SAMPLE_RPT_RUN_TY] = 'DLY' OR [SAMPLE_RPT_RUN_TY] = 'WKLY' OR [SAMPLE_RPT_RUN_TY] = 'MNTH' OR [SAMPLE_RPT_RUN_TY] = 'MNT') AND [SAMPLE_SMPL_RUN_KEY] = { FIXED [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_PERIOD] : MAX([SAMPLE_SMPL_RUN_KEY]) }
```

#### Calculated field: Trend date (Sample)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [SAMPLE_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [SAMPLE_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [SAMPLE_RPT_START_DT])) ELSE [SAMPLE_RPT_START_DT] END
```

#### Calculated field: Record key (Sample)

Uses Sample.

```
'AUTHZN_ID=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([SAMPLE_CASE_KEY], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|AUTHZN_REVSN_NUM=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([SAMPLE_CASE_KEY], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

#### Calculated field: Case risk

Uses Sample only. The risk level of a sampled case, by the same rules as Record risk, from the exception counts that `04_Sample.sql` brings with each case.

```
IF [SAMPLE_SERIOUS_CNT] >= 1 OR [SAMPLE_DECISION_CNT] >= 1 OR [SAMPLE_COMPLIANCE_CNT] >= [High-risk compliance flags] THEN 'High' ELSEIF [SAMPLE_COMPLIANCE_CNT] >= 1 THEN 'Medium' ELSEIF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 'Low' ELSE 'No exceptions' END
```

#### Calculated field: Exceptions on the case

Uses Sample only. How many GRE exceptions the sampled case has in its batch; 0 when it has none.

```
SUM([SAMPLE_EXCEPTION_CNT])
```

#### Calculated field: Cases with exceptions

Uses Sample only. Sampled cases with at least one exception in their batch.

```
SUM(IF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 1 ELSE 0 END)
```

#### Sheet: Sample KPIs

Tables: Sample. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Sample KPIs**.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card (below Marks), drag every pill off, then drag in, in this order: `SUM(SAMPLE_CASE_CNT)`, `MAX(SAMPLE_TARGET_CNT)` (right-click the pill: **Measure > Maximum**), `Selected vs target`, `Clinical auditor cases`, `Expedited cases`, `Out-of-network denials`, `SUM(SAMPLE_OON_IND)`, `Cases with exceptions`.
1. Right-click each column header, **Edit Alias...**, and rename them: **Selected**, **Target**, **Over or short of target**, **Need clinical auditor**, **Expedited**, **OON denials**, **Out of network**.
1. Click **Text** on the Marks card, **...**, select all, font size **20**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` and `Report end (Sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `SAMPLE_RPT_START_DT` and `SAMPLE_RPT_END_DT` onto **Rows** (each: right-click the pill, **Exact Date**, then **Discrete**), so each line of numbers shows its report period. Then drag `SAMPLE_SMPL_RUN_KEY` onto **Detail** on the Marks card: it stays out of sight, and a click still opens the records of the right batch.
1. Double-click the title and type: **Sample** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Calculated field: Bar color

Uses Sample. What the bars of **Sample mix** are colored by: the determination, or standard against expedited, as picked in **Color bars by**.

```
IF [Color bars by] = 'Standard or expedited' THEN [SAMPLE_PROCESSING] ELSE [SAMPLE_DETERMINATION] END
```

#### Sheet: Sample mix

Tables: Sample.

1. Create a new worksheet and rename its tab **Sample mix**.
1. **Columns:** `SUM(SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `SAMPLE_RPT_RUN_TY`, `SAMPLE_AREA_GROUP`, `SAMPLE_FUNCTIONAL_AREA`. The area group is the parent: `Medical` holds OP Medical and IP Medical, `OP PAC` holds DME and HHC, every other area is its own group. Each functional area keeps its own row under its group.
1. On the Marks card choose **Bar**.
1. Drag `Bar color` onto **Color** on the Marks card. The **Color bars by** control on the dashboard switches it between approved or denied and standard or expedited. Set both sets of colors once (the look, last part): pick each value of the control in turn and click **Color > Edit Colors...**.
1. Drag `Expedited cases` onto **Tooltip** on the Marks card.
1. Drag `Out-of-network denials` onto **Tooltip** on the Marks card.
1. Drag `Clinical auditor cases` onto **Tooltip** on the Marks card.
1. Sort `SAMPLE_FUNCTIONAL_AREA`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(SAMPLE_CASE_CNT)`, close.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` and `Report end (Sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Sample by area** *(bold, 12)*, then on the same line *click a bar to filter the cases* *(size 9, grey)*

#### Sheet: Case list

Tables: Sample.

1. Create a new worksheet and rename its tab **Case list**.
1. **Rows:** drag, in this order, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Case risk`, `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `SAMPLE_PROCESSING`, `SAMPLE_NETWORK`, `SAMPLE_AUDITOR_TYPE`, `SAMPLE_CPT_LIST`, `SAMPLE_CASE_SELECTION_STAT`, `SAMPLE_RSN_TXT`.
1. On the Marks card choose **Text**.
1. Drag `Exceptions on the case` onto **Text** on the Marks card.
1. Drag `Record key (Sample)` onto **Detail** on the Marks card.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Tooltip** on the Marks card. Every pill of this sheet comes from Sample, so a case stays on the list whether or not it has an exception.
1. Sort `SAMPLE_SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close. This is the engine's order. To read the list by risk instead, sort the same pill by **Field**, `Exceptions on the case`, **Descending**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` and `Report end (Sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `SAMPLE_RPT_RUN_TY` and `SAMPLE_SMPL_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Cases to audit** *(bold, 12)*, then on the same line *priority order; click to open the record* *(size 9, grey)*

#### Sheet: Exceptions on sampled cases

Tables: Sample and GRE exceptions.

1. Create a new worksheet and rename its tab **Exceptions on sampled cases**.
1. **Rows:** drag, in this order, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `Record risk`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text** on the Marks card.
1. Drag `Record key (Sample)` onto **Detail** on the Marks card.
1. Sort `SAMPLE_SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` and `Report end (Sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Sample)` onto **Filters**, tick only **True**, OK.
1. Cases with no exception are not listed here; the **Case list** shows them as **No exceptions**.
1. Drag `SAMPLE_RPT_RUN_TY` and `SAMPLE_SMPL_RUN_KEY` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Exceptions on sampled cases** *(bold, 12)*, then on the same line *click to open the record; blank = none found* *(size 9, grey)*

#### Sheet: Sample trends

Tables: Sample. Also used on **1 Overview**.

1. Create a new worksheet and rename its tab **Sample trends**.
1. **Columns:** `DAY(Trend date (Sample))` (right-click the pill and choose the second **Day** (May 8, 2015)), so the axis shows each report period, month, quarter or year, as picked in **Trend by**.
1. **Rows:** `SUM(SAMPLE_CASE_CNT)`, then `Out-of-network denials`, then `Clinical auditor cases` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `SUM(SAMPLE_CASE_CNT)`, choose **Area** and drag `SAMPLE_AREA_GROUP` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail** on the Marks card (the **All** tab), so each run type is its own line and a change compares a period with the one before of the same run type.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Sample)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. Drag `Scheduled run type (Sample)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. On each Marks tab that draws a line: **Color > Effects > Markers**, pick the one with dots (All), so a single report period still shows as a point.
1. Double-click the title and type: **Sample trend** *(bold, 12)*, then on the same line *size by area, OON denials, clinical auditor* *(size 9, grey)*

#### Dashboard: 1 Overview

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1616**. Header text: **Overview** *(size 18, bold, white)*, then on the same line *Universe, exceptions and sample at a glance* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *Pick a run type and report period for each row. Click a KPI or trend to open its page.* | 24 | 76 | 1552 | 56 |
| Text object: **ODAG1 data** *(size 14, bold)* | 24 | 152 | 200 | 56 |
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 244 | 152 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 504 | 152 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 764 | 152 | 240 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 228 | 1552 | 130 |
| Text object: **GRE exceptions** *(size 14, bold)* | 24 | 378 | 200 | 56 |
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Run type** | 244 | 378 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report start** | 504 | 378 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report end** | 764 | 378 | 240 | 56 |
| Sheet **Risk KPIs** (Entire View) | 24 | 454 | 1552 | 130 |
| Text object: **Sampling** *(size 14, bold)* | 24 | 604 | 200 | 56 |
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample KPIs**, titled **Run type** | 244 | 604 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report start** | 504 | 604 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report end** | 764 | 604 | 240 | 56 |
| Sheet **Sample KPIs** (Entire View) | 24 | 680 | 1552 | 130 |
| Text object: **Trends** *(size 14, bold)* | 24 | 830 | 200 | 56 |
| Parameter control **Trend by** (Single value list) | 244 | 830 | 240 | 56 |
| Filter card `UNIVERSE_SAMPLE_RUN_TY` (Single value (dropdown)) on **Universe trends**, titled **Universe run type** | 504 | 830 | 240 | 56 |
| Text object: *Trend by changes all three charts. The exception and sample charts use the run types picked above.* | 764 | 830 | 812 | 56 |
| Sheet **Universe trends** (Entire View) | 24 | 906 | 504 | 560 |
| Sheet **Risk trends** (Entire View) | 548 | 906 | 504 | 560 |
| Sheet **Sample trends** (Entire View) | 1072 | 906 | 504 | 560 |
| Color legend **Aberration (Universe)** of **Universe trends** | 24 | 1466 | 504 | 126 |
| Color legend **Exception severity** of **Risk trends** | 548 | 1466 | 302 | 126 |
| Color legend **Aberration (Exceptions)** of **Risk trends** | 850 | 1466 | 202 | 126 |
| Color legend **Area group** of **Sample trends** | 1072 | 1466 | 504 | 126 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown.

Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.

**Check step 8:** open **Sample KPIs**, **Sample mix**, **Case list**, **Exceptions on sampled cases**, **Sample trends**: each shows data. Open **1 Overview**: every item shows data. Save (**Ctrl+S**).

### Step 9: Universe sample issues

Add `06_Universe_risks_and_errors.sql` as in 2.2: drop it next to **Universe sample** and rename it **Universe sample issues**. Relationship (Universe sample field = Universe sample issues field): `UNIVERSE_SAMPLE_BTCH_ID` = `UNIVERSE_SAMPLE_ISSUE_BTCH_ID` and `UNIVERSE_SAMPLE_CASE_KEY` = `UNIVERSE_SAMPLE_ISSUE_CASE_KEY`. In **Edit Relationship** click **Add more fields** until both pairs are there: without the batch pair a case that is in several batches is counted once for each.

**Check step 9:** the relationship line between **Universe sample** and **Universe sample issues** is not red. Save (**Ctrl+S**).

### Step 10: Selection

Add `17_Selection.sql` as in 2.2: drop it next to **Universe sample** and rename it **Selection**. Relationship (Universe sample field = Selection field): `UNIVERSE_SAMPLE_BTCH_ID` = `SAMPLE_SELECTION_RUN_KEY` and `UNIVERSE_SAMPLE_CASE_KEY` = `SAMPLE_SELECTION_CASE_KEY`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Selection** is the sampling engine's result for each case: status, reason, bucket and run. Tableau links it to Universe by batch and case key, so Teradata never has to join the two big tables. In **Edit Relationship** click **Add more fields** to add the second pair. A universe case the engine did not look at has no Selection row; its `SAMPLE_SELECTION_SAMPLE_STATUS` shows as **Null**. To show it as *Not sampled*, right-click `SAMPLE_SELECTION_SAMPLE_STATUS` in the Data pane, **Aliases...**, set the alias of **Null** to `Not sampled`, OK. If Null is not listed there, right-click **Null** in any sheet's color legend instead, **Edit Alias...**, and type `Not sampled`.

#### Calculated field: Candidates

```
SUM(IF [SAMPLE_SELECTION_SAMPLE_STATUS] = 'Selected' OR [SAMPLE_SELECTION_SAMPLE_STATUS] = 'Not selected' OR [SAMPLE_SELECTION_SAMPLE_STATUS] = 'Replaced' THEN 1 ELSE 0 END)
```

#### Calculated field: Universe share (candidates)

```
[Candidates] / TOTAL([Candidates])
```

#### Calculated field: Sample share

```
SUM([SAMPLE_SELECTION_SELECTED_IND]) / TOTAL(SUM([SAMPLE_SELECTION_SELECTED_IND]))
```

#### Calculated field: Record key (Issues)

Uses Universe sample issues.

```
'AUTHZN_ID=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([UNIVERSE_SAMPLE_ISSUE_CASE_KEY], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|AUTHZN_REVSN_NUM=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([UNIVERSE_SAMPLE_ISSUE_CASE_KEY], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

#### Calculated field: Universe share

Uses Universe sample. Share of all the cases of the batch. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM([UNIVERSE_SAMPLE_CASE_CNT]) / TOTAL(SUM([UNIVERSE_SAMPLE_CASE_CNT]))
```

#### Calculated field: Sample share minus universe share

Above zero: the sample holds more of this group than the universe does. Below zero: less. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
[Sample share] - [Universe share]
```

#### Sheet: Engine checks

Tables: Universe sample issues, Selection.

1. Create a new worksheet and rename its tab **Engine checks**.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT`, `UNIVERSE_SAMPLE_ISSUE_TXT`, `Record key (Issues)`, `UNIVERSE_SAMPLE_ISSUE_AUTHZN_ID`, `UNIVERSE_SAMPLE_ISSUE_COLUMN_NM`, `UNIVERSE_SAMPLE_ISSUE_VALUE_TXT`, `UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA`, `UNIVERSE_SAMPLE_ISSUE_DETERMINATION`, `SAMPLE_SELECTION_SAMPLE_STATUS`.
1. On the Marks card choose **Text**.
1. Drag `SUM(UNIVERSE_SAMPLE_ISSUE_CNT)` onto **Text** on the Marks card.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` and `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` and `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Universe checks** *(bold, 12)*, then on the same line *click to open the record* *(size 9, grey)*

#### Sheet: Universe funnel

Tables: Universe sample, Selection.

1. Create a new worksheet and rename its tab **Universe funnel**.
1. **Columns:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `SAMPLE_SELECTION_SAMPLE_STATUS`, `SAMPLE_SELECTION_EXCLUSION_RSN_TXT`.
1. On the Marks card choose **Bar**.
1. Drag `SAMPLE_SELECTION_EXCLUSION_CHECK` onto **Color** on the Marks card.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label** on the Marks card.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` and `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Universe to sample** *(bold, 12)*, then on the same line *in scope, excluded, candidates, selected* *(size 9, grey)*

#### Sheet: Universe by area

Tables: Universe sample, Selection.

1. Create a new worksheet and rename its tab **Universe by area**.
1. **Columns:** `UNIVERSE_SAMPLE_DETERMINATION`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `UNIVERSE_SAMPLE_AREA_GROUP`, `UNIVERSE_SAMPLE_FUNCTIONAL_AREA`. The area group is the parent: `Medical` holds OP Medical and IP Medical, `OP PAC` holds DME and HHC, every other area is its own group. Each functional area keeps its own row under its group.
1. On the Marks card choose **Square**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Color** on the Marks card.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label** on the Marks card.
1. Drag `Universe share (candidates)` onto **Tooltip** on the Marks card.
1. Drag `Sample share` onto **Tooltip** on the Marks card.
1. Drag `AVG(UNIVERSE_SAMPLE_DECISION_DAYS)` (right-click the pill: **Measure > Average**) onto **Tooltip** on the Marks card.
1. Drag `Late decision rate` onto **Tooltip** on the Marks card.
1. Drag `Denial rate` onto **Tooltip** on the Marks card.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` and `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Universe by area** *(bold, 12)*, then on the same line *click to filter the funnel and CPT codes* *(size 9, grey)*

#### Sheet: Sample vs universe

Tables: Universe sample and Selection.

1. Create a new worksheet and rename its tab **Sample vs universe**.
1. **Columns:** drag, in this order, `UNIVERSE_SAMPLE_FUNCTIONAL_AREA`, `UNIVERSE_SAMPLE_DETERMINATION`.
1. **Rows:** `Universe share`, then `Sample share`, then `Sample share minus universe share` (one below the other).
1. On the Marks card choose **Bar** on the **All** tab, and drag `UNIVERSE_SAMPLE_DETERMINATION` onto **Color** there.
1. On the **All** tab click **Label** and tick **Show mark labels**.
1. The shares compute **Table (across)**, which is the default; leave it, so all the bars of a row add up to 100%.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` and `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` and `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. They have one value in the view, so no mark splits.
1. Double-click the title and type: **Sample vs universe** *(bold, 12)*, then on the same line *share by area and determination* *(size 9, grey)*

#### Sheet: Top CPT codes

Tables: Universe sample, Selection.

1. Create a new worksheet and rename its tab **Top CPT codes**.
1. **Columns:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `UNIVERSE_SAMPLE_CPT_FIRST`.
1. On the Marks card choose **Bar**.
1. Drag `SAMPLE_SELECTION_SAMPLE_STATUS` onto **Color** on the Marks card.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, open the **Top** tab, **By field**: Top **15** by **Case_Cnt**, **Sum**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` and `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **Top 15 CPT codes** *(bold, 12)*, then on the same line *click to filter the trend* *(size 9, grey)*

#### Sheet: CPT trends

Tables: Universe sample.

1. Create a new worksheet and rename its tab **CPT trends**.
1. **Columns:** `Trend date (Universe sample)` (right-click the pill: **Exact Date**, then **Discrete**), so each report period, month, quarter or year picked in **Trend by** is a column of its own, even when there is only one.
1. **Rows:** `UNIVERSE_SAMPLE_CPT_FIRST` (named **CPT code** in the ready workbook).
1. On the Marks card choose **Square**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Color** on the Marks card.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label** on the Marks card.
1. Drag `Denial rate` onto **Tooltip** on the Marks card.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, open the **Top** tab, **By field**: Top **15** by **Case_Cnt**, **Sum**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** on the Marks card (the **All** tab), so each run type is its own line and a change compares a period with the one before of the same run type.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Universe sample)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. Drag `Scheduled run type (Universe sample)` onto **Detail** on the Marks card (the **All** tab if there is one), so a click can open this number's records. It has one value in the view, so no mark splits.
1. Double-click the title and type: **CPT code trend** *(bold, 12)*, then on the same line *click a count to open its records* *(size 9, grey)*

**Check step 10:** open **Engine checks**, **Universe funnel**, **Universe by area**, **Top CPT codes**, **CPT trends**: each shows data. Save (**Ctrl+S**).

### Step 11: Sampling runs

Add `02_Runs.sql` as in 2.2: drop it next to **Selection** and rename it **Sampling runs**. Relationship (Selection field = Sampling runs field): `SAMPLE_SELECTION_SMPL_RUN_ID` = `SAMPLING_RUN_SMPL_RUN_ID`.

#### Calculated field: Report start (Runs)

Uses Sampling runs. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [SAMPLING_RUN_KEY] = { FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX(IF [SAMPLING_RUN_RPT_END_DT] = { FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX([SAMPLING_RUN_RPT_END_DT]) } OR ISNULL({ FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX([SAMPLING_RUN_RPT_END_DT]) }) THEN [SAMPLING_RUN_KEY] END) } THEN IFNULL(MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Runs)

Uses Sampling runs. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Runs)], '(Latest Batch)')
```

#### Calculated field: Report end (Runs)

Uses Sampling runs. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([SAMPLING_RUN_RPT_END_DT]) THEN 'No report period, batch ' + [SAMPLING_RUN_KEY] ELSEIF { FIXED [SAMPLING_RUN_RPT_RUN_TY], [SAMPLING_RUN_RPT_PERIOD] : COUNTD([SAMPLING_RUN_KEY]) } > 1 THEN MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 9, 4) + ', batch ' + [SAMPLING_RUN_KEY] ELSE MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Scheduled run type (Runs)

Uses Sampling runs. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([SAMPLING_RUN_RPT_RUN_TY] = 'DLY' OR [SAMPLING_RUN_RPT_RUN_TY] = 'WKLY' OR [SAMPLING_RUN_RPT_RUN_TY] = 'MNTH' OR [SAMPLING_RUN_RPT_RUN_TY] = 'MNT') AND [SAMPLING_RUN_KEY] = { FIXED [SAMPLING_RUN_RPT_RUN_TY], [SAMPLING_RUN_RPT_PERIOD] : MAX([SAMPLING_RUN_KEY]) }
```

#### Calculated field: Trend date (Runs)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [SAMPLING_RUN_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [SAMPLING_RUN_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [SAMPLING_RUN_RPT_START_DT])) ELSE [SAMPLING_RUN_RPT_START_DT] END
```

#### Calculated field: Delivery deadline

```
DATEADD('hour', [Delivery deadline hour (Friday, CT)], DATETIME(DATEADD('day', 6 - DATEPART('weekday', [SAMPLING_RUN_AS_OF_DT_KEY]), [SAMPLING_RUN_AS_OF_DT_KEY])))
```

#### Calculated field: Delivery

```
IF [SAMPLING_RUN_RPT_RUN_TY] <> 'WKLY' THEN 'No deadline' ELSEIF [SAMPLING_RUN_STAT] <> 'COMPLETED' AND [SAMPLING_RUN_STAT] <> 'FINAL' THEN 'Not delivered' ELSEIF [SAMPLING_RUN_END_DTTS] <= [Delivery deadline] THEN 'On time' ELSE 'Late' END
```

#### Calculated field: In-scope change vs prior period

```
(SUM([SAMPLING_RUN_IN_SCOPE_CNT]) - LOOKUP(SUM([SAMPLING_RUN_IN_SCOPE_CNT]), -1)) / LOOKUP(SUM([SAMPLING_RUN_IN_SCOPE_CNT]), -1)
```

#### Calculated field: Aberration (Runs)

```
IF ABS([In-scope change vs prior period]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Sheet: Run trends

Tables: Sampling runs.

1. Create a new worksheet and rename its tab **Run trends**.
1. **Columns:** `DAY(Trend date (Runs))` (right-click the pill and choose the second **Day** (May 8, 2015)), so the axis shows each report period, month, quarter or year, as picked in **Trend by**.
1. **Rows:** `In-scope change vs prior period`, then `SUM(SAMPLING_RUN_SHORTFALL_CNT)` (one below the other).
1. On the Marks card choose **Line** on the **All** tab.
1. On the Marks tab for `In-scope change vs prior period`, choose **Bar** and drag `Aberration (Runs)` onto **Color**.
1. Change calculations (the ones with a triangle) compute **Table (across)**, which is the default; leave it.
1. Drag `SAMPLING_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Detail** on the Marks card (the **All** tab), so each run type is its own line and a change compares a period with the one before of the same run type.
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Runs)` onto **Filters**, tick only **True**, OK (ad hoc runs are left off the trends).
1. On each Marks tab that draws a line: **Color > Effects > Markers**, pick the one with dots (All), so a single report period still shows as a point.
1. Double-click the title and type: **Run trend** *(bold, 12)*, then on the same line *volume change and shortfall against target* *(size 9, grey)*

#### Sheet: Run log

Tables: Sampling runs.

1. Create a new worksheet and rename its tab **Run log**.
1. **Rows:** drag, in this order, `SAMPLING_RUN_RPT_PERIOD`, `SAMPLING_RUN_KEY`, `SAMPLING_RUN_TY`, `SAMPLING_RUN_KIND`, `SAMPLING_RUN_STAT`, `Delivery`, `SAMPLING_RUN_START_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLING_RUN_TRIGGERED_BY`, `SAMPLING_RUN_WEEKDAY`, `SAMPLING_RUN_ERROR_TXT`, `SAMPLING_RUN_RERUN_RSN_TXT`, `SAMPLING_RUN_OVERRIDE_RSN_TXT`, `SAMPLING_RUN_FINALIZED_BY`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_RUN_SELECTED_CNT)`, `SUM(SAMPLING_RUN_TARGET_CNT)`, `SUM(SAMPLING_RUN_SHORTFALL_CNT)`, `SUM(SAMPLING_RUN_DURATION_MIN)`, `SUM(SAMPLING_RUN_CONFIG_CHANGED_IND)`.
1. Right-click each column header, **Edit Alias...**: **Run selected**, **Run target**, **Shortfall**, **Minutes**, **Config changed**.
1. Sort `SAMPLING_RUN_KEY`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Runs)` and `Report end (Runs)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Runs)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Sampling runs** *(bold, 12)*

#### Dashboard: 5 Sample metrics and CPT trends

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 1812**. Header text: **Sample metrics and CPT trends** *(size 18, bold, white)*, then on the same line *How the sample compares, over time* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Trend by** (Single value list) | 24 | 76 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 284 | 76 | 240 | 56 |
| Parameter control **Standard decision days** (Slider) | 544 | 76 | 240 | 56 |
| Parameter control **Expedited decision days** (Slider) | 804 | 76 | 240 | 56 |
| Text object: *Click an area or CPT code to drill down.* | 1064 | 76 | 512 | 56 |
| Filter card `UNIVERSE_SAMPLE_RUN_TY` (Single value (dropdown)) on **Universe funnel**, titled **Run type** | 24 | 152 | 240 | 56 |
| Filter card `Report start (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report start** | 284 | 152 | 240 | 56 |
| Filter card `Report end (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report end** | 544 | 152 | 240 | 56 |
| Filter card `SAMPLING_RUN_RPT_RUN_TY` (Single value (dropdown)) on **Run trends**, titled **Run trend run type** | 804 | 152 | 240 | 56 |
| Sheet **Universe funnel** (Fit Width) | 24 | 228 | 766 | 440 |
| Sheet **Universe by area** (Fit Width) | 810 | 228 | 766 | 440 |
| Color legend **Exclusion check** of **Universe funnel** | 24 | 668 | 766 | 54 |
| Color legend **Universe case count** of **Universe by area** | 810 | 668 | 766 | 54 |
| Sheet **Top CPT codes** (Fit Width) | 24 | 742 | 500 | 500 |
| Sheet **CPT trends** (Fit Width) | 544 | 742 | 1032 | 500 |
| Color legend **Sample status** of **Top CPT codes** | 24 | 1242 | 500 | 72 |
| Color legend **Universe case count** of **CPT trends** | 544 | 1242 | 1032 | 72 |
| Sheet **Run trends** (Entire View) | 24 | 1334 | 1552 | 400 |
| Color legend **Aberration (Runs)** of **Run trends** | 24 | 1734 | 1552 | 54 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown.

Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.

**Check step 11:** open **Run trends**, **Run log**: each shows data. Open **5 Sample metrics and CPT trends**: every item shows data. Save (**Ctrl+S**).

### Step 12: Sampling run figures

Add `05_Run_figures.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Sampling run figures**. Relationship (Sampling runs field = Sampling run figures field): `SAMPLING_RUN_SMPL_RUN_ID` = `SAMPLING_RUN_FIGURE_SMPL_RUN_ID`.

#### Calculated field: Report start (Run figures)

Uses Sampling run figures. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [SAMPLING_RUN_FIGURE_RUN_KEY] = { FIXED [SAMPLING_RUN_FIGURE_RPT_RUN_TY] : MAX(IF [SAMPLING_RUN_FIGURE_RPT_END_DT] = { FIXED [SAMPLING_RUN_FIGURE_RPT_RUN_TY] : MAX([SAMPLING_RUN_FIGURE_RPT_END_DT]) } OR ISNULL({ FIXED [SAMPLING_RUN_FIGURE_RPT_RUN_TY] : MAX([SAMPLING_RUN_FIGURE_RPT_END_DT]) }) THEN [SAMPLING_RUN_FIGURE_RUN_KEY] END) } THEN IFNULL(MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Run figures)

Uses Sampling run figures. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Run figures)], '(Latest Batch)')
```

#### Calculated field: Report end (Run figures)

Uses Sampling run figures. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([SAMPLING_RUN_FIGURE_RPT_END_DT]) THEN 'No report period, batch ' + [SAMPLING_RUN_FIGURE_RUN_KEY] ELSEIF { FIXED [SAMPLING_RUN_FIGURE_RPT_RUN_TY], [SAMPLING_RUN_FIGURE_RPT_PERIOD] : COUNTD([SAMPLING_RUN_FIGURE_RUN_KEY]) } > 1 THEN MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_FIGURE_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 9, 4) + ', batch ' + [SAMPLING_RUN_FIGURE_RUN_KEY] ELSE MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_FIGURE_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_FIGURE_RPT_PERIOD], LEN([SAMPLING_RUN_FIGURE_RPT_PERIOD]) - 9, 4) END
```

#### Sheet: Targets and caps

Tables: Sampling run figures.

1. Create a new worksheet and rename its tab **Targets and caps**.
1. **Rows:** drag, in this order, `SAMPLING_RUN_FIGURE_RPT_RUN_TY`, `SAMPLING_RUN_FIGURE_KIND`, `SAMPLING_RUN_FIGURE_NM`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_RUN_FIGURE_TARGET_CNT)`, `SUM(SAMPLING_RUN_FIGURE_SELECTED_CNT)`, `SUM(SAMPLING_RUN_FIGURE_CANDIDATE_CNT)`, `SUM(SAMPLING_RUN_FIGURE_LIMIT_CNT)`, `SUM(SAMPLING_RUN_FIGURE_OVER_CNT)`, `SUM(SAMPLING_RUN_FIGURE_REPLACED_CNT)`, `SUM(SAMPLING_RUN_FIGURE_CASE_CNT)`, `AVG(SAMPLING_RUN_FIGURE_SAMPLING_FRACTION)` (right-click the pill: **Measure > Average**).
1. Right-click each column header, **Edit Alias...**: **Bucket target**, **Bucket selected**, **Candidates**, **Cap limit**, **Over cap**, **Replaced**, **Cases**, **Sampling fraction**.
1. Drag `ATTR(SAMPLING_RUN_FIGURE_TXT)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `SAMPLING_RUN_FIGURE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail** on the Marks card.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLING_RUN_FIGURE_KIND` onto **Filters**, tick every value except **Parent bucket**, OK.
1. Drag `SAMPLING_RUN_FIGURE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Run figures)` and `Report end (Run figures)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Run figures)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Targets and caps** *(bold, 12)*, then on the same line *click a bucket to filter the cases* *(size 9, grey)*

#### Dashboard: 4 Weekly sample

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 3626**. Header text: **Weekly sample** *(size 18, bold, white)*, then on the same line *Cases to audit and how they were chosen* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample KPIs**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report end** | 544 | 76 | 240 | 56 |
| Parameter control **Color bars by** (Compact list) | 804 | 76 | 240 | 56 |
| Text object: *Click a bar, bucket or case to drill down.* | 1064 | 76 | 512 | 56 |
| Sheet **Sample KPIs** (Entire View) | 24 | 152 | 1552 | 130 |
| Sheet **Sample mix** (Fit Width) | 24 | 302 | 1552 | 420 |
| Color legend **Bar color** of **Sample mix** | 24 | 722 | 1552 | 54 |
| Sheet **Case list** (Standard) | 24 | 796 | 1552 | 480 |
| Sheet **Exceptions on sampled cases** (Standard) | 24 | 1296 | 1552 | 360 |
| Sheet **ODAG1 record** (Standard) | 24 | 1676 | 1552 | 420 |
| Filter card `SAMPLING_RUN_FIGURE_RPT_RUN_TY` (Single value (dropdown)) on **Targets and caps**, titled **Run type** | 24 | 2116 | 240 | 56 |
| Filter card `Report start (Run figures)` (Single value (dropdown)) on **Targets and caps**, titled **Report start** | 284 | 2116 | 240 | 56 |
| Filter card `Report end (Run figures)` (Single value (dropdown)) on **Targets and caps**, titled **Report end** | 544 | 2116 | 240 | 56 |
| Sheet **Targets and caps** (Standard) | 24 | 2192 | 1552 | 440 |
| Filter card `UNIVERSE_SAMPLE_RUN_TY` (Single value (dropdown)) on **Engine checks**, titled **Run type** | 24 | 2652 | 240 | 56 |
| Filter card `Report start (Universe sample)` (Single value (dropdown)) on **Engine checks**, titled **Report start** | 284 | 2652 | 240 | 56 |
| Filter card `Report end (Universe sample)` (Single value (dropdown)) on **Engine checks**, titled **Report end** | 544 | 2652 | 240 | 56 |
| Sheet **Sample vs universe** (Entire View) | 24 | 2728 | 1552 | 440 |
| Color legend **Universe determination** of **Sample vs universe** | 24 | 3168 | 1552 | 54 |
| Sheet **Engine checks** (Standard) | 24 | 3242 | 1552 | 360 |


Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.

**Check step 12:** open **Targets and caps**: it shows data. Open **4 Weekly sample**: every item shows data. Save (**Ctrl+S**).

### Step 13: Request batches

Add `09_Batches.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Request batches**. Relationship (Sampling runs field = Request batches field): `SAMPLING_RUN_SMPL_RUN_ID` = `REQUEST_BATCH_SMPL_RUN_ID`.

#### Calculated field: Report start (Batches)

Uses Request batches. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [REQUEST_BATCH_BTCH_ID] = { FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX(IF [REQUEST_BATCH_RPT_END_DT] = { FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX([REQUEST_BATCH_RPT_END_DT]) } OR ISNULL({ FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX([REQUEST_BATCH_RPT_END_DT]) }) THEN [REQUEST_BATCH_BTCH_ID] END) } THEN IFNULL(MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 18, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 15, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 18, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 15, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Newest report (Batches)

Uses Request batches. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Batches)], '(Latest Batch)')
```

#### Calculated field: Report end (Batches)

Uses Request batches. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([REQUEST_BATCH_RPT_END_DT]) THEN 'No report period, batch ' + [REQUEST_BATCH_BTCH_ID] ELSEIF { FIXED [REQUEST_BATCH_RPT_RUN_TY], [REQUEST_BATCH_RPT_PERIOD] : COUNTD([REQUEST_BATCH_BTCH_ID]) } > 1 THEN MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([REQUEST_BATCH_RPT_PERIOD], 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 9, 4) + ', batch ' + [REQUEST_BATCH_BTCH_ID] ELSE MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([REQUEST_BATCH_RPT_PERIOD], 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 9, 4) END
```

#### Sheet: Batches

Tables: Request batches.

1. Create a new worksheet and rename its tab **Batches**.
1. **Rows:** drag, in this order, `REQUEST_BATCH_RPT_PERIOD`, `REQUEST_BATCH_BTCH_ID`, `REQUEST_BATCH_RUN_TY`, `REQUEST_BATCH_STATUS`, `REQUEST_BATCH_SAMPLED_STATUS`, `REQUEST_BATCH_RUN_STAT`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(REQUEST_BATCH_SOURCE_CNT)`, `SUM(REQUEST_BATCH_CLOSED_SOURCE_CNT)`, `SUM(REQUEST_BATCH_SELECTED_CNT)`.
1. Right-click each column header, **Edit Alias...**: **Sources**, **Sources closed**, **Batch selected**.
1. Sort `REQUEST_BATCH_BTCH_ID`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Descending**, close.
1. Drag `REQUEST_BATCH_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Batches)` and `Report end (Batches)` onto **Filters**, **All**, OK, then right-click each, **Add to Context**. Drag `Newest report (Batches)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Batches** *(bold, 12)*, then on the same line *and whether each was sampled* *(size 9, grey)*

**Check step 13:** open **Batches**: it shows data. Save (**Ctrl+S**).

### Step 14: Sampling revalidation

Add `07_Revalidation.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Sampling revalidation**. Relationship (Sampling runs field = Sampling revalidation field): `SAMPLING_RUN_SMPL_RUN_ID` = `SAMPLING_REVALIDATION_SMPL_RUN_ID`.

#### Sheet: Revalidation

Tables: Sampling revalidation.

1. Create a new worksheet and rename its tab **Revalidation**.
1. **Rows:** drag, in this order, `SAMPLING_REVALIDATION_RUN_TY`, `SAMPLING_REVALIDATION_RUN_KEY`, `SAMPLING_REVALIDATION_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLING_REVALIDATION_STAT`, `SAMPLING_REVALIDATION_SIGNED_OFF`, `SAMPLING_REVALIDATION_SIGNOFF_BY`, `SAMPLING_REVALIDATION_ERROR_TXT`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_REVALIDATION_ORIG_SELECTED_CNT)`, `SUM(SAMPLING_REVALIDATION_REPLAY_SELECTED_CNT)`, `SUM(SAMPLING_REVALIDATION_SAME_CNT)`, `SUM(SAMPLING_REVALIDATION_ONLY_ORIG_CNT)`, `SUM(SAMPLING_REVALIDATION_ONLY_REPLAY_CNT)`, `SUM(SAMPLING_REVALIDATION_MISSING_CNT)`, `SUM(SAMPLING_REVALIDATION_DAYS_TO_SIGNOFF)`.
1. Right-click each column header, **Edit Alias...**: **Original**, **Replay**, **Same**, **Only original**, **Only replay**, **Missing**, **Days to sign-off**.
1. Drag `ATTR(SAMPLING_REVALIDATION_DIFF_TXT)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `SAMPLING_REVALIDATION_RUN_TY` onto **Filters**, tick only **Weekly**, OK.
1. Double-click the title and type: **Revalidation and sign-off** *(bold, 12)*, then on the same line *every six months* *(size 9, grey)*

**Check step 14:** open **Revalidation**: it shows data. Save (**Ctrl+S**).

### Step 15: Sampling rules

Add `03_Rules.sql` as in 2.2: drop it next to **Sampling run figures** and rename it **Sampling rules**. Relationship (Sampling run figures field = Sampling rules field): `SAMPLING_RUN_FIGURE_RULE_ID` = `SAMPLING_RULE_ID`.

#### Sheet: Sampling rules

Tables: Sampling rules.

1. Create a new worksheet and rename its tab **Sampling rules**.
1. **Rows:** drag, in this order, `SAMPLING_RULE_SEQ_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_CLASS_CD`, `SAMPLING_RULE_NM`, `SAMPLING_RULE_TY`, `SAMPLING_RULE_LEVEL_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_PARENT_PATH_TXT`, `SAMPLING_RULE_QUOTA_CD`, `SAMPLING_RULE_IN_EFFECT`.
1. Drag `Measure Names` onto **Columns** and `Measure Values` onto **Text**. On the **Measure Values** card drag every pill off, then drag in, in this order: `MIN(SAMPLING_RULE_QUOTA_VAL)` (right-click the pill: **Measure > Minimum**), `MIN(SAMPLING_RULE_MAX_VAL)` (right-click the pill: **Measure > Minimum**).
1. Right-click each column header, **Edit Alias...**: **Quota**, **Cap**.
1. Drag `ATTR(SAMPLING_RULE_DESC)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(SAMPLING_RULE_SQL_TXT)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Sort `SAMPLING_RULE_SEQ_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers this is by value), **Ascending**, close.
1. Double-click the title and type: **Sampling rules** *(bold, 12)*, then on the same line *right-click a rule for its run figures* *(size 9, grey)*

**Check step 15:** open **Sampling rules**: it shows data. Save (**Ctrl+S**).

### Step 16: Sampling refinement

Add `08_Refinement.sql` as in 2.2: drop it next to **Sampling rules** and rename it **Sampling refinement**. Relationship (Sampling rules field = Sampling refinement field): `SAMPLING_RULE_ID` = `SAMPLING_REFINEMENT_RULE_ID`.

#### Sheet: Refinement

Tables: Sampling refinement.

1. Create a new worksheet and rename its tab **Refinement**.
1. **Rows:** drag, in this order, `SAMPLING_REFINEMENT_ROW_KIND`, `SAMPLING_REFINEMENT_FINDING_TY`, `SAMPLING_REFINEMENT_FINDING_NM`, `SAMPLING_REFINEMENT_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_REFINEMENT_REVIEW_STATUS`, `SAMPLING_REFINEMENT_FINDING_TXT`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLING_REFINEMENT_CASE_CNT)` onto **Text** on the Marks card.
1. Drag `ATTR(SAMPLING_REFINEMENT_REVIEW_TXT)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Drag `ATTR(SAMPLING_REFINEMENT_THRESHOLD_TXT)` (right-click the pill: **Attribute**) onto **Tooltip** on the Marks card.
1. Double-click the title and type: **Rule refinement** *(bold, 12)*, then on the same line *opportunities and human review* *(size 9, grey)*

**Check step 16:** open **Refinement**: it shows data. Save (**Ctrl+S**).

### Step 17: Retention

Retention goes in **its own data source**, not in ODAG1 Sampling. It counts the rows each batch keeps in every table (ODAG1, the sample and the sampling tables), so no single table is its parent, and linking it to one would drop the batches that table does not have. **Data > New Data Source > Teradata**, sign in as in 2.1, drag **New Custom SQL** onto the empty canvas, paste `10_Retention.sql`, **OK**, rename the table **Retention** and the data source **ODAG1 Retention** (top left). Make it an extract the same way as in step 1. Each sheet reads one data source: pick **ODAG1 Retention** at the top of the Data pane before you build the Retention sheet.

#### Sheet: Retention

Tables: Retention.

1. Create a new worksheet and rename its tab **Retention**.
1. **Columns:** `RETENTION_OBJECT_NM`.
1. **Rows:** drag, in this order, `RETENTION_RUN_TY`, `RETENTION_DATA_YEAR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `RETENTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RETENTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RETENTION_BTCH_ID`.
1. On the Marks card choose **Text**.
1. Drag `SUM(RETENTION_ROW_CNT)` onto **Text** on the Marks card.
1. Sort `RETENTION_DATA_YEAR`, `RETENTION_RPT_START_DT` and `RETENTION_BTCH_ID`, each the same way: click the pill's arrow, **Sort**, Sort By **Alphabetic** (for numbers and dates this is by value), **Descending**, close.
1. Drag `RETENTION_RUN_TY` onto **Filters**, tick only **Weekly**, OK.
1. Double-click the title and type: **10-year retention** *(bold, 12)*, then on the same line *rows kept per batch* *(size 9, grey)*

One row is one batch; the years group the batches. The year is the year of the batch's report start (the date of its rows when RequestControl has no report period for it). Refinement reports are not counted here: each one covers several runs, so it belongs to no single batch.

#### Sheet: Data check

Tables: all 16 of ODAG1 Sampling. It shows at a glance which table has no rows.

1. Create a new worksheet and rename its tab **Data check**.
1. Drag `Measure Names` onto **Rows** and `Measure Values` onto **Text** on the Marks card.
1. On the **Measure Values** card drag every pill off, then drag in these fields one by one (each: right-click the pill, **Measure > Count**) and give each the alias shown (right-click its row label, **Edit Alias...**).

| Table | Field to count | Alias |
|---|---|---|
| Universe ODAG1 | `UNIVERSE_ODAG1_RECORD_KEY` | ODAG1 rows |
| GRE exceptions | `GRE_EXCEPTION_RUN_KEY` | GRE exception rows |
| GRE results | `GRE_RESULT_RUN_KEY` | GRE result rows |
| GRE rule audit | `GRE_RUN_KEY` | GRE run rows |
| GRE rules | `GRE_RULE_ID` | GRE rule rows |
| GRE rule errors | `GRE_RULE_ERROR_RULE_ID` | GRE rule error rows |
| Universe sample | `UNIVERSE_SAMPLE_BTCH_ID` | Universe sample rows |
| Universe sample | `UNIVERSE_SAMPLE_CPT_FIRST` | Universe sample rows with a CPT code |
| Sample | `SAMPLE_SMPL_RUN_KEY` | Sample rows |
| Selection | `SAMPLE_SELECTION_RUN_KEY` | Selection rows |
| Universe sample issues | `UNIVERSE_SAMPLE_ISSUE_BTCH_ID` | Universe check rows |
| Sampling runs | `SAMPLING_RUN_KEY` | Sampling run rows |
| Sampling run figures | `SAMPLING_RUN_FIGURE_RUN_KEY` | Run figure rows |
| Sampling rules | `SAMPLING_RULE_ID` | Sampling rule rows |
| Request batches | `REQUEST_BATCH_BTCH_ID` | Request batch rows |
| Sampling revalidation | `SAMPLING_REVALIDATION_RUN_KEY` | Revalidation rows |
| Sampling refinement | `SAMPLING_REFINEMENT_FINDING_NM` | Refinement rows |

1. Add no filter: the sheet counts every row loaded.
1. Double-click the title and type: **Data check** *(bold, 12)*, then on the same line *rows loaded from each table; 0 = nothing to show* *(size 9, grey)*

#### Dashboard: 6 Operations and configuration

Every sheet it needs now exists. Build it with the dashboard rules (4.1).

Size **1600 x 3504**. Header text: **Operations and configuration** *(size 18, bold, white)*, then on the same line *Runs, sign-off, retention and rules* *(size 10, `#b9c9ea`)*


| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Delivery deadline hour (Friday, CT)** (Slider) | 24 | 76 | 240 | 56 |
| Filter card `SAMPLING_RUN_RPT_RUN_TY` (Single value (dropdown)) on **Run log**, titled **Run type** | 284 | 76 | 240 | 56 |
| Filter card `Report start (Runs)` (Single value (dropdown)) on **Run log**, titled **Report start** | 544 | 76 | 240 | 56 |
| Filter card `Report end (Runs)` (Single value (dropdown)) on **Run log**, titled **Report end** | 804 | 76 | 240 | 56 |
| Text object: *Right-click a run to open the weekly sample.* | 1064 | 76 | 512 | 56 |
| Sheet **Run log** (Standard) | 24 | 152 | 1552 | 420 |
| Filter card `REQUEST_BATCH_RPT_RUN_TY` (Single value (dropdown)) on **Batches**, titled **Run type** | 24 | 592 | 240 | 56 |
| Filter card `Report start (Batches)` (Single value (dropdown)) on **Batches**, titled **Report start** | 284 | 592 | 240 | 56 |
| Filter card `Report end (Batches)` (Single value (dropdown)) on **Batches**, titled **Report end** | 544 | 592 | 240 | 56 |
| Sheet **Batches** (Standard) | 24 | 668 | 1552 | 380 |
| Filter card `SAMPLING_REVALIDATION_RUN_TY` (Single value (dropdown)) on **Revalidation**, titled **Run type** | 24 | 1068 | 240 | 56 |
| Sheet **Revalidation** (Standard) | 24 | 1144 | 1552 | 340 |
| Sheet **Refinement** (Standard) | 24 | 1504 | 1552 | 340 |
| Filter card `RETENTION_RUN_TY` (Single value (dropdown)) on **Retention**, titled **Run type** | 24 | 1864 | 240 | 56 |
| Sheet **Retention** (Standard) | 24 | 1940 | 1552 | 400 |
| Sheet **Sampling rules** (Standard) | 24 | 2360 | 1552 | 560 |
| Sheet **Data check** (Standard) | 24 | 2940 | 1552 | 540 |

Controls: select any sheet on the dashboard, its arrow (**More options**), **Parameters**, and pick the parameter; on the card's arrow choose the style shown.

Filter cards: select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field. On the card's arrow choose **Single Value (dropdown)**. On the **Run type** cards choose **All Values in Database**; on **Report start** and **Report end** choose **All Values in Context**. On the run type cards that open on **Weekly** also untick **Customize > Show "All" Value**. Rename the cards **Run type**, **Report start** and **Report end**, and **Apply to Worksheets > Selected Worksheets**: every sheet that reads the same table (the same **Run type** field). Each section lists only the run types and report dates its own table holds.

**Check step 17:** open **Retention**: it shows data. Open **6 Operations and configuration**: every item shows data. Save (**Ctrl+S**).

## Part 5: The 0 Start here dashboard

Size **1600 x 830**. Header text: **Start here** *(size 18, bold, white)*, then on the same line *Make the extract first, then open Overview* *(size 10, `#b9c9ea`)*. Then these text objects and color bars, nothing else, so the page sends no query:

| Item | x | y | w | h |
|---|---|---|---|---|
| Text: **Before you open another page** | 24 | 76 | 1552 | 28 |
| Text: **1  Make the extract** / *Data > ODAG1 Sampling > Extract Data... > Data Storage: Logical Tables, Number of Rows: All rows > Extract. Save the .hyper file, then do the same for ODAG1 Retention. Tableau runs each of the 17 queries once.* | 24 | 110 | 504 | 106 |
| Text: **2  Why it matters** / *Without the extract every sheet and filter queries Teradata, and a page can take 30 minutes or more to open.* | 548 | 110 | 504 | 106 |
| Text: **3  Keep it fresh** / *Open Overview when the extract has finished. Refresh it every day after the daily run: Data > ODAG1 Sampling > Extract > Refresh. Once published, Tableau Server refreshes it on a schedule.* | 1072 | 110 | 504 | 106 |
| Text: **What each page shows** | 24 | 240 | 1552 | 28 |
| Blank object, background `#257de0` | 24 | 274 | 373 | 6 |
| Blank object, background `#257de0` | 417 | 274 | 373 | 6 |
| Blank object, background `#f47230` | 810 | 274 | 373 | 6 |
| Blank object, background `#00b894` | 1203 | 274 | 373 | 6 |
| Text: **1 Overview** / *The universe, its exceptions and the weekly sample side by side, each with its trend.* | 24 | 280 | 373 | 120 |
| Text: **2 Universe data** / *Every current ODAG1 row for up to 10 years, by run type and report period: determinations, request types, decision times and the full records.* | 417 | 280 | 373 | 120 |
| Text: **3 Universe risks and errors** / *GRE rule results and exceptions by rule, severity, service type and record risk, the full record, GRE runs, rules that did not run, and the rule library.* | 810 | 280 | 373 | 120 |
| Text: **4 Weekly sample** / *Prioritized cases, functional area, clinical auditor, exceptions on sampled cases, targets and caps, universe checks, and the sample against the universe.* | 1203 | 280 | 373 | 120 |
| Blank object, background `#00b894` | 24 | 420 | 373 | 6 |
| Blank object, background `#6a4ce2` | 417 | 420 | 373 | 6 |
| Blank object, background `#f47230` | 810 | 420 | 373 | 6 |
| Blank object, background `#257de0` | 1203 | 420 | 373 | 6 |
| Text: **5 Sample metrics and CPT trends** / *From universe to sample, top CPT codes and their trends, and changes over the alert threshold.* | 24 | 426 | 373 | 120 |
| Text: **6 Operations and configuration** / *Runs on schedule, batches, six-monthly revalidation and sign-off, rule refinement, 10-year retention and the sampling rules.* | 417 | 426 | 373 | 120 |
| Text: **7 Records behind a number** / *Opens when you click a number on pages 1 to 5. It lists the records that number counts.* | 810 | 426 | 373 | 120 |
| Text: **How to read the pages** | 24 | 570 | 1552 | 28 |
| Text: **Which report you see** / *Universe and exceptions open on the newest daily report, then weekly, monthly, ad hoc. Sampling opens on weekly. Report start marks the newest report (Latest Batch); (All) shows it too. Pick another date to open an older report. Every count is for one report; trends cover the scheduled runs of the run type picked.* | 24 | 604 | 373 | 200 |
| Text: **What you can click** / *Click a bar, rule or bucket to filter the list beside it. Click a record or case to show its full ODAG1 record. Choose Show these records on any number to list the records behind it. Change is against the prior period of the same run type.* | 417 | 604 | 373 | 200 |
| Text: **What the colors mean** / *Blue is the universe, orange is exceptions, green is the sample, purple is operations. Red marks a data validation error, a failed rule or a change over the alert threshold. Yellow is a compliance flag, violet is timeliness. Darker cells hold more records. Each chart has its legend below it.* | 810 | 604 | 373 | 200 |
| Text: **Export the data** / *On Tableau Server click Download on the page, then Crosstab, pick the list, then Excel or CSV. In Tableau Desktop click the list, then Worksheet > Export > Crosstab to Excel. The file holds what your filters and clicks show. It can contain member data: save it only where that is allowed.* | 1203 | 604 | 373 | 200 |

Drag the **0 Start here** tab to the far left and save the workbook while it is the open tab: Tableau opens a workbook on the tab it was saved on.

You move between dashboards with the tabs at the top (in Desktop, and on Tableau Server when you publish with **Show Sheets as Tabs** ticked). If you want buttons as well, drag **Navigation** from *Objects* into the header, **Edit Button...**, *Navigate to* the dashboard; the ready workbook has none.

## Part 6: The actions (links between sheets)

The ready workbook has no actions yet: add them by hand. Open each dashboard, **Dashboard > Actions...**, **Add Action**, and create the actions listed for it. *Run on* **Select** fires on a click; **Menu** puts a link in the tooltip menu (right-click or hover a mark).

- **Change Parameter**: *Source sheets* the sheet, *Target parameter*, *Source field*, *Aggregation* **None**, *Clearing the selection will* **Set value to**, with the box left empty, so *ODAG1 record* goes back to its top 100 when you clear the click.
- **Go to Sheet**: *Source sheets* the sheet, *Target sheet* the dashboard.
- **Filter**: *Source sheets* the sheet, *Target sheets* (pick the dashboard first, then the sheet), *Clearing the selection will* **Show all values** unless the table says otherwise, *Filter* as listed. For **Selected fields**, add the source field and the target field as a pair.
- An action whose source field is not on Rows uses the copy on **Detail** that its sheet step added.

In the ready workbook the fields have short names: Part 10 lists them next to the original names used here (for example `GRE_RESULT_RULE_ID` is **Result rule ID**).

| # | Dashboard | Type | Source sheet | Run on | Target | Field | Name |
|---|---|---|---|---|---|---|---|
| 1 | 1 Overview | Go to Sheet | Universe KPIs | Select | 2 Universe data |  | Open universe data |
| 2 | 1 Overview | Go to Sheet | Risk KPIs | Select | 3 Universe risks and errors |  | Open risks and errors |
| 3 | 1 Overview | Go to Sheet | Sample KPIs | Select | 4 Weekly sample |  | Open the weekly sample |
| 4 | 1 Overview | Go to Sheet | Universe trends | Select | 5 Sample metrics and CPT trends |  | Open sample metrics (universe trends) |
| 5 | 1 Overview | Go to Sheet | Risk trends | Select | 3 Universe risks and errors |  | Open risks and errors (trends) |
| 6 | 1 Overview | Go to Sheet | Sample trends | Select | 4 Weekly sample |  | Open the weekly sample (trends) |
| 7 | 2 Universe data | Filter | Determination by request type | Select | Every universe row | All fields | Filter rows by cell |
| 8 | 3 Universe risks and errors | Change Parameter | Risk and error list | Select | Selected record | GRE_EXCEPTION_RECORD_KEY | Show ODAG1 record (risk) |
| 9 | 3 Universe risks and errors | Filter | GRE results by rule | Select | Risk and error list | Selected fields: GRE_RESULT_RULE_ID = GRE_EXCEPTION_RULE_ID | Filter risks by rule |
| 10 | 3 Universe risks and errors | Filter | Results by type | Select | Risk and error list | All fields | Filter risks by type |
| 11 | 3 Universe risks and errors | Filter | Exceptions by service type | Select | Risk and error list | All fields | Filter risks by service type |
| 12 | 3 Universe risks and errors | Filter | GRE rules | Select | GRE results by rule | Selected fields: GRE_RULE_ID = GRE_RESULT_RULE_ID | Filter results by rule |
| 13 | 4 Weekly sample | Change Parameter | Case list | Select | Selected record | Record key (Sample) | Show ODAG1 record (case) |
| 14 | 4 Weekly sample | Change Parameter | Exceptions on sampled cases | Select | Selected record | Record key (Sample) | Show ODAG1 record (case exception) |
| 15 | 4 Weekly sample | Change Parameter | Engine checks | Select | Selected record | Record key (Issues) | Show ODAG1 record (engine check) |
| 16 | 4 Weekly sample | Filter | Sample mix | Select | Case list, Exceptions on sampled cases | All fields | Filter cases by area |
| 17 | 4 Weekly sample | Filter | Targets and caps | Select | Case list | Selected fields: SAMPLING_RUN_FIGURE_NM = SAMPLE_SMPL_STRATUM_PATH | Filter cases by bucket |
| 18 | 5 Sample metrics and CPT trends | Filter | Universe by area | Select | Universe funnel, Top CPT codes, CPT trends | All fields | Filter by area |
| 19 | 5 Sample metrics and CPT trends | Filter | Top CPT codes | Select | CPT trends | Selected fields: UNIVERSE_SAMPLE_CPT_FIRST = UNIVERSE_SAMPLE_CPT_FIRST | Filter CPT trends |
| 20 | 6 Operations and configuration | Go to Sheet | Run log | Menu | 4 Weekly sample |  | Open the weekly sample for this run |
| 21 | 6 Operations and configuration | Filter | Refinement | Select | Sampling rules | Selected fields: SAMPLING_REFINEMENT_RULE_ID = SAMPLING_RULE_ID | Show this rule |
| 22 | 6 Operations and configuration | Filter | Sampling rules | Menu | Targets and caps (on 4 Weekly sample) | Selected fields: SAMPLING_RULE_ID = SAMPLING_RUN_FIGURE_RULE_ID | Show run figures for this rule |
| 23 | 1 Overview | Filter | Universe KPIs, Risk KPIs, Sample KPIs, Universe trends, Risk trends, Sample trends | Menu | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Show these records |
| 24 | 2 Universe data | Filter | Universe KPIs, Authorization KPIs, Determination by request type, Days to decision, Universe pulls | Menu | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Show these records |
| 25 | 3 Universe risks and errors | Filter | Risk KPIs, Results by type, GRE results by rule, Risk and error list, Risk trends, Severity trends by run type, Exceptions by service type, Top failing rules by period | Menu | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Show these records |
| 26 | 4 Weekly sample | Filter | Sample KPIs, Sample mix, Case list, Exceptions on sampled cases, Engine checks, Sample vs universe | Menu | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Show these records |
| 27 | 5 Sample metrics and CPT trends | Filter | Universe funnel, Universe by area, Top CPT codes | Menu | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Show these records |
| 28 | 5 Sample metrics and CPT trends | Filter | CPT trends | Select | Authorization records (on 7 Records behind a number) | All fields; clearing: **Exclude all values** | Open the records of this CPT count |
| 29 | 3 Universe risks and errors | Change Parameter | ODAG1 record | Select | Selected record | UNIVERSE_ODAG1_RECORD_KEY | Show only this record (risks) |
| 30 | 4 Weekly sample | Change Parameter | ODAG1 record | Select | Selected record | UNIVERSE_ODAG1_RECORD_KEY | Show only this record (sample) |

How you use them:

- **Overview to detail.** On **1 Overview**, click a KPI row or a trend: Tableau opens its dashboard.
- **Exception to actual data.** On **3 Universe risks and errors**, click a row in *Risk and error list*: *ODAG1 record* below shows every column of that record, for every pull. On **4 Weekly sample**, click a case in *Case list* or a row in *Exceptions on sampled cases* or *Engine checks*: the same *ODAG1 record* sheet on that dashboard shows it.
    - Before any click, *ODAG1 record* lists the 100 records of the newest batch (daily first) with the most exceptions, and its title says so. It does not follow the run type picked on the dashboard. Click a record, there or in a list, and the title changes to that record; click it again to go back to the 100.
- **Universe data.** On **2 Universe data**, set the run type, report start and report end; click a cell of *Determination by request type* to list just those rows. *Universe pulls* lists every batch of the run type: to open an older one, pick its report start on the card.
- **One batch at a time.** Pick the run type, report start and report end of a section: every sheet of that section follows, on every dashboard.
- **Any number to its records.** On dashboards 1 to 5, click a number, bar or trend point and choose **Show these records** in its tooltip (or right-click it): **7 Records behind a number** opens with the ODAG1 records behind it, with every column. On *CPT trends* a plain click opens them.
    - The records follow the run type, report period and groups of the mark: a cell of *Determination by request type* opens that request type and determination, a rule opens the records that failed it, a bar of *Sample mix* opens the sampled cases of that area.
    - A KPI opens every record of its batch (*Risk KPIs*: every record with an exception; *Sample KPIs*: every sampled case), not only the part a percentage measures. For the denied records, click **Denied** in *Determination by request type*.
    - Exception sheets count exceptions and the page lists records, so a record with three exceptions is three there and one here. An exception with no record key has no record to show.
    - CPT counts use the first code of each record, so a record can list other codes after it.
    - The records follow the mark, not the filters set by clicking another sheet. Each mark opens the one batch it counts.
    - Not linked, because they do not count authorization records: *Targets and caps* (click a bucket to filter *Case list*, then open the case), *Run trends*, and dashboard 6.
- **Rules.** Right-click a sampling rule (6 Operations and configuration) to see its targets and caps on 4 Weekly sample; click a GRE rule to filter its results; click a refinement finding to show its rule.

The drill-through reads the record key from each exception: `13_GRE_exceptions.sql` reads `AUTHZN_ID` and `AUTHZN_REVSN_NUM` by name from the exception's `src_key_value` (pairs like `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...`, the columns the rule lists in `src_key_cols`). An exception without either column (for example the rules on the NAS file) has no record key and shows no ODAG1 record. `SRC_DATA_KEY` is the same for every UMCM row today, so it is only a filter, never a key.

## Part 7: Publish, hide the sheets and check

Publish the data source so Tableau Server refreshes it:

1. Publish the two data sources, **ODAG1 Sampling** and **ODAG1 Retention**, the same way: **Server > Publish Data Source > ODAG1 Sampling**. Choose the project; under **Authentication** choose **Embedded password**; tick **Update workbook to use the published data source**; **Publish**.
2. On Tableau Server, open the published data source, **Extract Refreshes** tab, **New Extract Refresh**: **Full refresh**, the schedule you want (for example daily at 6 AM and 2 PM), **Create**.

Why this does not run out of spool:

- Every query reads one table, with no window functions, no cross join and no join between two big tables. The joins that used to run in Teradata (Universe to SampleSelection, Universe to the issue list) are now relationships, and Tableau does them inside the extract.
- **Logical tables** makes Tableau pull each table with its own query, so no query joins the tables.
- 10 years of ODAG1 is about 110 million rows (daily, weekly and monthly pulls). If the refresh of **Universe ODAG1** alone still reports *No more spool space*, the query itself is fine but the answer is bigger than your Teradata user's spool limit: ask the DBA to raise spool for the account that refreshes the extract.

Then hide the sheets and check:

1. Right-click each dashboard tab, **Hide All Sheets** (already done in the ready workbook). Only the 8 dashboards remain as tabs; the sheets are still in the workbook (right-click a dashboard item, **Go to Sheet** to edit one).
2. Drag the dashboard tabs into the order 0 to 8 and save.
3. Open **1 Overview**: the three KPI rows and trends show data. Click a KPI row: its dashboard opens (once the Part 6 actions are added).
4. Open **2 Universe data**: the KPIs show the newest daily batch (or weekly, monthly, then ad hoc when there is no daily one). Change the **Run type**, **Report start** and **Report end** cards: every sheet changes (**Universe pulls** follows only the run type and lists all its batches). Click a cell of *Determination by request type*: the rows below filter.
5. Open **3 Universe risks and errors**, pick a run type and report dates, click a risk: the ODAG1 record changes. Click a rule in *GRE results by rule*: the list filters to it. Click an exception: its full ODAG1 record shows below.
6. Open **4 Weekly sample**: the KPIs show the latest batch of the run type picked. Click a case: its ODAG1 rows show at the bottom.
7. Open **5 Sample metrics and CPT trends**, move **Alert threshold (% change)**: the aberration colours change. Click a CPT code: CPT trends filters. Click a count in CPT trends: **7 Records behind a number** opens with that many records.
8. Open **6 Operations and configuration**, pick a run type: the run log and the batches show its latest batch.
9. If a sheet shows a red error, open it (**Go to Sheet**) and check its pills against its step in Part 4. If the GRE sheets are empty, check that HSABC_V has rows whose rule_group starts with UMCM1, and that the Run type card lists the run type you picked. If the universe tab is empty, check that RequestControl has rows for project UMCM, table ODAG1, for that run type.
10. **File > Save**, close Tableau, and open the file again to make sure it opens cleanly.
11. Before putting the workbook in git, save it over `ODAG1_Sampling_Dashboard.twb` and take the server name out (PowerShell):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace "server='[^']*'", "server='TERADATA_SERVER'" -replace 'server="[^"]*"', 'server="TERADATA_SERVER"' | Set-Content $f -Encoding utf8
    ```

## Part 8: What each requirement uses

From *Clinical Audit Sample Optimization* (Phase 1, HealthSpring UM).

| Requirement | Where | Sheets |
|---|---|---|
| 1.01 to 1.03 Universe pull, frequency, fields | 2 Universe data | Universe KPIs, Authorization KPIs, Determination by request type, Days to decision, Universe pulls (run type, report period, batch, file, version), Every universe row (every field) |
| 2.01 Review the daily, weekly, monthly universe | 3 Universe risks and errors | Risk KPIs (with the exception rate), Risk and error list, Run type, Report start and Report end cards |
| 2.02 Cases in error or at risk, by rule | 3 Universe risks and errors | Risk and error list, GRE results by rule, GRE rules, Top failing rules by period, Exceptions by service type |
| 2.03 One-year look back | 3 Universe risks and errors | Risk trends (monthly, by result type) |
| 2.04 Dashboard summary and detail: rule, result type, category, risk scoring, priority | 3 Universe risks and errors | Risk KPIs, Results by type, Risk and error list (Record risk, sorted by risk), ODAG1 record |
| 2.05 Notify teams | not a dashboard item | done by the Airflow jobs; the dashboard shows the same output |
| 2.06 Runs every day, many users | 3 Universe risks and errors | GRE run log, GRE errors |
| 3.01, 3.02, 6.01, 6.02 Store inputs and outputs 10 years | 6 Operations and configuration, 2 Universe data | Retention (rows kept per run type and batch, grouped by year), Universe data (10-year window) |
| 4.01 Weekly sample criteria and mix | 4 Weekly sample, 5 Sample metrics and CPT trends | Sample mix, Sample vs universe, Targets and caps, Universe funnel, Universe by area, Top CPT codes, CPT trends |
| 4.02 Validate against history | 6 Operations and configuration, 5 Sample metrics and CPT trends | Revalidation, trends |
| 4.03 Sample output by Friday 3pm CT: prioritized cases, functional area, clinical auditor, universe risks | 4 Weekly sample, 6 Operations and configuration | Case list (the engine's priority order, with risk level and number of exceptions), Exceptions on sampled cases, Sample KPIs, Engine checks, ODAG1 record, Run log (Delivery on time or late) |
| 4.04 Runs every Friday | 6 Operations and configuration | Run log, Batches |
| 5 Queue in the audit tool | not a dashboard item | stretch requirement, outside Tableau |
| 7.01 Shared dashboards | all | dashboards 1 to 7, with 1 Overview showing everything together |
| 7.02 Aberrations over x% vs prior period of the same run type | 1 Overview, 5 Sample metrics and CPT trends, 3 Universe risks and errors | Run trends, Universe trends, Risk trends, Severity trends by run type (Alert threshold slider) |
| 7.03, 7.04 Trends and frequency of high-risk errors | 5 Sample metrics and CPT trends, 3 Universe risks and errors, 1 Overview | Severity trends by run type, Top failing rules by period, Risk trends, CPT trends, Sample trends |
| 8.01 to 8.03 Revalidation, human checkpoints, refinement | 6 Operations and configuration | Revalidation, Run log (finalized by, overrides), Refinement |
| 9 Scalable | 6 Operations and configuration, 3 Universe risks and errors | Sampling rules, GRE rules (configuration, not code) |
| 10.01, 10.02 Configurable frequency and case mix | 6 Operations and configuration, 4 Weekly sample | Run log (run type), Sampling rules, Targets and caps |

Scope: the dashboards pull the sample for business validation, show the data exceptions the rules found, compare the metrics and their trends, and show the record details. Correcting errors, notifications and marking results for the CMS submission are outside them. 1.03 *contract status for servicing provider* is read from `SVC_PROV_TY` (PAR or NONPAR, shown as in or out of network); confirm with the business that this is the field it means.

## Part 9: Export the data

Every list and chart can be exported, with the filters, parameters and clicks that are on the screen.

**Add the Download button** (once per dashboard, 1 to 8; the ready workbook does not have it yet):

1. Open the dashboard. From **Objects** (left pane) drag **Download** onto the header. If it lands in the layout, select it and tick **Floating**.
2. **Layout** tab: x **1400**, y **10**, w **176**, h **36**.
3. Click the arrow on the button, **Edit Button...**: **Export to** **Crosstab**, **Button Style** **Text**, title **Export data**, white text on `#257de0`, OK. If the dialog lets you pick sheets, tick every list of that dashboard.
4. Copying the button to another dashboard: select it, **Ctrl+C**, open the other dashboard, **Ctrl+V**, then type the same position.

Crosstab download works only after you publish the workbook to Tableau Server or Tableau Cloud. Until then use the Desktop steps below. While you edit the dashboard in Desktop, a button needs **Alt+click**.

**Use it.**

- **On Tableau Server or Cloud:** set the filters, click what you want to narrow down to, click **Export data** (or **Download > Crosstab** in the toolbar), pick the sheet, then **Excel** or **CSV**.
- **In Tableau Desktop:** click the list on the dashboard, then **Worksheet > Export > Crosstab to Excel**.

| To export | Dashboard | Sheet |
|---|---|---|
| Every authorization record of a report | 2 Universe data | Every universe row |
| Only some of them (for example denied, expedited) | 2 Universe data | click a cell of Determination by request type, then Every universe row |
| Records with exceptions | 3 Universe risks and errors | Risk and error list |
| The records behind any number | 7 Records behind a number | Authorization records |
| The sampled cases | 4 Weekly sample | Case list |
| Exceptions on the sampled cases | 4 Weekly sample | Exceptions on sampled cases |

*ODAG1 record* holds the top 100 records or the one you clicked, so it is not the sheet for a full export.

**Permissions.** On the published workbook, the people who export need **Download Summary Data**; **Download Full Data** also lets them take the underlying rows. Grant them to the group that uses the dashboard. An export holds member names and IDs: save it only in a location approved for PHI. Very large exports can be slow or fail; export one report period at a time.

## Part 10: The look: colors and short field names

Do this last, when every sheet works. The ready workbook already has it.

**Why the names are last.** A renamed field keeps working in every sheet, but a formula typed afterwards must use the new name. The rest of this guide uses the original names; the table at the end pairs them.

1. **Page.** On each dashboard: **Dashboard** menu, **Format**, **Dashboard Shading** `#f3f5fa`. Select the header text object, **Layout** tab: **Background** `#17233f`.
2. **Cards.** Select each sheet and filter, **Layout** tab: **Background** white, **Border** thin line `#e3e8f2`, **Inner padding** 12 for sheets and 4 for filters, **Outer padding** 0. Keep the 20-pixel gaps between items.
3. **KPI rows.** Open the sheet, **Format > Font**, **Pane**: size **18**, bold, in the dark color of its subject from the table below.
4. **Lists.** **Format > Shading**, **Row Banding** `#f6f8fc`. **Format > Font**, **Field Labels**: bold, `#6b7690`.
5. **Colors.** Click **Color > Edit Colors...** and set the colors below. For the heat tables choose **Custom Sequential** and the last color of the subject.
6. **Field names.** In the Data pane, right-click a field, **Rename**, and type the short name.

| Subject | Main color | KPI numbers | Heat tables (light to dark) |
|---|---|---|---|
| Universe | `#257de0` | `#1b5fb4` | `#eaf2fd` `#8fbdf2` `#257de0` |
| Exceptions | `#f47230` | `#b8450f` | `#fef0e8` `#fbb48d` `#e0561a` |
| Sample | `#00b894` | `#047a63` | `#e2f7f2` `#7ddcc7` `#00997b` |
| Operations | `#6a4ce2` | `#5237c4` |  |

| Field | Value and color |
|---|---|
| Severity | COMPLIANCE FLAG `#f2a600`, COMPLIANCE FLAG, TIMELINESS `#257de0`, TIMELINESS, COMPLIANCE FLAG `#257de0`, DATA VALIDATION ERROR `#ec4647`, TIMELINESS `#6a4ce2` |
| Determination | Approved `#257de0`, Denied `#f47230`, Dismissed `#6a4ce2`, Missing `#9aa5bb`, Other `#f2a600` |
| Rule result status | PASS `#257de0`, PASSED `#257de0`, SUCCESS `#257de0`, WARN `#f2a600`, WARNING `#f2a600`, FAIL `#ec4647`, FAILED `#ec4647`, ERROR `#6a4ce2`, ERRORED `#6a4ce2` |
| Record risk | High `#c92a2a`, Medium `#a35f00`, Low `#6b7690` |
| Aberration fields | Over threshold `#ec4647`, Within threshold `#b9c6dc` |
| Sample status | Selected `#00b894`, Not selected `#b9c6dc`, Excluded `#9aa5bb`, Replaced `#f47230`, Skipped `#f2a600`, Prior selection `#6a4ce2` |
| Exclusion check | - `#257de0`, Agrees `#00b894`, Differs `#ec4647` |

| Original name | Short name |
|---|---|
| SAMPLE_SELECTION_SAMPLE_STATUS | Sample status |
| UNIVERSE_SAMPLE_BTCH_ID | Universe batch ID |
| UNIVERSE_SAMPLE_AUTHZN_ID | Universe authorization ID |
| UNIVERSE_SAMPLE_SRC_DATA_KEY | Universe source data key |
| UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM | Universe authorization revision number |
| UNIVERSE_SAMPLE_CASE_KEY | Universe case key |
| UNIVERSE_SAMPLE_FUNCTIONAL_AREA | Universe functional area |
| UNIVERSE_SAMPLE_DETERMINATION | Universe determination |
| UNIVERSE_SAMPLE_PROCESSING | Universe processing |
| UNIVERSE_SAMPLE_TIMEFRAME_EXT_IND | Universe timeframe extension flag |
| UNIVERSE_SAMPLE_CPT_FIRST | CPT code |
| UNIVERSE_SAMPLE_DECISION_DAYS | Universe decision days |
| UNIVERSE_SAMPLE_CASE_CNT | Universe case count |
| UNIVERSE_SAMPLE_RUN_TY | Universe run type |
| UNIVERSE_SAMPLE_RPT_START_DT | Universe report start date |
| UNIVERSE_SAMPLE_RPT_END_DT | Universe report end date |
| UNIVERSE_SAMPLE_RPT_PERIOD | Universe report period |
| UNIVERSE_ODAG1_BTCH_ID | Batch ID |
| UNIVERSE_ODAG1_AUTHZN_ID | Authorization ID |
| UNIVERSE_ODAG1_SRC_DATA_KEY | Source data key |
| UNIVERSE_ODAG1_MBR_FRST_NM | Member first name |
| UNIVERSE_ODAG1_MBR_LAST_NM | Member last name |
| UNIVERSE_ODAG1_MBR_ID | Member ID |
| UNIVERSE_ODAG1_CNTRCT_NUM | Contract number |
| UNIVERSE_ODAG1_PBP_NUM | PBP number |
| UNIVERSE_ODAG1_FDR_NM | FDR name |
| UNIVERSE_ODAG1_AUTHZN_REQ_DT | Authorization request date |
| UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM | Authorization request date time |
| UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT | AOR notification received date |
| UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM | AOR notification received date time |
| UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT | Determination notification date |
| UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM | Determination notification date time |
| UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT | Member oral notification date |
| UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM | Member oral notification date time |
| UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT | Member written notification date |
| UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM | Member written notification date time |
| UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT | Provider written notification date |
| UNIVERSE_ODAG1_EFFUATION_DT | Effectuation date |
| UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY | Determination type |
| UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND | Standard or expedited |
| UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND | Expedited processed as standard |
| UNIVERSE_ODAG1_TIMEFRAME_EXT_IND | Timeframe extension flag |
| UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND | Part B drug request |
| UNIVERSE_ODAG1_REQSTR_TY_CD | Requester type |
| UNIVERSE_ODAG1_ISS_DESC | Issue description |
| UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND | Denied for medical necessity |
| UNIVERSE_ODAG1_SVC_CTGRY_CD | Service category code |
| UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC | Authorization status reason description |
| UNIVERSE_ODAG1_AUTHZN_STAT_RSN | Authorization status reason |
| UNIVERSE_ODAG1_REQ_PROV_TY | Request provider type |
| UNIVERSE_ODAG1_SVC_PROV_TY | Service provider type |
| UNIVERSE_ODAG1_CPT_PROC_CD | CPT codes |
| UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD | Discharge ICD diagnosis code |
| UNIVERSE_ODAG1_AUTHZN_REVW_TY | Authorization review type |
| UNIVERSE_ODAG1_AUTHZN_REVSN_NUM | Authorization revision number |
| UNIVERSE_ODAG1_UNVRS_VRSN_CD | Universe version code |
| UNIVERSE_ODAG1_FILE_NM | File name |
| UNIVERSE_ODAG1_ETL_LOAD_DT_TM | ETL load date time |
| UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM | ETL last update date time |
| UNIVERSE_ODAG1_SRC_DATA_KEY_TXT | Source data key (text) |
| UNIVERSE_ODAG1_RUN_TY | Run type |
| UNIVERSE_ODAG1_REQUEST_DT | Request date |
| UNIVERSE_ODAG1_DETERMINATION_DT | Determination date |
| UNIVERSE_ODAG1_RPT_START_DT | Report start date |
| UNIVERSE_ODAG1_RPT_END_DT | Report end date |
| UNIVERSE_ODAG1_RPT_VERSION | Version |
| UNIVERSE_ODAG1_REQ_DT | ODAG1 request date |
| SAMPLE_SRC_DATA_KEY | Sample source data key |
| SAMPLE_SMPL_RUN_KEY | Sampling run |
| SAMPLE_SMPL_ORDER_NBR | Order |
| SAMPLE_SMPL_STRATUM_PATH | Sample stratum path |
| SAMPLE_CASE_KEY | Case |
| SAMPLE_FUNCTIONAL_AREA | Sample functional area |
| SAMPLE_AREA_GROUP | Area group |
| SAMPLE_DETERMINATION | Sample determination |
| SAMPLE_PROCESSING | Sample processing |
| SAMPLE_NETWORK | Sample network |
| SAMPLE_OON_IND | Out-of-network flag |
| SAMPLE_CPT_LIST | CPT list |
| SAMPLE_NEEDS_CLINICAL_AUDITOR | Needs clinical auditor |
| SAMPLE_AUDITOR_TYPE | Auditor |
| SAMPLE_TARGET_CNT | Sample target count |
| SAMPLE_EXCEPTION_CNT | Sample exception count |
| SAMPLE_COMPLIANCE_CNT | Compliance flag count |
| SAMPLE_SERIOUS_CNT | Validation or timeliness count |
| SAMPLE_DECISION_CNT | Decision rule count |
| SAMPLE_CASE_CNT | Sample case count |
| SAMPLE_CASE_SELECTION_STAT | Selection status |
| SAMPLE_RSN_TXT | Why selected |
| SAMPLE_DESIGN_WEIGHT | Design weight |
| SAMPLE_SELECTION_RUN_KEY | Selection run key |
| SAMPLE_SELECTION_CASE_KEY | Selection case key |
| SAMPLE_SELECTION_SMPL_RUN_ID | Selection sample run ID |
| SAMPLE_SELECTION_EXCLUSION_RSN_TXT | Reason excluded |
| SAMPLE_SELECTION_SELECTED_IND | Selected flag |
| SAMPLE_SELECTION_EXCLUSION_CHECK | Exclusion check |
| SAMPLING_RUN_SMPL_RUN_ID | Run sample run ID |
| SAMPLING_RUN_TY | Sampling run type |
| SAMPLING_RUN_KEY | Run key |
| SAMPLING_RUN_AS_OF_DT_KEY | As of date |
| SAMPLING_RUN_STAT | Run status |
| SAMPLING_RUN_CURR_IND | Current flag |
| SAMPLING_RUN_IN_SCOPE_CNT | In scope count |
| SAMPLING_RUN_SELECTED_CNT | Run selected count |
| SAMPLING_RUN_SHORTFALL_CNT | Shortfall count |
| SAMPLING_RUN_TARGET_CNT | Run target count |
| SAMPLING_RUN_ERROR_TXT | Run error |
| SAMPLING_RUN_OVERRIDE_RSN_TXT | Override reason |
| SAMPLING_RUN_RERUN_RSN_TXT | Rerun reason |
| SAMPLING_RUN_FINALIZED_BY | Finalized by |
| SAMPLING_RUN_TRIGGERED_BY | Run triggered by |
| SAMPLING_RUN_START_DTTS | Run started |
| SAMPLING_RUN_END_DTTS | End time |
| SAMPLING_RUN_DURATION_MIN | Duration minutes |
| SAMPLING_RUN_WEEKDAY | Weekday |
| SAMPLING_RUN_KIND | Run kind |
| SAMPLING_RUN_CONFIG_CHANGED_IND | Config changed flag |
| REQUEST_BATCH_RUN_TY | Batch run type |
| REQUEST_BATCH_BTCH_ID | Request batch ID |
| REQUEST_BATCH_SOURCE_CNT | Source count |
| REQUEST_BATCH_CLOSED_SOURCE_CNT | Closed source count |
| REQUEST_BATCH_STATUS | Batch status |
| REQUEST_BATCH_SMPL_RUN_ID | Batch sample run ID |
| REQUEST_BATCH_RUN_STAT | Batch run status |
| REQUEST_BATCH_SELECTED_CNT | Batch selected count |
| REQUEST_BATCH_SAMPLED_STATUS | Sampled status |
| GRE_RULE_ID | Rule ID |
| GRE_RULE_NM | Rule name |
| GRE_RULE_ACT_IND | Active |
| GRE_RULE_GROUP | Group |
| GRE_RULE_SEQ_NO | Rule sequence number |
| GRE_RULE_SYNTAX | Syntax |
| GRE_RULE_ELEMENT_NAME | Element name |
| GRE_RULE_THRESHOLD_PCT | Threshold % |
| GRE_RULE_SEVERITY | Rule severity |
| GRE_RULE_DGR_NBR | Rule DGR number |
| GRE_RULE_BUSINESS_RULE | Rule business rule |
| GRE_RULE_DESCRIPTION | Rule description |
| GRE_EXCEPTION_RUN_KEY | Exception run key |
| GRE_EXCEPTION_RULE_ID | Exception rule ID |
| GRE_EXCEPTION_RULE_NM | Exception rule name |
| GRE_EXCEPTION_ELEMENT_NAME | Element |
| GRE_EXCEPTION_SRC_KEY_VALUE | Source key |
| GRE_EXCEPTION_DGR_NBR | Exception DGR number |
| GRE_EXCEPTION_SEVERITY | Exception severity |
| GRE_EXCEPTION_BUSINESS_RULE | Exception business rule |
| GRE_EXCEPTION_LOAD_DT | Load date |
| GRE_EXCEPTION_LOAD_DTTS | Load time |
| GRE_EXCEPTION_CNT | Exception count |
| GRE_RESULT_RUN_ID | Run ID |
| GRE_RESULT_RULE_ID | Result rule ID |
| GRE_RESULT_RUN_KEY | Result run key |
| GRE_RESULT_TOTAL_RECORDS | Total records |
| GRE_RESULT_FAILED_RECORDS | Failed records |
| GRE_RESULT_FAILURE_PCT | Failure % |
| GRE_RESULT_THRESHOLD_PCT_USED | Threshold % used |
| GRE_RESULT_STATUS | Result status |
| GRE_RESULT_ERROR_MESSAGE | Error message |
| GRE_RESULT_RULE_NM | Result rule name |
| GRE_RESULT_DGR_NBR | Result DGR number |
| GRE_RESULT_SEVERITY | Result severity |
| GRE_RESULT_BUSINESS_RULE | Result business rule |
| GRE_RESULT_RPT_RUN_TY | Result run type |
| GRE_RESULT_RPT_END_DT | Result report end date |
| GRE_RESULT_RPT_PERIOD | Result report period |
| GRE_RESULT_RUN_TY_LABEL | Result run type label |
| GRE_RESULT_RUN_STARTED_DTTS | Run started time |
| GRE_RUN_ID | GRE run ID |
| GRE_RUN_RULE_GROUP | Rule group |
| GRE_RUN_KEY | GRE run key |
| GRE_RUN_RPT_RUN_TY | GRE run run type |
| GRE_RUN_RUN_TY_LABEL | GRE run run type label |
| GRE_RUN_RPT_START_DT | GRE run report start |
| GRE_RUN_RPT_END_DT | GRE run report end |
| GRE_RUN_PARAMS | GRE run settings |
| GRE_RUN_STARTED_DTTS | GRE run started |
| GRE_RUN_STATUS | GRE run status |
| GRE_RUN_TOTAL_RULES | Total rules |
| GRE_RUN_RULES_SUCCEEDED | Rules succeeded |
| GRE_RUN_RULES_ERRORED | Rules errored |
| GRE_RUN_TRIGGERED_BY | GRE run triggered by |
| GRE_RULE_ERROR_RULE_ID | Error rule ID |
| GRE_RULE_ERROR_RUN_KEY | Error run key |
| GRE_RULE_ERROR_RPT_RUN_TY | Error run type |
| GRE_RULE_ERROR_RUN_TY_LABEL | Error run type label |
| GRE_RULE_ERROR_RPT_START_DT | Error report start |
| GRE_RULE_ERROR_RPT_END_DT | Error report end |
| GRE_RULE_ERROR_TYPE | Error type |
| GRE_RULE_ERROR_MESSAGE | Error text |
| GRE_RULE_ERROR_OCCURRED_DTTS | Error time |
| GRE_RULE_ERROR_CNT | Error count |
| SAMPLING_REVALIDATION_SMPL_RUN_ID | Revalidation sample run ID |
| SAMPLING_REVALIDATION_RUN_KEY | Revalidation run key |
| SAMPLING_REVALIDATION_RUN_TY | Revalidation run type |
| SAMPLING_REVALIDATION_DTTS | Revalidated at |
| SAMPLING_REVALIDATION_STAT | Revalidation status |
| SAMPLING_REVALIDATION_ORIG_SELECTED_CNT | Original selected count |
| SAMPLING_REVALIDATION_REPLAY_SELECTED_CNT | Replay selected count |
| SAMPLING_REVALIDATION_SAME_CNT | Same count |
| SAMPLING_REVALIDATION_ONLY_ORIG_CNT | Only original count |
| SAMPLING_REVALIDATION_ONLY_REPLAY_CNT | Only replay count |
| SAMPLING_REVALIDATION_MISSING_CNT | Missing count |
| SAMPLING_REVALIDATION_DIFF_TXT | Differences |
| SAMPLING_REVALIDATION_ERROR_TXT | Revalidation error |
| SAMPLING_REVALIDATION_SIGNOFF_BY | Signed off by |
| SAMPLING_REVALIDATION_SIGNED_OFF | Signed off |
| SAMPLING_REVALIDATION_DAYS_TO_SIGNOFF | Days to signoff |
| SAMPLING_RUN_FIGURE_SMPL_RUN_ID | Figure sample run ID |
| SAMPLING_RUN_FIGURE_RUN_KEY | Figure run key |
| SAMPLING_RUN_FIGURE_NM | Bucket or cap |
| SAMPLING_RUN_FIGURE_RULE_ID | Figure rule ID |
| SAMPLING_RUN_FIGURE_CANDIDATE_CNT | Candidate count |
| SAMPLING_RUN_FIGURE_TARGET_CNT | Figure target count |
| SAMPLING_RUN_FIGURE_SELECTED_CNT | Figure selected count |
| SAMPLING_RUN_FIGURE_LIMIT_CNT | Limit count |
| SAMPLING_RUN_FIGURE_OVER_CNT | Over count |
| SAMPLING_RUN_FIGURE_REPLACED_CNT | Replaced count |
| SAMPLING_RUN_FIGURE_CASE_CNT | Figure case count |
| SAMPLING_RUN_FIGURE_TXT | Figure |
| SAMPLING_RUN_FIGURE_RUN_CURR_IND | Run current flag |
| SAMPLING_RUN_FIGURE_SAMPLING_FRACTION | Sampling fraction |
| SAMPLING_RUN_FIGURE_KIND | Figure kind |
| SAMPLING_RULE_ID | Sampling rule ID |
| SAMPLING_RULE_CLASS_CD | Class code |
| SAMPLING_RULE_SEQ_NBR | Sampling rule sequence number |
| SAMPLING_RULE_NM | Sampling rule name |
| SAMPLING_RULE_TY | Sampling rule type |
| SAMPLING_RULE_LEVEL_NBR | Level number |
| SAMPLING_RULE_PARENT_PATH_TXT | Parent path |
| SAMPLING_RULE_QUOTA_CD | Quota code |
| SAMPLING_RULE_QUOTA_VAL | Quota value |
| SAMPLING_RULE_MAX_VAL | Maximum value |
| SAMPLING_RULE_DESC | Sampling rule description |
| SAMPLING_RULE_SQL_TXT | SQL |
| SAMPLING_RULE_IN_EFFECT | In effect |
| SAMPLING_REFINEMENT_FINDING_TY | Finding type |
| SAMPLING_REFINEMENT_FINDING_NM | Finding name |
| SAMPLING_REFINEMENT_RULE_ID | Refinement rule ID |
| SAMPLING_REFINEMENT_CASE_CNT | Refinement case count |
| SAMPLING_REFINEMENT_FINDING_TXT | Finding |
| SAMPLING_REFINEMENT_THRESHOLD_TXT | Threshold |
| SAMPLING_REFINEMENT_REVIEW_TXT | Review text |
| SAMPLING_REFINEMENT_ROW_KIND | Row kind |
| SAMPLING_REFINEMENT_REVIEW_STATUS | Review status |
| UNIVERSE_SAMPLE_ISSUE_BTCH_ID | Check batch ID |
| UNIVERSE_SAMPLE_ISSUE_AUTHZN_ID | Check authorization ID |
| UNIVERSE_SAMPLE_ISSUE_SRC_DATA_KEY | Check source data key |
| UNIVERSE_SAMPLE_ISSUE_CASE_KEY | Check case key |
| UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA | Check functional area |
| UNIVERSE_SAMPLE_ISSUE_DETERMINATION | Check determination |
| UNIVERSE_SAMPLE_ISSUE_TXT | Check |
| UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT | Check result |
| UNIVERSE_SAMPLE_ISSUE_COLUMN_NM | Column checked |
| UNIVERSE_SAMPLE_ISSUE_VALUE_TXT | Value found |
| UNIVERSE_SAMPLE_ISSUE_CNT | Check count |
| SAMPLING_RUN_RPT_START_DT | Run report start date |
| SAMPLING_RUN_RPT_END_DT | Run report end date |
| SAMPLING_RUN_RPT_RUN_TY | Run run type |
| SAMPLING_RUN_RPT_PERIOD | Run report period |
| SAMPLING_RUN_FIGURE_RPT_START_DT | Figure report start date |
| SAMPLING_RUN_FIGURE_RPT_END_DT | Figure report end date |
| SAMPLING_RUN_FIGURE_RPT_RUN_TY | Figure run type |
| SAMPLING_RUN_FIGURE_RPT_PERIOD | Figure report period |
| REQUEST_BATCH_RPT_START_DT | Batch report start date |
| REQUEST_BATCH_RPT_END_DT | Batch report end date |
| REQUEST_BATCH_RPT_RUN_TY | Batch report run type |
| REQUEST_BATCH_RPT_PERIOD | Batch report period |
| SAMPLE_RPT_START_DT | Sample report start |
| SAMPLE_RPT_END_DT | Sample report end |
| SAMPLE_RPT_RUN_TY | Sample run type |
| SAMPLE_RPT_PERIOD | Sample report period |
| UNIVERSE_ODAG1_RPT_PERIOD | Report period |
| UNIVERSE_ODAG1_RECORD_KEY | Record key |
| UNIVERSE_ODAG1_RUN_TY_LABEL | Run type label |
| UNIVERSE_ODAG1_DETERMINATION | Determination |
| UNIVERSE_ODAG1_PROCESSING | Processing |
| UNIVERSE_ODAG1_REQUEST_TYPE | Request type |
| UNIVERSE_ODAG1_SERVICE_AREA | Service area |
| UNIVERSE_ODAG1_NETWORK | Network |
| UNIVERSE_ODAG1_DECISION_DAYS | Decision days |
| GRE_EXCEPTION_RECORD_KEY | Exception record key |
| GRE_EXCEPTION_RPT_RUN_TY | Exception run type |
| GRE_EXCEPTION_RPT_START_DT | Exception report start |
| GRE_EXCEPTION_RPT_END_DT | Exception report end |
| GRE_EXCEPTION_RPT_PERIOD | Exception report period |
| GRE_EXCEPTION_RUN_TY_LABEL | Exception run type label |
| GRE_EXCEPTION_BATCH_RECORDS | Records checked |
| RETENTION_RUN_TY | Run type |
| RETENTION_DATA_YEAR | Data year |
| RETENTION_RPT_START_DT | Report start date |
| RETENTION_RPT_END_DT | Report end date |
| RETENTION_BTCH_ID | Batch ID |
| RETENTION_OBJECT_NM | Object name |
| RETENTION_ROW_CNT | Row count |
