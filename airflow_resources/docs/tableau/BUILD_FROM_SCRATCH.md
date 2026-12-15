# ODAG1 Sampling dashboard: build it from scratch in Tableau

The workbook `ODAG1_Sampling_Dashboard.twb` (in this folder) is already built: two data sources (**ODAG1 Sampling** with 15 tables and **ODAG1 Retention** with the Retention table), 8 parameters, 112 calculated fields, 43 worksheets, 38 click actions and **11 dashboards**, listed below. It opens on **0 Start here**.

**Quick start: use the ready workbook**

1. Pull the repository (Part 1, step 1).
2. Put the server name in before you open the file, so Tableau asks only for your user name and password. The file says `TERADATA_SERVER` instead of the real server name, and each of its two data sources (**ODAG1 Sampling**, **ODAG1 Retention**) has its own connection, so without this Tableau asks for the server twice, and every sheet of a data source you skip stays empty. In PowerShell, with your server in place of `YOUR_SERVER`, make your own copy in Documents and open that copy (run it again after each pull):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace 'server="TERADATA_SERVER"', 'server="YOUR_SERVER"' | Set-Content "$env:USERPROFILE\Documents\ODAG1_Sampling_Dashboard.twb" -Encoding utf8
    ```

   Sign in once for each data source when Tableau asks. If you cancel one, its sheets stay empty and the **Data Source** tab lists only the data sources that signed in: close the workbook without saving and open it again.
3. The workbook opens on **0 Start here**. Stay there and make the extract first: **Data > ODAG1 Sampling > Extract Data...**, **Data Storage: Logical Tables**, **Number of Rows: All rows**, **Extract**, and save the `.hyper` file in your Documents folder. Do the same for **ODAG1 Retention**. Tableau runs each of the 16 queries once. On a live connection every sheet and filter sends its own query to Teradata, and a dashboard can take 30 minutes or more. If you opened a dashboard by mistake and a **Processing request** box appears, click **Cancel** and go back to **0 Start here**. Then publish it (Part 7).
4. The click actions are already in the file (Part 6 lists them). On the **Run type** cards that open on **Weekly**, untick **Customize > Show "All" Value**. On **All records**, **All exceptions**, **All samples**, **ODAG1 record** and **Authorization records**, check **Analysis > Table Layout > Advanced**: **Maximum levels of row labels** must say **50**, or the columns after the first 16 are squeezed into one.
5. Click the **0 Start here** tab, then **File > Save**, so the workbook opens there next time. Before putting it back in git, take the server name out (Part 7, step 12).

If a sheet shows a red error after you sign in, open it (right-click the dashboard item, **Go to Sheet**) and compare its pills with its step in Part 4.

To build it yourself instead, follow every part in order. Part 4 builds the workbook in 16 steps, one table at a time, starting with the dashboard that needs the fewest tables. After each step every sheet you have built works, so a problem shows up in the step that caused it. If the ready workbook gives error 2805CF18 or opens with blank sheets, build it by hand this way. `BUILD_COMPLETE_WORKBOOK.md` builds the same workbook part by part (all tables first, then parameters, fields, sheets, dashboards) and lists every relationship with its join condition in its section 2.3.

Nothing is created in Teradata: Tableau only reads. The sampling tables, the ODAG1 table and GOVT_RGLTRY_RequestControl are read from **HSLABBOSS**; the GRE rules engine tables from **HSABC_V**.

When building by hand, follow the parts in order and type every name exactly as written, because the calculated fields refer to fields and parameters by name.

## Contents

1. Before you start
2. Connect (2.4: if the relationships stay red; 2.5: every run type)
3. The parameters
4. Build it in 16 steps, one table at a time
5. The 0 Start here dashboard
6. The actions (links between sheets)
7. Publish, hide the sheets and check
8. What each requirement uses
9. Export the data
10. The look: colors and short field names

The dashboards:

| Dashboard | What it shows |
|---|---|
| 0 Start here | How to make the extract, what each page shows and how to read it |
| 1 All records | Every ODAG1 record of one or several reports, every column |
| 2 All exceptions | Every exception of one or several reports, with its full ODAG1 record |
| 3 All samples | Every sampled case of one or several reports, with its full ODAG1 record and its exceptions |
| 4 Overview | Universe, exception and sample KPIs and trends |
| 5 Universe data | Determinations, decision times, areas, record trends and every report received |
| 6 Universe risks and errors | Exceptions by risk level, service type and rule, the records behind them, trends and the rule library |
| 7 Weekly sample | Sample by area, cases to audit, targets and caps |
| 8 Sample metrics and CPT trends | Universe to sample, sample against universe, universe checks, CPT codes, run trend |
| 9 Operations and configuration | Sampling runs, GRE runs, batches, revalidation, refinement, retention, sampling rules |
| 10 Records behind a number | The records behind a number you clicked |

## Part 1: Before you start

1. Pull the repository on the PC (PowerShell):

   ```
   git -C C:\Script\frameworks\GOV_RGLTRY\Sampling pull
   ```

2. Open `C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\custom_sql\`. Each of the 16 files holds one complete query: open it in Notepad, **Ctrl+A**, **Ctrl+C**, and paste it into Tableau.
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
| GRE rules, GRE results, GRE exceptions, GRE rule audit | the rules engine: data validation rules of rule group UMCM1 (the ODAG1 table and file), results per rule and run, one exception per record per rule, and runs |
| Universe ODAG1 | every row of the ODAG1 table with its report period, for requirement 1, the record drill-through and the universe pulls |

### 2.3 The finished data source

After step 16 the canvas looks like this (Tableau may draw it from a different corner; the lines are what matter):

```
Universe ODAG1 (all ODAG1 data) ─┬─ GRE exceptions ─┬─ GRE results ── GRE rule audit
                                 │                  └─ GRE rules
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
2. Add the 15 tables of ODAG1 Sampling as in the steps of Part 4: paste each file, rename each table, set each relationship. ODAG1 Retention is a data source of its own and is not affected.
3. Rename the new data source: right-click its name at the top of the Data pane, **Rename**, `ODAG1 Sampling (new)`.
4. Open any sheet, for example **Case list**. **Data > Replace Data Source...**: *Current* **ODAG1 Sampling**, *Replacement* **ODAG1 Sampling (new)**, **OK**. Every sheet now reads the new one; the calculated fields are copied over.
5. Right-click the old **ODAG1 Sampling** in the Data pane, **Close**. Rename the new one to `ODAG1 Sampling`.
6. Set the alias of **Null** on `SAMPLE_SELECTION_SAMPLE_STATUS` to `Not sampled` again (Part 4, step 9).
7. Make the extract (Part 4, step 1) and save.

### 2.5 Every run type

Sampling may run for any run type. No query is limited to one run type. `01_Universe.sql` and `06_Universe_risks_and_errors.sql` read the current ODAG1 rows of every batch the sampling engine ran on: the batch and run type of each row must have a run in `GOVT_RGLTRY_SamplingRun` (an `IN (SELECT ...)` on that small table, not a join, so the big ODAG1 read stays one table). `17_Selection.sql` and `09_Batches.sql` read every run type; in 09 a batch's request control rows and its run are matched on batch and run type. The relationships stay as they are: the sampling tables link to Universe by batch id. `01_Universe.sql` also reads the run type of each row and its report dates from RequestControl (a small lookup join), so the sampling sheets pick run types and dates from the sampled batches only.

**One set of cards per page.** Each page has one set of **Run type**, **Report start** and **Report end** cards at the top, and every sheet under it follows. **4 Overview** has three sets (ODAG1 data, GRE exceptions, Sampling), and **9 Operations and configuration** has one per log, because those are separate tables.

- **Run type** reads **Daily**, **Weekly**, **Monthly** or **Ad hoc**. Records and exceptions open on **Daily**, the newest daily report; their **Run type** cards use **All Values in Database**, so every run type is always listed. Sampling opens on **Weekly**. On the sampling fields the names are aliases: right-click each field ending in `RUN_TY`, **Aliases...**.
- **Report start** lists the start dates; the newest of each run type reads **(Latest Batch)**. **(All)** shows that newest report. Pick another date to open an older one.
- **Report end** lists the end dates. When one period has several batches, each is listed with its batch ID.
- Spellings are cleaned in the queries: `Daily`, `DAILY` and `DLY` all count as Daily, and so on.
- Trends compare a report with the one before it of the same run type, and leave ad hoc runs out.
- **Batch** is a card of its own only on pages 1 to 3, where one or several can be ticked.

## Part 3: The parameters

### 3.1 Create the parameters

Create all 8 parameters now, before Part 4. Go to **Sheet 1**. In the Data pane click the arrow at the top, **Create Parameter...**, and create these.

| Name | Data type | Current value | Allowable values | Settings |
|---|---|---|---|---|
| Alert threshold (% change) | Float | 0.2 | Range | Minimum 0, Maximum 1, Step size 0.05 |
| Delivery deadline hour (Friday, CT) | Integer | 15 | Range | Minimum 0, Maximum 23, Step size 1 |
| Show records | String | No | List | Type these values, one per row: No, Yes |
| Color bars by | String | Determination | List | Type these values, one per row: Determination, Standard or expedited |
| Trend by | String | Report period | List | Type these values, one per row: Report period, Month, Quarter, Year |
| Reports shown | String | Newest report | List | Type these values, one per row: Newest report, Every report picked |
| Search | String | (leave empty) | All |  |
| Split trend by | String | Determination | List | Type these values, one per row: Determination, Standard or expedited, Functional area, Network |

The run type, report start and report end are not parameters: each section picks them on its own drop-down cards (2.5), filled from the data.

- **Reports shown**: *Newest report* lists one report; *Every report picked* lists every date and batch ticked on pages 1 to 3.
- **Search**: one box for the record lists. It finds an authorization ID, member ID, name, CPT code or contract.
- **Alert threshold (% change)**: a trend bar turns red when the count moves more than this from the prior report of the same run type. 0.2 is 20%.
- **Trend by** adds reports up into months, quarters or years. **Split trend by** picks the lines of *Record trends*.
- **Risk** has no parameter: Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order).
- **Show records**: Yes loads page 10. No keeps it from loading every record.
- **Late** has no parameter: a record is late when it failed a GRE timeliness rule.

## Part 4: Build it in 16 steps, one table at a time

Each step adds one table to the data source, then the calculated fields and sheets that table makes possible, then any dashboard whose sheets are now all there. Do the steps in order. At the end of each step, open each new sheet and check it shows data before you go on; if it does not, the problem is in that step.

| Step | Adds table | Then build | Dashboard finished |
|---|---|---|---|
| 1 | Universe ODAG1 | All records, Universe KPIs, Authorization KPIs, Determination by request type, Universe pulls, Authorization records | 1 All records, 10 Records behind a number |
| 2 | GRE exceptions | All exceptions, Risk KPIs, Universe trends, Risk trends, Days to decision, Universe by area, Record trends, Results by type, Exceptions by service type, Risk and error list, ODAG1 record, Severity trends by run type, Top failing rules by period | 2 All exceptions, 5 Universe data |
| 3 | GRE rules | GRE rules |  |
| 4 | GRE results | GRE results by rule | 6 Universe risks and errors |
| 5 | GRE rule audit | GRE run log |  |
| 6 | Universe sample | CPT trends |  |
| 7 | Sample | All samples, Exceptions on sampled cases, Sample KPIs, Sample mix KPIs, Sample trends, Sample mix, Case list | 3 All samples, 4 Overview |
| 8 | Universe sample issues |  |  |
| 9 | Selection | Universe funnel, Sample vs universe, Engine checks, Top CPT codes |  |
| 10 | Sampling runs | Run trends, Run log | 8 Sample metrics and CPT trends |
| 11 | Sampling run figures | Targets and caps | 7 Weekly sample |
| 12 | Request batches | Batches |  |
| 13 | Sampling revalidation | Revalidation |  |
| 14 | Sampling rules | Sampling rules |  |
| 15 | Sampling refinement | Refinement, Data check |  |
| 16 | Retention | Retention | 9 Operations and configuration |

### 4.1 Rules for every step

**Calculated fields.** A field that uses one table's columns only must stay that way; do not mix tables in one row-level formula. In the Data pane click the arrow at the top, **Create Calculated Field...**, type the name, paste the formula, **OK**.

**Sheets.**

- Drag fields from the **Data** pane; type the name in its search box to find it.
- A plain name means the field as a dimension (blue). `SUM(x)` is the default for a measure. For `AVG`, `MIN`, `MAX`, `COUNTD`, right-click the pill, **Measure**, and pick it. `ATTR(x)`: right-click, **Attribute**.
- `CNT(UNIVERSE_ODAG1_RECORD_KEY)` counts ODAG1 rows: drag `UNIVERSE_ODAG1_RECORD_KEY`, right-click the pill, **Measure > Count**.
- A filter on a calculated True/False field: tick **True** only.
- In lists, **Rows** take many fields; that is intended. If a heading or value is cut, drag the right edge of its heading on the sheet to widen it.

**Dashboards.** Each dashboard is **1600** wide and scrolls; its height is in its own section. To build one:

1. Click **New Dashboard** at the bottom and rename the tab.
2. In the **Dashboard** pane, **Size**: **Fixed size**, **1600** x the height.
3. At the bottom of the Dashboard pane click **Floating**, so every item can be placed exactly.
4. Drag each item in, then on the **Layout** tab type its **Position** (x, y) and **Size** (w, h).
5. Each sheet: on its title bar arrow choose the **Fit** named in the table. **Entire View** squeezes every row into the box, so use it only for KPIs and charts: a long list turns into a grey block or overlapping text. **Standard** is for every list: it keeps the rows and columns at their own size and scrolls down and sideways, so the numbers never turn into `###` and the list never shows blank. **Fit Width** is only for short bar lists.
    - If a heading is cut (`UNIVERS..`), drag the right edge of that heading on the sheet itself until it shows. If a KPI shows `####`, its box is too narrow: widen it.
6. **Cards.** Select the sheet named in the card's row, its arrow (**More options**), **Filters**, and the field; for a parameter, **Parameters**. On the card's arrow choose the style shown and **Only Relevant Values**, so every filter narrows the others. The one exception is the **Run type** card of records and exceptions: choose **All Values in Database**, so it always lists every run type. The same run type and report cards are shared: **Apply to Worksheets > Selected Worksheets** and tick every sheet that has the same filter (its section lists them).
7. A sheet can sit on more than one dashboard (for example the KPI rows): drag the same sheet in again.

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

#### Calculated field: Records change vs prior period

Uses Universe ODAG1. Change in records against the prior report of the same run type. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
(COUNT([UNIVERSE_ODAG1_RECORD_KEY]) - LOOKUP(COUNT([UNIVERSE_ODAG1_RECORD_KEY]), -1)) / LOOKUP(COUNT([UNIVERSE_ODAG1_RECORD_KEY]), -1)
```

#### Calculated field: Aberration (Universe)

```
IF ABS([Records change vs prior period]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Calculated field: Run type (ODAG1)

Uses Universe ODAG1. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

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

#### Calculated field: Records page is on

True when **Show records** is Yes. It keeps the records page from loading every ODAG1 record when nothing has been clicked.

```
[Show records] = 'Yes'
```

#### Calculated field: Report start (ODAG1)

Uses Universe ODAG1. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_BTCH_ID] : MAX(IF [UNIVERSE_ODAG1_RPT_END_DT] = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) }) THEN IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#) END) } = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX(IF [UNIVERSE_ODAG1_RPT_END_DT] = { FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_ODAG1_RUN_TY] : MAX([UNIVERSE_ODAG1_RPT_END_DT]) }) THEN IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#) END) } THEN IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Report end (ODAG1)

Uses Universe ODAG1. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([UNIVERSE_ODAG1_RPT_END_DT]) THEN 'No report period, batch ' + [UNIVERSE_ODAG1_BTCH_ID] ELSEIF { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_PERIOD] : COUNTD([UNIVERSE_ODAG1_BTCH_ID]) } > 1 THEN MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) + ', batch ' + [UNIVERSE_ODAG1_BTCH_ID] ELSE MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: First run type (ODAG1)

Uses Universe ODAG1. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) END) = { MIN((IF [UNIVERSE_ODAG1_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([UNIVERSE_ODAG1_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Newest report (ODAG1)

Uses Universe ODAG1. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (ODAG1)], '(Latest Batch)')
```

#### Calculated field: Reports to list (ODAG1)

True for the newest report of the first run type, and for every report picked when **Reports shown** is *Every report picked*. Used by the list pages. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF ([First run type (ODAG1)] AND [Newest report (ODAG1)]) OR [Reports shown] = 'Every report picked' THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Report to show (ODAG1)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF ([First run type (ODAG1)] AND [Newest report (ODAG1)]) THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Run type to show (ODAG1)

True for the run type picked, or the first run type that has data when **(All)** is on. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [First run type (ODAG1)] THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Scheduled run type (ODAG1)

Uses Universe ODAG1. Keeps ad hoc runs off the trends and counts a period that was run again once, with the batch loaded last.

```
([UNIVERSE_ODAG1_RUN_TY] = 'DLY' OR [UNIVERSE_ODAG1_RUN_TY] = 'WKLY' OR [UNIVERSE_ODAG1_RUN_TY] = 'MNTH' OR [UNIVERSE_ODAG1_RUN_TY] = 'MNT') AND { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_PERIOD], [UNIVERSE_ODAG1_BTCH_ID] : MAX(IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#)) } = { FIXED [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_PERIOD] : MAX(IFNULL([UNIVERSE_ODAG1_ETL_LOAD_DT_TM], #1900-01-01#)) }
```

#### Calculated field: Trend date (ODAG1)

Uses Universe ODAG1. The report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [UNIVERSE_ODAG1_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [UNIVERSE_ODAG1_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [UNIVERSE_ODAG1_RPT_START_DT])) ELSE [UNIVERSE_ODAG1_RPT_START_DT] END
```

#### Calculated field: Approved %

Uses Universe ODAG1. Share of the report that was approved. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Approved' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Dismissed %

Uses Universe ODAG1. Share of the report that was dismissed. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Dismissed' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Standard %

Uses Universe ODAG1. Share of the report that is standard. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM(IF [UNIVERSE_ODAG1_PROCESSING] = 'Standard' THEN 1 ELSE 0 END) / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Trend lines

Uses Universe ODAG1. The lines of **Record trends**, as picked in **Split trend by**.

```
CASE [Split trend by] WHEN 'Standard or expedited' THEN [UNIVERSE_ODAG1_PROCESSING] WHEN 'Functional area' THEN [UNIVERSE_ODAG1_SERVICE_AREA] WHEN 'Network' THEN [UNIVERSE_ODAG1_NETWORK] ELSE [UNIVERSE_ODAG1_DETERMINATION] END
```

#### Calculated field: Matches the search (ODAG1)

True when the authorization ID, member ID, name, CPT code, contract or request type contains what is typed in **Search**. An empty box keeps every row.

```
IFNULL([Search], '') = '' OR CONTAINS(UPPER(IFNULL(MIN([UNIVERSE_ODAG1_AUTHZN_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_FRST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_LAST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CPT_PROC_CD]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CNTRCT_NUM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_REQUEST_TYPE]), '')), UPPER(TRIM([Search])))
```

#### Calculated field: First 100 rows

Keeps the first 100 rows of **ODAG1 record**. Set **Compute Using** to **Table (down)** on the sheet.

```
INDEX() <= 100
```

#### Sheet: All records

Tables: Universe ODAG1. On **1 All records**.

1. Create a new worksheet and rename its tab **All records**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_BTCH_ID`, `UNIVERSE_ODAG1_RECORD_KEY`, `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_SRC_DATA_KEY` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY`, `UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_SVC_PROV_TY`, `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `UNIVERSE_ODAG1_DETERMINATION` onto **Filters**, **All**, OK.
1. Drag `UNIVERSE_ODAG1_PROCESSING` onto **Filters**, **All**, OK.
1. Drag `Reports to list (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (ODAG1)` onto **Filters**, tick only **True**, OK.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **All records** *(bold, 12)*, then on the same line *one row per ODAG1 record; scroll right* *(size 9, grey)*

#### Sheet: Universe KPIs

Tables: Universe ODAG1. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **ODAG1 rows**, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` **Authorizations**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Universe** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Sheet: Authorization KPIs

Tables: Universe ODAG1. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Authorization KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Approved %`, `Denied %`, `Dismissed %`, `Standard %`, `Expedited %`, `Part B %`, `Extension %`, `Out-of-network %`, `Medical necessity denial %`.
1. Right-click each header, **Edit Alias...**: `Approved %` **Approved %**, `Dismissed %` **Dismissed %**, `Standard %` **Standard %**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Authorization mix** *(bold, 12)*, then on the same line *share of this report* *(size 9, grey)*

#### Sheet: Determination by request type

Tables: Universe ODAG1. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Determination by request type**.
1. **Columns:** `UNIVERSE_ODAG1_DETERMINATION`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_PROCESSING`.
1. On the Marks card choose **Square**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Color**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Determination by request type** *(bold, 12)*, then on the same line *click a cell to list its records* *(size 9, grey)*

#### Sheet: Universe pulls

Tables: Universe ODAG1. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe pulls**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_PERIOD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_REQ_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_VERSION`, `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `MIN(UNIVERSE_ODAG1_DETERMINATION_DT)` (right-click the pill: **Measure > Minimum**), `MAX(UNIVERSE_ODAG1_DETERMINATION_DT)` (right-click the pill: **Measure > Maximum**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**), `Approved %`, `Denied %`, `Dismissed %`.
1. Right-click each header, **Edit Alias...**: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **ODAG1 rows**, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` **Authorizations**, `Approved %` **Approved %**, `Dismissed %` **Dismissed %**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_ODAG1_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Reports received** *(bold, 12)*, then on the same line *every report of the run type picked* *(size 9, grey)*

#### Sheet: Authorization records

Tables: Universe ODAG1. On **10 Records behind a number**.

1. Create a new worksheet and rename its tab **Authorization records**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RECORD_KEY`, `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_SRC_DATA_KEY` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY`, `UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_SVC_PROV_TY`, `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `Records page is on` onto **Filters**, tick only **True**, OK (untick **False** when True is not listed).
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **Authorization records** *(bold, 12)*, then on the same line *behind the number you clicked* *(size 9, grey)*

#### Dashboard: 1 All records

Size **1600 x 1152**. Header text: **All records** *(size 18, bold, white)*, then on the same line *Every ODAG1 record of the reports you pick* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **All records**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Multiple values (dropdown)) on **All records**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Multiple values (dropdown)) on **All records**, titled **Report end** | 544 | 76 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_BTCH_ID` (Multiple values (dropdown)) on **All records**, titled **Batch** | 804 | 76 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 76 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 76 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_DETERMINATION` (Multiple values (dropdown)) on **All records**, titled **Determination** | 24 | 152 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_PROCESSING` (Multiple values (dropdown)) on **All records**, titled **Standard or expedited** | 284 | 152 | 240 | 56 |
| Text object: *Opens on the newest report. To list several, tick the dates or batches and set Reports shown to Every report picked. Search finds an authorization ID, member ID, name, CPT code or contract.* | 544 | 152 | 1032 | 56 |
| Sheet **All records** (Standard) | 24 | 228 | 1552 | 900 |

#### Dashboard: 10 Records behind a number

Size **1600 x 1076**. Header text: **Records behind a number** *(size 18, bold, white)*, then on the same line *Opens when you choose Show these records on a number* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Parameter control **Show records** (Compact list) | 24 | 76 | 240 | 56 |
| Text object: *On pages 4 to 8 click a number and choose Show these records in its tooltip, then set Show records to Yes. No keeps the page from loading every record.* | 284 | 76 | 1292 | 56 |
| Sheet **Authorization records** (Standard) | 24 | 152 | 1552 | 900 |

**Check step 1:** open **All records**, **Universe KPIs**, **Authorization KPIs**, **Determination by request type**, **Universe pulls**, **Authorization records**: each shows data. Open **1 All records**, **10 Records behind a number**: every item shows data. Save (**Ctrl+S**).

### Step 2: GRE exceptions

Add `13_GRE_exceptions.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **GRE exceptions**. Relationship (Universe ODAG1 field = GRE exceptions field), 2 pairs: `UNIVERSE_ODAG1_RECORD_KEY` = `GRE_EXCEPTION_RECORD_KEY`, then **Add more fields**: `UNIVERSE_ODAG1_BTCH_ID` = `GRE_EXCEPTION_RUN_KEY` (the GRE `run_key` is the batch ID).

**GRE exceptions** is one row per ODAG1 record per GRE rule it failed. The GRE rules engine checks all ODAG1 data, not just the weekly sample, so the GRE tables hang off **Universe ODAG1**, linked by the record key: `GRE_EXCEPTION_RECORD_KEY` is the exception's `AUTHZN_ID` and `AUTHZN_REVSN_NUM`, read by name from its `src_key_value` and written the same way as `UNIVERSE_ODAG1_RECORD_KEY`: `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...`. An exception whose rule has no such columns (the rules on the NAS file) simply matches no row.

#### Calculated field: Scheduled run type (Exceptions)

Uses GRE exceptions. True for the scheduled run types (daily, weekly, monthly) of each exception's batch; ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([GRE_EXCEPTION_RPT_RUN_TY] = 'DLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'WKLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNTH' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNT') AND { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD], [GRE_EXCEPTION_RUN_KEY] : MAX(IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#)) } = { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD] : MAX(IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#)) }
```

#### Calculated field: Report start (Exceptions)

Uses GRE exceptions. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RUN_KEY] : MAX(IF [GRE_EXCEPTION_RPT_END_DT] = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) }) THEN IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#) END) } = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX(IF [GRE_EXCEPTION_RPT_END_DT] = { FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) } OR ISNULL({ FIXED [GRE_EXCEPTION_RPT_RUN_TY] : MAX([GRE_EXCEPTION_RPT_END_DT]) }) THEN IFNULL([GRE_EXCEPTION_LOAD_DTTS], #1900-01-01#) END) } THEN IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Run type (Exceptions)

Uses GRE exceptions. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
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

Records that failed a GRE timeliness rule out of all ODAG1 records of the mark. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
[Late (GRE timeliness rules)] / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Risk change vs prior period

Uses GRE exceptions.

```
(SUM([GRE_EXCEPTION_CNT]) - LOOKUP(SUM([GRE_EXCEPTION_CNT]), -1)) / LOOKUP(SUM([GRE_EXCEPTION_CNT]), -1)
```

#### Calculated field: Aberration (Exceptions)

Flags a period whose exceptions changed more than the alert threshold against the period before.

```
IF ABS([Risk change vs prior period]) > [Alert threshold (% change)] THEN 'Over threshold' ELSE 'Within threshold' END
```

#### Calculated field: Compliance flags (record)

Uses GRE exceptions.

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'COMPLIANCE') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Timeliness results (record)

Uses GRE exceptions. The record's Timeliness results in the batch.

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Data validation errors (record)

Uses GRE exceptions. The record's Data Validation Errors in the batch.

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'VALIDATION') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Decision results (record)

Uses GRE exceptions. Counts the results of the record whose rule name or element name is about the decision (requirement 2.04).

```
{ FIXED [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY] : SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETRMTN') THEN [GRE_EXCEPTION_CNT] ELSE 0 END) }
```

#### Calculated field: Risk category

Uses GRE exceptions. The category of one exception, in priority order. A rule with more than one severity takes the first that applies, so each exception has one category.

```
IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN 'Timeliness'
ELSEIF CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETRMTN') THEN 'Decision Making Error'
ELSEIF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'VALIDATION') THEN 'Data Validation Error'
ELSEIF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'COMPLIANCE') THEN 'Compliance Flag'
ELSE 'Other' END
```

#### Calculated field: Risk level

Uses GRE exceptions. The risk level of one exception: Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order). Right-click the field, **Default Properties > Sort**, **Manual**: Critical, High, Medium, Low.

```
CASE [Risk category] WHEN 'Timeliness' THEN 'Critical' WHEN 'Decision Making Error' THEN 'Critical' WHEN 'Data Validation Error' THEN 'High' WHEN 'Compliance Flag' THEN 'Medium' ELSE 'Low' END
```

#### Calculated field: Record risk

Uses GRE exceptions. The risk of a record is its worst exception: Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order).

```
IF [Timeliness results (record)] >= 1 OR [Decision results (record)] >= 1 THEN 'Critical'
ELSEIF [Data validation errors (record)] >= 1 THEN 'High'
ELSEIF [Compliance flags (record)] >= 1 THEN 'Medium'
ELSE 'Low' END
```

#### Calculated field: Risk order

Uses GRE exceptions. Sorts the list: timeliness results first, then decision making errors, data validation errors and compliance flags.

```
[Timeliness results (record)] * 1000000 + [Decision results (record)] * 10000 + [Data validation errors (record)] * 100 + [Compliance flags (record)]
```

#### Calculated field: Critical records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'Critical' THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: High records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'High' THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: Medium records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'Medium' THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: Medical necessity denial %

Uses Universe ODAG1. Medical necessity denials as a share of all the records of the report, like the other columns of Authorization mix. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
[Medical necessity denials] / COUNT([UNIVERSE_ODAG1_RECORD_KEY])
```

#### Calculated field: Approved (ODAG1)

Uses Universe ODAG1. A column of Universe by area. It shows 0 when there are none, so the column is always there. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Approved' THEN 1 ELSE 0 END)
```

#### Calculated field: Denied (ODAG1)

Uses Universe ODAG1. A column of Universe by area. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Denied' THEN 1 ELSE 0 END)
```

#### Calculated field: Dismissed (ODAG1)

Uses Universe ODAG1. A column of Universe by area: it shows 0 when the report has no dismissed records, so the Dismissed column is always there. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Dismissed' THEN 1 ELSE 0 END)
```

#### Calculated field: Missing determination (ODAG1)

Uses Universe ODAG1. A column of Universe by area: records with no determination. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Missing' THEN 1 ELSE 0 END)
```

#### Calculated field: Other determination (ODAG1)

Uses Universe ODAG1. A column of Universe by area: records whose determination is not Approved, Denied or Dismissed. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF [UNIVERSE_ODAG1_DETERMINATION] = 'Other' THEN 1 ELSE 0 END)
```

#### Calculated field: Timeliness exceptions

Uses GRE exceptions. A bar of Exceptions by risk (Critical). Every exception whose severity contains Timeliness, also when the rule has a second severity. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN [GRE_EXCEPTION_CNT] ELSE 0 END)
```

#### Calculated field: Decision making error exceptions

Uses GRE exceptions. A bar of Exceptions by risk (Critical): exceptions whose rule name or element name is about the decision. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETRMTN') THEN [GRE_EXCEPTION_CNT] ELSE 0 END)
```

#### Calculated field: Data validation error exceptions

Uses GRE exceptions. A bar of Exceptions by risk (High). A rule with severity *Compliance Flag, Data Validation Error* counts here and under Compliance flag exceptions. Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'VALIDATION') THEN [GRE_EXCEPTION_CNT] ELSE 0 END)
```

#### Calculated field: Compliance flag exceptions

Uses GRE exceptions. A bar of Exceptions by risk (Medium). Right-click the field, **Default Properties > Number Format > Number (Custom)**, 0 decimals.

```
SUM(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'COMPLIANCE') THEN [GRE_EXCEPTION_CNT] ELSE 0 END)
```

#### Calculated field: Report end (Exceptions)

Uses GRE exceptions. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([GRE_EXCEPTION_RPT_END_DT]) THEN 'No report period, batch ' + [GRE_EXCEPTION_RUN_KEY] ELSEIF { FIXED [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_PERIOD] : COUNTD([GRE_EXCEPTION_RUN_KEY]) } > 1 THEN MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) + ', batch ' + [GRE_EXCEPTION_RUN_KEY] ELSE MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Trend date (Exceptions)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [GRE_EXCEPTION_RPT_START_DT])) ELSE [GRE_EXCEPTION_RPT_START_DT] END
```

#### Calculated field: First run type (Exceptions)

Uses GRE exceptions. True for the first run type that has data among the ones picked: daily, then weekly, monthly, ad hoc. With **(All)** on the card it keeps that one run type, so nothing is added across run types and no page opens empty.

```
(IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) END) = { MIN((IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN '5' ELSE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) END)) }
```

#### Calculated field: Newest report (Exceptions)

Uses GRE exceptions. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Exceptions)], '(Latest Batch)')
```

#### Calculated field: Reports to list (Exceptions)

True for the newest report of the first run type, and for every report picked when **Reports shown** is *Every report picked*. Used by the list pages. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF ([First run type (Exceptions)] AND [Newest report (Exceptions)]) OR [Reports shown] = 'Every report picked' THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Report to show (Exceptions)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF ([First run type (Exceptions)] AND [Newest report (Exceptions)]) THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Run type to show (Exceptions)

True for the run type picked, or the first run type that has data when **(All)** is on. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [First run type (Exceptions)] THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Matches the search (Exceptions)

True when the authorization ID, member ID, name, CPT code, contract or request type contains what is typed in **Search**. An empty box keeps every row.

```
IFNULL([Search], '') = '' OR CONTAINS(UPPER(IFNULL(MIN([GRE_EXCEPTION_SRC_KEY_VALUE]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_AUTHZN_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_FRST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_LAST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CPT_PROC_CD]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CNTRCT_NUM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_REQUEST_TYPE]), '')), UPPER(TRIM([Search])))
```

#### Sheet: All exceptions

Tables: GRE exceptions, Universe ODAG1. On **2 All exceptions**.

1. Create a new worksheet and rename its tab **All exceptions**.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `GRE_EXCEPTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RUN_KEY`, `Record risk`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_ELEMENT_NAME`, `GRE_EXCEPTION_LOAD_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_SRC_DATA_KEY` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY`, `UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_SVC_PROV_TY`, `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `Record risk` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `GRE_EXCEPTION_SEVERITY` onto **Filters**, **All**, OK.
1. Drag `GRE_EXCEPTION_RULE_NM` onto **Filters**, **All**, OK.
1. Drag `Record risk` onto **Filters**, **All**, OK.
1. Drag `Reports to list (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (Exceptions)` onto **Filters**, tick only **True**, OK.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **All exceptions** *(bold, 12)*, then on the same line *one row per exception, with its ODAG1 record; scroll right* *(size 9, grey)*

#### Sheet: Risk KPIs

Tables: GRE exceptions. On **4 Overview**.

1. Create a new worksheet and rename its tab **Risk KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**), `Exception rate`, `Critical records`, `High records`, `Medium records`, `COUNTD(GRE_EXCEPTION_RULE_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**, `Critical records` **Critical records**, `High records` **High records**, `Medium records` **Medium records**, `COUNTD(GRE_EXCEPTION_RULE_ID)` **Rules with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exceptions** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Sheet: Universe trends

Tables: GRE exceptions, Universe ODAG1. On **4 Overview**.

1. Create a new worksheet and rename its tab **Universe trends**.
1. **Columns:** `Trend date (ODAG1)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `Records change vs prior period`, `Denied %`, `Dismissed %`, `Late %`.
1. On the Marks card (the **All** tab) choose **Line**.
1. Drag `UNIVERSE_ODAG1_RUN_TY` onto **Detail** (the **All** tab).
1. Drag `Scheduled run type (ODAG1)` onto **Detail** (the **All** tab).
1. On the Marks card (the tab of `Records change vs prior period`) choose **Bar**.
1. Drag `Aberration (Universe)` onto **Color** (the tab of `Records change vs prior period`).
1. Drag `UNIVERSE_ODAG1_RUN_TY` onto **Detail** (the tab of `Records change vs prior period`).
1. Drag `Scheduled run type (ODAG1)` onto **Detail** (the tab of `Records change vs prior period`).
1. Right-click `Records change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Universe)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `Scheduled run type (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **Records**, `Records change vs prior period` **Change**, `Denied %` **Denied %**, `Dismissed %` **Dismissed %**, `Late %` **Late %**, `Trend date (ODAG1)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Universe trend** *(bold, 12)*, then on the same line *records, change, denied, dismissed and late rates* *(size 9, grey)*

#### Sheet: Risk trends

Tables: GRE exceptions. On **4 Overview**.

1. Create a new worksheet and rename its tab **Risk trends**.
1. **Columns:** `Trend date (Exceptions)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `SUM(GRE_EXCEPTION_CNT)`, `Critical records`, `Risk change vs prior period`.
1. On the Marks card (the **All** tab) choose **Line**.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail** (the **All** tab).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** (the **All** tab).
1. On the Marks card (the tab of `SUM(GRE_EXCEPTION_CNT)`) choose **Bar**.
1. Drag `Risk level` onto **Color** (the tab of `SUM(GRE_EXCEPTION_CNT)`).
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail** (the tab of `SUM(GRE_EXCEPTION_CNT)`).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** (the tab of `SUM(GRE_EXCEPTION_CNT)`).
1. On the Marks card (the tab of `Risk change vs prior period`) choose **Bar**.
1. Drag `Aberration (Exceptions)` onto **Color** (the tab of `Risk change vs prior period`).
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail** (the tab of `Risk change vs prior period`).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** (the tab of `Risk change vs prior period`).
1. Right-click `Risk change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Exceptions)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `Critical records` **Critical records**, `Risk change vs prior period` **Change**, `Trend date (Exceptions)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Exception trend** *(bold, 12)*, then on the same line *red = change over the alert threshold* *(size 9, grey)*

#### Sheet: Days to decision

Tables: GRE exceptions, Universe ODAG1. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Days to decision**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_PROCESSING`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**), `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Maximum**), `Late (GRE timeliness rules)`, `Late %`.
1. Right-click each header, **Edit Alias...**: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **ODAG1 rows**, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` **Avg days**, `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` **Max days**, `Late (GRE timeliness rules)` **Late**. Short names keep the headers from being cut.
1. Drag each of the five pills of the **Measure Values** card onto **Tooltip** as well. Click **Tooltip** on the Marks card and replace the text with these lines, inserting each field with **Insert**: `<UNIVERSE_ODAG1_RUN_TY> <UNIVERSE_ODAG1_PROCESSING>`, then *ODAG1 rows*, *Average days from request to decision*, *Longest days from request to decision*, *Late (failed a GRE timeliness rule)* and *Late % (late records out of all records)*, each followed by its field. Hovering over any number then shows every header in full.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Days to decision** *(bold, 12)*, then on the same line *late = failed a GRE timeliness rule* *(size 9, grey)*

#### Sheet: Universe by area

Tables: GRE exceptions, Universe ODAG1. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe by area**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_SERVICE_AREA`.
1. On the Marks card choose **Square**.
1. Drag `Measure Values` onto **Color**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Approved (ODAG1)`, `Denied (ODAG1)`, `Dismissed (ODAG1)`, `Missing determination (ODAG1)`, `Other determination (ODAG1)`. Each column is a count of its own, so **Dismissed** shows 0 instead of disappearing when the report has none.
1. Right-click each header, **Edit Alias...**: **Approved records**, **Denied records**, **Dismissed records**, **No determination**, **Other determination**.
1. Drag `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**) onto **Tooltip**.
1. Drag `Late %` onto **Tooltip**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_ODAG1_SERVICE_AREA`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `Approved (ODAG1)`, close.
1. Double-click the title and type: **Universe by area** *(bold, 12)*, then on the same line *click a cell to list its records* *(size 9, grey)*

#### Sheet: Record trends

Tables: GRE exceptions, Universe ODAG1. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Record trends**.
1. **Columns:** `Trend date (ODAG1)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**), `Late %`.
1. On the Marks card choose **Line**.
1. Drag `Trend lines` onto **Color**.
1. Drag `UNIVERSE_ODAG1_RUN_TY` onto **Detail**.
1. Drag `Scheduled run type (ODAG1)` onto **Detail**.
1. Drag `Scheduled run type (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **Records**, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` **Days to decision**, `Late %` **Late %**, `Trend date (ODAG1)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Record trend** *(bold, 12)*, then on the same line *pick the lines with Split trend by* *(size 9, grey)*

#### Sheet: Results by type

Tables: GRE exceptions. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Results by type**.
1. **Columns:** `Measure Values`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `Measure Names`.
1. On the Marks card choose **Bar**.
1. Drag `Measure Names` onto **Color**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Timeliness exceptions`, `Decision making error exceptions`, `Data validation error exceptions`, `Compliance flag exceptions`. An exception counts under every type it has, so a rule with two severities adds to both bars, and the bars can add up to more than the exceptions.
1. Right-click each header, **Edit Alias...**: **Critical: Timeliness**, **Critical: Decision Making Error**, **High: Data Validation Error**, **Medium: Compliance Flag**.
1. Click **Color**, **Edit Colors...**: Critical: Timeliness `#c92a2a`, Critical: Decision Making Error `#8f1d1d`, High: Data Validation Error `#f47230`, Medium: Compliance Flag `#f2a600`.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the axis and type its title: **Exceptions**.
1. Double-click the title and type: **Exceptions by risk** *(bold, 12)*, then on the same line *an exception counts under each type it has* *(size 9, grey)*

#### Sheet: Exceptions by service type

Tables: GRE exceptions, Universe ODAG1. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Exceptions by service type**.
1. **Columns:** `UNIVERSE_ODAG1_DETERMINATION`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `UNIVERSE_ODAG1_SERVICE_AREA`.
1. On the Marks card choose **Square**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exceptions by service type** *(bold, 12)*, then on the same line *click a cell to filter the list* *(size 9, grey)*

#### Sheet: Risk and error list

Tables: GRE exceptions, Universe ODAG1. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Risk and error list**.
1. **Rows:** drag, in this order, `Risk order` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Record risk`, `GRE_EXCEPTION_RECORD_KEY`, `Risk category`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`, `GRE_EXCEPTION_SRC_KEY_VALUE`, `GRE_EXCEPTION_LOAD_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `Record risk` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `GRE_EXCEPTION_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `GRE_EXCEPTION_SEVERITY` onto **Filters**, **All**, OK.
1. Drag `GRE_EXCEPTION_RULE_NM` onto **Filters**, **All**, OK.
1. Drag `Record risk` onto **Filters**, **All**, OK.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `Risk order`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Exceptions, one row per failed rule** *(bold, 12)*, then on the same line *click a row for its full record* *(size 9, grey)*

#### Sheet: ODAG1 record

Tables: GRE exceptions, Universe ODAG1. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **ODAG1 record**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RECORD_KEY`, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_SRC_DATA_KEY` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY`, `UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_SVC_PROV_TY`, `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Right-click `First 100 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `First 100 rows` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_ODAG1_RECORD_KEY`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_EXCEPTION_CNT)`, close.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **Full ODAG1 records with exceptions** *(bold, 12)*, then on the same line *top 100; click a row above to see one* *(size 9, grey)*

#### Sheet: Severity trends by run type

Tables: GRE exceptions. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Severity trends by run type**.
1. **Columns:** `Trend date (Exceptions)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_RUN_TY`, `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**), `Risk change vs prior period`.
1. On the Marks card (the **All** tab) choose **Line**.
1. Drag `Risk level` onto **Color** (the **All** tab).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** (the **All** tab).
1. On the Marks card (the tab of `Risk change vs prior period`) choose **Bar**.
1. Drag `Aberration (Exceptions)` onto **Color** (the tab of `Risk change vs prior period`).
1. Drag `Risk level` onto **Detail** (the tab of `Risk change vs prior period`).
1. Drag `Scheduled run type (Exceptions)` onto **Detail** (the tab of `Risk change vs prior period`).
1. Right-click `Risk change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Exceptions)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records**, `Risk change vs prior period` **Change**, `Trend date (Exceptions)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Risk level by run type** *(bold, 12)*, then on the same line *one exception = one record failing one rule* *(size 9, grey)*

#### Sheet: Top failing rules by period

Tables: GRE exceptions. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Top failing rules by period**.
1. **Columns:** `Trend date (Exceptions)` (right-click the pill: **Exact Date**, then **Discrete**).
1. **Rows:** drag, in this order, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_SEVERITY`.
1. On the Marks card choose **Square**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Label**.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail**.
1. Drag `Scheduled run type (Exceptions)` onto **Detail**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `GRE_EXCEPTION_DGR_NBR` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM(IF [First run type (Exceptions)] THEN [GRE_EXCEPTION_CNT] ELSE 0 END)`, OK.
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK, then right-click it, **Add to Context**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `GRE_EXCEPTION_DGR_NBR`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_EXCEPTION_CNT)`, close.
1. Double-click the title and type: **Top 15 failing rules** *(bold, 12)*, then on the same line *DGR number; hover for the rule, click for the library* *(size 9, grey)*

#### Dashboard: 2 All exceptions

Size **1600 x 1206**. Header text: **All exceptions** *(size 18, bold, white)*, then on the same line *Every exception of the reports you pick, with its full ODAG1 record* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **All exceptions**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Multiple values (dropdown)) on **All exceptions**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Multiple values (dropdown)) on **All exceptions**, titled **Report end** | 544 | 76 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RUN_KEY` (Multiple values (dropdown)) on **All exceptions**, titled **Batch** | 804 | 76 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 76 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 76 | 240 | 56 |
| Filter card `GRE_EXCEPTION_SEVERITY` (Multiple values (dropdown)) on **All exceptions**, titled **Severity** | 24 | 152 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RULE_NM` (Multiple values (dropdown)) on **All exceptions**, titled **Rule** | 284 | 152 | 240 | 56 |
| Filter card `Record risk` (Multiple values (dropdown)) on **All exceptions**, titled **Record risk** | 544 | 152 | 240 | 56 |
| Text object: *Opens on the newest report. To list several, tick the dates or batches and set Reports shown to Every report picked. Search finds an authorization ID, member ID, name, CPT code or contract.* | 804 | 152 | 772 | 56 |
| Sheet **All exceptions** (Standard) | 24 | 228 | 1552 | 900 |
| Color legend **Record risk** of **All exceptions** | 24 | 1128 | 1552 | 54 |

#### Dashboard: 5 Universe data

Size **1600 x 2612**. Header text: **Universe data** *(size 18, bold, white)*, then on the same line *Authorizations received, decisions and timing* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 544 | 76 | 240 | 56 |
| Text object: *Late means the record failed a GRE timeliness rule. Click a cell of the two tables to list its records.* | 804 | 76 | 772 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 152 | 1552 | 130 |
| Sheet **Authorization KPIs** (Entire View) | 24 | 302 | 1552 | 130 |
| Sheet **Determination by request type** (Entire View) | 24 | 452 | 766 | 300 |
| Color legend **Record key** of **Determination by request type** | 24 | 752 | 766 | 54 |
| Sheet **Days to decision** (Entire View) | 810 | 452 | 766 | 354 |
| Sheet **Universe by area** (Entire View) | 24 | 826 | 1552 | 460 |
| Color legend **Measure Values** of **Universe by area** | 24 | 1286 | 1552 | 54 |
| Parameter control **Trend by** (Compact list) | 24 | 1360 | 240 | 56 |
| Parameter control **Split trend by** (Compact list) | 284 | 1360 | 240 | 56 |
| Text object: *The trend follows the run type picked at the top and covers every report of it.* | 544 | 1360 | 1032 | 56 |
| Sheet **Record trends** (Entire View) | 24 | 1436 | 1552 | 620 |
| Color legend **Trend lines** of **Record trends** | 24 | 2056 | 1552 | 72 |
| Sheet **Universe pulls** (Standard) | 24 | 2148 | 1552 | 440 |

**Check step 2:** open **All exceptions**, **Risk KPIs**, **Universe trends**, **Risk trends**, **Days to decision**, **Universe by area**, **Record trends**, **Results by type**, **Exceptions by service type**, **Risk and error list**, **ODAG1 record**, **Severity trends by run type**, **Top failing rules by period**: each shows data. Open **2 All exceptions**, **5 Universe data**: every item shows data. Save (**Ctrl+S**).

### Step 3: GRE rules

Add `11_GRE_rules.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE rules**. Relationship (GRE exceptions field = GRE rules field): `GRE_EXCEPTION_RULE_ID` = `GRE_RULE_ID`.

#### Sheet: GRE rules

Tables: GRE rules. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **GRE rules**.
1. **Rows:** drag, in this order, `GRE_RULE_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_RULE_SEVERITY`, `GRE_RULE_BUSINESS_RULE`, `GRE_RULE_DESCRIPTION`, `GRE_RULE_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `MIN(GRE_RULE_THRESHOLD_PCT)` (right-click the pill: **Measure > Minimum**) onto **Text**.
1. Drag `GRE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Sort `GRE_RULE_DGR_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Ascending**, close.
1. Double-click the title and type: **Rule library** *(bold, 12)*, then on the same line *active rules; click a rule above to see only that one* *(size 9, grey)*

**Check step 3:** open **GRE rules**: it shows data. Save (**Ctrl+S**).

### Step 4: GRE results

Add `12_GRE_results.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE results**. Relationship (GRE exceptions field = GRE results field), 2 pairs: `GRE_EXCEPTION_RULE_ID` = `GRE_RESULT_RULE_ID`, then **Add more fields**: `GRE_EXCEPTION_RUN_KEY` = `GRE_RESULT_RUN_KEY`, so a result belongs to the run (batch) that raised the exception, not to every run of the rule.

#### Sheet: GRE results by rule

Tables: GRE exceptions, GRE results. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **GRE results by rule**.
1. **Columns:** `SUM(GRE_RESULT_FAILED_RECORDS)`.
1. **Rows:** drag, in this order, `GRE_RESULT_RPT_RUN_TY`, `GRE_RESULT_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**).
1. On the Marks card choose **Bar**.
1. Drag `GRE_RESULT_STATUS` onto **Color**.
1. Drag `SUM(GRE_RESULT_FAILED_RECORDS)` onto **Label**.
1. Drag `GRE_RESULT_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Drag `GRE_RESULT_RUN_KEY` onto **Detail**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `ATTR(GRE_RESULT_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `ATTR(GRE_RESULT_SEVERITY)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `AVG(GRE_RESULT_FAILURE_PCT)` (right-click the pill: **Measure > Average**) onto **Tooltip**.
1. Drag `ATTR(GRE_RESULT_THRESHOLD_PCT_USED)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `SUM(GRE_RESULT_TOTAL_RECORDS)` onto **Tooltip**.
1. Drag `ATTR(GRE_RESULT_ERROR_MESSAGE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `GRE_RESULT_DGR_NBR`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_RESULT_FAILED_RECORDS)`, close.
1. Double-click each axis and type its title: `SUM(GRE_RESULT_FAILED_RECORDS)` **Failed records**.
1. Double-click the title and type: **Results by rule** *(bold, 12)*, then on the same line *DGR number; hover for the business rule, click to filter* *(size 9, grey)*

#### Dashboard: 6 Universe risks and errors

Size **1600 x 4494**. Header text: **Universe risks and errors** *(size 18, bold, white)*, then on the same line *What failed, where and why* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Results by type**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Results by type**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Results by type**, titled **Report end** | 544 | 76 | 240 | 56 |
| Text object: *Risk in priority order: Timeliness and Decision Making Errors are Critical, Data Validation Errors High, Compliance Flags Medium.* | 804 | 76 | 772 | 56 |
| Sheet **Results by type** (Entire View) | 24 | 152 | 766 | 420 |
| Color legend **Measure Names** of **Results by type** | 24 | 572 | 766 | 72 |
| Sheet **Exceptions by service type** (Entire View) | 810 | 152 | 766 | 420 |
| Color legend **Exception count** of **Exceptions by service type** | 810 | 572 | 766 | 72 |
| Sheet **GRE results by rule** (Standard) | 24 | 664 | 1552 | 520 |
| Color legend **Result status** of **GRE results by rule** | 24 | 1184 | 1552 | 54 |
| Filter card `GRE_EXCEPTION_SEVERITY` (Multiple values (dropdown)) on **Risk and error list**, titled **Severity** | 24 | 1258 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RULE_NM` (Multiple values (dropdown)) on **Risk and error list**, titled **Rule** | 284 | 1258 | 240 | 56 |
| Filter card `Record risk` (Multiple values (dropdown)) on **Risk and error list**, titled **Record risk** | 544 | 1258 | 240 | 56 |
| Parameter control **Search** (Type in) | 804 | 1258 | 240 | 56 |
| Text object: *These filter the list below. Search finds an ID, name, CPT code or contract.* | 1064 | 1258 | 512 | 56 |
| Sheet **Risk and error list** (Standard) | 24 | 1334 | 1552 | 480 |
| Color legend **Record risk** of **Risk and error list** | 24 | 1814 | 1552 | 54 |
| Sheet **ODAG1 record** (Standard) | 24 | 1888 | 1552 | 440 |
| Parameter control **Trend by** (Compact list) | 24 | 2348 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 284 | 2348 | 240 | 56 |
| Text object: *Severity by run type always shows daily, weekly and monthly.* | 544 | 2348 | 1032 | 56 |
| Sheet **Severity trends by run type** (Entire View) | 24 | 2424 | 1552 | 760 |
| Color legend **Risk level** of **Severity trends by run type** | 24 | 3184 | 1000 | 72 |
| Color legend **Aberration (Exceptions)** of **Severity trends by run type** | 1024 | 3184 | 552 | 72 |
| Sheet **Top failing rules by period** (Standard) | 24 | 3276 | 1552 | 520 |
| Color legend **Exception count** of **Top failing rules by period** | 24 | 3796 | 1552 | 54 |
| Sheet **GRE rules** (Standard) | 24 | 3870 | 1552 | 600 |

**Check step 4:** open **GRE results by rule**: it shows data. Open **6 Universe risks and errors**: every item shows data. Save (**Ctrl+S**).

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

#### Calculated field: Run type to show (GRE runs)

True for the run type picked, or the first run type that has data when **(All)** is on. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [First run type (GRE runs)] THEN 1 ELSE 0 END) = 1
```

#### Sheet: GRE run log

Tables: GRE rule audit. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **GRE run log**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `GRE_RUN_RPT_RUN_TY`, `GRE_RUN_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_RULE_GROUP`, `GRE_RUN_STATUS`, `GRE_RUN_STARTED_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_RUN_TRIGGERED_BY`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_RUN_KEY` onto **Detail**.
1. Drag `ATTR(GRE_RUN_PARAMS)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_RUN_TOTAL_RULES)`, `SUM(GRE_RUN_RULES_SUCCEEDED)`, `SUM(GRE_RUN_RULES_ERRORED)`.
1. Right-click each header, **Edit Alias...**: `SUM(GRE_RUN_TOTAL_RULES)` **Rules**, `SUM(GRE_RUN_RULES_SUCCEEDED)` **Succeeded**, `SUM(GRE_RUN_RULES_ERRORED)` **Errored**.
1. Drag `Run type (GRE runs)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (GRE runs)` onto **Filters**, tick only **True**, OK.
1. Sort `GRE_RUN_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **GRE runs** *(bold, 12)*, then on the same line *one row per run of the GRE rules* *(size 9, grey)*

**Check step 5:** open **GRE run log**: it shows data. Save (**Ctrl+S**).

### Step 6: Universe sample

Add `01_Universe.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **Universe sample**. Relationship (Universe ODAG1 field = Universe sample field): `UNIVERSE_ODAG1_BTCH_ID` = `UNIVERSE_SAMPLE_BTCH_ID` and `UNIVERSE_ODAG1_AUTHZN_ID` = `UNIVERSE_SAMPLE_AUTHZN_ID` and `UNIVERSE_ODAG1_SRC_DATA_KEY` = `UNIVERSE_SAMPLE_SRC_DATA_KEY` and `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` = `UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Universe sample** is the current ODAG1 rows of every batch the sampling engine ran on, of any run type: the engine's input. From here on every table is about sampling and hangs off Universe.

#### Calculated field: Denial rate

```
SUM(IF [UNIVERSE_SAMPLE_DETERMINATION] = 'Denied' THEN 1 ELSE 0 END) / SUM([UNIVERSE_SAMPLE_CASE_CNT])
```

#### Calculated field: Scheduled run type (Universe sample)

Uses Universe sample. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([UNIVERSE_SAMPLE_RUN_TY] = 'DLY' OR [UNIVERSE_SAMPLE_RUN_TY] = 'WKLY' OR [UNIVERSE_SAMPLE_RUN_TY] = 'MNTH' OR [UNIVERSE_SAMPLE_RUN_TY] = 'MNT') AND [UNIVERSE_SAMPLE_BTCH_ID] = { FIXED [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_PERIOD] : MAX([UNIVERSE_SAMPLE_BTCH_ID]) }
```

#### Calculated field: Report start (Universe sample)

Uses Universe sample. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [UNIVERSE_SAMPLE_BTCH_ID] = { FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX(IF [UNIVERSE_SAMPLE_RPT_END_DT] = { FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX([UNIVERSE_SAMPLE_RPT_END_DT]) } OR ISNULL({ FIXED [UNIVERSE_SAMPLE_RUN_TY] : MAX([UNIVERSE_SAMPLE_RPT_END_DT]) }) THEN [UNIVERSE_SAMPLE_BTCH_ID] END) } THEN IFNULL(MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Report end (Universe sample)

Uses Universe sample. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([UNIVERSE_SAMPLE_RPT_END_DT]) THEN 'No report period, batch ' + [UNIVERSE_SAMPLE_BTCH_ID] ELSEIF { FIXED [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_PERIOD] : COUNTD([UNIVERSE_SAMPLE_BTCH_ID]) } > 1 THEN MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_SAMPLE_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 9, 4) + ', batch ' + [UNIVERSE_SAMPLE_BTCH_ID] ELSE MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_SAMPLE_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_SAMPLE_RPT_PERIOD], LEN([UNIVERSE_SAMPLE_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Universe share

Uses Universe sample. Share of all the cases of the batch. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
SUM([UNIVERSE_SAMPLE_CASE_CNT]) / TOTAL(SUM([UNIVERSE_SAMPLE_CASE_CNT]))
```

#### Calculated field: Trend date (Universe sample)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [UNIVERSE_SAMPLE_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [UNIVERSE_SAMPLE_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [UNIVERSE_SAMPLE_RPT_START_DT])) ELSE [UNIVERSE_SAMPLE_RPT_START_DT] END
```

#### Calculated field: Newest report (Universe sample)

Uses Universe sample. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Universe sample)], '(Latest Batch)')
```

#### Calculated field: Report to show (Universe sample)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [Newest report (Universe sample)] THEN 1 ELSE 0 END) = 1
```

#### Sheet: CPT trends

Tables: Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **CPT trends**.
1. **Columns:** `Trend date (Universe sample)` (right-click the pill: **Exact Date**, then **Discrete**).
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_CPT_FIRST`.
1. On the Marks card choose **Square**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Color**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail**.
1. Drag `Scheduled run type (Universe sample)` onto **Detail**.
1. Drag `Denial rate` onto **Tooltip**.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM([UNIVERSE_SAMPLE_CASE_CNT])`, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Double-click the title and type: **CPT code trend** *(bold, 12)*, then on the same line *click a count to open its records* *(size 9, grey)*

**Check step 6:** open **CPT trends**: it shows data. Save (**Ctrl+S**).

### Step 7: Sample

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

#### Calculated field: Scheduled run type (Sample)

Uses Sample. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([SAMPLE_RPT_RUN_TY] = 'DLY' OR [SAMPLE_RPT_RUN_TY] = 'WKLY' OR [SAMPLE_RPT_RUN_TY] = 'MNTH' OR [SAMPLE_RPT_RUN_TY] = 'MNT') AND [SAMPLE_SMPL_RUN_KEY] = { FIXED [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_PERIOD] : MAX([SAMPLE_SMPL_RUN_KEY]) }
```

#### Calculated field: Report start (Sample)

Uses Sample. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [SAMPLE_SMPL_RUN_KEY] = { FIXED [SAMPLE_RPT_RUN_TY] : MAX(IF [SAMPLE_RPT_END_DT] = { FIXED [SAMPLE_RPT_RUN_TY] : MAX([SAMPLE_RPT_END_DT]) } OR ISNULL({ FIXED [SAMPLE_RPT_RUN_TY] : MAX([SAMPLE_RPT_END_DT]) }) THEN [SAMPLE_SMPL_RUN_KEY] END) } THEN IFNULL(MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Bar color

Uses Sample. What the bars of **Sample mix** are colored by: the determination, or standard against expedited, as picked in **Color bars by**.

```
IF [Color bars by] = 'Standard or expedited' THEN [SAMPLE_PROCESSING] ELSE [SAMPLE_DETERMINATION] END
```

#### Calculated field: Cases with exceptions

Uses Sample only. Sampled cases with at least one exception in their batch.

```
SUM(IF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 1 ELSE 0 END)
```

#### Calculated field: Case risk

Uses Sample only. The risk level of a sampled case, by the same priority as Record risk (Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order)), from the exception counts that `04_Sample.sql` brings with each case. A case whose exceptions fit none of these is Low.

```
IF [SAMPLE_TIMELINESS_CNT] >= 1 OR [SAMPLE_DECISION_CNT] >= 1 THEN 'Critical' ELSEIF [SAMPLE_VALIDATION_CNT] >= 1 THEN 'High' ELSEIF [SAMPLE_COMPLIANCE_CNT] >= 1 THEN 'Medium' ELSEIF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 'Low' ELSE 'No exceptions' END
```

#### Calculated field: Exceptions on the case

Uses Sample only. How many GRE exceptions the sampled case has in its batch; 0 when it has none.

```
SUM([SAMPLE_EXCEPTION_CNT])
```

#### Calculated field: Record key (Sample)

Uses Sample.

```
'AUTHZN_ID=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([SAMPLE_CASE_KEY], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|AUTHZN_REVSN_NUM=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([SAMPLE_CASE_KEY], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

#### Calculated field: Report end (Sample)

Uses Sample. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([SAMPLE_RPT_END_DT]) THEN 'No report period, batch ' + [SAMPLE_SMPL_RUN_KEY] ELSEIF { FIXED [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_PERIOD] : COUNTD([SAMPLE_SMPL_RUN_KEY]) } > 1 THEN MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLE_RPT_PERIOD], 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 9, 4) + ', batch ' + [SAMPLE_SMPL_RUN_KEY] ELSE MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLE_RPT_PERIOD], 2) + '/' + MID([SAMPLE_RPT_PERIOD], LEN([SAMPLE_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Trend date (Sample)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [SAMPLE_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [SAMPLE_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [SAMPLE_RPT_START_DT])) ELSE [SAMPLE_RPT_START_DT] END
```

#### Calculated field: Newest report (Sample)

Uses Sample. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Sample)], '(Latest Batch)')
```

#### Calculated field: Reports to list (Sample)

True for the newest report of the first run type, and for every report picked when **Reports shown** is *Every report picked*. Used by the list pages. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [Newest report (Sample)] OR [Reports shown] = 'Every report picked' THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Report to show (Sample)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [Newest report (Sample)] THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Approved cases

Uses Sample. Sampled cases that were approved.

```
SUM(IF [SAMPLE_DETERMINATION] = 'Approved' THEN 1 ELSE 0 END)
```

#### Calculated field: Denied cases

Uses Sample. Sampled cases that were denied.

```
SUM(IF [SAMPLE_DETERMINATION] = 'Denied' THEN 1 ELSE 0 END)
```

#### Calculated field: Dismissed cases

Uses Sample. Sampled cases that were dismissed.

```
SUM(IF [SAMPLE_DETERMINATION] = 'Dismissed' THEN 1 ELSE 0 END)
```

#### Calculated field: Standard cases

Uses Sample. Standard sampled cases.

```
SUM(IF [SAMPLE_PROCESSING] = 'Standard' THEN 1 ELSE 0 END)
```

#### Calculated field: Part B cases

Uses Sample. Sampled cases of the Part B area.

```
SUM(IF [SAMPLE_FUNCTIONAL_AREA] = 'Part B' THEN 1 ELSE 0 END)
```

#### Calculated field: Matches the search (Sample)

True when the authorization ID, member ID, name, CPT code, contract or request type contains what is typed in **Search**. An empty box keeps every row.

```
IFNULL([Search], '') = '' OR CONTAINS(UPPER(IFNULL(MIN([SAMPLE_CASE_KEY]), '') + ' ' + IFNULL(MIN([SAMPLE_CPT_LIST]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_AUTHZN_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_FRST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_LAST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CPT_PROC_CD]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CNTRCT_NUM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_REQUEST_TYPE]), '')), UPPER(TRIM([Search])))
```

#### Sheet: All samples

Tables: Sample, Universe ODAG1. On **3 All samples**.

1. Create a new worksheet and rename its tab **All samples**.
1. **Rows:** drag, in this order, `SAMPLE_RPT_RUN_TY`, `SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_SMPL_RUN_KEY`, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLE_CASE_KEY`, `Case risk`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `SAMPLE_PROCESSING`, `SAMPLE_NETWORK`, `SAMPLE_AUDITOR_TYPE`, `SAMPLE_CPT_LIST`, `SAMPLE_CASE_SELECTION_STAT`, `SAMPLE_RSN_TXT`, `SAMPLE_SMPL_STRATUM_PATH`, `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `Case risk` onto **Color**.
1. Drag `Exceptions on the case` onto **Text**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `SAMPLE_FUNCTIONAL_AREA` onto **Filters**, **All**, OK.
1. Drag `SAMPLE_AUDITOR_TYPE` onto **Filters**, **All**, OK.
1. Drag `SAMPLE_CASE_SELECTION_STAT` onto **Filters**, **All**, OK.
1. Drag `Reports to list (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (Sample)` onto **Filters**, tick only **True**, OK.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **All samples** *(bold, 12)*, then on the same line *one row per sampled case; the number is its exceptions* *(size 9, grey)*

#### Sheet: Exceptions on sampled cases

Tables: GRE exceptions, Sample, Universe ODAG1. On **3 All samples**.

1. Create a new worksheet and rename its tab **Exceptions on sampled cases**.
1. **Rows:** drag, in this order, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `Record risk`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `Record key (Sample)` onto **Detail**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Reports to list (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `SAMPLE_SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Ascending**, close.
1. Double-click the title and type: **Exceptions on sampled cases** *(bold, 12)*, then on the same line *one row per exception; blank = none found* *(size 9, grey)*

#### Sheet: Sample KPIs

Tables: Sample. On **4 Overview**.

1. Create a new worksheet and rename its tab **Sample KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLE_CASE_CNT)`, `MAX(SAMPLE_TARGET_CNT)` (right-click the pill: **Measure > Maximum**), `Selected vs target`, `Clinical auditor cases`, `SUM(SAMPLE_OON_IND)`, `Out-of-network denials`.
1. Right-click each header, **Edit Alias...**: `SUM(SAMPLE_CASE_CNT)` **Selected**, `MAX(SAMPLE_TARGET_CNT)` **Target**, `Selected vs target` **Over or short of target**, `Clinical auditor cases` **Need clinical auditor**, `SUM(SAMPLE_OON_IND)` **Out of network**, `Out-of-network denials` **OON denials**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Sample** *(bold, 12)*, then on the same line *for this report period* *(size 9, grey)*

#### Sheet: Sample mix KPIs

Tables: Sample. On **4 Overview**.

1. Create a new worksheet and rename its tab **Sample mix KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Approved cases`, `Denied cases`, `Dismissed cases`, `Standard cases`, `Expedited cases`, `Part B cases`, `Cases with exceptions`.
1. Right-click each header, **Edit Alias...**: `Approved cases` **Approved**, `Denied cases` **Denied**, `Dismissed cases` **Dismissed**, `Standard cases` **Standard**, `Expedited cases` **Expedited**, `Part B cases` **Part B**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Sample mix** *(bold, 12)*, then on the same line *number of sampled cases* *(size 9, grey)*

#### Sheet: Sample trends

Tables: Sample. On **4 Overview**.

1. Create a new worksheet and rename its tab **Sample trends**.
1. **Columns:** `Trend date (Sample)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `SUM(SAMPLE_CASE_CNT)`, `CNT(SAMPLE_CASE_KEY)`, `Out-of-network denials`, `Clinical auditor cases`.
1. On the Marks card (the **All** tab) choose **Line**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail** (the **All** tab).
1. Drag `Scheduled run type (Sample)` onto **Detail** (the **All** tab).
1. On the Marks card (the tab of `SUM(SAMPLE_CASE_CNT)`) choose **Bar**.
1. Drag `SAMPLE_AREA_GROUP` onto **Color** (the tab of `SUM(SAMPLE_CASE_CNT)`).
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail** (the tab of `SUM(SAMPLE_CASE_CNT)`).
1. Drag `Scheduled run type (Sample)` onto **Detail** (the tab of `SUM(SAMPLE_CASE_CNT)`).
1. On the Marks card (the tab of `CNT(SAMPLE_CASE_KEY)`) choose **Bar**.
1. Drag `SAMPLE_DETERMINATION` onto **Color** (the tab of `CNT(SAMPLE_CASE_KEY)`).
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail** (the tab of `CNT(SAMPLE_CASE_KEY)`).
1. Drag `Scheduled run type (Sample)` onto **Detail** (the tab of `CNT(SAMPLE_CASE_KEY)`).
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(SAMPLE_CASE_CNT)` **Cases by area**, `CNT(SAMPLE_CASE_KEY)` **By decision**, `Out-of-network denials` **OON denials**, `Clinical auditor cases` **Clinical auditor**, `Trend date (Sample)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Sample trend** *(bold, 12)*, then on the same line *cases by area and determination* *(size 9, grey)*

#### Sheet: Sample mix

Tables: Sample. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample mix**.
1. **Columns:** `SUM(SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `SAMPLE_RPT_RUN_TY`, `SAMPLE_AREA_GROUP`, `SAMPLE_FUNCTIONAL_AREA`.
1. On the Marks card choose **Bar**.
1. Drag `Bar color` onto **Color**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Label**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `Expedited cases` onto **Tooltip**.
1. Drag `Out-of-network denials` onto **Tooltip**.
1. Drag `Clinical auditor cases` onto **Tooltip**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `SAMPLE_FUNCTIONAL_AREA`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(SAMPLE_CASE_CNT)`, close.
1. Double-click each axis and type its title: `SUM(SAMPLE_CASE_CNT)` **Cases**.
1. Double-click the title and type: **Sample by area** *(bold, 12)*, then on the same line *click a bar to filter the cases* *(size 9, grey)*

#### Sheet: Case list

Tables: Sample, Universe ODAG1. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Case list**.
1. **Rows:** drag, in this order, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Case risk`, `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `SAMPLE_PROCESSING`, `SAMPLE_NETWORK`, `SAMPLE_AUDITOR_TYPE`, `SAMPLE_CPT_LIST`, `SAMPLE_SMPL_STRATUM_PATH`, `SAMPLE_RSN_TXT`.
1. On the Marks card choose **Text**.
1. Drag `Exceptions on the case` onto **Text**.
1. Drag `Record key (Sample)` onto **Detail**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Tooltip**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `SAMPLE_FUNCTIONAL_AREA` onto **Filters**, **All**, OK.
1. Drag `SAMPLE_DETERMINATION` onto **Filters**, **All**, OK.
1. Drag `SAMPLE_AUDITOR_TYPE` onto **Filters**, **All**, OK.
1. Drag `Matches the search (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `SAMPLE_SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Ascending**, close.
1. Double-click the title and type: **Cases to audit** *(bold, 12)*, then on the same line *priority order; click a case to open it on All samples* *(size 9, grey)*

#### Dashboard: 3 All samples

Size **1600 x 1546**. Header text: **All samples** *(size 18, bold, white)*, then on the same line *Every sampled case of the reports you pick, with its full ODAG1 record* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **All samples**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Sample)` (Multiple values (dropdown)) on **All samples**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Sample)` (Multiple values (dropdown)) on **All samples**, titled **Report end** | 544 | 76 | 240 | 56 |
| Filter card `SAMPLE_SMPL_RUN_KEY` (Multiple values (dropdown)) on **All samples**, titled **Batch** | 804 | 76 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 76 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 76 | 240 | 56 |
| Filter card `SAMPLE_FUNCTIONAL_AREA` (Multiple values (dropdown)) on **All samples**, titled **Functional area** | 24 | 152 | 240 | 56 |
| Filter card `SAMPLE_AUDITOR_TYPE` (Multiple values (dropdown)) on **All samples**, titled **Auditor** | 284 | 152 | 240 | 56 |
| Filter card `SAMPLE_CASE_SELECTION_STAT` (Multiple values (dropdown)) on **All samples**, titled **Selection status** | 544 | 152 | 240 | 56 |
| Text object: *Opens on the newest report. To list several, tick the dates or batches and set Reports shown to Every report picked. Search finds an authorization ID, member ID, name, CPT code or contract.* | 804 | 152 | 772 | 56 |
| Sheet **All samples** (Standard) | 24 | 228 | 1552 | 800 |
| Color legend **Case risk** of **All samples** | 24 | 1028 | 1552 | 54 |
| Sheet **Exceptions on sampled cases** (Standard) | 24 | 1102 | 1552 | 420 |

#### Dashboard: 4 Overview

Size **1600 x 1980**. Header text: **Overview** *(size 18, bold, white)*, then on the same line *Universe, exceptions and sample at a glance* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *ODAG1 data* | 24 | 76 | 200 | 56 |
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 244 | 76 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 504 | 76 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 764 | 76 | 240 | 56 |
| Text object: *Click a number and choose Show these records to list them.* | 1024 | 76 | 552 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 152 | 1552 | 130 |
| Sheet **Authorization KPIs** (Entire View) | 24 | 302 | 1552 | 130 |
| Text object: *GRE exceptions* | 24 | 452 | 200 | 56 |
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Run type** | 244 | 452 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report start** | 504 | 452 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report end** | 764 | 452 | 240 | 56 |
| Sheet **Risk KPIs** (Entire View) | 24 | 528 | 1552 | 130 |
| Text object: *Sampling* | 24 | 678 | 200 | 56 |
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample KPIs**, titled **Run type** | 244 | 678 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report start** | 504 | 678 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report end** | 764 | 678 | 240 | 56 |
| Sheet **Sample KPIs** (Entire View) | 24 | 754 | 1552 | 130 |
| Sheet **Sample mix KPIs** (Entire View) | 24 | 904 | 1552 | 130 |
| Text object: *Trends* | 24 | 1054 | 200 | 56 |
| Parameter control **Trend by** (Compact list) | 244 | 1054 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 504 | 1054 | 240 | 56 |
| Text object: *Each trend uses the run type picked above it. Change bars turn red when the count moves more than the alert threshold from the prior report.* | 764 | 1054 | 812 | 56 |
| Sheet **Universe trends** (Entire View) | 24 | 1130 | 504 | 700 |
| Sheet **Risk trends** (Entire View) | 548 | 1130 | 504 | 700 |
| Sheet **Sample trends** (Entire View) | 1072 | 1130 | 504 | 700 |
| Color legend **Aberration (Universe)** of **Universe trends** | 24 | 1830 | 504 | 126 |
| Color legend **Risk level** of **Risk trends** | 548 | 1830 | 302 | 126 |
| Color legend **Aberration (Exceptions)** of **Risk trends** | 850 | 1830 | 202 | 126 |
| Color legend **Area group** of **Sample trends** | 1072 | 1830 | 252 | 126 |
| Color legend **Sample determination** of **Sample trends** | 1324 | 1830 | 252 | 126 |

**Check step 7:** open **All samples**, **Exceptions on sampled cases**, **Sample KPIs**, **Sample mix KPIs**, **Sample trends**, **Sample mix**, **Case list**: each shows data. Open **3 All samples**, **4 Overview**: every item shows data. Save (**Ctrl+S**).

### Step 8: Universe sample issues

Add `06_Universe_risks_and_errors.sql` as in 2.2: drop it next to **Universe sample** and rename it **Universe sample issues**. Relationship (Universe sample field = Universe sample issues field): `UNIVERSE_SAMPLE_BTCH_ID` = `UNIVERSE_SAMPLE_ISSUE_BTCH_ID` and `UNIVERSE_SAMPLE_CASE_KEY` = `UNIVERSE_SAMPLE_ISSUE_CASE_KEY`. In **Edit Relationship** click **Add more fields** until both pairs are there: without the batch pair a case that is in several batches is counted once for each.

#### Calculated field: Record key (Issues)

Uses Universe sample issues.

```
'AUTHZN_ID=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([UNIVERSE_SAMPLE_ISSUE_CASE_KEY], 'AUTHZN_ID=([^|]*)')), '[.]0*$', '') + '|AUTHZN_REVSN_NUM=' + REGEXP_REPLACE(TRIM(REGEXP_EXTRACT([UNIVERSE_SAMPLE_ISSUE_CASE_KEY], 'AUTHZN_REVSN_NUM=([^|]*)')), '[.]0*$', '')
```

**Check step 8:** the new relationship line is not red. Save (**Ctrl+S**).

### Step 9: Selection

Add `17_Selection.sql` as in 2.2: drop it next to **Universe sample** and rename it **Selection**. Relationship (Universe sample field = Selection field): `UNIVERSE_SAMPLE_BTCH_ID` = `SAMPLE_SELECTION_RUN_KEY` and `UNIVERSE_SAMPLE_CASE_KEY` = `SAMPLE_SELECTION_CASE_KEY`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Selection** is the sampling engine's result for each case: status, reason, bucket and run. Tableau links it to Universe by batch and case key, so Teradata never has to join the two big tables. In **Edit Relationship** click **Add more fields** to add the second pair. A universe case the engine did not look at has no Selection row; its `SAMPLE_SELECTION_SAMPLE_STATUS` shows as **Null**. To show it as *Not sampled*, right-click `SAMPLE_SELECTION_SAMPLE_STATUS` in the Data pane, **Aliases...**, set the alias of **Null** to `Not sampled`, OK. If Null is not listed there, right-click **Null** in any sheet's color legend instead, **Edit Alias...**, and type `Not sampled`.

#### Calculated field: Sample share

```
SUM([SAMPLE_SELECTION_SELECTED_IND]) / TOTAL(SUM([SAMPLE_SELECTION_SELECTED_IND]))
```

#### Calculated field: Sample share minus universe share

Above zero: the sample holds more of this group than the universe does. Below zero: less. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
[Sample share] - [Universe share]
```

#### Sheet: Universe funnel

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Universe funnel**.
1. **Columns:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `SAMPLE_SELECTION_SAMPLE_STATUS`, `SAMPLE_SELECTION_EXCLUSION_RSN_TXT`, `SAMPLE_SELECTION_EXCLUSION_CHECK`.
1. On the Marks card choose **Bar**.
1. Drag `SAMPLE_SELECTION_EXCLUSION_CHECK` onto **Color**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label**.
1. Drag `Universe share` onto **Label**.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail**.
1. Right-click `Universe share`, **Compute Using > Table (down)**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(UNIVERSE_SAMPLE_CASE_CNT)` **Cases**.
1. Double-click the title and type: **Universe to sample** *(bold, 12)*, then on the same line *cases and share of the universe* *(size 9, grey)*

#### Sheet: Sample vs universe

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Sample vs universe**.
1. **Columns:** `Universe share`, `Sample share`, `Sample share minus universe share`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_FUNCTIONAL_AREA`, `UNIVERSE_SAMPLE_DETERMINATION`.
1. On the Marks card (the **All** tab) choose **Bar**.
1. Drag `UNIVERSE_SAMPLE_DETERMINATION` onto **Color** (the **All** tab).
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** (the **All** tab).
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** (the **All** tab).
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Tooltip** (the **All** tab).
1. Drag `SUM(SAMPLE_SELECTION_SELECTED_IND)` onto **Tooltip** (the **All** tab).
1. On the Marks card (the tab of `Universe share`) choose **Bar**.
1. Drag `UNIVERSE_SAMPLE_DETERMINATION` onto **Color** (the tab of `Universe share`).
1. Drag `Universe share` onto **Label** (the tab of `Universe share`).
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** (the tab of `Universe share`).
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** (the tab of `Universe share`).
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Tooltip** (the tab of `Universe share`).
1. Drag `SUM(SAMPLE_SELECTION_SELECTED_IND)` onto **Tooltip** (the tab of `Universe share`).
1. On the Marks card (the tab of `Sample share`) choose **Bar**.
1. Drag `UNIVERSE_SAMPLE_DETERMINATION` onto **Color** (the tab of `Sample share`).
1. Drag `Sample share` onto **Label** (the tab of `Sample share`).
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** (the tab of `Sample share`).
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** (the tab of `Sample share`).
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Tooltip** (the tab of `Sample share`).
1. Drag `SUM(SAMPLE_SELECTION_SELECTED_IND)` onto **Tooltip** (the tab of `Sample share`).
1. On the Marks card (the tab of `Sample share minus universe share`) choose **Bar**.
1. Drag `UNIVERSE_SAMPLE_DETERMINATION` onto **Color** (the tab of `Sample share minus universe share`).
1. Drag `Sample share minus universe share` onto **Label** (the tab of `Sample share minus universe share`).
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail** (the tab of `Sample share minus universe share`).
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail** (the tab of `Sample share minus universe share`).
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Tooltip** (the tab of `Sample share minus universe share`).
1. Drag `SUM(SAMPLE_SELECTION_SELECTED_IND)` onto **Tooltip** (the tab of `Sample share minus universe share`).
1. Right-click `Universe share`, **Compute Using > Table (down)**.
1. Right-click `Sample share`, **Compute Using > Table (down)**.
1. Right-click `Sample share minus universe share`, **Compute Using > Table (down)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `Universe share` **Share of universe**, `Sample share` **Share of sample**, `Sample share minus universe share` **Sample minus universe**.
1. Double-click the title and type: **Sample vs universe** *(bold, 12)*, then on the same line *share of cases; hover for the counts* *(size 9, grey)*

#### Sheet: Engine checks

Tables: Selection, Universe sample, Universe sample issues. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Engine checks**.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT`, `UNIVERSE_SAMPLE_ISSUE_TXT`, `Record key (Issues)`, `UNIVERSE_SAMPLE_ISSUE_AUTHZN_ID`, `UNIVERSE_SAMPLE_ISSUE_COLUMN_NM`, `UNIVERSE_SAMPLE_ISSUE_VALUE_TXT`, `UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA`, `UNIVERSE_SAMPLE_ISSUE_DETERMINATION`, `SAMPLE_SELECTION_SAMPLE_STATUS`, `SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT`.
1. On the Marks card choose **Text**.
1. Drag `SUM(UNIVERSE_SAMPLE_ISSUE_CNT)` onto **Text**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail**.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Universe checks** *(bold, 12)*, then on the same line *and why each record was not selected* *(size 9, grey)*

#### Sheet: Top CPT codes

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Top CPT codes**.
1. **Columns:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `UNIVERSE_SAMPLE_CPT_FIRST`.
1. On the Marks card choose **Bar**.
1. Drag `SAMPLE_SELECTION_SAMPLE_STATUS` onto **Color**.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail**.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM(IF [Newest report (Universe sample)] THEN [UNIVERSE_SAMPLE_CASE_CNT] ELSE 0 END)`, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Double-click each axis and type its title: `SUM(UNIVERSE_SAMPLE_CASE_CNT)` **Cases**.
1. Double-click the title and type: **Top 15 CPT codes** *(bold, 12)*, then on the same line *click to filter the trend* *(size 9, grey)*

**Check step 9:** open **Universe funnel**, **Sample vs universe**, **Engine checks**, **Top CPT codes**: each shows data. Save (**Ctrl+S**).

### Step 10: Sampling runs

Add `02_Runs.sql` as in 2.2: drop it next to **Selection** and rename it **Sampling runs**. Relationship (Selection field = Sampling runs field): `SAMPLE_SELECTION_SMPL_RUN_ID` = `SAMPLING_RUN_SMPL_RUN_ID`.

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

#### Calculated field: Scheduled run type (Runs)

Uses Sampling runs. True for the scheduled run types (daily, weekly, monthly); ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([SAMPLING_RUN_RPT_RUN_TY] = 'DLY' OR [SAMPLING_RUN_RPT_RUN_TY] = 'WKLY' OR [SAMPLING_RUN_RPT_RUN_TY] = 'MNTH' OR [SAMPLING_RUN_RPT_RUN_TY] = 'MNT') AND [SAMPLING_RUN_KEY] = { FIXED [SAMPLING_RUN_RPT_RUN_TY], [SAMPLING_RUN_RPT_PERIOD] : MAX([SAMPLING_RUN_KEY]) }
```

#### Calculated field: Report start (Runs)

Uses Sampling runs. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [SAMPLING_RUN_KEY] = { FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX(IF [SAMPLING_RUN_RPT_END_DT] = { FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX([SAMPLING_RUN_RPT_END_DT]) } OR ISNULL({ FIXED [SAMPLING_RUN_RPT_RUN_TY] : MAX([SAMPLING_RUN_RPT_END_DT]) }) THEN [SAMPLING_RUN_KEY] END) } THEN IFNULL(MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 18, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 15, 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Report end (Runs)

Uses Sampling runs. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([SAMPLING_RUN_RPT_END_DT]) THEN 'No report period, batch ' + [SAMPLING_RUN_KEY] ELSEIF { FIXED [SAMPLING_RUN_RPT_RUN_TY], [SAMPLING_RUN_RPT_PERIOD] : COUNTD([SAMPLING_RUN_KEY]) } > 1 THEN MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 9, 4) + ', batch ' + [SAMPLING_RUN_KEY] ELSE MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([SAMPLING_RUN_RPT_PERIOD], 2) + '/' + MID([SAMPLING_RUN_RPT_PERIOD], LEN([SAMPLING_RUN_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Trend date (Runs)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [SAMPLING_RUN_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [SAMPLING_RUN_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [SAMPLING_RUN_RPT_START_DT])) ELSE [SAMPLING_RUN_RPT_START_DT] END
```

#### Calculated field: Newest report (Runs)

Uses Sampling runs. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Runs)], '(Latest Batch)')
```

#### Calculated field: Report to show (Runs)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [Newest report (Runs)] THEN 1 ELSE 0 END) = 1
```

#### Sheet: Run trends

Tables: Sampling runs, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Run trends**.
1. **Columns:** `Trend date (Runs)` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** drag, in this order, `SUM(SAMPLING_RUN_IN_SCOPE_CNT)`, `In-scope change vs prior period`, `SUM(SAMPLING_RUN_SHORTFALL_CNT)`.
1. On the Marks card (the **All** tab) choose **Line**.
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Detail** (the **All** tab).
1. Drag `ATTR(SAMPLING_RUN_KEY)` (right-click the pill: **Attribute**) onto **Tooltip** (the **All** tab).
1. Drag `SUM(SAMPLING_RUN_SELECTED_CNT)` onto **Tooltip** (the **All** tab).
1. Drag `SUM(SAMPLING_RUN_TARGET_CNT)` onto **Tooltip** (the **All** tab).
1. On the Marks card (the tab of `In-scope change vs prior period`) choose **Bar**.
1. Drag `Aberration (Runs)` onto **Color** (the tab of `In-scope change vs prior period`).
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Detail** (the tab of `In-scope change vs prior period`).
1. Drag `ATTR(SAMPLING_RUN_KEY)` (right-click the pill: **Attribute**) onto **Tooltip** (the tab of `In-scope change vs prior period`).
1. Right-click `In-scope change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Runs)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `SAMPLING_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Runs)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(SAMPLING_RUN_IN_SCOPE_CNT)` **Cases in scope**, `In-scope change vs prior period` **Change**, `SUM(SAMPLING_RUN_SHORTFALL_CNT)` **Shortfall**, `Trend date (Runs)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Run trend** *(bold, 12)*, then on the same line *in scope, change and shortfall against target* *(size 9, grey)*

#### Sheet: Run log

Tables: Sampling runs. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Run log**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLING_RUN_RPT_PERIOD`, `SAMPLING_RUN_KEY`, `SAMPLING_RUN_TY`, `SAMPLING_RUN_KIND`, `SAMPLING_RUN_STAT`, `Delivery`, `SAMPLING_RUN_START_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLING_RUN_TRIGGERED_BY`, `SAMPLING_RUN_WEEKDAY`, `SAMPLING_RUN_ERROR_TXT`, `SAMPLING_RUN_RERUN_RSN_TXT`, `SAMPLING_RUN_OVERRIDE_RSN_TXT`, `SAMPLING_RUN_FINALIZED_BY`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_RUN_SELECTED_CNT)`, `SUM(SAMPLING_RUN_TARGET_CNT)`, `SUM(SAMPLING_RUN_SHORTFALL_CNT)`, `SUM(SAMPLING_RUN_DURATION_MIN)`, `SUM(SAMPLING_RUN_CONFIG_CHANGED_IND)`.
1. Right-click each header, **Edit Alias...**: `SUM(SAMPLING_RUN_SELECTED_CNT)` **Run selected**, `SUM(SAMPLING_RUN_TARGET_CNT)` **Run target**, `SUM(SAMPLING_RUN_SHORTFALL_CNT)` **Shortfall**, `SUM(SAMPLING_RUN_DURATION_MIN)` **Minutes**, `SUM(SAMPLING_RUN_CONFIG_CHANGED_IND)` **Config changed**.
1. Drag `SAMPLING_RUN_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Runs)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Runs)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Runs)` onto **Filters**, tick only **True**, OK.
1. Sort `SAMPLING_RUN_KEY`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Sampling runs** *(bold, 12)*

#### Dashboard: 8 Sample metrics and CPT trends

Size **1600 x 3250**. Header text: **Sample metrics and CPT trends** *(size 18, bold, white)*, then on the same line *How the sample compares, over time* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `UNIVERSE_SAMPLE_RUN_TY` (Single value (dropdown)) on **Universe funnel**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report end** | 544 | 76 | 240 | 56 |
| Parameter control **Trend by** (Compact list) | 804 | 76 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 1064 | 76 | 240 | 56 |
| Sheet **Universe funnel** (Entire View) | 24 | 152 | 1552 | 440 |
| Color legend **Exclusion check** of **Universe funnel** | 24 | 592 | 1552 | 54 |
| Sheet **Sample vs universe** (Entire View) | 24 | 666 | 1552 | 820 |
| Color legend **Universe determination** of **Sample vs universe** | 24 | 1486 | 1552 | 54 |
| Sheet **Engine checks** (Standard) | 24 | 1560 | 1552 | 420 |
| Sheet **Top CPT codes** (Entire View) | 24 | 2000 | 500 | 520 |
| Color legend **Sample status** of **Top CPT codes** | 24 | 2520 | 500 | 72 |
| Sheet **CPT trends** (Standard) | 544 | 2000 | 1032 | 520 |
| Color legend **Universe case count** of **CPT trends** | 544 | 2520 | 1032 | 72 |
| Sheet **Run trends** (Entire View) | 24 | 2612 | 1552 | 560 |
| Color legend **Aberration (Runs)** of **Run trends** | 24 | 3172 | 1552 | 54 |

**Check step 10:** open **Run trends**, **Run log**: each shows data. Open **8 Sample metrics and CPT trends**: every item shows data. Save (**Ctrl+S**).

### Step 11: Sampling run figures

Add `05_Run_figures.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Sampling run figures**. Relationship (Sampling runs field = Sampling run figures field): `SAMPLING_RUN_SMPL_RUN_ID` = `SAMPLING_RUN_FIGURE_SMPL_RUN_ID`.

#### Sheet: Targets and caps

Tables: Sample, Sampling run figures. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Targets and caps**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLING_RUN_FIGURE_RPT_RUN_TY`, `SAMPLING_RUN_FIGURE_KIND`, `SAMPLING_RUN_FIGURE_NM`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `SAMPLING_RUN_FIGURE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Drag `ATTR(SAMPLING_RUN_FIGURE_TXT)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_RUN_FIGURE_TARGET_CNT)`, `SUM(SAMPLING_RUN_FIGURE_SELECTED_CNT)`, `SUM(SAMPLING_RUN_FIGURE_CANDIDATE_CNT)`, `SUM(SAMPLING_RUN_FIGURE_LIMIT_CNT)`, `SUM(SAMPLING_RUN_FIGURE_OVER_CNT)`, `SUM(SAMPLING_RUN_FIGURE_REPLACED_CNT)`, `SUM(SAMPLING_RUN_FIGURE_CASE_CNT)`, `AVG(SAMPLING_RUN_FIGURE_SAMPLING_FRACTION)` (right-click the pill: **Measure > Average**).
1. Right-click each header, **Edit Alias...**: `SUM(SAMPLING_RUN_FIGURE_TARGET_CNT)` **Bucket target**, `SUM(SAMPLING_RUN_FIGURE_SELECTED_CNT)` **Bucket selected**, `SUM(SAMPLING_RUN_FIGURE_CANDIDATE_CNT)` **Candidates**, `SUM(SAMPLING_RUN_FIGURE_LIMIT_CNT)` **Cap limit**, `SUM(SAMPLING_RUN_FIGURE_OVER_CNT)` **Over cap**, `SUM(SAMPLING_RUN_FIGURE_REPLACED_CNT)` **Replaced**, `SUM(SAMPLING_RUN_FIGURE_CASE_CNT)` **Cases**, `AVG(SAMPLING_RUN_FIGURE_SAMPLING_FRACTION)` **Sampling fraction**.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLING_RUN_FIGURE_KIND` onto **Filters**, tick only **True**, OK (untick **False** when True is not listed).
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Targets and caps** *(bold, 12)*, then on the same line *click a bucket to filter the cases* *(size 9, grey)*

#### Dashboard: 7 Weekly sample

Size **1600 x 1826**. Header text: **Weekly sample** *(size 18, bold, white)*, then on the same line *Cases to audit and how they were chosen* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample mix**, titled **Run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample mix**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample mix**, titled **Report end** | 544 | 76 | 240 | 56 |
| Parameter control **Color bars by** (Compact list) | 804 | 76 | 240 | 56 |
| Text object: *Click a bar to filter the cases.* | 1064 | 76 | 512 | 56 |
| Sheet **Sample mix** (Entire View) | 24 | 152 | 1552 | 440 |
| Color legend **Bar color** of **Sample mix** | 24 | 592 | 1552 | 54 |
| Filter card `SAMPLE_FUNCTIONAL_AREA` (Multiple values (dropdown)) on **Case list**, titled **Functional area** | 24 | 666 | 240 | 56 |
| Filter card `SAMPLE_DETERMINATION` (Multiple values (dropdown)) on **Case list**, titled **Determination** | 284 | 666 | 240 | 56 |
| Filter card `SAMPLE_AUDITOR_TYPE` (Multiple values (dropdown)) on **Case list**, titled **Auditor** | 544 | 666 | 240 | 56 |
| Parameter control **Search** (Type in) | 804 | 666 | 240 | 56 |
| Text object: *These filter the cases. Search finds an ID, name, CPT code or contract.* | 1064 | 666 | 512 | 56 |
| Sheet **Case list** (Standard) | 24 | 742 | 1552 | 560 |
| Sheet **Targets and caps** (Standard) | 24 | 1322 | 1552 | 480 |

**Check step 11:** open **Targets and caps**: it shows data. Open **7 Weekly sample**: every item shows data. Save (**Ctrl+S**).

### Step 12: Request batches

Add `09_Batches.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Request batches**. Relationship (Sampling runs field = Request batches field): `SAMPLING_RUN_SMPL_RUN_ID` = `REQUEST_BATCH_SMPL_RUN_ID`.

#### Calculated field: Report start (Batches)

Uses Request batches. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [REQUEST_BATCH_BTCH_ID] = { FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX(IF [REQUEST_BATCH_RPT_END_DT] = { FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX([REQUEST_BATCH_RPT_END_DT]) } OR ISNULL({ FIXED [REQUEST_BATCH_RPT_RUN_TY] : MAX([REQUEST_BATCH_RPT_END_DT]) }) THEN [REQUEST_BATCH_BTCH_ID] END) } THEN IFNULL(MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 18, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 15, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 18, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 15, 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Report end (Batches)

Uses Request batches. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([REQUEST_BATCH_RPT_END_DT]) THEN 'No report period, batch ' + [REQUEST_BATCH_BTCH_ID] ELSEIF { FIXED [REQUEST_BATCH_RPT_RUN_TY], [REQUEST_BATCH_RPT_PERIOD] : COUNTD([REQUEST_BATCH_BTCH_ID]) } > 1 THEN MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([REQUEST_BATCH_RPT_PERIOD], 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 9, 4) + ', batch ' + [REQUEST_BATCH_BTCH_ID] ELSE MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([REQUEST_BATCH_RPT_PERIOD], 2) + '/' + MID([REQUEST_BATCH_RPT_PERIOD], LEN([REQUEST_BATCH_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Newest report (Batches)

Uses Request batches. True for the newest batch of what the cards have picked. With **(All)** on **Report start** that is the newest report of the run type; with a date picked it is the newest batch of that date. It works only when the **Run type**, **Report start** and **Report end** filters are in context.

```
ENDSWITH([Report start (Batches)], '(Latest Batch)')
```

#### Calculated field: Report to show (Batches)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [Newest report (Batches)] THEN 1 ELSE 0 END) = 1
```

#### Sheet: Batches

Tables: Request batches. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Batches**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `REQUEST_BATCH_RPT_PERIOD`, `REQUEST_BATCH_BTCH_ID`, `REQUEST_BATCH_RUN_TY`, `REQUEST_BATCH_STATUS`, `REQUEST_BATCH_SAMPLED_STATUS`, `REQUEST_BATCH_RUN_STAT`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(REQUEST_BATCH_SOURCE_CNT)`, `SUM(REQUEST_BATCH_CLOSED_SOURCE_CNT)`, `SUM(REQUEST_BATCH_SELECTED_CNT)`.
1. Right-click each header, **Edit Alias...**: `SUM(REQUEST_BATCH_SOURCE_CNT)` **Sources**, `SUM(REQUEST_BATCH_CLOSED_SOURCE_CNT)` **Sources closed**, `SUM(REQUEST_BATCH_SELECTED_CNT)` **Batch selected**.
1. Drag `REQUEST_BATCH_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Batches)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Batches)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Batches)` onto **Filters**, tick only **True**, OK.
1. Sort `REQUEST_BATCH_BTCH_ID`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Batches** *(bold, 12)*, then on the same line *and whether each was sampled* *(size 9, grey)*

**Check step 12:** open **Batches**: it shows data. Save (**Ctrl+S**).

### Step 13: Sampling revalidation

Add `07_Revalidation.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Sampling revalidation**. Relationship (Sampling runs field = Sampling revalidation field): `SAMPLING_RUN_SMPL_RUN_ID` = `SAMPLING_REVALIDATION_SMPL_RUN_ID`.

#### Sheet: Revalidation

Tables: Sampling revalidation. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Revalidation**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLING_REVALIDATION_RUN_TY`, `SAMPLING_REVALIDATION_RUN_KEY`, `SAMPLING_REVALIDATION_DTTS` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLING_REVALIDATION_STAT`, `SAMPLING_REVALIDATION_SIGNED_OFF`, `SAMPLING_REVALIDATION_SIGNOFF_BY`, `SAMPLING_REVALIDATION_ERROR_TXT`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `ATTR(SAMPLING_REVALIDATION_DIFF_TXT)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLING_REVALIDATION_ORIG_SELECTED_CNT)`, `SUM(SAMPLING_REVALIDATION_REPLAY_SELECTED_CNT)`, `SUM(SAMPLING_REVALIDATION_SAME_CNT)`, `SUM(SAMPLING_REVALIDATION_ONLY_ORIG_CNT)`, `SUM(SAMPLING_REVALIDATION_ONLY_REPLAY_CNT)`, `SUM(SAMPLING_REVALIDATION_MISSING_CNT)`, `SUM(SAMPLING_REVALIDATION_DAYS_TO_SIGNOFF)`.
1. Right-click each header, **Edit Alias...**: `SUM(SAMPLING_REVALIDATION_ORIG_SELECTED_CNT)` **Original**, `SUM(SAMPLING_REVALIDATION_REPLAY_SELECTED_CNT)` **Replay**, `SUM(SAMPLING_REVALIDATION_SAME_CNT)` **Same**, `SUM(SAMPLING_REVALIDATION_ONLY_ORIG_CNT)` **Only original**, `SUM(SAMPLING_REVALIDATION_ONLY_REPLAY_CNT)` **Only replay**, `SUM(SAMPLING_REVALIDATION_MISSING_CNT)` **Missing**, `SUM(SAMPLING_REVALIDATION_DAYS_TO_SIGNOFF)` **Days to sign-off**.
1. Drag `SAMPLING_REVALIDATION_RUN_TY` onto **Filters**, tick only **Weekly**, OK.
1. Double-click the title and type: **Revalidation and sign-off** *(bold, 12)*, then on the same line *every six months* *(size 9, grey)*

**Check step 13:** open **Revalidation**: it shows data. Save (**Ctrl+S**).

### Step 14: Sampling rules

Add `03_Rules.sql` as in 2.2: drop it next to **Sampling run figures** and rename it **Sampling rules**. Relationship (Sampling run figures field = Sampling rules field): `SAMPLING_RUN_FIGURE_RULE_ID` = `SAMPLING_RULE_ID`.

#### Sheet: Sampling rules

Tables: Sampling rules. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Sampling rules**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLING_RULE_SEQ_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_CLASS_CD`, `SAMPLING_RULE_NM`, `SAMPLING_RULE_TY`, `SAMPLING_RULE_LEVEL_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_RULE_PARENT_PATH_TXT`, `SAMPLING_RULE_QUOTA_CD`, `SAMPLING_RULE_IN_EFFECT`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `ATTR(SAMPLING_RULE_DESC)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `ATTR(SAMPLING_RULE_SQL_TXT)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `MIN(SAMPLING_RULE_QUOTA_VAL)` (right-click the pill: **Measure > Minimum**), `MIN(SAMPLING_RULE_MAX_VAL)` (right-click the pill: **Measure > Minimum**).
1. Right-click each header, **Edit Alias...**: `MIN(SAMPLING_RULE_QUOTA_VAL)` **Quota**, `MIN(SAMPLING_RULE_MAX_VAL)` **Cap**.
1. Sort `SAMPLING_RULE_SEQ_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Ascending**, close.
1. Double-click the title and type: **Sampling rules** *(bold, 12)*, then on the same line *right-click a rule for its run figures* *(size 9, grey)*

**Check step 14:** open **Sampling rules**: it shows data. Save (**Ctrl+S**).

### Step 15: Sampling refinement

Add `08_Refinement.sql` as in 2.2: drop it next to **Sampling rules** and rename it **Sampling refinement**. Relationship (Sampling rules field = Sampling refinement field): `SAMPLING_RULE_ID` = `SAMPLING_REFINEMENT_RULE_ID`.

#### Sheet: Refinement

Tables: Sampling refinement. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Refinement**.
1. **Rows:** drag, in this order, `SAMPLING_REFINEMENT_ROW_KIND`, `SAMPLING_REFINEMENT_FINDING_TY`, `SAMPLING_REFINEMENT_FINDING_NM`, `SAMPLING_REFINEMENT_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLING_REFINEMENT_REVIEW_STATUS`, `SAMPLING_REFINEMENT_FINDING_TXT`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLING_REFINEMENT_CASE_CNT)` onto **Text**.
1. Drag `ATTR(SAMPLING_REFINEMENT_REVIEW_TXT)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `ATTR(SAMPLING_REFINEMENT_THRESHOLD_TXT)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Double-click the title and type: **Rule refinement** *(bold, 12)*, then on the same line *opportunities and human review* *(size 9, grey)*

#### Sheet: Data check

Tables: all 15 of ODAG1 Sampling. It shows at a glance which table has no rows.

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

**Check step 15:** open **Refinement**, **Data check**: each shows data. Save (**Ctrl+S**).

### Step 16: Retention

Retention goes in **its own data source**, not in ODAG1 Sampling. It counts the rows each batch keeps in every table (ODAG1, the sample and the sampling tables), so no single table is its parent, and linking it to one would drop the batches that table does not have. **Data > New Data Source > Teradata**, sign in as in 2.1, drag **New Custom SQL** onto the empty canvas, paste `10_Retention.sql`, **OK**, rename the table **Retention** and the data source **ODAG1 Retention** (top left). Make it an extract the same way as in step 1. Each sheet reads one data source: pick **ODAG1 Retention** at the top of the Data pane before you build the Retention sheet.

#### Sheet: Retention

Tables: Retention. On **9 Operations and configuration**.

1. Create a new worksheet and rename its tab **Retention**.
1. **Columns:** `RETENTION_OBJECT_NM`.
1. **Rows:** drag, in this order, `RETENTION_RUN_TY`, `RETENTION_DATA_YEAR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `RETENTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RETENTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RETENTION_BTCH_ID`.
1. On the Marks card choose **Text**.
1. Drag `SUM(RETENTION_ROW_CNT)` onto **Text**.
1. Drag `RETENTION_RUN_TY` onto **Filters**, tick only **Weekly**, OK.
1. Sort `RETENTION_DATA_YEAR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Sort `RETENTION_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Sort `RETENTION_BTCH_ID`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **10-year retention** *(bold, 12)*, then on the same line *rows kept per batch* *(size 9, grey)*

#### Dashboard: 9 Operations and configuration

Size **1600 x 3980**. Header text: **Operations and configuration** *(size 18, bold, white)*, then on the same line *Runs, sign-off, retention and rules* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Filter card `SAMPLING_RUN_RPT_RUN_TY` (Single value (dropdown)) on **Run log**, titled **Sampling run type** | 24 | 76 | 240 | 56 |
| Filter card `Report start (Runs)` (Single value (dropdown)) on **Run log**, titled **Report start** | 284 | 76 | 240 | 56 |
| Filter card `Report end (Runs)` (Single value (dropdown)) on **Run log**, titled **Report end** | 544 | 76 | 240 | 56 |
| Parameter control **Delivery deadline hour (Friday, CT)** (Slider) | 804 | 76 | 240 | 56 |
| Text object: *Each section has its own filters: the logs are separate tables.* | 1064 | 76 | 512 | 56 |
| Sheet **Run log** (Standard) | 24 | 152 | 1552 | 420 |
| Filter card `Run type (GRE runs)` (Single value (dropdown)) on **GRE run log**, titled **GRE run type** | 24 | 592 | 240 | 56 |
| Sheet **GRE run log** (Standard) | 24 | 668 | 1552 | 380 |
| Filter card `REQUEST_BATCH_RPT_RUN_TY` (Single value (dropdown)) on **Batches**, titled **Batch run type** | 24 | 1068 | 240 | 56 |
| Filter card `Report start (Batches)` (Single value (dropdown)) on **Batches**, titled **Report start** | 284 | 1068 | 240 | 56 |
| Filter card `Report end (Batches)` (Single value (dropdown)) on **Batches**, titled **Report end** | 544 | 1068 | 240 | 56 |
| Sheet **Batches** (Standard) | 24 | 1144 | 1552 | 380 |
| Filter card `SAMPLING_REVALIDATION_RUN_TY` (Single value (dropdown)) on **Revalidation**, titled **Revalidation run type** | 24 | 1544 | 240 | 56 |
| Sheet **Revalidation** (Standard) | 24 | 1620 | 1552 | 340 |
| Sheet **Refinement** (Standard) | 24 | 1980 | 1552 | 340 |
| Filter card `RETENTION_RUN_TY` (Single value (dropdown)) on **Retention**, titled **Retention run type** | 24 | 2340 | 240 | 56 |
| Sheet **Retention** (Standard) | 24 | 2416 | 1552 | 400 |
| Sheet **Sampling rules** (Standard) | 24 | 2836 | 1552 | 560 |
| Sheet **Data check** (Standard) | 24 | 3416 | 1552 | 540 |

**Check step 16:** open **Retention**: it shows data. Open **9 Operations and configuration**: every item shows data. Save (**Ctrl+S**).

## Part 5: The 0 Start here dashboard

Size **1600 x 978**. Header text: **Start here** *(size 18, bold, white)*, then on the same line *Make the extract first, then open Overview* *(size 10, `#b9c9ea`)*

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *Before you open another page* | 24 | 76 | 1552 | 28 |
| Text object: **1  Make the extract** *Data > ODAG1 Sampling > Extract Data... > Data Storage: Logical Tables, Number of Rows: All rows > Extract. Save the .hyper file, then do the same for ODAG1 Retention. Tableau runs each of the 16 queries once.* | 24 | 110 | 504 | 106 |
| Text object: **2  Why it matters** *Without the extract every sheet and filter queries Teradata, and a page can take 30 minutes or more to open.* | 548 | 110 | 504 | 106 |
| Text object: **3  Keep it fresh** *Open Overview when the extract has finished. Refresh it every day after the daily run: Data > ODAG1 Sampling > Extract > Refresh. Once published, Tableau Server refreshes it on a schedule.* | 1072 | 110 | 504 | 106 |
| Text object: *What each page shows* | 24 | 240 | 1552 | 28 |
| Blank object, background `#257de0` | 24 | 274 | 373 | 6 |
| Text object: **1 All records** *Every ODAG1 record of the reports, dates or batches you pick, with every column.* | 24 | 280 | 373 | 110 |
| Blank object, background `#f47230` | 417 | 274 | 373 | 6 |
| Text object: **2 All exceptions** *Every exception of the reports you pick: severity, rule, record risk and the full ODAG1 record.* | 417 | 280 | 373 | 110 |
| Blank object, background `#00b894` | 810 | 274 | 373 | 6 |
| Text object: **3 All samples** *Every sampled case of the reports you pick: why it was selected, its exceptions and the full ODAG1 record.* | 810 | 280 | 373 | 110 |
| Blank object, background `#17233f` | 1203 | 274 | 373 | 6 |
| Text object: **4 Overview** *The universe, its exceptions and the sample side by side, each with its trend.* | 1203 | 280 | 373 | 110 |
| Blank object, background `#257de0` | 24 | 416 | 373 | 6 |
| Text object: **5 Universe data** *Determinations, request types, decision times and areas of one report, their trends, and every report received.* | 24 | 422 | 373 | 110 |
| Blank object, background `#f47230` | 417 | 416 | 373 | 6 |
| Text object: **6 Universe risks and errors** *Exceptions by risk level, rule and service type, the records behind them, their trends and the rule library.* | 417 | 422 | 373 | 110 |
| Blank object, background `#00b894` | 810 | 416 | 373 | 6 |
| Text object: **7 Weekly sample** *Sample by area, the cases to audit in priority order, and targets and caps.* | 810 | 422 | 373 | 110 |
| Blank object, background `#00b894` | 1203 | 416 | 373 | 6 |
| Text object: **8 Sample metrics and CPT trends** *From universe to sample, sample against universe, universe checks, CPT codes and run trends.* | 1203 | 422 | 373 | 110 |
| Blank object, background `#6a4ce2` | 24 | 558 | 373 | 6 |
| Text object: **9 Operations and configuration** *Sampling runs, GRE runs, batches, revalidation and sign-off, refinement, retention and sampling rules.* | 24 | 564 | 373 | 110 |
| Blank object, background `#9aa5bb` | 417 | 558 | 373 | 6 |
| Text object: **10 Records behind a number** *The records behind a number you clicked on pages 4 to 8.* | 417 | 564 | 373 | 110 |
| Text object: *How to read the pages* | 24 | 710 | 1552 | 28 |
| Text object: **Which report you see** *Records and exceptions open on the newest daily report, then weekly, monthly, ad hoc. Sampling opens on weekly. Report start marks the newest report (Latest Batch); (All) shows it too. Pick another date to open an older report. On pages 1 to 3 you can list several reports at once.* | 24 | 744 | 373 | 210 |
| Text object: **What you can click** *A bar, rule or cell filters the list beside it. An exception opens its full ODAG1 record, a case opens on All samples. Choose Show these records on any number to list the records behind it. Change is against the prior report of the same run type.* | 417 | 744 | 373 | 210 |
| Text object: **What the words mean** *Late: the record failed a GRE timeliness rule. Exception: one record failing one rule, so a record can have several. Exception rate: records with an exception out of all ODAG1 records of the batch. Alert threshold: the change that turns a trend bar red, 20% unless you move it.* | 810 | 744 | 373 | 210 |
| Text object: **Export the data** *On Tableau Server click Download on the page, then Crosstab, pick the list, then Excel or CSV. In Tableau Desktop click the list, then Worksheet > Export > Crosstab to Excel. The file holds what your filters and clicks show. It can contain member data: save it only where that is allowed.* | 1203 | 744 | 373 | 210 |

## Part 6: The actions (links between sheets)

The ready workbook already has these 38 actions. Building by hand: open each dashboard, **Dashboard > Actions...**, **Add Action**, and create the ones listed for it. *Run on* **Select** fires on a click; **Menu** puts a link in the tooltip.

- **Filter**: *Source sheets* the sheet, *Target sheets* the dashboard, then tick only the sheets named. *Clearing the selection will* **Show all values** for **Select**, **Keep filtered values** for **Menu**. *Filter* **All fields**.
- Where the target is another dashboard, tick the list on it: **1 All records** = *All records*, **3 All samples** = both its sheets, **10 Records behind a number** = *Authorization records*.

| # | Dashboard | Type | Source sheet | Run on | Target | Field | Name |
|---|---|---|---|---|---|---|---|
| 1 | 5 Universe data | Filter | Determination by request type | Select | 1 All records | All fields | List the records of this cell |
| 2 | 5 Universe data | Filter | Universe by area | Select | 1 All records | All fields | List the records of this area |
| 3 | 6 Universe risks and errors | Filter | Results by type | Select | Risk and error list | All fields | Filter the exceptions (Results by type) |
| 4 | 6 Universe risks and errors | Filter | Exceptions by service type | Select | Risk and error list | All fields | Filter the exceptions (Exceptions by service type) |
| 5 | 6 Universe risks and errors | Filter | GRE results by rule | Select | Risk and error list, GRE rules | All fields | Filter the exceptions and the rule library |
| 6 | 6 Universe risks and errors | Filter | Top failing rules by period | Select | GRE rules | All fields | Show this rule in the rule library |
| 7 | 6 Universe risks and errors | Filter | Risk and error list | Select | ODAG1 record | All fields | Show the full ODAG1 record |
| 8 | 7 Weekly sample | Filter | Sample mix | Select | Case list | All fields | Filter the cases |
| 9 | 7 Weekly sample | Filter | Case list | Select | 3 All samples | All fields | Open this case on All samples |
| 10 | 3 All samples | Filter | All samples | Select | Exceptions on sampled cases | All fields | Show the exceptions of this case |
| 11 | 4 Overview | Filter | Universe KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 12 | 4 Overview | Filter | Authorization KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 13 | 4 Overview | Filter | Risk KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 14 | 4 Overview | Filter | Sample KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 15 | 4 Overview | Filter | Sample mix KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 16 | 4 Overview | Filter | Universe trends | Menu | 10 Records behind a number | All fields | Show these records |
| 17 | 4 Overview | Filter | Risk trends | Menu | 10 Records behind a number | All fields | Show these records |
| 18 | 4 Overview | Filter | Sample trends | Menu | 10 Records behind a number | All fields | Show these records |
| 19 | 5 Universe data | Filter | Universe KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 20 | 5 Universe data | Filter | Authorization KPIs | Menu | 10 Records behind a number | All fields | Show these records |
| 21 | 5 Universe data | Filter | Determination by request type | Menu | 10 Records behind a number | All fields | Show these records |
| 22 | 5 Universe data | Filter | Days to decision | Menu | 10 Records behind a number | All fields | Show these records |
| 23 | 5 Universe data | Filter | Universe by area | Menu | 10 Records behind a number | All fields | Show these records |
| 24 | 5 Universe data | Filter | Record trends | Menu | 10 Records behind a number | All fields | Show these records |
| 25 | 5 Universe data | Filter | Universe pulls | Menu | 10 Records behind a number | All fields | Show these records |
| 26 | 6 Universe risks and errors | Filter | Results by type | Menu | 10 Records behind a number | All fields | Show these records |
| 27 | 6 Universe risks and errors | Filter | Exceptions by service type | Menu | 10 Records behind a number | All fields | Show these records |
| 28 | 6 Universe risks and errors | Filter | GRE results by rule | Menu | 10 Records behind a number | All fields | Show these records |
| 29 | 6 Universe risks and errors | Filter | Risk and error list | Menu | 10 Records behind a number | All fields | Show these records |
| 30 | 6 Universe risks and errors | Filter | Severity trends by run type | Menu | 10 Records behind a number | All fields | Show these records |
| 31 | 6 Universe risks and errors | Filter | Top failing rules by period | Menu | 10 Records behind a number | All fields | Show these records |
| 32 | 7 Weekly sample | Filter | Sample mix | Menu | 10 Records behind a number | All fields | Show these records |
| 33 | 7 Weekly sample | Filter | Case list | Menu | 10 Records behind a number | All fields | Show these records |
| 34 | 8 Sample metrics and CPT trends | Filter | Universe funnel | Menu | 10 Records behind a number | All fields | Show these records |
| 35 | 8 Sample metrics and CPT trends | Filter | Sample vs universe | Menu | 10 Records behind a number | All fields | Show these records |
| 36 | 8 Sample metrics and CPT trends | Filter | Engine checks | Menu | 10 Records behind a number | All fields | Show these records |
| 37 | 8 Sample metrics and CPT trends | Filter | Top CPT codes | Menu | 10 Records behind a number | All fields | Show these records |
| 38 | 8 Sample metrics and CPT trends | Filter | CPT trends | Menu | 10 Records behind a number | All fields | Show these records |

How you use them:

- **Overview to detail.** Use the page tabs. To have a click on the Overview open a page, add it in Tableau on **4 Overview**: **Dashboard > Actions > Add Action > Go to Sheet**, *Source sheets* the KPI row or trend, *Run action on* **Select**, *Target sheet* the page.
- **A cell to its records.** On **5 Universe data** click a cell of *Determination by request type* or *Universe by area*: **1 All records** opens with just those records, on the same report.
- **A rule.** On **6 Universe risks and errors** click a DGR number in *Results by rule*: the exceptions list and the rule library show that rule. Click one in *Top 15 failing rules*: the rule library shows it. Click it again to clear.
- **An exception to its record.** Click a row of the exceptions list: the full ODAG1 record shows below it.
- **A case.** On **7 Weekly sample** click a case: **3 All samples** opens on it, with its exceptions below.
- **Any number to its records.** On pages 4 to 8 click a number, choose **Show these records** in its tooltip, then set **Show records** to **Yes** on **10 Records behind a number**. Exception sheets count exceptions and that page lists records, so a record with three exceptions is three there and one here.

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

1. Right-click each dashboard tab, **Hide All Sheets** (already done in the ready workbook). Only the 11 dashboards remain as tabs.
2. Drag the dashboard tabs into the order 0 to 10 and save.
3. Open **1 All records**: the newest daily report is listed. Tick two report start dates and set **Reports shown** to *Every report picked*: both are listed. Type part of a member name in **Search**: the list narrows.
4. Do the same on **2 All exceptions** and **3 All samples** (it opens on weekly).
5. Open **4 Overview**: the KPI rows and trends show data. Move **Alert threshold (% change)**: the change bars change color.
6. Open **5 Universe data** and click a cell of *Determination by request type*: **1 All records** opens with as many records as the cell shows.
7. Open **6 Universe risks and errors**, pick a run type and a date: every sheet follows. Click a DGR number: the list and the rule library show that rule. Click an exception: its record shows below.
8. Open **7 Weekly sample** and click a case: **3 All samples** opens on it.
9. Open **8 Sample metrics and CPT trends** and **9 Operations and configuration**: each section shows data. The logs on page 9 keep their own filters, because they are separate tables.
10. Pick a run type and look at the other cards: they list only what goes with it. If a card lists everything, click its arrow and choose **Only Relevant Values** (not the records and exceptions **Run type** cards, which list every run type).
11. If a sheet shows a red error, open it (**Go to Sheet**) and check its pills against this guide. If the GRE sheets are empty, check that HSABC_V has rows whose rule_group starts with UMCM1.
12. Before putting the workbook in git, save it over `ODAG1_Sampling_Dashboard.twb` and take the server name out (PowerShell):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace "server='[^']*'", "server='TERADATA_SERVER'" -replace 'server="[^"]*"', 'server="TERADATA_SERVER"' | Set-Content $f -Encoding utf8
    ```

## Part 8: What each requirement uses

From *Clinical Audit Sample Optimization* (Phase 1, HealthSpring UM).

| Requirement | Where | Sheets |
|---|---|---|
| 1.01 to 1.03 Universe pull, frequency, fields | 1 All records, 5 Universe data | All records (every field, one or several reports), Universe KPIs, Authorization KPIs, Determination by request type, Days to decision, Universe by area, Record trends, Universe pulls |
| 2.01 Review the daily, weekly, monthly universe | 2 All exceptions, 6 Universe risks and errors | All exceptions (one or several reports), Risk and error list |
| 2.02 Cases in error or at risk, by rule | 6 Universe risks and errors | Risk and error list, GRE results by rule, GRE rules, Top failing rules by period, Exceptions by service type |
| 2.03 One-year look back | 4 Overview, 6 Universe risks and errors | Risk trends and Severity trends by run type with Trend by Month. Correcting errors is outside the dashboards |
| 2.04 Summary and detail: rule, category (the severity), risk, priority | 4 Overview, 2 All exceptions, 6 Universe risks and errors | Risk KPIs, Results by type, Risk and error list (sorted by risk), ODAG1 record |
| 2.05 Notify teams | not a dashboard item | outside the dashboards |
| 2.06 Runs every day, many users | 9 Operations and configuration | GRE run log |
| 3.01, 3.02, 6.01, 6.02 Store inputs and outputs 10 years | 9 Operations and configuration | Retention |
| 4.01 Weekly sample criteria and mix | 3 All samples, 7 Weekly sample, 8 Sample metrics and CPT trends | All samples, Sample mix, Targets and caps, Universe funnel, Sample vs universe, Top CPT codes, CPT trends |
| 4.02 Validate against history | 9 Operations and configuration | Revalidation |
| 4.03 Sample by Friday 3pm CT: prioritized cases, area, clinical auditor, risks | 7 Weekly sample, 3 All samples, 9 Operations and configuration | Case list, All samples, Exceptions on sampled cases, Run log (Delivery on time or late) |
| 4.04 Runs every Friday | 9 Operations and configuration | Run log, Batches |
| 5 Queue in the audit tool | not a dashboard item | outside Tableau |
| 7.01 Shared dashboards | all | 4 Overview shows everything together |
| 7.02 Aberrations over x% vs prior period | 4 Overview, 6 Universe risks and errors, 8 Sample metrics and CPT trends | Universe trends, Risk trends, Severity trends by run type, Run trends: the Alert threshold slider colors them |
| 7.03, 7.04 Monthly, quarterly, yearly trends | 4 Overview, 5 Universe data, 6 Universe risks and errors, 8 Sample metrics and CPT trends | every trend, with Trend by |
| 8.01 to 8.03 Revalidation, human checkpoints, refinement | 9 Operations and configuration | Revalidation, Run log, Refinement |
| 9, 10.01, 10.02 Scalable, configurable | 9 Operations and configuration, 7 Weekly sample | Sampling rules, Run log, Targets and caps |

Scope: the dashboards pull the sample for business validation, show the data exceptions the rules found, compare the metrics and their trends, and show the record details. Correcting errors, notifications and marking results for the CMS submission are outside them. 1.03 *contract status for servicing provider* is read from `SVC_PROV_TY` (PAR or NONPAR, shown as in or out of network); confirm with the business that this is the field it means.

## Part 9: Export the data

Every list and chart can be exported, with the filters, parameters and clicks that are on the screen.

**Add the Download button** (once per dashboard, 1 to 10; the ready workbook does not have it yet):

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
| Every authorization record of one or several reports | 1 All records | All records |
| Every exception, with its full record | 2 All exceptions | All exceptions |
| Every sampled case, with its full record | 3 All samples | All samples |
| Exceptions on the sampled cases | 3 All samples | Exceptions on sampled cases |
| The records behind any number | 10 Records behind a number | Authorization records |

*ODAG1 record* holds the first 100 records or the one you clicked, so it is not the sheet for a full export.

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
| Record risk, Risk level | Critical `#c92a2a`, High `#f47230`, Medium `#f2a600`, Low `#6b7690` |
| Case risk | as Record risk, and No exceptions `#9aa5bb` |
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
| SAMPLE_TIMELINESS_CNT | Timeliness result count |
| SAMPLE_VALIDATION_CNT | Data validation error count |
| SAMPLE_DECISION_CNT | Decision rule count |
| SAMPLE_CASE_CNT | Sample case count |
| SAMPLE_CASE_SELECTION_STAT | Selection status |
| SAMPLE_RSN_TXT | Why selected |
| SAMPLE_SELECTION_RUN_KEY | Selection run key |
| SAMPLE_SELECTION_CASE_KEY | Selection case key |
| SAMPLE_SELECTION_SMPL_RUN_ID | Selection sample run ID |
| SAMPLE_SELECTION_EXCLUSION_RSN_TXT | Reason excluded |
| SAMPLE_SELECTION_SELECTED_IND | Selected flag |
| SAMPLE_SELECTION_EXCLUSION_CHECK | Exclusion check |
| SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT | Why not selected |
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
| UNIVERSE_SAMPLE_AREA_GROUP | Universe area group |
| RETENTION_RUN_TY | Run type |
| RETENTION_DATA_YEAR | Data year |
| RETENTION_RPT_START_DT | Report start date |
| RETENTION_RPT_END_DT | Report end date |
| RETENTION_BTCH_ID | Batch ID |
| RETENTION_OBJECT_NM | Object name |
| RETENTION_ROW_CNT | Row count |
