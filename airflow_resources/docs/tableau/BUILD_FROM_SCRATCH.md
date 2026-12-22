# ODAG1 Sampling dashboard: build it from scratch in Tableau

The workbook `ODAG1_Sampling_Dashboard.twb` (in this folder) is already built: two data sources (**ODAG1 Sampling** with 19 tables and **ODAG1 Run type comparison** with 3 tables), 8 parameters, 177 calculated fields, 86 worksheets, 15 click actions and **11 dashboards**, listed below. It opens on **1 All records**. The dashboards hold the last 13 months.

**Quick start: use the ready workbook**

1. Pull the repository (Part 1, step 1).
2. Put the server name in before you open the file, so Tableau asks only for your user name and password. The file says `TERADATA_SERVER` instead of the real server name, and each of its two data sources (**ODAG1 Sampling**, **ODAG1 Run type comparison**) has its own connection, so without this Tableau asks for the server twice, and every sheet of a data source you skip stays empty. In PowerShell, with your server in place of `YOUR_SERVER`, make your own copy in Documents and open that copy (run it again after each pull):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace 'server="TERADATA_SERVER"', 'server="YOUR_SERVER"' | Set-Content "$env:USERPROFILE\Documents\ODAG1_Sampling_Dashboard.twb" -Encoding utf8
    ```

   Sign in once for each data source when Tableau asks. If you cancel one, its sheets stay empty and the **Data Source** tab lists only the data sources that signed in: close the workbook without saving and open it again.
3. Make the extract before you open any dashboard: **Data > ODAG1 Sampling > Extract Data...**, **Data Storage: Logical Tables**, **Number of Rows: All rows**, **Extract**, and save the `.hyper` file in your Documents folder. Do the same for **ODAG1 Run type comparison**. Tableau runs each of the 22 queries once. On a live connection every sheet and filter sends its own query to Teradata, and a dashboard can take 30 minutes or more. If you opened a dashboard by mistake and a **Processing request** box appears, click **Cancel**. Then publish it (Part 6).
4. The click actions are already in the file (Part 5 lists them). On the **Run type** cards that open on **Weekly**, untick **Customize > Show "All" Value**. On **All records**, **All exceptions**, **All samples** and **ODAG1 record**, check **Analysis > Table Layout > Advanced**: **Maximum levels of row labels** must say **50**, or the columns after the first 16 are squeezed into one.
5. Click the **1 All records** tab, then **File > Save**, so the workbook opens there next time. Before putting it back in git, take the server name out (Part 6, step 12).

If a sheet shows a red error after you sign in, open it (right-click the dashboard item, **Go to Sheet**) and compare its pills with its step in Part 4.

To build it yourself instead, follow every part in order. Part 4 builds the workbook in 16 steps, one table at a time, starting with the dashboard that needs the fewest tables. After each step every sheet you have built works, so a problem shows up in the step that caused it. If the ready workbook gives error 2805CF18 or opens with blank sheets, build it by hand this way. `BUILD_COMPLETE_WORKBOOK.md` builds the same workbook part by part (all tables first, then parameters, fields, sheets, dashboards) and lists every relationship with its join condition in its section 2.3.

Nothing is created in Teradata: Tableau only reads. The sampling tables, the ODAG1 table and GOVT_RGLTRY_RequestControl are read from **HSLABBOSS**; the GRE rules engine tables from **HSABC_V**.

When building by hand, follow the parts in order and type every name exactly as written, because the calculated fields refer to fields and parameters by name.

## Contents

1. Before you start
2. Connect (2.4: if the relationships stay red; 2.5: every run type)
3. The parameters
4. Build it in 16 steps, one table at a time
5. The actions (links between sheets)
6. Publish, hide the sheets and check
7. What each requirement uses
8. Export the data
9. The look: colors and short field names

The dashboards:

| Dashboard | What it shows |
|---|---|
| 1 All records | Every ODAG1 record of one or several reports, every column |
| 2 All exceptions | Every exception of one or several reports, with its full ODAG1 record |
| 3 All samples | Every sampled case of one or several reports, with its full ODAG1 record and its exceptions |
| 4 Overview | Universe, exception and sample numbers and trends, with the records behind each number |
| 5 Universe data | Determinations, decision times, areas, record trends, every report received and the records behind each number |
| 6 Universe risks and errors | Exceptions by risk level, service type and rule, the records behind them, trends and the rule library |
| 7 Weekly sample | Sample by area, targets and caps, cases to audit and their exceptions |
| 8 Sample metrics and CPT trends | Universe to sample, sample against universe, universe checks, CPT codes, run trend |
| 9 Operations and configuration | Sampling runs, GRE runs, batches, revalidation, refinement, sampling rules |
| 10 Daily vs weekly vs monthly | What changes from daily to weekly to monthly reports: exceptions fixed, still open or new, and records added or changed |
| 11 Counts by report period | Daily, weekly and monthly counts side by side for each report period: records, exceptions, records with exceptions and denied records |

## Part 1: Before you start

1. Pull the repository on the PC (PowerShell):

   ```
   git -C C:\Script\frameworks\GOV_RGLTRY\Sampling pull
   ```

2. Open `C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\custom_sql\`. Each of the 22 files holds one complete query: open it in Notepad, **Ctrl+A**, **Ctrl+C**, and paste it into Tableau.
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
| Run type comparison | what changed between daily, weekly and monthly reports of the same dates; its own data source, **ODAG1 Run type comparison** |
| Sampling rules | the sampling configuration |
| GRE rules, GRE results, GRE exceptions, GRE rule audit | the rules engine: data validation rules of rule group UMCM1 (the ODAG1 table and file), results per rule and run, one exception per record per rule, and runs |
| Universe ODAG1 | every row of the ODAG1 table with its report period, for requirement 1, the record drill-through and the universe pulls |

### 2.3 The finished data source

After step 15 the canvas looks like this (Tableau may draw it from a different corner; the lines are what matter):

```
Universe ODAG1 (all ODAG1 data) ─┬─ GRE exceptions ─┬─ GRE results ── GRE rule audit
                                 │                  └─ GRE rules
                                 └─ Universe sample (sampled batches) ─┬─ Selection ───────── Sampling runs ─┬─ Sampling run figures ─┬─ Sampling rules ── Sampling refinement
                                                                   │                                     │                         └─ Figure cases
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
2. Add the 19 tables of ODAG1 Sampling as in the steps of Part 4: paste each file, rename each table, set each relationship. ODAG1 Run type comparison is a data source of its own and is not affected.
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
- Trends compare a report with the one before it of the same run type, and leave ad hoc runs out. A daily trend opens on the last 30 days.
- **13 months.** Every query on a table that grows reads only the days since the first day of the month 13 months ago: by load date, run start or report end. Older reports stay in Teradata.
- **Batch** is a card of its own only on pages 1 to 3, where one or several can be ticked.

## Part 3: The parameters

### 3.1 Create the parameters

Create all 8 parameters now, before Part 4. Go to **Sheet 1**. In the Data pane click the arrow at the top, **Create Parameter...**, and create these.

| Name | Data type | Current value | Allowable values | Settings |
|---|---|---|---|---|
| Alert threshold (% change) | Float | 0.2 | Range | Minimum 0, Maximum 1, Step size 0.05 |
| Delivery deadline hour (Friday, CT) | Integer | 15 | Range | Minimum 0, Maximum 23, Step size 1 |
| Color bars by | String | Determination | List | Type these values, one per row: Determination, Standard or expedited |
| Trend by | String | Report period | List | Type these values, one per row: Report period, Month, Quarter, Year |
| Reports shown | String | Newest report | List | Type these values, one per row: Newest report, Every report picked |
| Search | String | (leave empty) | All |  |
| Split trend by | String | Determination | List | Type these values, one per row: Determination, Standard or expedited, Functional area, Network |
| Daily trend shows | String | Last 30 days | List | Type these values, one per row: Last 30 days, Last 60 days, Last 90 days, Full year |

The run type, report start and report end are not parameters: each section picks them on its own drop-down cards (2.5), filled from the data.

- **Reports shown**: *Newest report* lists one report; *Every report picked* lists every date and batch ticked on pages 1 to 3.
- **Search**: one box for the record lists. It finds an authorization ID, member ID, name, CPT code or contract.
- **Alert threshold (% change)**: a trend bar turns red when the count moves more than this from the prior report of the same run type. 0.2 is 20%.
- **Trend by** adds reports up into months, quarters or years. **Split trend by** picks the lines of *Record trends*.
- **Risk** has no parameter: Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order).
- **Daily trend shows**: how many days a daily trend covers, counted back from the newest daily report. Weekly and monthly trends always show the full year, and so does a daily trend that **Trend by** adds up into months, quarters or years.
- **Late** has no parameter: a record is late when it failed a GRE timeliness rule.

## Part 4: Build it in 16 steps, one table at a time

Each step adds one table to the data source, then the calculated fields and sheets that table makes possible, then any dashboard whose sheets are now all there. Do the steps in order. At the end of each step, open each new sheet and check it shows data before you go on; if it does not, the problem is in that step.

| Step | Adds table | Then build | Dashboard finished |
|---|---|---|---|
| 1 | Universe ODAG1 | Data as of, All records, Universe KPIs, Determination KPIs, Processing KPIs, Network KPIs, Part B KPIs, Extension KPIs, Medical necessity KPIs, Overview records, Determination by request type, Universe by area, Universe pulls, Universe records | 1 All records |
| 2 | GRE exceptions | All exceptions, Risk KPIs, Records by risk KPIs, Universe trends, Risk trends, Overview exceptions, Days to decision, Late records KPIs, Record trends, Timeliness KPIs, Decision making error KPIs, Data validation error KPIs, Compliance flag KPIs, Exceptions by service type, Severity trends by run type, Top failing rules by period, Risk and error list, ODAG1 record | 2 All exceptions, 5 Universe data |
| 3 | GRE rules | GRE rules |  |
| 4 | GRE results | GRE results by rule | 6 Universe risks and errors |
| 5 | GRE rule audit | GRE run log |  |
| 6 | Universe sample | CPT trends |  |
| 7 | Sample | All samples, Exceptions on sampled cases, Sample KPIs, Sample determination KPIs, Sample processing KPIs, Sample network KPIs, Sample auditor KPIs, Sample area KPIs, Sample exception KPIs, Sample trends, Overview samples, Sample mix, Case list, Exceptions of a case | 3 All samples, 4 Overview |
| 8 | Universe sample issues |  |  |
| 9 | Selection | Universe funnel, Sample vs universe, Engine checks, Top CPT codes, Universe sample records |  |
| 10 | Sampling runs | Run trends, Run log | 8 Sample metrics and CPT trends |
| 11 | Sampling run figures | Target vs picked, Cases left out, Caps, Figure cases | 7 Weekly sample |
| 12 | Request batches | Batches |  |
| 13 | Sampling revalidation | Revalidation |  |
| 14 | Sampling rules | Sampling rules |  |
| 15 | Sampling refinement | Refinement, Data check | 9 Operations and configuration |
| 16 | Run type comparison | Comparison KPIs, Exceptions by outcome, Records by outcome, Records earlier and later, Exceptions per 100 records, Fixed exceptions trend, Rules by outcome, Areas by outcome, Decision changes, Compared records, Monthly records, Monthly exceptions, Monthly records with exceptions, Monthly denied records, Weekly records, Weekly exceptions, Weekly records with exceptions, Weekly denied records, Period record list, Period exception list | 10 Daily vs weekly vs monthly, 11 Counts by report period |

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

Every dashboard has the same header: a text object at x **0**, y **0**, w **900**, h **104** with a dark background (`#17233f`), padding 14 and 16 at the top. It has two lines: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)* and the page name *(size 24, bold, white)*. Right of it come the team name *(size 14, bold, white, 38 padding at the top)*, the sheet **Data as of** and a blank, all 104 high with the same dark background. Under them a blank, 6 high and the full width, has the background `#5fd3c6`, so the banner is 110 high. To change the team name, edit that text on each page. Items start 24 pixels from the left and have 20 pixels between them. The right end of the header is for the **Download** button (the part on exporting).

Every colored sheet has its **color legend** right below it, touching it. If a legend is not on the dashboard, select the sheet, click its arrow (**More options**), **Legends**, and pick the color legend; then make it **Floating** and type the position from the table. Trends with two legends show the severity legend on the left and the alert legend on the right. Legends list only the values in the data shown.

### Step 1: Universe ODAG1

Add `16_ODAG1_data.sql` as in 2.2: drop it on the empty canvas (no relationship, it is the first table) and rename it **Universe ODAG1**. Rename the data source **ODAG1 Sampling** (top left).

Then add `22_Universe_reports.sql` the same way: drop it next to **Universe ODAG1** and rename it **Universe reports**. Relationship (Universe ODAG1 field = Universe reports field): `UNIVERSE_ODAG1_BTCH_ID` = `UNIVERSE_ODAG1_REPORT_BTCH_ID` and `UNIVERSE_ODAG1_RUN_TY` = `UNIVERSE_ODAG1_REPORT_RUN_TY`. It holds one row per ODAG1 report (batch and run type): its report period, version and request date, and whether it is the newest.

**Universe ODAG1** is the ODAG1 table itself, every current row that is not deleted, of every pull (daily, weekly, monthly), plus a few helper columns and each pull's report period (`UNIVERSE_ODAG1_RPT_START_DT`, `UNIVERSE_ODAG1_RPT_END_DT`, `UNIVERSE_ODAG1_RPT_VERSION`, `UNIVERSE_ODAG1_REQ_DT`) from HSLABBOSS.GOVT_RGLTRY_RequestControl, matched on batch id and run type (project UMCM, table ODAG1). A pull with no RequestControl row has no report period. Its own columns start with `Odag1_` (for example `UNIVERSE_ODAG1_BTCH_ID`), so no field name is shared with Universe and Tableau never has to rename one.

Make it an extract now, so the sheets you build read a copy of the data instead of sending a query to Teradata on every click:

1. On the Data Source page, top right, choose **Extract**, then click **Edit** next to it.
2. **Data Storage**: choose **Logical tables**. **Number of Rows**: **All rows**. Leave the filters empty. **OK**.
3. Go to **Sheet 1**. Tableau asks where to save the extract: save it in your Documents folder, not in the repository. Let it finish.

From now on, each step that adds a table changes the data source. When you go back to a sheet, Tableau rebuilds the extract with the new table; let it finish before you build the step's sheets.

#### Calculated field: UNIVERSE_ODAG1_RPT_PERIOD

Uses Universe reports.

```
[UNIVERSE_ODAG1_REPORT_RUN_TY] + ' ' + STR(YEAR([UNIVERSE_ODAG1_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([UNIVERSE_ODAG1_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([UNIVERSE_ODAG1_RPT_START_DT])), 2) + ' to ' + STR(YEAR([UNIVERSE_ODAG1_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([UNIVERSE_ODAG1_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([UNIVERSE_ODAG1_RPT_END_DT])), 2)
```

#### Calculated field: UNIVERSE_ODAG1_RUN_TY_LABEL

Uses Universe ODAG1.

```
CASE [UNIVERSE_ODAG1_RUN_TY] WHEN 'DLY' THEN '1 ' WHEN 'WKLY' THEN '2 ' WHEN 'MNTH' THEN '3 ' ELSE '4 ' END + [UNIVERSE_ODAG1_RUN_TY]
```

#### Calculated field: UNIVERSE_ODAG1_DECISION_DAYS

Uses Universe ODAG1.

```
DATEDIFF('day', [UNIVERSE_ODAG1_REQUEST_DT], [UNIVERSE_ODAG1_DETERMINATION_DT])
```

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

#### Calculated field: Report start (ODAG1)

Uses Universe reports. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [UNIVERSE_ODAG1_REPORT_RANK] % 100000 = 1 THEN IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 18, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 15, 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Report end (ODAG1)

Uses Universe reports. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([UNIVERSE_ODAG1_RPT_END_DT]) THEN 'No report period, batch ' + [UNIVERSE_ODAG1_REPORT_BTCH_ID] ELSEIF [UNIVERSE_ODAG1_PERIOD_BATCHES] > 1 THEN MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) + ', batch ' + [UNIVERSE_ODAG1_REPORT_BTCH_ID] ELSE MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([UNIVERSE_ODAG1_RPT_PERIOD], 2) + '/' + MID([UNIVERSE_ODAG1_RPT_PERIOD], LEN([UNIVERSE_ODAG1_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: First run type (ODAG1)

Uses Universe reports. The run type whose newest report opens first: daily, then weekly, monthly, ad hoc. The query numbers the reports (`UNIVERSE_ODAG1_REPORT_RANK`), so Tableau only picks the lowest number.

```
INT([UNIVERSE_ODAG1_REPORT_RANK] / 100000) = { MIN(INT([UNIVERSE_ODAG1_REPORT_RANK] / 100000)) }
```

#### Calculated field: Reports to list (ODAG1)

True for the newest report of the first run type, and for every report picked when **Reports shown** is *Every report picked*. Used by the list pages. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [UNIVERSE_ODAG1_REPORT_RANK] = { MIN([UNIVERSE_ODAG1_REPORT_RANK]) } OR [Reports shown] = 'Every report picked' THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Report to show (ODAG1)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [UNIVERSE_ODAG1_REPORT_RANK] = { MIN([UNIVERSE_ODAG1_REPORT_RANK]) } THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Run type to show (ODAG1)

True for the run type picked, or the first run type that has data when **(All)** is on. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [First run type (ODAG1)] THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Scheduled run type (ODAG1)

Uses Universe reports. Keeps ad hoc runs off the trends and counts a period that was run again once, with the batch loaded last.

```
([UNIVERSE_ODAG1_REPORT_RUN_TY] = 'DLY' OR [UNIVERSE_ODAG1_REPORT_RUN_TY] = 'WKLY' OR [UNIVERSE_ODAG1_REPORT_RUN_TY] = 'MNTH' OR [UNIVERSE_ODAG1_REPORT_RUN_TY] = 'MNT') AND [UNIVERSE_ODAG1_NEWEST_LOAD_IND] = 1
```

#### Calculated field: Trend date (ODAG1)

Uses Universe reports. The report start date, or its month, quarter or year, as picked in **Trend by**.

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

#### Calculated field: Share of records

Uses Universe ODAG1. Share of the ODAG1 rows of the tile. Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

```
COUNT([UNIVERSE_ODAG1_RECORD_KEY]) / TOTAL(COUNT([UNIVERSE_ODAG1_RECORD_KEY]))
```

#### Calculated field: Part B or not

Uses Universe ODAG1. Splits the records for the **Part B** tile.

```
IF [UNIVERSE_ODAG1_REQUEST_TYPE] = 'Part B' THEN 'Part B' ELSE 'Not Part B' END
```

#### Calculated field: Extended or not

Uses Universe ODAG1. Splits the records for the **Timeframe extension** tile.

```
IF UPPER(TRIM([UNIVERSE_ODAG1_TIMEFRAME_EXT_IND])) = 'Y' THEN 'Extended' ELSE 'Not extended' END
```

#### Calculated field: Medical necessity denial or not

Uses Universe ODAG1. Splits the records for the **Medical necessity** tile.

```
IF [UNIVERSE_ODAG1_DETERMINATION] = 'Denied' AND UPPER(TRIM([UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND])) = 'Y' THEN 'Medical necessity denial' ELSEIF [UNIVERSE_ODAG1_DETERMINATION] = 'Denied' THEN 'Other denial' ELSE 'Not denied' END
```

#### Calculated field: Daily trend days (ODAG1)

Uses Universe reports. Keeps the daily trend to the days picked in **Daily trend shows**. Weekly and monthly reports are never cut.

```
[UNIVERSE_ODAG1_REPORT_RUN_TY] <> 'DLY' OR [Trend by] <> 'Report period' OR IFNULL([UNIVERSE_ODAG1_DAYS_BACK], 0) <= CASE [Daily trend shows] WHEN 'Last 30 days' THEN 29 WHEN 'Last 60 days' THEN 59 WHEN 'Last 90 days' THEN 89 ELSE 9999 END
```

#### Calculated field: First 1,000 rows

Uses . Keeps a records list quick to open. Set **Compute Using** to **Table (down)** on the sheet.

```
INDEX() <= 1000
```

#### Calculated field: Report to list (ODAG1)

Uses Universe ODAG1 and Universe reports. Before a click the list shows the newest report; after a click it shows the report of the number you clicked.

```
MIN([UNIVERSE_ODAG1_REPORT_RANK]) = MIN({ EXCLUDE [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_START_DT], [UNIVERSE_ODAG1_RPT_END_DT], [UNIVERSE_ODAG1_AUTHZN_ID], [UNIVERSE_ODAG1_AUTHZN_REVSN_NUM], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [UNIVERSE_ODAG1_SERVICE_AREA], [UNIVERSE_ODAG1_DETERMINATION], [UNIVERSE_ODAG1_PROCESSING], [UNIVERSE_ODAG1_NETWORK], [UNIVERSE_ODAG1_REQUEST_DT], [UNIVERSE_ODAG1_DETERMINATION_DT], [UNIVERSE_ODAG1_CPT_PROC_CD], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC], [UNIVERSE_ODAG1_BTCH_ID], [UNIVERSE_ODAG1_RECORD_KEY] : MIN([UNIVERSE_ODAG1_REPORT_RANK]) }) OR MIN({ EXCLUDE [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_START_DT], [UNIVERSE_ODAG1_RPT_END_DT], [UNIVERSE_ODAG1_AUTHZN_ID], [UNIVERSE_ODAG1_AUTHZN_REVSN_NUM], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [UNIVERSE_ODAG1_SERVICE_AREA], [UNIVERSE_ODAG1_DETERMINATION], [UNIVERSE_ODAG1_PROCESSING], [UNIVERSE_ODAG1_NETWORK], [UNIVERSE_ODAG1_REQUEST_DT], [UNIVERSE_ODAG1_DETERMINATION_DT], [UNIVERSE_ODAG1_CPT_PROC_CD], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC], [UNIVERSE_ODAG1_BTCH_ID], [UNIVERSE_ODAG1_RECORD_KEY] : COUNTD([Trend date (ODAG1)]) }) = 1
```

#### Sheet: Data as of

Tables: Universe ODAG1. On **1 All records**, **2 All exceptions**, **3 All samples**, **4 Overview**, **5 Universe data**, **6 Universe risks and errors**, **7 Weekly sample**, **8 Sample metrics and CPT trends**, **9 Operations and configuration**, **10 Daily vs weekly vs monthly**, **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Data as of**.
1. On the Marks card choose **Text**.
1. Drag `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` onto **Text**, then right-click the pill: **Measure > Maximum**.
1. Right-click the pill, **Format...**, **Pane** tab, **Numbers > Custom**: `mm/dd/yyyy`.
1. Click **Text** on the Marks card, **...**, and type `Data loaded ` before the field: size **10**, `#b9c9ea`, the field **bold** and white, OK.
1. **Format > Shading**: **Worksheet** and **Pane** `#17233f`, **Row Banding** none. **Format > Borders**: none.
1. Add no filter: it always shows the newest load. On each dashboard, right-click it and untick **Title**, and leave it out of every action.
1. Double-click the title and type: **Data as of** *(bold, 12)*, then on the same line *newest ODAG1 load* *(size 9, grey)*

#### Sheet: All records

Tables: Universe ODAG1, Universe reports. On **1 All records**.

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
1. Double-click the title and type: **All records** *(bold, 12)*

#### Sheet: Universe KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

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
1. Double-click the title and type: **Universe** *(bold, 12)*

#### Sheet: Determination KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Determination KPIs**.
1. **Rows:** `UNIVERSE_ODAG1_DETERMINATION`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<UNIVERSE_ODAG1_DETERMINATION>`; `Determination: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Determination** *(bold, 12)*

#### Sheet: Processing KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Processing KPIs**.
1. **Rows:** `UNIVERSE_ODAG1_PROCESSING`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<UNIVERSE_ODAG1_PROCESSING>`; `Standard or expedited: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Standard / expedited** *(bold, 12)*

#### Sheet: Network KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Network KPIs**.
1. **Rows:** `UNIVERSE_ODAG1_NETWORK`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<UNIVERSE_ODAG1_NETWORK>`; `Network: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Network** *(bold, 12)*

#### Sheet: Part B KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Part B KPIs**.
1. **Rows:** `Part B or not`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Part B or not>`; `Part B: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Part B** *(bold, 12)*

#### Sheet: Extension KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Extension KPIs**.
1. **Rows:** `Extended or not`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Extended or not>`; `Timeframe extension: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Timeframe extension** *(bold, 12)*

#### Sheet: Medical necessity KPIs

Tables: Universe ODAG1, Universe reports. On **4 Overview**, **5 Universe data**.

1. Create a new worksheet and rename its tab **Medical necessity KPIs**.
1. **Rows:** `Medical necessity denial or not`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `Share of records` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Medical necessity denial or not>`; `Medical necessity: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Share: <Share of records>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Medical necessity** *(bold, 12)*

#### Sheet: Overview records

Tables: Universe ODAG1, Universe reports. On **4 Overview**.

1. Create a new worksheet and rename its tab **Overview records**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_SERVICE_AREA`, `UNIVERSE_ODAG1_DETERMINATION`, `UNIVERSE_ODAG1_PROCESSING`, `UNIVERSE_ODAG1_NETWORK`, `UNIVERSE_ODAG1_REQUEST_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_DETERMINATION_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `UNIVERSE_ODAG1_RECORD_KEY` onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Record detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Sheet: Determination by request type

Tables: Universe ODAG1, Universe reports. On **5 Universe data**.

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
1. Double-click the title and type: **Determination by request type** *(bold, 12)*, then on the same line *click a number to list its records* *(size 9, grey)*

#### Sheet: Universe by area

Tables: Universe ODAG1, Universe reports. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe by area**.
1. **Columns:** `UNIVERSE_ODAG1_DETERMINATION`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_SERVICE_AREA`.
1. On the Marks card choose **Square**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Color**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Universe by area** *(bold, 12)*, then on the same line *click a number to list its records* *(size 9, grey)*

#### Sheet: Universe pulls

Tables: Universe ODAG1, Universe reports. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe pulls**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_PERIOD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_REQ_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_VERSION`, `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `MIN(UNIVERSE_ODAG1_DETERMINATION_DT)` (right-click the pill: **Measure > Minimum**), `MAX(UNIVERSE_ODAG1_DETERMINATION_DT)` (right-click the pill: **Measure > Maximum**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` (right-click the pill: **Measure > Count (Distinct)**), `Approved %`, `Denied %`, `Dismissed %`.
1. Right-click each header, **Edit Alias...**: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **ODAG1 rows**, `COUNTD(UNIVERSE_ODAG1_AUTHZN_ID)` **Authorizations**, `Approved %` **Approved %**, `Dismissed %` **Dismissed %**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_ODAG1_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Reports received** *(bold, 12)*

#### Sheet: Universe records

Tables: Universe ODAG1, Universe reports. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Universe records**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_SERVICE_AREA`, `UNIVERSE_ODAG1_DETERMINATION`, `UNIVERSE_ODAG1_PROCESSING`, `UNIVERSE_ODAG1_NETWORK`, `UNIVERSE_ODAG1_REQUEST_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_DETERMINATION_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`.
1. On the Marks card choose **Text**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `UNIVERSE_ODAG1_RECORD_KEY` onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Record detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Dashboard: 1 All records

Size **1600 x 1206**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **All records** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **All records**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Multiple values (dropdown)) on **All records**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Multiple values (dropdown)) on **All records**, titled **Report end** | 544 | 130 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_BTCH_ID` (Multiple values (dropdown)) on **All records**, titled **Batch** | 804 | 130 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 130 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 130 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_DETERMINATION` (Multiple values (dropdown)) on **All records**, titled **Determination** | 24 | 206 | 240 | 56 |
| Filter card `UNIVERSE_ODAG1_PROCESSING` (Multiple values (dropdown)) on **All records**, titled **Standard or expedited** | 284 | 206 | 240 | 56 |
| Sheet **All records** (Standard) | 24 | 282 | 1552 | 900 |

**Check step 1:** open **Data as of**, **All records**, **Universe KPIs**, **Determination KPIs**, **Processing KPIs**, **Network KPIs**, **Part B KPIs**, **Extension KPIs**, **Medical necessity KPIs**, **Overview records**, **Determination by request type**, **Universe by area**, **Universe pulls**, **Universe records**: each shows data. Open **1 All records**: every item shows data. Save (**Ctrl+S**).

### Step 2: GRE exceptions

Add `13_GRE_exceptions.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **GRE exceptions**. Relationship (Universe ODAG1 field = GRE exceptions field), 2 pairs: `UNIVERSE_ODAG1_RECORD_KEY` = `GRE_EXCEPTION_RECORD_KEY`, then **Add more fields**: `UNIVERSE_ODAG1_BTCH_ID` = `GRE_EXCEPTION_RUN_KEY` (the GRE `run_key` is the batch ID).

Then add `23_Exception_reports.sql` the same way: drop it next to **GRE exceptions** and rename it **Exception reports**. Relationship (GRE exceptions field = Exception reports field): `GRE_EXCEPTION_RUN_KEY` = `GRE_EXCEPTION_REPORT_RUN_KEY`. It holds one row per batch the GRE rules engine checked: its run type and report period, how many ODAG1 records it holds and whether it is the newest.

**GRE exceptions** is one row per ODAG1 record per GRE rule it failed. The GRE rules engine checks all ODAG1 data, not just the weekly sample, so the GRE tables hang off **Universe ODAG1**, linked by the record key: `GRE_EXCEPTION_RECORD_KEY` is the exception's `AUTHZN_ID` and `AUTHZN_REVSN_NUM`, read by name from its `src_key_value` and written the same way as `UNIVERSE_ODAG1_RECORD_KEY`: `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...`. An exception whose rule has no such columns (the rules on the NAS file) simply matches no row.

#### Calculated field: GRE_EXCEPTION_RPT_PERIOD

Uses Exception reports.

```
[GRE_EXCEPTION_RPT_RUN_TY] + ' ' + STR(YEAR([GRE_EXCEPTION_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([GRE_EXCEPTION_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([GRE_EXCEPTION_RPT_START_DT])), 2) + ' to ' + STR(YEAR([GRE_EXCEPTION_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([GRE_EXCEPTION_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([GRE_EXCEPTION_RPT_END_DT])), 2)
```

#### Calculated field: GRE_EXCEPTION_RUN_TY_LABEL

Uses Exception reports.

```
CASE [GRE_EXCEPTION_RPT_RUN_TY] WHEN 'DLY' THEN '1 ' WHEN 'WKLY' THEN '2 ' WHEN 'MNTH' THEN '3 ' ELSE '4 ' END + [GRE_EXCEPTION_RPT_RUN_TY]
```

#### Calculated field: Scheduled run type (Exceptions)

Uses Exception reports. True for the scheduled run types (daily, weekly, monthly) of each exception's batch; ad hoc runs such as ADH, IN1, IN2 or CMS are False and stay off the trends. When a report period was run more than once, only its last batch is True, so a rerun is never counted twice.

```
([GRE_EXCEPTION_RPT_RUN_TY] = 'DLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'WKLY' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNTH' OR [GRE_EXCEPTION_RPT_RUN_TY] = 'MNT') AND [GRE_EXCEPTION_NEWEST_LOAD_IND] = 1
```

#### Calculated field: Report start (Exceptions)

Uses Exception reports. The values of its **Report start** card: the report start date, with *(Latest Batch)* after it for the newest batch of each run type, or *No report period* when the batch has no dates in RequestControl.

```
IF [GRE_EXCEPTION_REPORT_RANK] % 100000 = 1 THEN IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') + ' (Latest Batch)' ELSE IFNULL(MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 18, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 15, 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 23, 4), 'No report period') END
```

#### Calculated field: Run type (Exceptions)

Uses Exception reports. The values of its **Run type** card: **Daily**, **Weekly**, **Monthly**, **Ad hoc**, and **No run type** when RequestControl has no row for the batch. Right-click the field, **Default Properties > Sort > Manual**, and put them in that order.

```
CASE LEFT([GRE_EXCEPTION_RUN_TY_LABEL], 1) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE IF [GRE_EXCEPTION_RUN_TY_LABEL] = '4 No run type' THEN 'No run type' ELSE 'Ad hoc' END END
```

#### Calculated field: Exception rate

Uses GRE exceptions and Exception reports only. Records with at least one exception, as a share of the records the rules checked in that batch (`GRE_EXCEPTION_BATCH_RECORDS`, the largest `total_records` in `gre_results` for the batch). Right-click the field, **Default Properties > Number Format > Percentage**, 1 decimal.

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
IF [GRE_EXCEPTION_RECORD_TIMELINESS_CNT] >= 1 OR [GRE_EXCEPTION_RECORD_DECISION_CNT] >= 1 THEN 'Critical'
ELSEIF [GRE_EXCEPTION_RECORD_VALIDATION_CNT] >= 1 THEN 'High'
ELSEIF [GRE_EXCEPTION_RECORD_COMPLIANCE_CNT] >= 1 THEN 'Medium'
ELSE 'Low' END
```

#### Calculated field: Risk order

Uses GRE exceptions. Sorts the list: timeliness results first, then decision making errors, data validation errors and compliance flags.

```
[GRE_EXCEPTION_RECORD_TIMELINESS_CNT] * 1000000 + [GRE_EXCEPTION_RECORD_DECISION_CNT] * 10000 + [GRE_EXCEPTION_RECORD_VALIDATION_CNT] * 100 + [GRE_EXCEPTION_RECORD_COMPLIANCE_CNT]
```

#### Calculated field: Critical records

Uses GRE exceptions.

```
COUNTD(IF [Record risk] = 'Critical' THEN [GRE_EXCEPTION_RECORD_KEY] END)
```

#### Calculated field: Report end (Exceptions)

Uses Exception reports. The values of its **Report end** card: the report end date, with the batch ID when the period has more than one batch.

```
IF ISNULL([GRE_EXCEPTION_RPT_END_DT]) THEN 'No report period, batch ' + [GRE_EXCEPTION_REPORT_RUN_KEY] ELSEIF [GRE_EXCEPTION_PERIOD_BATCHES] > 1 THEN MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) + ', batch ' + [GRE_EXCEPTION_REPORT_RUN_KEY] ELSE MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 4, 2) + '/' + RIGHT([GRE_EXCEPTION_RPT_PERIOD], 2) + '/' + MID([GRE_EXCEPTION_RPT_PERIOD], LEN([GRE_EXCEPTION_RPT_PERIOD]) - 9, 4) END
```

#### Calculated field: Trend date (Exceptions)

The date axis of the trends: the report start date, or its month, quarter or year, as picked in **Trend by**.

```
CASE [Trend by] WHEN 'Month' THEN DATE(DATETRUNC('month', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Quarter' THEN DATE(DATETRUNC('quarter', [GRE_EXCEPTION_RPT_START_DT])) WHEN 'Year' THEN DATE(DATETRUNC('year', [GRE_EXCEPTION_RPT_START_DT])) ELSE [GRE_EXCEPTION_RPT_START_DT] END
```

#### Calculated field: First run type (Exceptions)

Uses Exception reports. The same for the exceptions.

```
INT([GRE_EXCEPTION_REPORT_RANK] / 100000) = { MIN(INT([GRE_EXCEPTION_REPORT_RANK] / 100000)) }
```

#### Calculated field: Reports to list (Exceptions)

True for the newest report of the first run type, and for every report picked when **Reports shown** is *Every report picked*. Used by the list pages. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [GRE_EXCEPTION_REPORT_RANK] = { MIN([GRE_EXCEPTION_REPORT_RANK]) } OR [Reports shown] = 'Every report picked' THEN 1 ELSE 0 END) = 1
```

#### Calculated field: Report to show (Exceptions)

True for the one report the sheet opens on: the newest report of the run type picked (or of the first run type that has data). Pick an older date and it follows that date. It is worked out per mark, so every mark needs the batch on Rows or Detail.

```
MIN(IF [GRE_EXCEPTION_REPORT_RANK] = { MIN([GRE_EXCEPTION_REPORT_RANK]) } THEN 1 ELSE 0 END) = 1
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

#### Calculated field: Share of records with exceptions

Uses GRE exceptions. Share of the records that have an exception. Number format **Percentage**, 1 decimal.

```
COUNTD([GRE_EXCEPTION_RECORD_KEY]) / TOTAL(COUNTD([GRE_EXCEPTION_RECORD_KEY]))
```

#### Calculated field: Timeliness flag

Uses GRE exceptions. An exception counts under every type its severity names.

```
IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN 'Timeliness' ELSE 'Not timeliness' END
```

#### Calculated field: Decision making error flag

Uses GRE exceptions. The rule or element names the decision, its date or its time.

```
IF CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([GRE_EXCEPTION_ELEMENT_NAME]), 'DETRMTN') THEN 'Decision making error' ELSE 'Not a decision making error' END
```

#### Calculated field: Data validation error flag

Uses GRE exceptions. An exception counts under every type its severity names.

```
IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'VALIDATION') THEN 'Data validation error' ELSE 'Not a data validation error' END
```

#### Calculated field: Compliance flag or not

Uses GRE exceptions. An exception counts under every type its severity names.

```
IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'COMPLIANCE') THEN 'Compliance flag' ELSE 'Not a compliance flag' END
```

#### Calculated field: Daily trend days (Exceptions)

Uses Exception reports. Keeps the daily trend to the days picked in **Daily trend shows**. Weekly and monthly reports are never cut.

```
[GRE_EXCEPTION_RPT_RUN_TY] <> 'DLY' OR [Trend by] <> 'Report period' OR IFNULL([GRE_EXCEPTION_DAYS_BACK], 0) <= CASE [Daily trend shows] WHEN 'Last 30 days' THEN 29 WHEN 'Last 60 days' THEN 59 WHEN 'Last 90 days' THEN 89 ELSE 9999 END
```

#### Calculated field: Exceptions in the prior report

Uses GRE exceptions. For the tooltip of the change bars. Set **Compute Using** to **Table (across)** on the sheet.

```
LOOKUP(SUM([GRE_EXCEPTION_CNT]), -1)
```

#### Calculated field: Report to list (Exceptions)

Uses Universe ODAG1, Universe reports, GRE exceptions and Exception reports. Before a click the list shows the newest report; after a click it shows the report of the number you clicked.

```
MIN([GRE_EXCEPTION_REPORT_RANK]) = MIN({ EXCLUDE [Record risk], [Risk category], [GRE_EXCEPTION_DGR_NBR], [GRE_EXCEPTION_RULE_NM], [GRE_EXCEPTION_ELEMENT_NAME], [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_START_DT], [GRE_EXCEPTION_RPT_END_DT], [UNIVERSE_ODAG1_AUTHZN_ID], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [UNIVERSE_ODAG1_SERVICE_AREA], [UNIVERSE_ODAG1_DETERMINATION], [UNIVERSE_ODAG1_PROCESSING], [GRE_EXCEPTION_SEVERITY], [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY], [GRE_EXCEPTION_RULE_ID], [GRE_EXCEPTION_SRC_KEY_VALUE], [Risk order], [GRE_EXCEPTION_LOAD_DT], [UNIVERSE_ODAG1_RECORD_KEY], [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_START_DT], [UNIVERSE_ODAG1_RPT_END_DT], [UNIVERSE_ODAG1_SRC_DATA_KEY], [UNIVERSE_ODAG1_CNTRCT_NUM], [UNIVERSE_ODAG1_PBP_NUM], [UNIVERSE_ODAG1_FDR_NM], [UNIVERSE_ODAG1_AUTHZN_REQ_DT], [UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM], [UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT], [UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM], [UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT], [UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM], [UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT], [UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM], [UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT], [UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM], [UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT], [UNIVERSE_ODAG1_EFFUATION_DT], [UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY], [UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND], [UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND], [UNIVERSE_ODAG1_TIMEFRAME_EXT_IND], [UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND], [UNIVERSE_ODAG1_REQSTR_TY_CD], [UNIVERSE_ODAG1_ISS_DESC], [UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND], [UNIVERSE_ODAG1_SVC_CTGRY_CD], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN], [UNIVERSE_ODAG1_REQ_PROV_TY], [UNIVERSE_ODAG1_SVC_PROV_TY], [UNIVERSE_ODAG1_CPT_PROC_CD], [UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD], [UNIVERSE_ODAG1_AUTHZN_REVW_TY], [UNIVERSE_ODAG1_AUTHZN_REVSN_NUM], [UNIVERSE_ODAG1_UNVRS_VRSN_CD], [UNIVERSE_ODAG1_FILE_NM], [UNIVERSE_ODAG1_ETL_LOAD_DT_TM], [UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM], [UNIVERSE_ODAG1_BTCH_ID] : MIN([GRE_EXCEPTION_REPORT_RANK]) }) OR MIN({ EXCLUDE [Record risk], [Risk category], [GRE_EXCEPTION_DGR_NBR], [GRE_EXCEPTION_RULE_NM], [GRE_EXCEPTION_ELEMENT_NAME], [GRE_EXCEPTION_RPT_RUN_TY], [GRE_EXCEPTION_RPT_START_DT], [GRE_EXCEPTION_RPT_END_DT], [UNIVERSE_ODAG1_AUTHZN_ID], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [UNIVERSE_ODAG1_SERVICE_AREA], [UNIVERSE_ODAG1_DETERMINATION], [UNIVERSE_ODAG1_PROCESSING], [GRE_EXCEPTION_SEVERITY], [GRE_EXCEPTION_RUN_KEY], [GRE_EXCEPTION_RECORD_KEY], [GRE_EXCEPTION_RULE_ID], [GRE_EXCEPTION_SRC_KEY_VALUE], [Risk order], [GRE_EXCEPTION_LOAD_DT], [UNIVERSE_ODAG1_RECORD_KEY], [UNIVERSE_ODAG1_RUN_TY], [UNIVERSE_ODAG1_RPT_START_DT], [UNIVERSE_ODAG1_RPT_END_DT], [UNIVERSE_ODAG1_SRC_DATA_KEY], [UNIVERSE_ODAG1_CNTRCT_NUM], [UNIVERSE_ODAG1_PBP_NUM], [UNIVERSE_ODAG1_FDR_NM], [UNIVERSE_ODAG1_AUTHZN_REQ_DT], [UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM], [UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT], [UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM], [UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT], [UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM], [UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT], [UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM], [UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT], [UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM], [UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT], [UNIVERSE_ODAG1_EFFUATION_DT], [UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY], [UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND], [UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND], [UNIVERSE_ODAG1_TIMEFRAME_EXT_IND], [UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND], [UNIVERSE_ODAG1_REQSTR_TY_CD], [UNIVERSE_ODAG1_ISS_DESC], [UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND], [UNIVERSE_ODAG1_SVC_CTGRY_CD], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC], [UNIVERSE_ODAG1_AUTHZN_STAT_RSN], [UNIVERSE_ODAG1_REQ_PROV_TY], [UNIVERSE_ODAG1_SVC_PROV_TY], [UNIVERSE_ODAG1_CPT_PROC_CD], [UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD], [UNIVERSE_ODAG1_AUTHZN_REVW_TY], [UNIVERSE_ODAG1_AUTHZN_REVSN_NUM], [UNIVERSE_ODAG1_UNVRS_VRSN_CD], [UNIVERSE_ODAG1_FILE_NM], [UNIVERSE_ODAG1_ETL_LOAD_DT_TM], [UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM], [UNIVERSE_ODAG1_BTCH_ID] : COUNTD([Trend date (Exceptions)]) }) = 1
```

#### Sheet: All exceptions

Tables: Universe ODAG1, GRE exceptions, Exception reports. On **2 All exceptions**.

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
1. Double-click the title and type: **All exceptions** *(bold, 12)*

#### Sheet: Risk KPIs

Tables: GRE exceptions, Exception reports. On **4 Overview**.

1. Create a new worksheet and rename its tab **Risk KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `GRE_EXCEPTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**), `Exception rate`, `COUNTD(GRE_EXCEPTION_RULE_ID)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**, `COUNTD(GRE_EXCEPTION_RULE_ID)` **Rules with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exceptions** *(bold, 12)*

#### Sheet: Records by risk KPIs

Tables: GRE exceptions, Exception reports. On **4 Overview**.

1. Create a new worksheet and rename its tab **Records by risk KPIs**.
1. **Rows:** `Record risk`.
1. On the Marks card choose **Text**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Text**.
1. Drag `Share of records with exceptions` onto **Text**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Record risk>`; `Records by risk: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`; `Share: <Share of records with exceptions>`. Untick **Include command buttons**, OK.
1. Right-click `Share of records with exceptions`, **Compute Using > Table (down)**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `Record risk`: click the pill's arrow, **Sort**, Sort By **Manual**, in this order: **Critical**, **High**, **Medium**, **Low**, close.
1. Double-click the title and type: **Records by risk** *(bold, 12)*

#### Sheet: Universe trends

Tables: Universe ODAG1, Universe reports, GRE exceptions. On **4 Overview**.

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
1. Drag `Daily trend days (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **Records**, `Records change vs prior period` **Change**, `Denied %` **Denied %**, `Dismissed %` **Dismissed %**, `Late %` **Late %**, `Trend date (ODAG1)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Universe trend** *(bold, 12)*

#### Sheet: Risk trends

Tables: GRE exceptions, Exception reports. On **4 Overview**.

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
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Drag `Exceptions in the prior report` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Drag `Risk change vs prior period` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Click **Tooltip** on the Marks card (the tab of `Risk change vs prior period`), clear it and type these lines, taking each name in `< >` from **Insert**: `<GRE_EXCEPTION_RPT_RUN_TY>`; `Report start: <Trend date (Exceptions)>`; `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Prior report: <Exceptions in the prior report>`; `Change: <Risk change vs prior period>`; `Alert threshold: <Alert threshold (% change)>`; `Status: <Aberration (Exceptions)>`. Untick **Include command buttons**, OK.
1. Right-click `Exceptions in the prior report`, **Compute Using > Table (across)**.
1. Right-click `Risk change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Exceptions)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Daily trend days (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `Critical records` **Critical records**, `Risk change vs prior period` **Change**, `Trend date (Exceptions)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Exception trend** *(bold, 12)*, then on the same line *red = over threshold* *(size 9, grey)*

#### Sheet: Overview exceptions

Tables: Universe ODAG1, Universe reports, GRE exceptions, Exception reports. On **4 Overview**.

1. Create a new worksheet and rename its tab **Overview exceptions**.
1. **Rows:** drag, in this order, `Record risk`, `Risk category`, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`, `GRE_EXCEPTION_RPT_RUN_TY`, `GRE_EXCEPTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_SERVICE_AREA`, `UNIVERSE_ODAG1_DETERMINATION`, `UNIVERSE_ODAG1_PROCESSING`, `GRE_EXCEPTION_SEVERITY`.
1. On the Marks card choose **Text**.
1. Drag `Record risk` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `GRE_EXCEPTION_RECORD_KEY` onto **Detail**.
1. Drag `GRE_EXCEPTION_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Drag `GRE_EXCEPTION_SRC_KEY_VALUE` onto **Detail**.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exception detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Sheet: Days to decision

Tables: Universe ODAG1, Universe reports, GRE exceptions. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Days to decision**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_PROCESSING`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `CNT(UNIVERSE_ODAG1_RECORD_KEY)` onto **Tooltip**.
1. Drag `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**) onto **Tooltip**.
1. Drag `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Maximum**) onto **Tooltip**.
1. Drag `Late %` onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<UNIVERSE_ODAG1_RUN_TY> <UNIVERSE_ODAG1_PROCESSING>`; `ODAG1 rows: <CNT(UNIVERSE_ODAG1_RECORD_KEY)>`; `Avg days: <AVG(UNIVERSE_ODAG1_DECISION_DAYS)>`; `Max days: <MAX(UNIVERSE_ODAG1_DECISION_DAYS)>`; `Late %: <Late %>`.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `CNT(UNIVERSE_ODAG1_RECORD_KEY)`, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Average**), `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` (right-click the pill: **Measure > Maximum**), `Late %`.
1. Right-click each header, **Edit Alias...**: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **ODAG1 rows**, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` **Avg days**, `MAX(UNIVERSE_ODAG1_DECISION_DAYS)` **Max days**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Days to decision** *(bold, 12)*, then on the same line *late = failed a GRE timeliness rule* *(size 9, grey)*

#### Sheet: Late records KPIs

Tables: Universe ODAG1, Universe reports, GRE exceptions. On **5 Universe data**.

1. Create a new worksheet and rename its tab **Late records KPIs**.
1. **Rows:** `UNIVERSE_ODAG1_PROCESSING`.
1. On the Marks card choose **Text**.
1. Drag `Late (GRE timeliness rules)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `Timeliness flag` onto **Detail**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<UNIVERSE_ODAG1_PROCESSING>`; `Late records: <Late (GRE timeliness rules)>`. Untick **Include command buttons**, OK.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (ODAG1)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (ODAG1)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Timeliness flag` onto **Filters**, tick only **Timeliness**, OK.
1. Drag `Report to show (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Late records** *(bold, 12)*

#### Sheet: Record trends

Tables: Universe ODAG1, Universe reports, GRE exceptions. On **5 Universe data**.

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
1. Drag `Daily trend days (ODAG1)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `CNT(UNIVERSE_ODAG1_RECORD_KEY)` **Records**, `AVG(UNIVERSE_ODAG1_DECISION_DAYS)` **Days to decision**, `Late %` **Late %**, `Trend date (ODAG1)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Record trend** *(bold, 12)*

#### Sheet: Timeliness KPIs

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Timeliness KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Timeliness flag`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Records with exceptions: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`. Untick **Include command buttons**, OK.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Timeliness flag` onto **Filters**, tick only **Timeliness**, OK.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Timeliness** *(bold, 12)*, then on the same line *Critical risk* *(size 9, grey)*

#### Sheet: Decision making error KPIs

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Decision making error KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Decision making error flag`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Records with exceptions: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`. Untick **Include command buttons**, OK.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Decision making error flag` onto **Filters**, tick only **Decision making error**, OK.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Decision making errors** *(bold, 12)*, then on the same line *Critical risk* *(size 9, grey)*

#### Sheet: Data validation error KPIs

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Data validation error KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Data validation error flag`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Records with exceptions: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`. Untick **Include command buttons**, OK.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Data validation error flag` onto **Filters**, tick only **Data validation error**, OK.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Data validation errors** *(bold, 12)*, then on the same line *High risk* *(size 9, grey)*

#### Sheet: Compliance flag KPIs

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Compliance flag KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Compliance flag or not`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip**.
1. Drag `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**) onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Records with exceptions: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`. Untick **Include command buttons**, OK.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(GRE_EXCEPTION_CNT)`, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` (right-click the pill: **Measure > Count (Distinct)**).
1. Right-click each header, **Edit Alias...**: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records with exceptions**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Exceptions)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Compliance flag or not` onto **Filters**, tick only **Compliance flag**, OK.
1. Drag `Report to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Compliance flags** *(bold, 12)*, then on the same line *Medium risk* *(size 9, grey)*

#### Sheet: Exceptions by service type

Tables: Universe ODAG1, GRE exceptions, Exception reports. On **6 Universe risks and errors**.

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

#### Sheet: Severity trends by run type

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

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
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Drag `Exceptions in the prior report` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Drag `Risk change vs prior period` onto **Tooltip** (the tab of `Risk change vs prior period`).
1. Click **Tooltip** on the Marks card (the tab of `Risk change vs prior period`), clear it and type these lines, taking each name in `< >` from **Insert**: `<GRE_EXCEPTION_RPT_RUN_TY>`; `Risk level: <Risk level>`; `Report start: <Trend date (Exceptions)>`; `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Prior report: <Exceptions in the prior report>`; `Change: <Risk change vs prior period>`; `Alert threshold: <Alert threshold (% change)>`; `Status: <Aberration (Exceptions)>`. Untick **Include command buttons**, OK.
1. Right-click `Exceptions in the prior report`, **Compute Using > Table (across)**.
1. Right-click `Risk change vs prior period`, **Compute Using > Table (across)**.
1. Right-click `Aberration (Exceptions)`, **Compute Using > Table (across)** for it and the fields inside it (**Edit Table Calculation**).
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Daily trend days (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `SUM(GRE_EXCEPTION_CNT)` **Exceptions**, `COUNTD(GRE_EXCEPTION_RECORD_KEY)` **Records**, `Risk change vs prior period` **Change**, `Trend date (Exceptions)` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Risk level trend** *(bold, 12)*

#### Sheet: Top failing rules by period

Tables: GRE exceptions, Exception reports. On **6 Universe risks and errors**.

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
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `DGR number: <GRE_EXCEPTION_DGR_NBR>`; `Severity: <GRE_EXCEPTION_SEVERITY>`; `Report start: <Trend date (Exceptions)>`; `Exceptions: <SUM(GRE_EXCEPTION_CNT)>`; `Records: <COUNTD(GRE_EXCEPTION_RECORD_KEY)>`; `Rule: <ATTR(GRE_EXCEPTION_BUSINESS_RULE)>`. Untick **Include command buttons**, OK.
1. Drag `GRE_EXCEPTION_DGR_NBR` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM(IF [First run type (Exceptions)] THEN [GRE_EXCEPTION_CNT] ELSE 0 END)`, OK.
1. Drag `Scheduled run type (Exceptions)` onto **Filters**, tick only **True**, OK, then right-click it, **Add to Context**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Daily trend days (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `GRE_EXCEPTION_DGR_NBR`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_EXCEPTION_CNT)`, close.
1. Double-click the title and type: **Top 15 failing rules** *(bold, 12)*

#### Sheet: Risk and error list

Tables: Universe ODAG1, Universe reports, GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **Risk and error list**.
1. **Rows:** drag, in this order, `Risk order` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Record risk`, `GRE_EXCEPTION_RECORD_KEY`, `Risk category`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`, `GRE_EXCEPTION_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `GRE_EXCEPTION_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_SERVICE_AREA`, `UNIVERSE_ODAG1_DETERMINATION`, `GRE_EXCEPTION_SRC_KEY_VALUE`, `GRE_EXCEPTION_LOAD_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `Record risk` onto **Color**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `GRE_EXCEPTION_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Drag `GRE_EXCEPTION_RPT_RUN_TY` onto **Detail**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Drag `ATTR(GRE_EXCEPTION_BUSINESS_RULE)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `GRE_EXCEPTION_SEVERITY` onto **Filters**, **All**, OK.
1. Drag `GRE_EXCEPTION_RULE_NM` onto **Filters**, **All**, OK.
1. Drag `Record risk` onto **Filters**, **All**, OK.
1. Drag `Matches the search (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `Report to list (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Sort `Risk order`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Exception detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Sheet: ODAG1 record

Tables: Universe ODAG1, Universe reports, GRE exceptions, Exception reports. On **6 Universe risks and errors**.

1. Create a new worksheet and rename its tab **ODAG1 record**.
1. **Rows:** drag, in this order, `UNIVERSE_ODAG1_RECORD_KEY`, `UNIVERSE_ODAG1_RUN_TY`, `UNIVERSE_ODAG1_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_AUTHZN_ID`, `UNIVERSE_ODAG1_SRC_DATA_KEY` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `UNIVERSE_ODAG1_CNTRCT_NUM`, `UNIVERSE_ODAG1_PBP_NUM`, `UNIVERSE_ODAG1_FDR_NM`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DT_TM`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT`, `UNIVERSE_ODAG1_AOR_NOTFTN_RCPT_DT_TM`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT`, `UNIVERSE_ODAG1_DETRMTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_ORAL_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_MBR_WRTN_NOTFTN_DT_TM`, `UNIVERSE_ODAG1_PROV_WRTN_NOTFTN_DT`, `UNIVERSE_ODAG1_EFFUATION_DT`, `UNIVERSE_ODAG1_AUTHZN_REQ_DETRMTN_TY`, `UNIVERSE_ODAG1_AUTHZN_REQ_STD_OR_EXPDT_IND`, `UNIVERSE_ODAG1_AUTHZN_REQ_EXPDT_PROCS_STD_IND`, `UNIVERSE_ODAG1_TIMEFRAME_EXT_IND`, `UNIVERSE_ODAG1_PART_B_DRUG_REQ_IND`, `UNIVERSE_ODAG1_REQSTR_TY_CD`, `UNIVERSE_ODAG1_ISS_DESC`, `UNIVERSE_ODAG1_REQ_DENY_FOR_LACK_OF_MED_NECTY_IND`, `UNIVERSE_ODAG1_SVC_CTGRY_CD`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN_DESC`, `UNIVERSE_ODAG1_AUTHZN_STAT_RSN`, `UNIVERSE_ODAG1_REQ_PROV_TY`, `UNIVERSE_ODAG1_SVC_PROV_TY`, `UNIVERSE_ODAG1_CPT_PROC_CD`, `UNIVERSE_ODAG1_DISCHRG_ICD_DIAG_CD`, `UNIVERSE_ODAG1_AUTHZN_REVW_TY`, `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_ODAG1_UNVRS_VRSN_CD`, `UNIVERSE_ODAG1_FILE_NM`, `UNIVERSE_ODAG1_ETL_LOAD_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_ODAG1_ETL_LAST_UPDT_DT_TM` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `UNIVERSE_ODAG1_BTCH_ID` onto **Detail**.
1. Drag `GRE_EXCEPTION_RUN_KEY` onto **Detail**.
1. Right-click `First 100 rows`, **Compute Using > Table (down)**.
1. Drag `Run type (Exceptions)` onto **Filters**, tick only **Daily**, OK, then right-click it, **Add to Context**.
1. Drag `First 100 rows` onto **Filters**, tick only **True**, OK.
1. Drag `Report to list (Exceptions)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_ODAG1_RECORD_KEY`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(GRE_EXCEPTION_CNT)`, close.
1. **Analysis > Table Layout > Advanced...**, under **Rows** untick **Automatic** and set **Maximum levels of row labels** to **50**, OK. Without this Tableau squeezes the columns after the first 16 into one.
1. Double-click the title and type: **ODAG1 records** *(bold, 12)*, then on the same line *first 100 rows* *(size 9, grey)*

#### Dashboard: 2 All exceptions

Size **1600 x 1260**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **All exceptions** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **All exceptions**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Multiple values (dropdown)) on **All exceptions**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Multiple values (dropdown)) on **All exceptions**, titled **Report end** | 544 | 130 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RUN_KEY` (Multiple values (dropdown)) on **All exceptions**, titled **Batch** | 804 | 130 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 130 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 130 | 240 | 56 |
| Filter card `GRE_EXCEPTION_SEVERITY` (Multiple values (dropdown)) on **All exceptions**, titled **Severity** | 24 | 206 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RULE_NM` (Multiple values (dropdown)) on **All exceptions**, titled **Rule** | 284 | 206 | 240 | 56 |
| Filter card `Record risk` (Multiple values (dropdown)) on **All exceptions**, titled **Record risk** | 544 | 206 | 240 | 56 |
| Sheet **All exceptions** (Standard) | 24 | 282 | 1552 | 900 |
| Color legend **Record risk** of **All exceptions** | 24 | 1182 | 1552 | 54 |

#### Dashboard: 5 Universe data

Size **1600 x 3532**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Universe data** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 544 | 130 | 240 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 206 | 1552 | 130 |
| Sheet **Determination KPIs** (Entire View) | 24 | 356 | 504 | 160 |
| Sheet **Processing KPIs** (Entire View) | 548 | 356 | 504 | 160 |
| Sheet **Network KPIs** (Entire View) | 1072 | 356 | 504 | 160 |
| Sheet **Part B KPIs** (Entire View) | 24 | 536 | 504 | 160 |
| Sheet **Extension KPIs** (Entire View) | 548 | 536 | 504 | 160 |
| Sheet **Medical necessity KPIs** (Entire View) | 1072 | 536 | 504 | 160 |
| Sheet **Determination by request type** (Entire View) | 24 | 716 | 610 | 300 |
| Color legend **Record key** of **Determination by request type** | 24 | 1016 | 610 | 54 |
| Sheet **Days to decision** (Entire View) | 654 | 716 | 600 | 354 |
| Sheet **Late records KPIs** (Entire View) | 1274 | 716 | 302 | 354 |
| Sheet **Universe by area** (Entire View) | 24 | 1090 | 1552 | 460 |
| Color legend **Record key** of **Universe by area** | 24 | 1550 | 1552 | 54 |
| Parameter control **Trend by** (Compact list) | 24 | 1624 | 240 | 56 |
| Parameter control **Daily trend shows** (Compact list) | 284 | 1624 | 240 | 56 |
| Parameter control **Split trend by** (Compact list) | 544 | 1624 | 240 | 56 |
| Sheet **Record trends** (Entire View) | 24 | 1700 | 1552 | 620 |
| Color legend **Trend lines** of **Record trends** | 24 | 2320 | 1552 | 72 |
| Sheet **Universe pulls** (Standard) | 24 | 2412 | 1552 | 440 |
| Text object: *Detail* | 24 | 2872 | 420 | 56 |
| Sheet **Universe records** (Standard) | 24 | 2948 | 1552 | 560 |

**Check step 2:** open **All exceptions**, **Risk KPIs**, **Records by risk KPIs**, **Universe trends**, **Risk trends**, **Overview exceptions**, **Days to decision**, **Late records KPIs**, **Record trends**, **Timeliness KPIs**, **Decision making error KPIs**, **Data validation error KPIs**, **Compliance flag KPIs**, **Exceptions by service type**, **Severity trends by run type**, **Top failing rules by period**, **Risk and error list**, **ODAG1 record**: each shows data. Open **2 All exceptions**: every item shows data. Open **5 Universe data**: every item shows data. Save (**Ctrl+S**).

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
1. Double-click the title and type: **Active rules** *(bold, 12)*

**Check step 3:** open **GRE rules**: it shows data. Save (**Ctrl+S**).

### Step 4: GRE results

Add `12_GRE_results.sql` as in 2.2: drop it next to **GRE exceptions** and rename it **GRE results**. Relationship (GRE exceptions field = GRE results field), 2 pairs: `GRE_EXCEPTION_RULE_ID` = `GRE_RESULT_RULE_ID`, then **Add more fields**: `GRE_EXCEPTION_RUN_KEY` = `GRE_RESULT_RUN_KEY`, so a result belongs to the run (batch) that raised the exception, not to every run of the rule.

#### Sheet: GRE results by rule

Tables: GRE exceptions, Exception reports, GRE results. On **6 Universe risks and errors**.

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
1. Double-click the title and type: **Results by DGR** *(bold, 12)*

#### Dashboard: 6 Universe risks and errors

Size **1600 x 4564**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Universe risks and errors** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Exceptions by service type**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Exceptions by service type**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Exceptions by service type**, titled **Report end** | 544 | 130 | 240 | 56 |
| Sheet **Timeliness KPIs** (Entire View) | 24 | 206 | 373 | 236 |
| Sheet **Decision making error KPIs** (Entire View) | 417 | 206 | 373 | 236 |
| Sheet **Data validation error KPIs** (Entire View) | 24 | 462 | 373 | 236 |
| Sheet **Compliance flag KPIs** (Entire View) | 417 | 462 | 373 | 236 |
| Sheet **Exceptions by service type** (Entire View) | 810 | 206 | 766 | 420 |
| Color legend **Exception count** of **Exceptions by service type** | 810 | 626 | 766 | 72 |
| Sheet **GRE results by rule** (Standard) | 24 | 718 | 1552 | 520 |
| Color legend **Result status** of **GRE results by rule** | 24 | 1238 | 1552 | 54 |
| Parameter control **Trend by** (Compact list) | 24 | 1312 | 240 | 56 |
| Parameter control **Daily trend shows** (Compact list) | 284 | 1312 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 544 | 1312 | 240 | 56 |
| Sheet **Severity trends by run type** (Entire View) | 24 | 1388 | 1552 | 620 |
| Color legend **Risk level** of **Severity trends by run type** | 24 | 2008 | 1000 | 72 |
| Color legend **Aberration (Exceptions)** of **Severity trends by run type** | 1024 | 2008 | 552 | 72 |
| Sheet **Top failing rules by period** (Standard) | 24 | 2100 | 1552 | 520 |
| Color legend **Exception count** of **Top failing rules by period** | 24 | 2620 | 1552 | 54 |
| Sheet **GRE rules** (Standard) | 24 | 2694 | 1552 | 600 |
| Text object: *Detail* | 24 | 3314 | 420 | 56 |
| Filter card `GRE_EXCEPTION_SEVERITY` (Multiple values (dropdown)) on **Risk and error list**, titled **Severity** | 24 | 3390 | 240 | 56 |
| Filter card `GRE_EXCEPTION_RULE_NM` (Multiple values (dropdown)) on **Risk and error list**, titled **Rule** | 284 | 3390 | 240 | 56 |
| Filter card `Record risk` (Multiple values (dropdown)) on **Risk and error list**, titled **Record risk** | 544 | 3390 | 240 | 56 |
| Parameter control **Search** (Type in) | 804 | 3390 | 240 | 56 |
| Sheet **Risk and error list** (Standard) | 24 | 3466 | 1552 | 560 |
| Color legend **Record risk** of **Risk and error list** | 24 | 4026 | 1552 | 54 |
| Sheet **ODAG1 record** (Standard) | 24 | 4100 | 1552 | 440 |

**Check step 4:** open **GRE results by rule**: it shows data. Open **6 Universe risks and errors**: every item shows data. Save (**Ctrl+S**).

### Step 5: GRE rule audit

Add `14_GRE_rule_audit.sql` as in 2.2: drop it next to **GRE results** and rename it **GRE rule audit**. Relationship (GRE results field = GRE rule audit field): `GRE_RESULT_RUN_ID` = `GRE_RUN_ID`.

#### Calculated field: GRE_RUN_RUN_TY_LABEL

Uses GRE rule audit.

```
CASE [GRE_RUN_RPT_RUN_TY] WHEN 'DLY' THEN '1 ' WHEN 'WKLY' THEN '2 ' WHEN 'MNTH' THEN '3 ' ELSE '4 ' END + [GRE_RUN_RPT_RUN_TY]
```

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
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `Run type (GRE runs)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Run type to show (GRE runs)` onto **Filters**, tick only **True**, OK.
1. Sort `GRE_RUN_RPT_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **GRE runs** *(bold, 12)*

**Check step 5:** open **GRE run log**: it shows data. Save (**Ctrl+S**).

### Step 6: Universe sample

Add `01_Universe.sql` as in 2.2: drop it next to **Universe ODAG1** and rename it **Universe sample**. Relationship (Universe ODAG1 field = Universe sample field): `UNIVERSE_ODAG1_BTCH_ID` = `UNIVERSE_SAMPLE_BTCH_ID` and `UNIVERSE_ODAG1_AUTHZN_ID` = `UNIVERSE_SAMPLE_AUTHZN_ID` and `UNIVERSE_ODAG1_SRC_DATA_KEY` = `UNIVERSE_SAMPLE_SRC_DATA_KEY` and `UNIVERSE_ODAG1_AUTHZN_REVSN_NUM` = `UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM`. In **Edit Relationship** click **Add more fields** until all the pairs are there.

**Universe sample** is the current ODAG1 rows of every batch the sampling engine ran on, of any run type: the engine's input. From here on every table is about sampling and hangs off Universe.

#### Calculated field: UNIVERSE_SAMPLE_RPT_PERIOD

Uses Universe sample.

```
[UNIVERSE_SAMPLE_RUN_TY] + ' ' + STR(YEAR([UNIVERSE_SAMPLE_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([UNIVERSE_SAMPLE_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([UNIVERSE_SAMPLE_RPT_START_DT])), 2) + ' to ' + STR(YEAR([UNIVERSE_SAMPLE_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([UNIVERSE_SAMPLE_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([UNIVERSE_SAMPLE_RPT_END_DT])), 2)
```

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
1. **Rows:** `UNIVERSE_SAMPLE_CPT_FIRST`.
1. On the Marks card choose **Square**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Color**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Label**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Detail**.
1. Drag `Scheduled run type (Universe sample)` onto **Detail**.
1. Drag `Denial rate` onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `CPT code: <UNIVERSE_SAMPLE_CPT_FIRST>`; `Report start: <Trend date (Universe sample)>`; `Cases: <SUM(UNIVERSE_SAMPLE_CASE_CNT)>`. Untick **Include command buttons**, OK.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM([UNIVERSE_SAMPLE_CASE_CNT])`, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Scheduled run type (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Double-click the title and type: **CPT code trend** *(bold, 12)*, then on the same line *click a count to open its records* *(size 9, grey)*

**Check step 6:** open **CPT trends**: it shows data. Save (**Ctrl+S**).

### Step 7: Sample

Add `04_Sample.sql` as in 2.2: drop it next to **Universe sample** and rename it **Sample**. Relationship (Universe sample field = Sample field): `UNIVERSE_SAMPLE_BTCH_ID` = `SAMPLE_SMPL_RUN_KEY` and `UNIVERSE_SAMPLE_CASE_KEY` = `SAMPLE_CASE_KEY`. In **Edit Relationship** click **Add more fields** until both pairs are there: without the batch pair a case that is in several batches is counted once for each.

Then add `24_Sample_exceptions.sql` the same way: drop it next to **Sample** and rename it **Sample exceptions**. Relationship (Sample field = Sample exceptions field): `SAMPLE_SMPL_RUN_KEY` = `SAMPLE_CHECKED_RUN_KEY` and `SAMPLE_CASE_KEY` = `SAMPLE_CHECKED_CASE_KEY`. It holds one row per sampled case: how many GRE exceptions it has, by type; 0 when it has none.

#### Calculated field: SAMPLE_RPT_PERIOD

Uses Sample.

```
[SAMPLE_RPT_RUN_TY] + ' ' + STR(YEAR([SAMPLE_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([SAMPLE_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([SAMPLE_RPT_START_DT])), 2) + ' to ' + STR(YEAR([SAMPLE_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([SAMPLE_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([SAMPLE_RPT_END_DT])), 2)
```

#### Calculated field: SAMPLE_AREA_GROUP

Uses Sample.

```
CASE [SAMPLE_FUNCTIONAL_AREA] WHEN 'DME' THEN 'OP PAC' WHEN 'HHC' THEN 'OP PAC' WHEN 'OP Medical' THEN 'Medical' WHEN 'IP Medical' THEN 'Medical' ELSE [SAMPLE_FUNCTIONAL_AREA] END
```

#### Calculated field: SAMPLE_OON_IND

Uses Sample.

```
IF [SAMPLE_NETWORK] = 'Out of network' THEN 1 ELSEIF NOT ISNULL([SAMPLE_NETWORK]) THEN 0 END
```

#### Calculated field: SAMPLE_NEEDS_CLINICAL_AUDITOR

Uses Sample.

```
IF [SAMPLE_DETERMINATION] = 'Denied' THEN 'Yes' ELSEIF NOT ISNULL([SAMPLE_DETERMINATION]) THEN 'No' END
```

#### Calculated field: SAMPLE_AUDITOR_TYPE

Uses Sample.

```
IF [SAMPLE_DETERMINATION] = 'Denied' THEN 'Clinical' ELSEIF NOT ISNULL([SAMPLE_DETERMINATION]) THEN 'Administrative' END
```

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

#### Calculated field: Case risk

Uses Sample exceptions only. The risk level of a sampled case, by the same priority as Record risk (Timeliness and Decision Making Errors are **Critical**, Data Validation Errors **High**, Compliance Flags **Medium** (requirement 2.04, in that priority order)), from the exception counts that `04_Sample.sql` brings with each case. A case whose exceptions fit none of these is Low.

```
IF [SAMPLE_TIMELINESS_CNT] >= 1 OR [SAMPLE_DECISION_CNT] >= 1 THEN 'Critical' ELSEIF [SAMPLE_VALIDATION_CNT] >= 1 THEN 'High' ELSEIF [SAMPLE_COMPLIANCE_CNT] >= 1 THEN 'Medium' ELSEIF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 'Low' ELSE 'No exceptions' END
```

#### Calculated field: Exceptions on the case

Uses Sample exceptions only. How many GRE exceptions the sampled case has in its batch; 0 when it has none.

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

#### Calculated field: Matches the search (Sample)

True when the authorization ID, member ID, name, CPT code, contract or request type contains what is typed in **Search**. An empty box keeps every row.

```
IFNULL([Search], '') = '' OR CONTAINS(UPPER(IFNULL(MIN([SAMPLE_CASE_KEY]), '') + ' ' + IFNULL(MIN([SAMPLE_CPT_LIST]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_AUTHZN_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_ID]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_FRST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_MBR_LAST_NM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CPT_PROC_CD]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_CNTRCT_NUM]), '') + ' ' + IFNULL(MIN([UNIVERSE_ODAG1_REQUEST_TYPE]), '')), UPPER(TRIM([Search])))
```

#### Calculated field: Share of sample

Uses Sample. Share of the sampled cases of the tile. Number format **Percentage**, 1 decimal.

```
SUM([SAMPLE_CASE_CNT]) / TOTAL(SUM([SAMPLE_CASE_CNT]))
```

#### Calculated field: Network and denial

Uses Sample. Splits the cases for the **Network** tile of the sample.

```
IF [SAMPLE_OON_IND] = 1 AND [SAMPLE_DETERMINATION] = 'Denied' THEN 'Out-of-network denial' ELSEIF [SAMPLE_OON_IND] = 1 THEN 'Other out of network' ELSE 'In network' END
```

#### Calculated field: Clinical auditor or not

Uses Sample. Splits the cases for the **Clinical auditor** tile.

```
IF [SAMPLE_NEEDS_CLINICAL_AUDITOR] = 'Yes' THEN 'Needs clinical auditor' ELSE 'No clinical auditor' END
```

#### Calculated field: Case has exceptions

Uses Sample exceptions. Splits the cases for the **Exceptions on the sample** tile.

```
IF [SAMPLE_EXCEPTION_CNT] >= 1 THEN 'With exceptions' ELSE 'No exceptions' END
```

#### Calculated field: Report to list (Sample)

Uses Universe ODAG1, Sample and Sample exceptions. Before a click the list shows the newest report; after a click it shows the report of the number you clicked.

```
MAX(IFNULL([SAMPLE_RPT_END_DT], #1900-01-01#)) = MAX({ EXCLUDE [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_START_DT], [SAMPLE_RPT_END_DT], [SAMPLE_SMPL_ORDER_NBR], [Case risk], [SAMPLE_CASE_KEY], [SAMPLE_FUNCTIONAL_AREA], [SAMPLE_DETERMINATION], [SAMPLE_PROCESSING], [SAMPLE_NETWORK], [Clinical auditor or not], [SAMPLE_CPT_LIST], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [SAMPLE_RSN_TXT], [SAMPLE_SMPL_RUN_KEY], [Record key (Sample)] : MAX(IFNULL([SAMPLE_RPT_END_DT], #1900-01-01#)) }) OR MIN({ EXCLUDE [SAMPLE_RPT_RUN_TY], [SAMPLE_RPT_START_DT], [SAMPLE_RPT_END_DT], [SAMPLE_SMPL_ORDER_NBR], [Case risk], [SAMPLE_CASE_KEY], [SAMPLE_FUNCTIONAL_AREA], [SAMPLE_DETERMINATION], [SAMPLE_PROCESSING], [SAMPLE_NETWORK], [Clinical auditor or not], [SAMPLE_CPT_LIST], [UNIVERSE_ODAG1_MBR_FRST_NM], [UNIVERSE_ODAG1_MBR_LAST_NM], [UNIVERSE_ODAG1_MBR_ID], [SAMPLE_RSN_TXT], [SAMPLE_SMPL_RUN_KEY], [Record key (Sample)] : COUNTD([Trend date (Sample)]) }) = 1
```

#### Sheet: All samples

Tables: Universe ODAG1, Sample, Sample exceptions. On **3 All samples**.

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
1. Double-click the title and type: **All samples** *(bold, 12)*, then on the same line *count = exceptions on the case* *(size 9, grey)*

#### Sheet: Exceptions on sampled cases

Tables: Universe ODAG1, GRE exceptions, Sample. On **3 All samples**.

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
1. Double-click the title and type: **Exceptions on sampled cases** *(bold, 12)*

#### Sheet: Sample KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(SAMPLE_CASE_CNT)`, `MAX(SAMPLE_TARGET_CNT)` (right-click the pill: **Measure > Maximum**), `Selected vs target`.
1. Right-click each header, **Edit Alias...**: `SUM(SAMPLE_CASE_CNT)` **Selected**, `MAX(SAMPLE_TARGET_CNT)` **Target**, `Selected vs target` **Vs target**.
1. Click **Text** on the Marks card, **...**, select all, font size **18**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Sample** *(bold, 12)*

#### Sheet: Sample determination KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample determination KPIs**.
1. **Rows:** `SAMPLE_DETERMINATION`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<SAMPLE_DETERMINATION>`; `Determination: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Determination** *(bold, 12)*

#### Sheet: Sample processing KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample processing KPIs**.
1. **Rows:** `SAMPLE_PROCESSING`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<SAMPLE_PROCESSING>`; `Standard or expedited: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Standard / expedited** *(bold, 12)*

#### Sheet: Sample network KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample network KPIs**.
1. **Rows:** `Network and denial`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Network and denial>`; `Network: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Network** *(bold, 12)*

#### Sheet: Sample auditor KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample auditor KPIs**.
1. **Rows:** `Clinical auditor or not`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Clinical auditor or not>`; `Clinical auditor: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Clinical auditor** *(bold, 12)*

#### Sheet: Sample area KPIs

Tables: Sample. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample area KPIs**.
1. **Rows:** `SAMPLE_FUNCTIONAL_AREA`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<SAMPLE_FUNCTIONAL_AREA>`; `Functional area: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Functional area** *(bold, 12)*

#### Sheet: Sample exception KPIs

Tables: Sample, Sample exceptions. On **4 Overview**, **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Sample exception KPIs**.
1. **Rows:** `Case has exceptions`.
1. On the Marks card choose **Text**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `Share of sample` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Click **Text** on the Marks card, **...**, and put both fields on one line: the count bold, size **12**, then three spaces and the share, size **9**, `#6b7690`, OK.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `<Case has exceptions>`; `Cases with exceptions: <SUM(SAMPLE_CASE_CNT)>`; `Share: <Share of sample>`. Untick **Include command buttons**, OK.
1. Right-click `Share of sample`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Cases with exceptions** *(bold, 12)*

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
1. Double-click the title and type: **Sample trend** *(bold, 12)*

#### Sheet: Overview samples

Tables: Universe ODAG1, Sample, Sample exceptions. On **4 Overview**.

1. Create a new worksheet and rename its tab **Overview samples**.
1. **Rows:** drag, in this order, `SAMPLE_RPT_RUN_TY`, `SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `Case risk`, `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `SAMPLE_PROCESSING`, `SAMPLE_NETWORK`, `Clinical auditor or not`, `SAMPLE_CPT_LIST`, `UNIVERSE_ODAG1_MBR_FRST_NM`, `UNIVERSE_ODAG1_MBR_LAST_NM`, `UNIVERSE_ODAG1_MBR_ID`, `SAMPLE_RSN_TXT`.
1. On the Marks card choose **Text**.
1. Drag `Case risk` onto **Color**.
1. Drag `Exceptions on the case` onto **Text**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `Record key (Sample)` onto **Detail**.
1. Drag `SUM(SAMPLE_CASE_CNT)` onto **Tooltip**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Sample detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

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

Tables: Universe ODAG1, Sample, Sample exceptions. On **7 Weekly sample**.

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
1. Double-click the title and type: **Case detail** *(bold, 12)*

#### Sheet: Exceptions of a case

Tables: Universe ODAG1, GRE exceptions, Sample. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Exceptions of a case**.
1. **Rows:** drag, in this order, `SAMPLE_SMPL_ORDER_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `SAMPLE_CASE_KEY`, `SAMPLE_FUNCTIONAL_AREA`, `SAMPLE_DETERMINATION`, `Record risk`, `GRE_EXCEPTION_SEVERITY`, `GRE_EXCEPTION_RULE_NM`, `GRE_EXCEPTION_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `SUM(GRE_EXCEPTION_CNT)` onto **Text**.
1. Drag `Record key (Sample)` onto **Detail**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `Matches the search (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `SAMPLE_SMPL_ORDER_NBR`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Ascending**, close.
1. Double-click the title and type: **Case exceptions** *(bold, 12)*

#### Dashboard: 3 All samples

Size **1600 x 1600**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **All samples** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **All samples**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Sample)` (Multiple values (dropdown)) on **All samples**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Sample)` (Multiple values (dropdown)) on **All samples**, titled **Report end** | 544 | 130 | 240 | 56 |
| Filter card `SAMPLE_SMPL_RUN_KEY` (Multiple values (dropdown)) on **All samples**, titled **Batch** | 804 | 130 | 240 | 56 |
| Parameter control **Reports shown** (Compact list) | 1064 | 130 | 240 | 56 |
| Parameter control **Search** (Type in) | 1324 | 130 | 240 | 56 |
| Filter card `SAMPLE_FUNCTIONAL_AREA` (Multiple values (dropdown)) on **All samples**, titled **Functional area** | 24 | 206 | 240 | 56 |
| Filter card `SAMPLE_AUDITOR_TYPE` (Multiple values (dropdown)) on **All samples**, titled **Auditor** | 284 | 206 | 240 | 56 |
| Filter card `SAMPLE_CASE_SELECTION_STAT` (Multiple values (dropdown)) on **All samples**, titled **Selection status** | 544 | 206 | 240 | 56 |
| Sheet **All samples** (Standard) | 24 | 282 | 1552 | 800 |
| Color legend **Case risk** of **All samples** | 24 | 1082 | 1552 | 54 |
| Sheet **Exceptions on sampled cases** (Standard) | 24 | 1156 | 1552 | 420 |

#### Dashboard: 4 Overview

Size **1600 x 4058**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Overview** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Text object: *ODAG1 data* | 24 | 130 | 200 | 56 |
| Filter card `Run type (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Run type** | 244 | 130 | 240 | 56 |
| Filter card `Report start (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report start** | 504 | 130 | 240 | 56 |
| Filter card `Report end (ODAG1)` (Single value (dropdown)) on **Universe KPIs**, titled **Report end** | 764 | 130 | 240 | 56 |
| Sheet **Universe KPIs** (Entire View) | 24 | 206 | 1552 | 130 |
| Sheet **Determination KPIs** (Entire View) | 24 | 356 | 504 | 160 |
| Sheet **Processing KPIs** (Entire View) | 548 | 356 | 504 | 160 |
| Sheet **Network KPIs** (Entire View) | 1072 | 356 | 504 | 160 |
| Sheet **Part B KPIs** (Entire View) | 24 | 536 | 504 | 160 |
| Sheet **Extension KPIs** (Entire View) | 548 | 536 | 504 | 160 |
| Sheet **Medical necessity KPIs** (Entire View) | 1072 | 536 | 504 | 160 |
| Text object: *GRE exceptions* | 24 | 716 | 200 | 56 |
| Filter card `Run type (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Run type** | 244 | 716 | 240 | 56 |
| Filter card `Report start (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report start** | 504 | 716 | 240 | 56 |
| Filter card `Report end (Exceptions)` (Single value (dropdown)) on **Risk KPIs**, titled **Report end** | 764 | 716 | 240 | 56 |
| Sheet **Risk KPIs** (Entire View) | 24 | 792 | 1028 | 170 |
| Sheet **Records by risk KPIs** (Entire View) | 1072 | 792 | 504 | 170 |
| Text object: *Sampling* | 24 | 982 | 200 | 56 |
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample KPIs**, titled **Run type** | 244 | 982 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report start** | 504 | 982 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample KPIs**, titled **Report end** | 764 | 982 | 240 | 56 |
| Sheet **Sample KPIs** (Entire View) | 24 | 1058 | 1552 | 130 |
| Sheet **Sample determination KPIs** (Entire View) | 24 | 1208 | 504 | 200 |
| Sheet **Sample processing KPIs** (Entire View) | 548 | 1208 | 504 | 200 |
| Sheet **Sample network KPIs** (Entire View) | 1072 | 1208 | 504 | 200 |
| Sheet **Sample auditor KPIs** (Entire View) | 24 | 1428 | 504 | 200 |
| Sheet **Sample area KPIs** (Entire View) | 548 | 1428 | 504 | 200 |
| Sheet **Sample exception KPIs** (Entire View) | 1072 | 1428 | 504 | 200 |
| Text object: *Trends* | 24 | 1648 | 200 | 56 |
| Parameter control **Trend by** (Compact list) | 244 | 1648 | 240 | 56 |
| Parameter control **Daily trend shows** (Compact list) | 504 | 1648 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 764 | 1648 | 240 | 56 |
| Sheet **Universe trends** (Entire View) | 24 | 1724 | 504 | 700 |
| Sheet **Risk trends** (Entire View) | 548 | 1724 | 504 | 700 |
| Sheet **Sample trends** (Entire View) | 1072 | 1724 | 504 | 700 |
| Color legend **Aberration (Universe)** of **Universe trends** | 24 | 2424 | 504 | 126 |
| Color legend **Risk level** of **Risk trends** | 548 | 2424 | 302 | 126 |
| Color legend **Aberration (Exceptions)** of **Risk trends** | 850 | 2424 | 202 | 126 |
| Color legend **Area group** of **Sample trends** | 1072 | 2424 | 252 | 126 |
| Color legend **Sample determination** of **Sample trends** | 1324 | 2424 | 252 | 126 |
| Text object: *Detail* | 24 | 2570 | 420 | 56 |
| Sheet **Overview records** (Standard) | 24 | 2646 | 1552 | 420 |
| Sheet **Overview exceptions** (Standard) | 24 | 3086 | 1552 | 400 |
| Color legend **Record risk** of **Overview exceptions** | 24 | 3486 | 1552 | 54 |
| Sheet **Overview samples** (Standard) | 24 | 3560 | 1552 | 400 |
| Color legend **Case risk** of **Overview samples** | 24 | 3960 | 1552 | 54 |

**Check step 7:** open **All samples**, **Exceptions on sampled cases**, **Sample KPIs**, **Sample determination KPIs**, **Sample processing KPIs**, **Sample network KPIs**, **Sample auditor KPIs**, **Sample area KPIs**, **Sample exception KPIs**, **Sample trends**, **Overview samples**, **Sample mix**, **Case list**, **Exceptions of a case**: each shows data. Open **3 All samples**: every item shows data. Open **4 Overview**: every item shows data. Save (**Ctrl+S**).

### Step 8: Universe sample issues

Add `06_Universe_risks_and_errors.sql` as in 2.2: drop it next to **Universe sample** and rename it **Universe sample issues**. Relationship (Universe sample field = Universe sample issues field): `UNIVERSE_SAMPLE_BTCH_ID` = `UNIVERSE_SAMPLE_ISSUE_BTCH_ID` and `UNIVERSE_SAMPLE_CASE_KEY` = `UNIVERSE_SAMPLE_ISSUE_CASE_KEY`. In **Edit Relationship** click **Add more fields** until both pairs are there: without the batch pair a case that is in several batches is counted once for each.

#### Calculated field: UNIVERSE_SAMPLE_ISSUE_TXT

Uses Universe sample issues. What is wrong with the record, from the number of the check.

```
CASE [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] WHEN 1 THEN 'Determination missing or not a known value' WHEN 2 THEN 'Issue description maps to no functional area' WHEN 3 THEN 'No procedure code' WHEN 4 THEN 'Servicing provider type is not PAR or Non par' WHEN 5 THEN 'Standard / expedited indicator is not S or E' WHEN 6 THEN 'Request date missing or not a date' WHEN 7 THEN 'Determination date missing or not a date' WHEN 8 THEN 'Determination date before the request date' WHEN 9 THEN 'Denial without the medical necessity indicator' WHEN 10 THEN 'Denial without a member written notification date' END
```

#### Calculated field: UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT

Uses Universe sample issues. Warning or Error, from the number of the check.

```
IF [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] = 2 OR [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] = 4 OR [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] = 9 OR [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] = 10 THEN 'Warning' ELSE 'Error' END
```

#### Calculated field: UNIVERSE_SAMPLE_ISSUE_COLUMN_NM

Uses Universe sample issues. The ODAG1 column the check reads.

```
CASE [UNIVERSE_SAMPLE_ISSUE_CHECK_NBR] WHEN 1 THEN 'AUTHZN_REQ_DETRMTN_TY' WHEN 2 THEN 'ISS_DESC' WHEN 3 THEN 'CPT_PROC_CD' WHEN 4 THEN 'SVC_PROV_TY' WHEN 5 THEN 'AUTHZN_REQ_STD_OR_EXPDT_IND' WHEN 6 THEN 'AUTHZN_REQ_DT' WHEN 7 THEN 'DETRMTN_NOTFTN_DT' WHEN 8 THEN 'DETRMTN_NOTFTN_DT' WHEN 9 THEN 'REQ_DENY_FOR_LACK_OF_MED_NECTY_IND' WHEN 10 THEN 'MBR_WRTN_NOTFTN_DT' END
```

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

#### Calculated field: Report to list (Universe sample)

Uses Selection, Universe sample. Before a click the list shows the newest report; after a click it shows the report of the number you clicked.

```
MAX(IFNULL([UNIVERSE_SAMPLE_RPT_END_DT], #1900-01-01#)) = MAX({ EXCLUDE [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_START_DT], [UNIVERSE_SAMPLE_RPT_END_DT], [UNIVERSE_SAMPLE_AUTHZN_ID], [UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM], [UNIVERSE_SAMPLE_FUNCTIONAL_AREA], [UNIVERSE_SAMPLE_DETERMINATION], [UNIVERSE_SAMPLE_PROCESSING], [UNIVERSE_SAMPLE_CPT_FIRST], [SAMPLE_SELECTION_SAMPLE_STATUS], [SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT], [SAMPLE_SELECTION_EXCLUSION_RSN_TXT], [UNIVERSE_SAMPLE_BTCH_ID], [UNIVERSE_SAMPLE_CASE_KEY] : MAX(IFNULL([UNIVERSE_SAMPLE_RPT_END_DT], #1900-01-01#)) }) OR MIN({ EXCLUDE [UNIVERSE_SAMPLE_RUN_TY], [UNIVERSE_SAMPLE_RPT_START_DT], [UNIVERSE_SAMPLE_RPT_END_DT], [UNIVERSE_SAMPLE_AUTHZN_ID], [UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM], [UNIVERSE_SAMPLE_FUNCTIONAL_AREA], [UNIVERSE_SAMPLE_DETERMINATION], [UNIVERSE_SAMPLE_PROCESSING], [UNIVERSE_SAMPLE_CPT_FIRST], [SAMPLE_SELECTION_SAMPLE_STATUS], [SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT], [SAMPLE_SELECTION_EXCLUSION_RSN_TXT], [UNIVERSE_SAMPLE_BTCH_ID], [UNIVERSE_SAMPLE_CASE_KEY] : COUNTD([Trend date (Universe sample)]) }) = 1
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
1. Double-click the title and type: **Universe to sample** *(bold, 12)*

#### Sheet: Sample vs universe

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Sample vs universe**.
1. **Columns:** drag, in this order, `Universe share`, `Sample share`, `Sample share minus universe share`.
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
1. Double-click the title and type: **Sample vs universe** *(bold, 12)*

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
1. Double-click the title and type: **Universe checks** *(bold, 12)*

#### Sheet: Top CPT codes

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Top CPT codes**.
1. **Columns:** `SUM(UNIVERSE_SAMPLE_CASE_CNT)`.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `UNIVERSE_SAMPLE_CPT_FIRST`.
1. On the Marks card choose **Bar**.
1. Drag `SAMPLE_SELECTION_SAMPLE_STATUS` onto **Color**.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `CPT code: <UNIVERSE_SAMPLE_CPT_FIRST>`; `Sample status: <SAMPLE_SELECTION_SAMPLE_STATUS>`; `Cases: <SUM(UNIVERSE_SAMPLE_CASE_CNT)>`. Untick **Include command buttons**, OK.
1. Drag `UNIVERSE_SAMPLE_CPT_FIRST` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM(IF [Newest report (Universe sample)] THEN [UNIVERSE_SAMPLE_CASE_CNT] ELSE 0 END)`, OK.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Universe sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Sort `UNIVERSE_SAMPLE_CPT_FIRST`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `SUM(UNIVERSE_SAMPLE_CASE_CNT)`, close.
1. Double-click each axis and type its title: `SUM(UNIVERSE_SAMPLE_CASE_CNT)` **Cases**.
1. Double-click the title and type: **Top 15 CPT codes** *(bold, 12)*, then on the same line *click a bar for its records* *(size 9, grey)*

#### Sheet: Universe sample records

Tables: Selection, Universe sample. On **8 Sample metrics and CPT trends**.

1. Create a new worksheet and rename its tab **Universe sample records**.
1. **Rows:** drag, in this order, `UNIVERSE_SAMPLE_RUN_TY`, `UNIVERSE_SAMPLE_RPT_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_SAMPLE_RPT_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `UNIVERSE_SAMPLE_AUTHZN_ID`, `UNIVERSE_SAMPLE_AUTHZN_REVSN_NUM` (if it turns green, right-click it: **Dimension**, then **Discrete**), `UNIVERSE_SAMPLE_FUNCTIONAL_AREA`, `UNIVERSE_SAMPLE_DETERMINATION`, `UNIVERSE_SAMPLE_PROCESSING`, `UNIVERSE_SAMPLE_CPT_FIRST`, `SAMPLE_SELECTION_SAMPLE_STATUS`, `SAMPLE_SELECTION_NOT_SELECTED_RSN_TXT`, `SAMPLE_SELECTION_EXCLUSION_RSN_TXT`.
1. On the Marks card choose **Text**.
1. Drag `SUM(UNIVERSE_SAMPLE_CASE_CNT)` onto **Text**.
1. Drag `UNIVERSE_SAMPLE_BTCH_ID` onto **Detail**.
1. Drag `UNIVERSE_SAMPLE_CASE_KEY` onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `UNIVERSE_SAMPLE_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list (Universe sample)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Record detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

**Check step 9:** open **Universe funnel**, **Sample vs universe**, **Engine checks**, **Top CPT codes**, **Universe sample records**: each shows data. Save (**Ctrl+S**).

### Step 10: Sampling runs

Add `02_Runs.sql` as in 2.2: drop it next to **Selection** and rename it **Sampling runs**. Relationship (Selection field = Sampling runs field): `SAMPLE_SELECTION_SMPL_RUN_ID` = `SAMPLING_RUN_SMPL_RUN_ID`.

#### Calculated field: SAMPLING_RUN_RPT_PERIOD

Uses Sampling runs.

```
[SAMPLING_RUN_RPT_RUN_TY] + ' ' + STR(YEAR([SAMPLING_RUN_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([SAMPLING_RUN_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([SAMPLING_RUN_RPT_START_DT])), 2) + ' to ' + STR(YEAR([SAMPLING_RUN_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([SAMPLING_RUN_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([SAMPLING_RUN_RPT_END_DT])), 2)
```

#### Calculated field: SAMPLING_RUN_DURATION_MIN

Uses Sampling runs.

```
DATEDIFF('second', [SAMPLING_RUN_START_DTTS], [SAMPLING_RUN_END_DTTS]) / 60
```

#### Calculated field: SAMPLING_RUN_WEEKDAY

Uses Sampling runs.

```
LEFT(DATENAME('weekday', [SAMPLING_RUN_START_DTTS]), 3)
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
1. Double-click the title and type: **Run trend** *(bold, 12)*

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

Size **1600 x 3960**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Sample metrics and CPT trends** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `UNIVERSE_SAMPLE_RUN_TY` (Single value (dropdown)) on **Universe funnel**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Universe sample)` (Single value (dropdown)) on **Universe funnel**, titled **Report end** | 544 | 130 | 240 | 56 |
| Parameter control **Trend by** (Compact list) | 804 | 130 | 240 | 56 |
| Parameter control **Alert threshold (% change)** (Slider) | 1064 | 130 | 240 | 56 |
| Sheet **Universe funnel** (Entire View) | 24 | 206 | 1552 | 440 |
| Color legend **Exclusion check** of **Universe funnel** | 24 | 646 | 1552 | 54 |
| Sheet **Sample vs universe** (Entire View) | 24 | 720 | 1552 | 820 |
| Color legend **Universe determination** of **Sample vs universe** | 24 | 1540 | 1552 | 54 |
| Sheet **Engine checks** (Standard) | 24 | 1614 | 1552 | 420 |
| Sheet **Top CPT codes** (Entire View) | 24 | 2054 | 500 | 520 |
| Color legend **Sample status** of **Top CPT codes** | 24 | 2574 | 500 | 72 |
| Sheet **CPT trends** (Standard) | 544 | 2054 | 1032 | 520 |
| Color legend **Universe case count** of **CPT trends** | 544 | 2574 | 1032 | 72 |
| Sheet **Run trends** (Entire View) | 24 | 2666 | 1552 | 560 |
| Color legend **Aberration (Runs)** of **Run trends** | 24 | 3226 | 1552 | 54 |
| Text object: *Detail* | 24 | 3300 | 420 | 56 |
| Sheet **Universe sample records** (Standard) | 24 | 3376 | 1552 | 560 |

**Check step 10:** open **Run trends**, **Run log**: each shows data. Open **8 Sample metrics and CPT trends**: every item shows data. Save (**Ctrl+S**).

### Step 11: Sampling run figures

Add `05_Run_figures.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Sampling run figures**. Relationship (Sampling runs field = Sampling run figures field): `SAMPLING_RUN_SMPL_RUN_ID` = `SAMPLING_RUN_FIGURE_SMPL_RUN_ID`.

Then add `19_Figure_cases.sql` the same way: drop it next to **Sampling run figures** and rename it **Figure cases**. Relationship, 2 pairs (Sampling run figures field = Figure cases field): `SAMPLING_RUN_FIGURE_SMPL_RUN_ID` = `FIGURE_CASE_SMPL_RUN_ID` and `SAMPLING_RUN_FIGURE_STAT_SEQ_NBR` = `FIGURE_CASE_STAT_SEQ_NBR`. It links each case to the number it counts in: picked cases to their area, left-out cases to their reason and cap.

#### Calculated field: Available

Uses Sampling run figures. Cases the area had to pick from.

```
SUM([SAMPLING_RUN_FIGURE_CANDIDATE_CNT])
```

#### Calculated field: Target

Uses Sampling run figures. Cases the area should get.

```
SUM([SAMPLING_RUN_FIGURE_TARGET_CNT])
```

#### Calculated field: Picked

Uses Sampling run figures. Cases the area got.

```
SUM([SAMPLING_RUN_FIGURE_SELECTED_CNT])
```

#### Calculated field: Limit

Uses Sampling run figures. Most cases the cap allows.

```
SUM([SAMPLING_RUN_FIGURE_LIMIT_CNT])
```

#### Calculated field: Blocked

Uses Sampling run figures. Picks the cap stopped.

```
SUM([SAMPLING_RUN_FIGURE_OVER_CNT])
```

#### Calculated field: Replaced

Uses Sampling run figures. Blocked picks filled by another case.

```
SUM([SAMPLING_RUN_FIGURE_REPLACED_CNT])
```

#### Calculated field: Cases

Uses Sampling run figures. Cases left out for this reason.

```
SUM([SAMPLING_RUN_FIGURE_CASE_CNT])
```

#### Calculated field: Area

Uses Sampling run figures. The area name, parts split by a slash.

```
[SAMPLING_RUN_FIGURE_LABEL]
```

#### Calculated field: Cap

Uses Sampling run figures. The cap, in the words of its sampling rule.

```
[SAMPLING_RUN_FIGURE_LABEL]
```

#### Calculated field: Reason

Uses Sampling run figures. Why cases were left out: the exclusion rule, or a short reason.

```
[SAMPLING_RUN_FIGURE_LABEL]
```

#### Calculated field: Applies to

Uses Sampling run figures. Whole sample, or the area for caps that count each area on its own.

```
[SAMPLING_RUN_FIGURE_AREA]
```

#### Calculated field: Not filled

Uses Sampling run figures. Blocked picks with no other case in the area. Top-up, if on, fills these from any area.

```
SUM([SAMPLING_RUN_FIGURE_OVER_CNT]) - SUM([SAMPLING_RUN_FIGURE_REPLACED_CNT])
```

#### Calculated field: Difference

Uses Sampling run figures. Picked minus target. Below 0 the area is short; above 0 it got top-up cases.

```
SUM([SAMPLING_RUN_FIGURE_SELECTED_CNT]) - SUM([SAMPLING_RUN_FIGURE_TARGET_CNT])
```

#### Sheet: Target vs picked

Tables: Sample, Sampling run figures. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Target vs picked**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Area`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLING_RUN_FIGURE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Available`, `Target`, `Picked`, `Difference`.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `SAMPLING_RUN_FIGURE_KIND` onto **Filters**, tick only **Leaf bucket**, OK.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Target vs picked** *(bold, 12)*

#### Sheet: Cases left out

Tables: Sample, Sampling run figures. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Cases left out**.
1. **Columns:** `Measure Names`.
1. **Rows:** `Reason`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLING_RUN_FIGURE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Cases`.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `SAMPLING_RUN_FIGURE_KIND` onto **Filters**, tick only **EXCLUSION**, **NOT_PICKED**, OK.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Sort `Reason`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `Cases`, close.
1. Double-click the title and type: **Cases left out** *(bold, 12)*

#### Sheet: Caps

Tables: Sample, Sampling run figures. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Caps**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `Cap`, `Applies to`.
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `SAMPLING_RUN_FIGURE_RPT_RUN_TY` onto **Detail**.
1. Drag `SAMPLE_SMPL_RUN_KEY` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Limit`, `Blocked`, `Replaced`, `Not filled`.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `SAMPLING_RUN_FIGURE_KIND` onto **Filters**, tick only **CAP**, OK.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Caps** *(bold, 12)*

#### Sheet: Figure cases

Tables: Figure cases, Sample, Sampling run figures. On **7 Weekly sample**.

1. Create a new worksheet and rename its tab **Figure cases**.
1. **Rows:** drag, in this order, `FIGURE_CASE_AUTHZN_ID`, `FIGURE_CASE_REVSN_NUM`, `FIGURE_CASE_AREA`, `FIGURE_CASE_STATUS`, `FIGURE_CASE_REASON`.
1. On the Marks card choose **Text**.
1. Drag `MIN(FIGURE_CASE_RANK)` (right-click the pill: **Measure > Minimum**) onto **Text**.
1. Drag `FIGURE_CASE_CASE_KEY` onto **Detail**.
1. Drag `FIGURE_CASE_RUN_KEY` onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `SAMPLING_RUN_FIGURE_RUN_CURR_IND` onto **Filters**, tick only **1**, OK.
1. Drag `SAMPLE_RPT_RUN_TY` onto **Filters**, tick only **Weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report start (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report end (Sample)` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Report to show (Sample)` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Cases behind the number** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Dashboard: 7 Weekly sample

Size **1600 x 3786**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Weekly sample** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `SAMPLE_RPT_RUN_TY` (Single value (dropdown)) on **Sample mix**, titled **Run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Sample)` (Single value (dropdown)) on **Sample mix**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Sample)` (Single value (dropdown)) on **Sample mix**, titled **Report end** | 544 | 130 | 240 | 56 |
| Parameter control **Color bars by** (Compact list) | 804 | 130 | 240 | 56 |
| Sheet **Sample KPIs** (Entire View) | 24 | 206 | 1552 | 130 |
| Sheet **Sample determination KPIs** (Entire View) | 24 | 356 | 504 | 200 |
| Sheet **Sample processing KPIs** (Entire View) | 548 | 356 | 504 | 200 |
| Sheet **Sample network KPIs** (Entire View) | 1072 | 356 | 504 | 200 |
| Sheet **Sample auditor KPIs** (Entire View) | 24 | 576 | 504 | 200 |
| Sheet **Sample area KPIs** (Entire View) | 548 | 576 | 504 | 200 |
| Sheet **Sample exception KPIs** (Entire View) | 1072 | 576 | 504 | 200 |
| Sheet **Sample mix** (Entire View) | 24 | 796 | 1552 | 440 |
| Color legend **Bar color** of **Sample mix** | 24 | 1236 | 1552 | 54 |
| Sheet **Target vs picked** (Standard) | 24 | 1310 | 764 | 480 |
| Sheet **Cases left out** (Standard) | 808 | 1310 | 768 | 480 |
| Sheet **Caps** (Standard) | 24 | 1810 | 1552 | 360 |
| Sheet **Figure cases** (Standard) | 24 | 2190 | 1552 | 440 |
| Text object: *Detail* | 24 | 2650 | 420 | 56 |
| Filter card `SAMPLE_FUNCTIONAL_AREA` (Multiple values (dropdown)) on **Case list**, titled **Functional area** | 24 | 2726 | 240 | 56 |
| Filter card `SAMPLE_DETERMINATION` (Multiple values (dropdown)) on **Case list**, titled **Determination** | 284 | 2726 | 240 | 56 |
| Filter card `SAMPLE_AUDITOR_TYPE` (Multiple values (dropdown)) on **Case list**, titled **Auditor** | 544 | 2726 | 240 | 56 |
| Parameter control **Search** (Type in) | 804 | 2726 | 240 | 56 |
| Sheet **Case list** (Standard) | 24 | 2802 | 1552 | 560 |
| Sheet **Exceptions of a case** (Standard) | 24 | 3382 | 1552 | 380 |

**Check step 11:** open **Target vs picked**, **Cases left out**, **Caps**, **Figure cases**: each shows data. Open **7 Weekly sample**: every item shows data. Save (**Ctrl+S**).

### Step 12: Request batches

Add `09_Batches.sql` as in 2.2: drop it next to **Sampling runs** and rename it **Request batches**. Relationship (Sampling runs field = Request batches field): `SAMPLING_RUN_SMPL_RUN_ID` = `REQUEST_BATCH_SMPL_RUN_ID`.

#### Calculated field: REQUEST_BATCH_RPT_PERIOD

Uses Request batches.

```
[REQUEST_BATCH_RPT_RUN_TY] + ' ' + STR(YEAR([REQUEST_BATCH_RPT_START_DT])) + '-' + RIGHT('0' + STR(MONTH([REQUEST_BATCH_RPT_START_DT])), 2) + '-' + RIGHT('0' + STR(DAY([REQUEST_BATCH_RPT_START_DT])), 2) + ' to ' + STR(YEAR([REQUEST_BATCH_RPT_END_DT])) + '-' + RIGHT('0' + STR(MONTH([REQUEST_BATCH_RPT_END_DT])), 2) + '-' + RIGHT('0' + STR(DAY([REQUEST_BATCH_RPT_END_DT])), 2)
```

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
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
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
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `SAMPLING_REVALIDATION_RUN_TY` onto **Filters**, tick only **Weekly**, OK.
1. Double-click the title and type: **Revalidation and sign-off** *(bold, 12)*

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
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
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
| Universe reports | `UNIVERSE_ODAG1_REPORT_BTCH_ID` | ODAG1 report rows |
| GRE exceptions | `GRE_EXCEPTION_RUN_KEY` | GRE exception rows |
| Exception reports | `GRE_EXCEPTION_REPORT_RUN_KEY` | GRE exception report rows |
| GRE results | `GRE_RESULT_RUN_KEY` | GRE result rows |
| GRE rule audit | `GRE_RUN_KEY` | GRE run rows |
| GRE rules | `GRE_RULE_ID` | GRE rule rows |
| Universe sample | `UNIVERSE_SAMPLE_BTCH_ID` | Universe sample rows |
| Universe sample | `UNIVERSE_SAMPLE_CPT_FIRST` | Universe sample rows with a CPT code |
| Sample | `SAMPLE_SMPL_RUN_KEY` | Sample rows |
| Sample exceptions | `SAMPLE_CHECKED_RUN_KEY` | Sample exception rows |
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

#### Dashboard: 9 Operations and configuration

Size **1600 x 3538**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Operations and configuration** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `SAMPLING_RUN_RPT_RUN_TY` (Single value (dropdown)) on **Run log**, titled **Sampling run type** | 24 | 130 | 240 | 56 |
| Filter card `Report start (Runs)` (Single value (dropdown)) on **Run log**, titled **Report start** | 284 | 130 | 240 | 56 |
| Filter card `Report end (Runs)` (Single value (dropdown)) on **Run log**, titled **Report end** | 544 | 130 | 240 | 56 |
| Parameter control **Delivery deadline hour (Friday, CT)** (Slider) | 804 | 130 | 240 | 56 |
| Sheet **Run log** (Standard) | 24 | 206 | 1552 | 420 |
| Filter card `Run type (GRE runs)` (Single value (dropdown)) on **GRE run log**, titled **GRE run type** | 24 | 646 | 240 | 56 |
| Sheet **GRE run log** (Standard) | 24 | 722 | 1552 | 380 |
| Filter card `REQUEST_BATCH_RPT_RUN_TY` (Single value (dropdown)) on **Batches**, titled **Batch run type** | 24 | 1122 | 240 | 56 |
| Filter card `Report start (Batches)` (Single value (dropdown)) on **Batches**, titled **Report start** | 284 | 1122 | 240 | 56 |
| Filter card `Report end (Batches)` (Single value (dropdown)) on **Batches**, titled **Report end** | 544 | 1122 | 240 | 56 |
| Sheet **Batches** (Standard) | 24 | 1198 | 1552 | 380 |
| Filter card `SAMPLING_REVALIDATION_RUN_TY` (Single value (dropdown)) on **Revalidation**, titled **Revalidation run type** | 24 | 1598 | 240 | 56 |
| Sheet **Revalidation** (Standard) | 24 | 1674 | 1552 | 340 |
| Sheet **Refinement** (Standard) | 24 | 2034 | 1552 | 340 |
| Sheet **Sampling rules** (Standard) | 24 | 2394 | 1552 | 560 |
| Sheet **Data check** (Standard) | 24 | 2974 | 1552 | 540 |

**Check step 15:** open **Refinement**, **Data check**: each shows data. Open **9 Operations and configuration**: every item shows data. Save (**Ctrl+S**).

### Step 16: Run type comparison

This goes in **its own data source**, because one row compares two reports. **Data > New Data Source > Teradata**, sign in as in 2.1, add these 3 tables (paste the file into **New Custom SQL**, **OK**, rename the table, set its relationship) and rename the data source **ODAG1 Run type comparison** (top left). Make it an extract the same way as in step 1. Pick it at the top of the Data pane before you create the fields and sheets of this step.

| Step | File | Rename to | Drag onto | Relationship (left = right) |
|---|---|---|---|---|
| 1 | `18_Compared_records.sql` | Compared records | the empty canvas | none, first table |
| 2 | `20_Compared_exceptions.sql` | Compared exceptions | Compared records | `RUN_TYPE_COMPARE_PAIR` = `RUN_TYPE_COMPARE_EXC_PAIR` and `RUN_TYPE_COMPARE_LATER_BTCH_ID` = `RUN_TYPE_COMPARE_EXC_LATER_BTCH_ID` and `RUN_TYPE_COMPARE_RECORD_KEY` = `RUN_TYPE_COMPARE_EXC_RECORD_KEY` |
| 3 | `21_Compared_rules.sql` | Compared rules | Compared exceptions | `RUN_TYPE_COMPARE_RULE_ID` = `RUN_TYPE_COMPARE_RULE_KEY` |

The three tables are linked by relationships (logical joins), and Tableau works out the outcomes:

- **Compared records**: one row per record in each pair of reports, with its earlier and later determination.
- **Compared exceptions**: one row per record and rule it failed, with whether it failed in the earlier report, the later report or both, and whether the rule ran on the later report, so an exception is called fixed only when its rule ran again.
- **Compared rules**: the DGR number and severity of each rule.

The **ODAG1 Run type comparison** data source compares each weekly or monthly report with the earlier reports of the same dates (daily to weekly, daily to monthly, weekly to monthly), record by record and rule by rule, over the last 13 months:

- **Fixed**: the record failed the rule in the earlier report and passes it in the later one.
- **Still open**: it fails the same rule in both.
- **New in later report**: it fails the rule only in the later report.
- **Not in later report**: the record itself is missing from the later report, so nobody can say it was fixed.
- **Rule not run**: the rule did not run on the later report.

When a date was sent several times, the batch loaded last counts. A weekly report that crosses a month end is compared with both months: its records count in a month only when that monthly report has them too.

#### Calculated field: RUN_TYPE_COMPARE_ROW_KIND

Uses Compared records and Compared exceptions. An exception of the comparison, or a record without one.

```
IF [RUN_TYPE_COMPARE_EXC_EARLIER_IND] + [RUN_TYPE_COMPARE_EXC_LATER_IND] >= 1 AND ([RUN_TYPE_COMPARE_EXC_INSIDE_IND] = 1 OR [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1) THEN 'Exception' ELSE 'Record' END
```

#### Calculated field: RUN_TYPE_COMPARE_RECORD_KIND

Uses Compared records. **Exception only** marks a record that has an exception but is not in the ODAG1 data.

```
IF [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] + [RUN_TYPE_COMPARE_LATER_RECORD_CNT] >= 1 THEN 'Record' ELSE 'Exception only' END
```

#### Calculated field: RUN_TYPE_COMPARE_RECORD_OUTCOME

Uses Compared records. What happened to the record in the later report.

```
IF [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] = 1 AND [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 0 THEN 'Not in later report' ELSEIF [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] = 0 AND [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1 THEN 'Added in later report' ELSEIF [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1 AND [RUN_TYPE_COMPARE_EARLIER_DETERMINATION] = [RUN_TYPE_COMPARE_LATER_DETERMINATION] THEN 'Same decision' ELSEIF [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1 THEN 'Decision changed' END
```

#### Calculated field: RUN_TYPE_COMPARE_EXCEPTION_OUTCOME

Uses Compared records and Compared exceptions. What happened to the exception in the later report.

```
IF [RUN_TYPE_COMPARE_ROW_KIND] = 'Record' THEN NULL ELSEIF [RUN_TYPE_COMPARE_EXC_EARLIER_IND] = 1 AND [RUN_TYPE_COMPARE_EXC_LATER_IND] = 1 THEN 'Still open' ELSEIF [RUN_TYPE_COMPARE_EXC_LATER_IND] = 1 THEN 'New in later report' ELSEIF [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 0 THEN 'Not in later report' ELSEIF [RUN_TYPE_COMPARE_RULE_RUN_IND] = 0 THEN 'Rule not run' ELSE 'Fixed' END
```

#### Calculated field: RUN_TYPE_COMPARE_RISK_CATEGORY

Uses Compared records, Compared exceptions and Compared rules. Worked out from the severity, the rule name and the element.

```
IF [RUN_TYPE_COMPARE_ROW_KIND] = 'Record' THEN NULL ELSEIF CONTAINS([RUN_TYPE_COMPARE_SEVERITY], 'TIMELI') THEN 'Timeliness' ELSEIF CONTAINS(UPPER([RUN_TYPE_COMPARE_RULE_NM]), 'DECISION') OR CONTAINS(UPPER([RUN_TYPE_COMPARE_RULE_NM]), 'DETERMINATION') OR CONTAINS(UPPER([RUN_TYPE_COMPARE_ELEMENT_NAME]), 'DECISION') OR CONTAINS(UPPER([RUN_TYPE_COMPARE_ELEMENT_NAME]), 'DETERMINATION') OR CONTAINS(UPPER([RUN_TYPE_COMPARE_ELEMENT_NAME]), 'DETRMTN') THEN 'Decision Making Error' ELSEIF CONTAINS([RUN_TYPE_COMPARE_SEVERITY], 'VALIDATION') THEN 'Data Validation Error' ELSEIF CONTAINS([RUN_TYPE_COMPARE_SEVERITY], 'COMPLIANCE') THEN 'Compliance Flag' ELSE 'Other' END
```

#### Calculated field: RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT

Uses Compared records and Compared exceptions. 1 when the record failed the rule in an earlier report.

```
IF [RUN_TYPE_COMPARE_EXC_EARLIER_IND] = 1 AND ([RUN_TYPE_COMPARE_EXC_INSIDE_IND] = 1 OR [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1) THEN 1 ELSE 0 END
```

#### Calculated field: RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT

Uses Compared records and Compared exceptions. 1 when the record failed the rule in the later report.

```
IF [RUN_TYPE_COMPARE_EXC_LATER_IND] = 1 AND ([RUN_TYPE_COMPARE_EXC_INSIDE_IND] = 1 OR [RUN_TYPE_COMPARE_LATER_RECORD_CNT] = 1) THEN 1 ELSE 0 END
```

#### Calculated field: RUN_TYPE_COMPARE_PERIOD

Uses Compared records.

```
RIGHT('0' + STR(MONTH([RUN_TYPE_COMPARE_START_DT])), 2) + '/' + RIGHT('0' + STR(DAY([RUN_TYPE_COMPARE_START_DT])), 2) + '/' + STR(YEAR([RUN_TYPE_COMPARE_START_DT])) + ' to ' + RIGHT('0' + STR(MONTH([RUN_TYPE_COMPARE_END_DT])), 2) + '/' + RIGHT('0' + STR(DAY([RUN_TYPE_COMPARE_END_DT])), 2) + '/' + STR(YEAR([RUN_TYPE_COMPARE_END_DT]))
```

#### Calculated field: RUN_TYPE_COMPARE_RISK_LEVEL

Uses Compared records, Compared exceptions and Compared rules.

```
CASE [RUN_TYPE_COMPARE_RISK_CATEGORY] WHEN 'Timeliness' THEN 'Critical' WHEN 'Decision Making Error' THEN 'Critical' WHEN 'Data Validation Error' THEN 'High' WHEN 'Compliance Flag' THEN 'Medium' WHEN 'Other' THEN 'Low' END
```

#### Calculated field: Records

Uses Compared records. Records in the earlier or the later report, whichever is there.

```
SUM(IF [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] >= [RUN_TYPE_COMPARE_LATER_RECORD_CNT] THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] ELSE [RUN_TYPE_COMPARE_LATER_RECORD_CNT] END)
```

#### Calculated field: Exceptions

Uses Compared records and Compared exceptions. Exceptions in the earlier or the later report, whichever is there.

```
SUM(IF [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] >= [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] ELSE [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] END)
```

#### Calculated field: Record difference

Uses Compared records. Later report minus earlier reports.

```
SUM([RUN_TYPE_COMPARE_LATER_RECORD_CNT]) - SUM([RUN_TYPE_COMPARE_EARLIER_RECORD_CNT])
```

#### Calculated field: Exceptions per 100 records (earlier)

Uses Compared records and Compared exceptions.

```
SUM([RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT]) * 100 / SUM([RUN_TYPE_COMPARE_EARLIER_RECORD_CNT])
```

#### Calculated field: Exceptions per 100 records (later)

Uses Compared records and Compared exceptions.

```
SUM([RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT]) * 100 / SUM([RUN_TYPE_COMPARE_LATER_RECORD_CNT])
```

#### Calculated field: Fixed %

Uses Compared records and Compared exceptions. Fixed exceptions out of all exceptions of the earlier reports. Number format **Percentage**, 1 decimal.

```
SUM(IF [RUN_TYPE_COMPARE_EXCEPTION_OUTCOME] = 'Fixed' THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] ELSE 0 END) / SUM([RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT])
```

#### Calculated field: Records or exceptions

Uses Compared records and Compared exceptions. The number shown beside each row of the list.

```
IF [Calculation_202] >= 1 THEN [Calculation_202] ELSE [Calculation_201] END
```

#### Calculated field: Newest later report

Uses Compared records. Opens the page on the newest later report.

```
MIN(IF [RUN_TYPE_COMPARE_END_DT] = { MAX([RUN_TYPE_COMPARE_END_DT]) } THEN 1 ELSE 0 END) = 1
```

#### Calculated field: First 1,000 rows

Uses . Keeps a records list quick to open. Set **Compute Using** to **Table (down)** on the sheet.

```
INDEX() <= 1000
```

#### Calculated field: Report to list

Uses Compared records, Compared exceptions and Compared rules. Before a click the list shows the newest later report; after a click it shows the report of the number you clicked.

```
MIN([RUN_TYPE_COMPARE_END_DT]) = MIN({ EXCLUDE [RUN_TYPE_COMPARE_ROW_KIND], [RUN_TYPE_COMPARE_START_DT], [RUN_TYPE_COMPARE_END_DT], [RUN_TYPE_COMPARE_AUTHZN_ID], [RUN_TYPE_COMPARE_REVSN_NUM], [RUN_TYPE_COMPARE_SERVICE_AREA], [RUN_TYPE_COMPARE_EARLIER_DETERMINATION], [RUN_TYPE_COMPARE_LATER_DETERMINATION], [RUN_TYPE_COMPARE_RECORD_OUTCOME], [RUN_TYPE_COMPARE_EXCEPTION_OUTCOME], [RUN_TYPE_COMPARE_RISK_LEVEL], [RUN_TYPE_COMPARE_RISK_CATEGORY], [RUN_TYPE_COMPARE_DGR_NBR], [RUN_TYPE_COMPARE_RULE_NM], [RUN_TYPE_COMPARE_ELEMENT_NAME], [RUN_TYPE_COMPARE_PAIR], [RUN_TYPE_COMPARE_LATER_BTCH_ID], [RUN_TYPE_COMPARE_RECORD_KEY], [RUN_TYPE_COMPARE_RULE_ID] : MAX([RUN_TYPE_COMPARE_END_DT]) })
```

#### Calculated field: Daily records

Uses Compared records. A record is counted once, even when several daily or weekly reports of the period have it. Empty when the period has no daily report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] END))
```

#### Calculated field: Weekly records

Uses Compared records. A record is counted once, even when several daily or weekly reports of the period have it. Empty when the period has no weekly report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] END))
```

#### Calculated field: Monthly records

Uses Compared records. A record is counted once, even when several daily or weekly reports of the period have it. Empty when the period has no monthly report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] END))
```

#### Calculated field: Weekly vs daily records

Uses Compared records. Weekly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Weekly records] - [Daily records]
```

#### Calculated field: Monthly vs daily records

Uses Compared records. Monthly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly records] - [Daily records]
```

#### Calculated field: Monthly vs weekly records

Uses Compared records. Monthly count minus the weekly count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly records] - [Weekly records]
```

#### Calculated field: Daily exceptions

Uses Compared records and Compared exceptions. The same record failing the same rule is counted once, even when several reports of the period have it. Empty when the period has no daily report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] END)) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] END)) END))
```

#### Calculated field: Weekly exceptions

Uses Compared records and Compared exceptions. The same record failing the same rule is counted once, even when several reports of the period have it. Empty when the period has no weekly report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] END)) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] END)) END))
```

#### Calculated field: Monthly exceptions

Uses Compared records and Compared exceptions. The same record failing the same rule is counted once, even when several reports of the period have it. Empty when the period has no monthly report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] END)) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN 1 ELSE 0 END) >= 1 THEN ZN(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] END)) END))
```

#### Calculated field: Weekly vs daily exceptions

Uses Compared records and Compared exceptions. Weekly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Weekly exceptions] - [Daily exceptions]
```

#### Calculated field: Monthly vs daily exceptions

Uses Compared records and Compared exceptions. Monthly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly exceptions] - [Daily exceptions]
```

#### Calculated field: Monthly vs weekly exceptions

Uses Compared records and Compared exceptions. Monthly count minus the weekly count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly exceptions] - [Weekly exceptions]
```

#### Calculated field: Daily records with exceptions

Uses Compared records and Compared exceptions. A record is counted once, however many rules it failed. Empty when the period has no daily report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' AND [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' AND [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END))
```

#### Calculated field: Weekly records with exceptions

Uses Compared records and Compared exceptions. A record is counted once, however many rules it failed. Empty when the period has no weekly report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' AND [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' AND [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END))
```

#### Calculated field: Monthly records with exceptions

Uses Compared records and Compared exceptions. A record is counted once, however many rules it failed. Empty when the period has no monthly report.

```
IFNULL((IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' AND [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END), (IF SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN 1 ELSE 0 END) >= 1 THEN COUNTD(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' AND [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] = 1 THEN [RUN_TYPE_COMPARE_RECORD_KEY] END) END))
```

#### Calculated field: Weekly vs daily records with exceptions

Uses Compared records and Compared exceptions. Weekly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Weekly records with exceptions] - [Daily records with exceptions]
```

#### Calculated field: Monthly vs daily records with exceptions

Uses Compared records and Compared exceptions. Monthly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly records with exceptions] - [Daily records with exceptions]
```

#### Calculated field: Monthly vs weekly records with exceptions

Uses Compared records and Compared exceptions. Monthly count minus the weekly count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly records with exceptions] - [Weekly records with exceptions]
```

#### Calculated field: Daily denied records

Uses Compared records. Records whose determination is Denied, each counted once. Empty when the period has no daily report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN (IF [RUN_TYPE_COMPARE_EARLIER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] ELSE 0 END) END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN (IF [RUN_TYPE_COMPARE_EARLIER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] ELSE 0 END) END))
```

#### Calculated field: Weekly denied records

Uses Compared records. Records whose determination is Denied, each counted once. Empty when the period has no weekly report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to weekly' THEN (IF [RUN_TYPE_COMPARE_LATER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] ELSE 0 END) END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN (IF [RUN_TYPE_COMPARE_EARLIER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_EARLIER_RECORD_CNT] ELSE 0 END) END))
```

#### Calculated field: Monthly denied records

Uses Compared records. Records whose determination is Denied, each counted once. Empty when the period has no monthly report.

```
IFNULL(SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Daily to monthly' THEN (IF [RUN_TYPE_COMPARE_LATER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] ELSE 0 END) END), SUM(IF [RUN_TYPE_COMPARE_PAIR] = 'Weekly to monthly' THEN (IF [RUN_TYPE_COMPARE_LATER_DETERMINATION] = 'Denied' THEN [RUN_TYPE_COMPARE_LATER_RECORD_CNT] ELSE 0 END) END))
```

#### Calculated field: Weekly vs daily denied records

Uses Compared records. Weekly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Weekly denied records] - [Daily denied records]
```

#### Calculated field: Monthly vs daily denied records

Uses Compared records. Monthly count minus the daily count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly denied records] - [Daily denied records]
```

#### Calculated field: Monthly vs weekly denied records

Uses Compared records. Monthly count minus the weekly count of the same dates. Number format **+#,##0;-#,##0**.

```
[Monthly denied records] - [Weekly denied records]
```

#### Sheet: Comparison KPIs

Tables: Compared records, Compared exceptions. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Comparison KPIs**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(RUN_TYPE_COMPARE_EARLIER_RECORD_CNT)`, `SUM(RUN_TYPE_COMPARE_LATER_RECORD_CNT)`, `Record difference`, `SUM(RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT)`, `SUM(RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT)`, `Exceptions per 100 records (earlier)`, `Exceptions per 100 records (later)`, `Fixed %`.
1. Right-click each header, **Edit Alias...**: `SUM(RUN_TYPE_COMPARE_EARLIER_RECORD_CNT)` **Records, earlier**, `SUM(RUN_TYPE_COMPARE_LATER_RECORD_CNT)` **Records, later**, `Record difference` **Difference**, `SUM(RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT)` **Exceptions, earlier**, `SUM(RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT)` **Exceptions, later**, `Exceptions per 100 records (earlier)` **Per 100 records, earlier**, `Exceptions per 100 records (later)` **Per 100 records, later**, `Fixed %` **Fixed**.
1. Click **Text** on the Marks card, **...**, select all, font size **16**, **bold**, OK. Set **Fit** (toolbar) to **Entire View**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Earlier vs later report** *(bold, 12)*

#### Sheet: Exceptions by outcome

Tables: Compared records, Compared exceptions. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Exceptions by outcome**.
1. **Columns:** `Exceptions`.
1. **Rows:** `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME`.
1. On the Marks card choose **Bar**.
1. Drag `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME` onto **Color**.
1. Drag `Exceptions` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_ROW_KIND` onto **Filters**, tick only **Exception**, OK.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `Exceptions` **Exceptions**.
1. Double-click the title and type: **Exception outcome** *(bold, 12)*

#### Sheet: Records by outcome

Tables: Compared records. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Records by outcome**.
1. **Columns:** `Records`.
1. **Rows:** `RUN_TYPE_COMPARE_RECORD_OUTCOME`.
1. On the Marks card choose **Bar**.
1. Drag `RUN_TYPE_COMPARE_RECORD_OUTCOME` onto **Color**.
1. Drag `Records` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KIND` onto **Filters**, tick only **Record**, OK.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Double-click each axis and type its title: `Records` **Records**.
1. Double-click the title and type: **Record outcome** *(bold, 12)*

#### Sheet: Records earlier and later

Tables: Compared records. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Records earlier and later**.
1. **Columns:** `RUN_TYPE_COMPARE_START_DT` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** `Measure Values`.
1. On the Marks card choose **Line**.
1. Drag `Measure Names` onto **Color**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Click **Color** on the Marks card, **Effects > Markers**, and pick the second one, so every report is a dot.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `SUM(RUN_TYPE_COMPARE_EARLIER_RECORD_CNT)`, `SUM(RUN_TYPE_COMPARE_LATER_RECORD_CNT)`.
1. Right-click each header, **Edit Alias...**: `SUM(RUN_TYPE_COMPARE_EARLIER_RECORD_CNT)` **Records, earlier**, `SUM(RUN_TYPE_COMPARE_LATER_RECORD_CNT)` **Records, later**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Double-click each axis and type its title: `RUN_TYPE_COMPARE_START_DT` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Record counts** *(bold, 12)*

#### Sheet: Exceptions per 100 records

Tables: Compared records, Compared exceptions. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Exceptions per 100 records**.
1. **Columns:** `RUN_TYPE_COMPARE_START_DT` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** `Measure Values`.
1. On the Marks card choose **Line**.
1. Drag `Measure Names` onto **Color**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Click **Color** on the Marks card, **Effects > Markers**, and pick the second one, so every report is a dot.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Exceptions per 100 records (earlier)`, `Exceptions per 100 records (later)`.
1. Right-click each header, **Edit Alias...**: `Exceptions per 100 records (earlier)` **Per 100 records, earlier**, `Exceptions per 100 records (later)` **Per 100 records, later**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Double-click each axis and type its title: `RUN_TYPE_COMPARE_START_DT` **Report start date**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Exceptions per 100 records** *(bold, 12)*

#### Sheet: Fixed exceptions trend

Tables: Compared records, Compared exceptions. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Fixed exceptions trend**.
1. **Columns:** `RUN_TYPE_COMPARE_START_DT` (right-click the pill: the second **Day**, so it is green and continuous).
1. **Rows:** `Fixed %`.
1. On the Marks card choose **Line**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Click **Color** on the Marks card, **Effects > Markers**, and pick the second one, so every report is a dot.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Double-click each axis and type its title: `RUN_TYPE_COMPARE_START_DT` **Report start date**, `Fixed %` **Fixed %**. Right-click the date axis, **Format > Scale > Dates**, and type `mm/dd/yy`.
1. Double-click the title and type: **Fixed %** *(bold, 12)*, then on the same line *of earlier exceptions* *(size 9, grey)*

#### Sheet: Rules by outcome

Tables: Compared records, Compared exceptions, Compared rules. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Rules by outcome**.
1. **Columns:** `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME`.
1. **Rows:** `RUN_TYPE_COMPARE_RULE_NM`.
1. On the Marks card choose **Square**.
1. Drag `Exceptions` onto **Color**.
1. Drag `Exceptions` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `ATTR(RUN_TYPE_COMPARE_DGR_NBR)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Drag `ATTR(RUN_TYPE_COMPARE_RISK_LEVEL)` (right-click the pill: **Attribute**) onto **Tooltip**.
1. Click **Tooltip** on the Marks card, clear it and type these lines, taking each name in `< >` from **Insert**: `Rule: <RUN_TYPE_COMPARE_RULE_NM>`; `DGR number: <ATTR(RUN_TYPE_COMPARE_DGR_NBR)>`; `Risk level: <ATTR(RUN_TYPE_COMPARE_RISK_LEVEL)>`; `Outcome: <RUN_TYPE_COMPARE_EXCEPTION_OUTCOME>`; `Exceptions: <Exceptions>`. Untick **Include command buttons**, OK.
1. Drag `RUN_TYPE_COMPARE_RULE_NM` onto **Filters**, tab **Top**, **By formula**, Top **15**, and paste `SUM(IF [RUN_TYPE_COMPARE_END_DT] = { MAX([RUN_TYPE_COMPARE_END_DT]) } THEN (IF [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] >= [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] THEN [RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT] ELSE [RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT] END) ELSE 0 END)`, OK.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_ROW_KIND` onto **Filters**, tick only **Exception**, OK.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Sort `RUN_TYPE_COMPARE_RULE_NM`: click the pill's arrow, **Sort**, Sort By **Field**, **Descending**, `Exceptions`, close.
1. Double-click the title and type: **Top 15 rules** *(bold, 12)*

#### Sheet: Areas by outcome

Tables: Compared records, Compared exceptions. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Areas by outcome**.
1. **Columns:** `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME`.
1. **Rows:** `RUN_TYPE_COMPARE_SERVICE_AREA`.
1. On the Marks card choose **Square**.
1. Drag `Exceptions` onto **Color**.
1. Drag `Exceptions` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_ROW_KIND` onto **Filters**, tick only **Exception**, OK.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exceptions by service area** *(bold, 12)*

#### Sheet: Decision changes

Tables: Compared records. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Decision changes**.
1. **Columns:** `RUN_TYPE_COMPARE_LATER_DETERMINATION`.
1. **Rows:** `RUN_TYPE_COMPARE_EARLIER_DETERMINATION`.
1. On the Marks card choose **Square**.
1. Drag `Records` onto **Color**.
1. Drag `Records` onto **Label**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_PERIOD` onto **Filters**, **All**, OK, then right-click it, **Add to Context**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KIND` onto **Filters**, tick only **Record**, OK.
1. Drag `Newest later report` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Decision changes** *(bold, 12)*, then on the same line *rows = earlier, columns = later* *(size 9, grey)*

#### Sheet: Compared records

Tables: Compared records, Compared exceptions, Compared rules. On **10 Daily vs weekly vs monthly**.

1. Create a new worksheet and rename its tab **Compared records**.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_ROW_KIND`, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_AUTHZN_ID`, `RUN_TYPE_COMPARE_REVSN_NUM`, `RUN_TYPE_COMPARE_SERVICE_AREA`, `RUN_TYPE_COMPARE_EARLIER_DETERMINATION`, `RUN_TYPE_COMPARE_LATER_DETERMINATION`, `RUN_TYPE_COMPARE_RECORD_OUTCOME`, `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME`, `RUN_TYPE_COMPARE_RISK_LEVEL`, `RUN_TYPE_COMPARE_RISK_CATEGORY`, `RUN_TYPE_COMPARE_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `RUN_TYPE_COMPARE_RULE_NM`, `RUN_TYPE_COMPARE_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `Records or exceptions` onto **Text**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KEY` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK, then right-click it, **Add to Context**.
1. Drag `Report to list` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Record detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Sheet: Monthly records

Tables: Compared records. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Monthly records**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily records`, `Weekly records`, `Monthly records`, `Monthly vs daily records`, `Monthly vs weekly records`.
1. Right-click each header, **Edit Alias...**: `Daily records` **Daily records**, `Weekly records` **Weekly records**, `Monthly records` **Monthly records**, `Monthly vs daily records` **Monthly vs daily records**, `Monthly vs weekly records` **Monthly vs weekly records**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to monthly**, **Weekly to monthly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Records** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Monthly exceptions

Tables: Compared records, Compared exceptions. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Monthly exceptions**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily exceptions`, `Weekly exceptions`, `Monthly exceptions`, `Monthly vs daily exceptions`, `Monthly vs weekly exceptions`.
1. Right-click each header, **Edit Alias...**: `Daily exceptions` **Daily exceptions**, `Weekly exceptions` **Weekly exceptions**, `Monthly exceptions` **Monthly exceptions**, `Monthly vs daily exceptions` **Monthly vs daily exceptions**, `Monthly vs weekly exceptions` **Monthly vs weekly exceptions**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to monthly**, **Weekly to monthly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Exceptions** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Monthly records with exceptions

Tables: Compared records, Compared exceptions. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Monthly records with exceptions**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily records with exceptions`, `Weekly records with exceptions`, `Monthly records with exceptions`, `Monthly vs daily records with exceptions`, `Monthly vs weekly records with exceptions`.
1. Right-click each header, **Edit Alias...**: `Daily records with exceptions` **Daily records with exceptions**, `Weekly records with exceptions` **Weekly records with exceptions**, `Monthly records with exceptions` **Monthly records with exceptions**, `Monthly vs daily records with exceptions` **Monthly vs daily records with exceptions**, `Monthly vs weekly records with exceptions` **Monthly vs weekly records with exceptions**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to monthly**, **Weekly to monthly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Records with exceptions** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Monthly denied records

Tables: Compared records. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Monthly denied records**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily denied records`, `Weekly denied records`, `Monthly denied records`, `Monthly vs daily denied records`, `Monthly vs weekly denied records`.
1. Right-click each header, **Edit Alias...**: `Daily denied records` **Daily denied records**, `Weekly denied records` **Weekly denied records**, `Monthly denied records` **Monthly denied records**, `Monthly vs daily denied records` **Monthly vs daily denied records**, `Monthly vs weekly denied records` **Monthly vs weekly denied records**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to monthly**, **Weekly to monthly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Denied records** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Weekly records

Tables: Compared records. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Weekly records**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily records`, `Weekly records`, `Weekly vs daily records`.
1. Right-click each header, **Edit Alias...**: `Daily records` **Daily records**, `Weekly records` **Weekly records**, `Weekly vs daily records` **Weekly vs daily records**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Records** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Weekly exceptions

Tables: Compared records, Compared exceptions. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Weekly exceptions**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily exceptions`, `Weekly exceptions`, `Weekly vs daily exceptions`.
1. Right-click each header, **Edit Alias...**: `Daily exceptions` **Daily exceptions**, `Weekly exceptions` **Weekly exceptions**, `Weekly vs daily exceptions` **Weekly vs daily exceptions**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Exceptions** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Weekly records with exceptions

Tables: Compared records, Compared exceptions. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Weekly records with exceptions**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily records with exceptions`, `Weekly records with exceptions`, `Weekly vs daily records with exceptions`.
1. Right-click each header, **Edit Alias...**: `Daily records with exceptions` **Daily records with exceptions**, `Weekly records with exceptions` **Weekly records with exceptions**, `Weekly vs daily records with exceptions` **Weekly vs daily records with exceptions**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Records with exceptions** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Weekly denied records

Tables: Compared records. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Weekly denied records**.
1. **Columns:** `Measure Names`.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**).
1. On the Marks card choose **Automatic**.
1. Drag `Measure Values` onto **Label**.
1. On the **Measure Values** card drag every pill off, then drag in, in this order: `Daily denied records`, `Weekly denied records`, `Weekly vs daily denied records`.
1. Right-click each header, **Edit Alias...**: `Daily denied records` **Daily denied records**, `Weekly denied records` **Weekly denied records**, `Weekly vs daily denied records` **Weekly vs daily denied records**.
1. Right-click a number in the sheet, **Format...**, **Pane** tab, **Alignment > Horizontal**: **Right**.
1. Drag `RUN_TYPE_COMPARE_PAIR` onto **Filters**, tick only **Daily to weekly**, OK.
1. Sort `RUN_TYPE_COMPARE_START_DT`: click the pill's arrow, **Sort**, Sort By **Alphabetic**, **Descending**, close.
1. Double-click the title and type: **Denied records** *(bold, 12)*, then on the same line ** *(size 9, grey)*

#### Sheet: Period record list

Tables: Compared records, Compared exceptions, Compared rules. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Period record list**.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_PAIR`, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_AUTHZN_ID`, `RUN_TYPE_COMPARE_REVSN_NUM`, `RUN_TYPE_COMPARE_SERVICE_AREA`, `RUN_TYPE_COMPARE_EARLIER_DETERMINATION`, `RUN_TYPE_COMPARE_LATER_DETERMINATION`, `RUN_TYPE_COMPARE_RECORD_OUTCOME`.
1. On the Marks card choose **Text**.
1. Drag `Records` onto **Text**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KEY` onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KIND` onto **Filters**, tick only **Record**, OK.
1. Drag `Report to list` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Record detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Sheet: Period exception list

Tables: Compared records, Compared exceptions, Compared rules. On **11 Counts by report period**.

1. Create a new worksheet and rename its tab **Period exception list**.
1. **Rows:** drag, in this order, `RUN_TYPE_COMPARE_PAIR`, `RUN_TYPE_COMPARE_START_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_END_DT` (right-click the pill: **Exact Date**, then **Discrete**), `RUN_TYPE_COMPARE_AUTHZN_ID`, `RUN_TYPE_COMPARE_REVSN_NUM`, `RUN_TYPE_COMPARE_SERVICE_AREA`, `RUN_TYPE_COMPARE_EXCEPTION_OUTCOME`, `RUN_TYPE_COMPARE_RISK_LEVEL`, `RUN_TYPE_COMPARE_DGR_NBR` (if it turns green, right-click it: **Dimension**, then **Discrete**), `RUN_TYPE_COMPARE_RULE_NM`, `RUN_TYPE_COMPARE_ELEMENT_NAME`.
1. On the Marks card choose **Text**.
1. Drag `Exceptions` onto **Text**.
1. Drag `RUN_TYPE_COMPARE_LATER_BTCH_ID` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_RECORD_KEY` onto **Detail**.
1. Drag `RUN_TYPE_COMPARE_RULE_ID` (if it turns green, right-click it: **Dimension**, then **Discrete**) onto **Detail**.
1. Right-click `First 1,000 rows`, **Compute Using > Table (down)**.
1. Drag `RUN_TYPE_COMPARE_ROW_KIND` onto **Filters**, tick only **Exception**, OK.
1. Drag `Report to list` onto **Filters**, tick only **True**, OK.
1. Drag `First 1,000 rows` onto **Filters**, tick only **True**, OK.
1. Double-click the title and type: **Exception detail** *(bold, 12)*, then on the same line *first 1,000 rows* *(size 9, grey)*

#### Dashboard: 10 Daily vs weekly vs monthly

Size **1600 x 2910**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Daily vs weekly vs monthly** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Filter card `RUN_TYPE_COMPARE_PAIR` (Single value (dropdown)) on **Comparison KPIs**, titled **Comparison** | 24 | 130 | 240 | 56 |
| Filter card `RUN_TYPE_COMPARE_PERIOD` (Single value (dropdown)) on **Comparison KPIs**, titled **Later report** | 284 | 130 | 240 | 56 |
| Sheet **Comparison KPIs** (Entire View) | 24 | 206 | 1552 | 130 |
| Sheet **Exceptions by outcome** (Entire View) | 24 | 356 | 766 | 300 |
| Color legend **Exception outcome** of **Exceptions by outcome** | 24 | 656 | 766 | 54 |
| Sheet **Records by outcome** (Entire View) | 810 | 356 | 766 | 300 |
| Color legend **Record outcome** of **Records by outcome** | 810 | 656 | 766 | 54 |
| Sheet **Records earlier and later** (Entire View) | 24 | 730 | 504 | 460 |
| Color legend **Measure Names** of **Records earlier and later** | 24 | 1190 | 504 | 72 |
| Sheet **Exceptions per 100 records** (Entire View) | 548 | 730 | 504 | 460 |
| Color legend **Measure Names** of **Exceptions per 100 records** | 548 | 1190 | 504 | 72 |
| Sheet **Fixed exceptions trend** (Entire View) | 1072 | 730 | 504 | 532 |
| Sheet **Rules by outcome** (Standard) | 24 | 1282 | 1552 | 520 |
| Color legend **Exceptions** of **Rules by outcome** | 24 | 1802 | 1552 | 54 |
| Sheet **Areas by outcome** (Entire View) | 24 | 1876 | 766 | 300 |
| Color legend **Exceptions** of **Areas by outcome** | 24 | 2176 | 766 | 54 |
| Sheet **Decision changes** (Entire View) | 810 | 1876 | 766 | 300 |
| Color legend **Records** of **Decision changes** | 810 | 2176 | 766 | 54 |
| Text object: *Detail* | 24 | 2250 | 420 | 56 |
| Sheet **Compared records** (Standard) | 24 | 2326 | 1552 | 560 |

#### Dashboard: 11 Counts by report period

Size **1600 x 2762**. Header text: **Utilization Management Care Management** *(size 13, bold, `#5fd3c6`)*, then **Counts by report period** *(size 24, bold, white)* on the next line

| Item | x | y | w | h |
|---|---|---|---|---|
| Text object: *HealthSpring UM* | 900 | 0 | 240 | 104 |
| Sheet **Data as of** (Entire View) | 1140 | 0 | 260 | 104 |
| Blank object, background `#17233f` | 1400 | 0 | 200 | 104 |
| Blank object, background `#5fd3c6` | 0 | 104 | 1600 | 6 |
| Text object: *Monthly reports* | 24 | 130 | 1552 | 56 |
| Sheet **Monthly records** (Fit Width) | 24 | 186 | 766 | 360 |
| Sheet **Monthly exceptions** (Fit Width) | 810 | 186 | 766 | 360 |
| Sheet **Monthly records with exceptions** (Fit Width) | 24 | 566 | 766 | 360 |
| Sheet **Monthly denied records** (Fit Width) | 810 | 566 | 766 | 360 |
| Text object: *Weekly reports* | 24 | 946 | 1552 | 56 |
| Sheet **Weekly records** (Fit Width) | 24 | 1002 | 766 | 360 |
| Sheet **Weekly exceptions** (Fit Width) | 810 | 1002 | 766 | 360 |
| Sheet **Weekly records with exceptions** (Fit Width) | 24 | 1382 | 766 | 360 |
| Sheet **Weekly denied records** (Fit Width) | 810 | 1382 | 766 | 360 |
| Text object: *Detail* | 24 | 1762 | 420 | 56 |
| Sheet **Period record list** (Standard) | 24 | 1838 | 1552 | 440 |
| Sheet **Period exception list** (Standard) | 24 | 2298 | 1552 | 440 |

**Check step 16:** open **Comparison KPIs**, **Exceptions by outcome**, **Records by outcome**, **Records earlier and later**, **Exceptions per 100 records**, **Fixed exceptions trend**, **Rules by outcome**, **Areas by outcome**, **Decision changes**, **Compared records**, **Monthly records**, **Monthly exceptions**, **Monthly records with exceptions**, **Monthly denied records**, **Weekly records**, **Weekly exceptions**, **Weekly records with exceptions**, **Weekly denied records**, **Period record list**, **Period exception list**: each shows data. Open **10 Daily vs weekly vs monthly**: every item shows data. Open **11 Counts by report period**: every item shows data. Save (**Ctrl+S**).

## Part 5: The actions (links between sheets)

The ready workbook already has these 15 actions. Building by hand: open each dashboard, **Dashboard > Actions...**, **Add Action > Filter**, and create the ones listed for it. *Run on* **Select** fires on a click.

- *Source sheets*: the dashboard, with only the sheets named ticked. *Target sheets*: the same dashboard, with only the target ticked.
- *Filter*: **All fields**.

| # | Dashboard | Type | Source sheets | Run on | Target | Clearing the selection will | Name |
|---|---|---|---|---|---|---|---|
| 1 | 4 Overview | Filter | Universe KPIs, Determination KPIs, Processing KPIs, Network KPIs, Part B KPIs, Extension KPIs, Medical necessity KPIs, Universe trends | Select | Overview records | Exclude all values | List the universe records |
| 2 | 4 Overview | Filter | Risk KPIs, Records by risk KPIs, Risk trends | Select | Overview exceptions | Exclude all values | List the exceptions |
| 3 | 4 Overview | Filter | Sample KPIs, Sample determination KPIs, Sample processing KPIs, Sample network KPIs, Sample auditor KPIs, Sample area KPIs, Sample exception KPIs, Sample trends | Select | Overview samples | Exclude all values | List the sampled cases |
| 4 | 5 Universe data | Filter | Universe KPIs, Determination KPIs, Processing KPIs, Network KPIs, Part B KPIs, Extension KPIs, Medical necessity KPIs, Determination by request type, Days to decision, Late records KPIs, Universe by area, Record trends, Universe pulls | Select | Universe records | Exclude all values | List the records |
| 5 | 6 Universe risks and errors | Filter | Timeliness KPIs, Decision making error KPIs, Data validation error KPIs, Compliance flag KPIs, Exceptions by service type, GRE results by rule, Severity trends by run type, Top failing rules by period | Select | Risk and error list | Exclude all values | List the exceptions (page 6) |
| 6 | 6 Universe risks and errors | Filter | GRE results by rule, Top failing rules by period | Select | GRE rules | Show all values | Show the rule in the rule library |
| 7 | 6 Universe risks and errors | Filter | Risk and error list | Select | ODAG1 record | Show all values | Show the full ODAG1 record |
| 8 | 7 Weekly sample | Filter | Sample KPIs, Sample determination KPIs, Sample processing KPIs, Sample network KPIs, Sample auditor KPIs, Sample area KPIs, Sample exception KPIs, Sample mix | Select | Case list | Show all values | List the cases |
| 9 | 7 Weekly sample | Filter | Target vs picked, Cases left out, Caps | Select | Figure cases | Exclude all values | List the cases behind the number |
| 10 | 7 Weekly sample | Filter | Case list | Select | Exceptions of a case | Show all values | Show the exceptions of the case |
| 11 | 3 All samples | Filter | All samples | Select | Exceptions on sampled cases | Show all values | Show the exceptions of this case |
| 12 | 8 Sample metrics and CPT trends | Filter | Universe funnel, Sample vs universe, Engine checks, Top CPT codes, CPT trends, Run trends | Select | Universe sample records | Exclude all values | List the universe sample records |
| 13 | 10 Daily vs weekly vs monthly | Filter | Comparison KPIs, Exceptions by outcome, Records by outcome, Records earlier and later, Exceptions per 100 records, Fixed exceptions trend, Rules by outcome, Areas by outcome, Decision changes | Select | Compared records | Exclude all values | List the compared records |
| 14 | 11 Counts by report period | Filter | Monthly records, Monthly denied records, Weekly records, Weekly denied records | Select | Period record list | Exclude all values | List the records of the period |
| 15 | 11 Counts by report period | Filter | Monthly exceptions, Monthly records with exceptions, Weekly exceptions, Weekly records with exceptions | Select | Period exception list | Exclude all values | List the exceptions of the period |

How you use them:

- **Any number to its records.** On pages 4 to 8, 10 and 11, click a number, bar, cell or point: its records are listed at the bottom of the same page. Click it again to clear.
- **Before the first click** a records list shows the newest report. After you clear a click it is empty until the next one. To open every page with empty lists, click one number on each page, click it again, and save the workbook.
- **1,000 rows.** Each records list shows the first 1,000 rows of what you clicked. For everything use pages 1 to 3.
- **Exceptions and records.** Exception sheets count exceptions and the records lists of the universe list records, so a record with three exceptions is three rows in one and one row in the other.
- **An exception to its record.** On **6 Universe risks and errors** click a row of the exceptions list: the full ODAG1 record shows below it.
- **A rule.** On the same page click a DGR number in *Results by rule* or *Top 15 failing rules*: the exceptions list and the rule library show that rule.
- **A case.** On **7 Weekly sample** click a case: its exceptions show below it.
- **Same decision.** On **10 Daily vs weekly vs monthly** records with the same decision in both reports are one row with a count, not a list.

The drill-through reads the record key from each exception: `13_GRE_exceptions.sql` reads `AUTHZN_ID` and `AUTHZN_REVSN_NUM` by name from the exception's `src_key_value` (pairs like `AUTHZN_ID=...|AUTHZN_REVSN_NUM=...`, the columns the rule lists in `src_key_cols`). An exception without either column (for example the rules on the NAS file) has no record key and shows no ODAG1 record. `SRC_DATA_KEY` is the same for every UMCM row today, so it is only a filter, never a key.

## Part 6: Publish, hide the sheets and check

Publish the data source so Tableau Server refreshes it:

1. Publish the two data sources, **ODAG1 Sampling** and **ODAG1 Run type comparison**, the same way: **Server > Publish Data Source > ODAG1 Sampling**. Choose the project; under **Authentication** choose **Embedded password**; tick **Update workbook to use the published data source**; **Publish**.
2. On Tableau Server, open the published data source, **Extract Refreshes** tab, **New Extract Refresh**: **Full refresh**, the schedule you want (for example daily at 6 AM and 2 PM), **Create**.

**Let the extract do the work.** After the extract is made, choose **Data > ODAG1 Sampling > Extract > Compute Calculations Now**. Tableau then stores the fields that depend on one row only (risk levels, labels, record keys). It cannot store totals, shares, change against the prior report or anything that uses a parameter; those are worked out from the extract when a page opens. On Tableau Server the refresh keeps the stored fields.

Why this does not run out of spool:

- Every query of **ODAG1 Sampling** reads one big table, with no join between two big tables (only small lookups such as RequestControl and the GRE rules, and a list of 10 checks in `06_Universe_risks_and_errors.sql`). Report dates, the newest report and the exceptions of a sampled case come from small tables of their own (`22_Universe_reports.sql`, `23_Exception_reports.sql`, `24_Sample_exceptions.sql`). Which report is newest, how many batches share a date and how many exceptions a record has are worked out in Teradata, so Tableau does not work them out on every click. `18_Compared_records.sql` and `20_Compared_exceptions.sql` match each report with the later report of the same dates; the outcomes are worked out in Tableau. The joins that used to run in Teradata (Universe to SampleSelection, Universe to the issue list) are now relationships, and Tableau does them inside the extract.
- Labels, report periods and day counts that need one row only are calculated fields in Tableau, so the queries send plain columns.
- `06_Universe_risks_and_errors.sql`, `18_Compared_records.sql` and `20_Compared_exceptions.sql` take a short number list from `SYS_CALENDAR.CALENDAR`. The Teradata account needs to read it.
- **Logical tables** makes Tableau pull each table with its own query, so no query joins the tables.
- The queries read the last 13 months, so the extract holds about a tenth of the 110 million rows of ten years. If the refresh of **Universe ODAG1** alone still reports *No more spool space*, the query itself is fine but the answer is bigger than your Teradata user's spool limit: ask the DBA to raise spool for the account that refreshes the extract.

Then hide the sheets and check:

1. Right-click each dashboard tab, **Hide All Sheets** (already done in the ready workbook). Only the 11 dashboards remain as tabs.
2. Drag the dashboard tabs into the order 1 to 11 and save.
3. Open **1 All records**: the newest daily report is listed. Tick two report start dates and set **Reports shown** to *Every report picked*: both are listed. Type part of a member name in **Search**: the list narrows.
4. Do the same on **2 All exceptions** and **3 All samples** (it opens on weekly).
5. Open **4 Overview**: the numbers, tiles and trends show data. Click a number of each section: its records show at the bottom. Click it again. Move **Alert threshold (% change)**: the change bars change color.
6. Open **5 Universe data** and click a cell of *Determination by request type*: the list at the bottom has as many records as the cell shows (up to 1,000).
7. Open **6 Universe risks and errors**, pick a run type and a date: every sheet follows. Click a DGR number: the list and the rule library show that rule. Click an exception: its record shows below.
8. Open **7 Weekly sample**, click a number, then a case: its exceptions show below it. Open **10 Daily vs weekly vs monthly**, pick a comparison and click *Fixed*: the records show at the bottom.
9. Open **8 Sample metrics and CPT trends** and **9 Operations and configuration**: each section shows data. The logs on page 9 keep their own filters, because they are separate tables.
10. Pick a run type and look at the other cards: they list only what goes with it. If a card lists everything, click its arrow and choose **Only Relevant Values** (not the records and exceptions **Run type** cards, which list every run type).
11. If a sheet shows a red error, open it (**Go to Sheet**) and check its pills against this guide. If the GRE sheets are empty, check that HSABC_V has rows whose rule_group starts with UMCM1.
12. Before putting the workbook in git, save it over `ODAG1_Sampling_Dashboard.twb` and take the server name out (PowerShell):

    ```
    $f = "C:\Script\frameworks\GOV_RGLTRY\Sampling\airflow_resources\docs\tableau\ODAG1_Sampling_Dashboard.twb"; (Get-Content $f -Raw) -replace "server='[^']*'", "server='TERADATA_SERVER'" -replace 'server="[^"]*"', 'server="TERADATA_SERVER"' | Set-Content $f -Encoding utf8
    ```

## Part 7: What each requirement uses

From *Clinical Audit Sample Optimization* (Phase 1, HealthSpring UM).

| Requirement | Where | Sheets |
|---|---|---|
| 1.01 to 1.03 Universe pull, frequency, fields | 1 All records, 5 Universe data | All records (every field, one or several reports), Universe KPIs, the six tiles (Determination KPIs to Medical necessity KPIs), Determination by request type, Days to decision, Universe by area, Record trends, Universe pulls |
| 2.01 Review the daily, weekly, monthly universe | 2 All exceptions, 6 Universe risks and errors | All exceptions (one or several reports), Risk and error list |
| 2.02 Cases in error or at risk, by rule | 6 Universe risks and errors | Risk and error list, GRE results by rule, GRE rules, Top failing rules by period, Exceptions by service type |
| 2.03 One-year look back | 4 Overview, 6 Universe risks and errors, 10 Daily vs weekly vs monthly | Risk trends and Severity trends by run type with Trend by Month; Exceptions by outcome and Fixed exceptions trend show what later reports fixed. Correcting errors is outside the dashboards |
| 2.04 Summary and detail: rule, category (the severity), risk, priority | 4 Overview, 2 All exceptions, 6 Universe risks and errors | Risk KPIs, Records by risk KPIs, the four tiles by type (Timeliness KPIs to Compliance flag KPIs), Risk and error list (sorted by risk), ODAG1 record |
| 2.05 Notify teams | not a dashboard item | outside the dashboards |
| 2.06 Runs every day, many users | 9 Operations and configuration | GRE run log |
| 4.01 Weekly sample criteria and mix | 3 All samples, 7 Weekly sample, 8 Sample metrics and CPT trends | All samples, Sample mix, Target vs picked, Caps, Cases left out, Universe funnel, Sample vs universe, Top CPT codes, CPT trends |
| 4.02 Validate against history | 9 Operations and configuration | Revalidation |
| 4.03 Sample by Friday 3pm CT: prioritized cases, area, clinical auditor, risks | 7 Weekly sample, 3 All samples, 9 Operations and configuration | Case list, Exceptions of a case, All samples, Exceptions on sampled cases, Run log (Delivery on time or late) |
| 4.04 Runs every Friday | 9 Operations and configuration | Run log, Batches |
| 5 Queue in the audit tool | not a dashboard item | outside Tableau |
| 7.01 Shared dashboards | all | 4 Overview shows everything together |
| 7.02 Aberrations over x% vs prior period | 4 Overview, 6 Universe risks and errors, 8 Sample metrics and CPT trends | Universe trends, Risk trends, Severity trends by run type, Run trends: the Alert threshold slider colors them |
| 7.03, 7.04 Monthly, quarterly, yearly trends | 4 Overview, 5 Universe data, 6 Universe risks and errors, 8 Sample metrics and CPT trends | every trend, with Trend by |
| 8.01 to 8.03 Revalidation, human checkpoints, refinement | 9 Operations and configuration | Revalidation, Run log, Refinement |
| 9, 10.01, 10.02 Scalable, configurable | 9 Operations and configuration, 7 Weekly sample | Sampling rules, Run log, Target vs picked, Caps, Cases left out |

Scope: the dashboards pull the sample for business validation, show the data exceptions the rules found, compare the metrics and their trends, and show the record details. Correcting errors, notifications and marking results for the CMS submission are outside them. 1.03 *contract status for servicing provider* is read from `SVC_PROV_TY` (PAR or NONPAR, shown as in or out of network); confirm with the business that this is the field it means.

## Part 8: Export the data

Every list and chart can be exported, with the filters, parameters and clicks that are on the screen.

**Add the Download button** (once per dashboard, 1 to 11; the ready workbook does not have it yet):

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
| The records behind a number you clicked, up to 1,000 rows | 4 to 8, 10 and 11 | the list at the bottom of the page |

*ODAG1 record* holds the first 100 records or the one you clicked, so it is not the sheet for a full export.

**Permissions.** On the published workbook, the people who export need **Download Summary Data**; **Download Full Data** also lets them take the underlying rows. Grant them to the group that uses the dashboard. An export holds member names and IDs: save it only in a location approved for PHI. Very large exports can be slow or fail; export one report period at a time.

## Part 9: The look: colors and short field names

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
| Exception outcome | Fixed `#00b894`, Still open `#ec4647`, New in later report `#f47230`, Not in later report `#9aa5bb`, Rule not run `#b9c6dc` |
| Record outcome | Same decision `#b9c6dc`, Decision changed `#6a4ce2`, Added in later report `#257de0`, Not in later report `#9aa5bb` |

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
| UNIVERSE_SAMPLE_CPT_FIRST | CPT code |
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
| UNIVERSE_ODAG1_RUN_TY | Run type |
| UNIVERSE_ODAG1_REQUEST_DT | Request date |
| UNIVERSE_ODAG1_DETERMINATION_DT | Determination date |
| UNIVERSE_ODAG1_RPT_START_DT | Report start date |
| UNIVERSE_ODAG1_RPT_END_DT | Report end date |
| UNIVERSE_ODAG1_RPT_VERSION | Version |
| UNIVERSE_ODAG1_REQ_DT | ODAG1 request date |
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
| GRE_RESULT_DGR_NBR | Result DGR number |
| GRE_RESULT_SEVERITY | Result severity |
| GRE_RESULT_BUSINESS_RULE | Result business rule |
| GRE_RESULT_RPT_RUN_TY | Result run type |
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
| SAMPLING_RUN_FIGURE_RULE_ID | Figure rule ID |
| SAMPLING_RUN_FIGURE_CANDIDATE_CNT | Candidate count |
| SAMPLING_RUN_FIGURE_TARGET_CNT | Figure target count |
| SAMPLING_RUN_FIGURE_SELECTED_CNT | Figure selected count |
| SAMPLING_RUN_FIGURE_LIMIT_CNT | Limit count |
| SAMPLING_RUN_FIGURE_OVER_CNT | Over count |
| SAMPLING_RUN_FIGURE_REPLACED_CNT | Replaced count |
| SAMPLING_RUN_FIGURE_CASE_CNT | Figure case count |
| SAMPLING_RUN_FIGURE_RUN_CURR_IND | Run current flag |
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
| UNIVERSE_SAMPLE_ISSUE_CASE_KEY | Check case key |
| UNIVERSE_SAMPLE_ISSUE_FUNCTIONAL_AREA | Check functional area |
| UNIVERSE_SAMPLE_ISSUE_DETERMINATION | Check determination |
| UNIVERSE_ODAG1_REPORT_BTCH_ID | Report batch ID (ODAG1) |
| UNIVERSE_ODAG1_REPORT_RUN_TY | Report run type (ODAG1) |
| GRE_EXCEPTION_REPORT_RUN_KEY | Report batch ID (Exceptions) |
| SAMPLE_CHECKED_RUN_KEY | Checked batch ID (Sample) |
| SAMPLE_CHECKED_CASE_KEY | Checked case key (Sample) |
| UNIVERSE_SAMPLE_ISSUE_CHECK_NBR | Data check number |
| UNIVERSE_SAMPLE_ISSUE_TXT | Check |
| UNIVERSE_SAMPLE_ISSUE_SEVERITY_TXT | Check result |
| UNIVERSE_SAMPLE_ISSUE_COLUMN_NM | Column checked |
| UNIVERSE_SAMPLE_ISSUE_VALUE_TXT | Value found |
| UNIVERSE_SAMPLE_ISSUE_CNT | Check count |
| SAMPLING_RUN_RPT_START_DT | Run report start date |
| SAMPLING_RUN_RPT_END_DT | Run report end date |
| SAMPLING_RUN_RPT_RUN_TY | Run run type |
| SAMPLING_RUN_RPT_PERIOD | Run report period |
| SAMPLING_RUN_FIGURE_RPT_RUN_TY | Figure run type |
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
| UNIVERSE_ODAG1_REPORT_RANK | Report rank |
| UNIVERSE_ODAG1_NEWEST_LOAD_IND | Newest load flag |
| UNIVERSE_ODAG1_PERIOD_BATCHES | Batches in the period |
| UNIVERSE_ODAG1_DAYS_BACK | Days before the newest report |
| GRE_EXCEPTION_REPORT_RANK | Exception report rank |
| GRE_EXCEPTION_NEWEST_LOAD_IND | Exception newest load flag |
| GRE_EXCEPTION_PERIOD_BATCHES | Exception batches in the period |
| GRE_EXCEPTION_DAYS_BACK | Exception days before the newest report |
| GRE_EXCEPTION_RECORD_TIMELINESS_CNT | Timeliness exceptions of the record |
| GRE_EXCEPTION_RECORD_DECISION_CNT | Decision making errors of the record |
| GRE_EXCEPTION_RECORD_VALIDATION_CNT | Data validation errors of the record |
| GRE_EXCEPTION_RECORD_COMPLIANCE_CNT | Compliance flags of the record |
| SAMPLING_RUN_FIGURE_LABEL | Figure name |
| SAMPLING_RUN_FIGURE_AREA | Figure area |
| SAMPLING_RUN_FIGURE_STAT_SEQ_NBR | Figure number |
| FIGURE_CASE_SMPL_RUN_ID | Figure case run |
| FIGURE_CASE_STAT_SEQ_NBR | Figure case number |
| FIGURE_CASE_RUN_KEY | Figure case run key |
| FIGURE_CASE_CASE_KEY | Case key |
| FIGURE_CASE_AUTHZN_ID | Case authorization ID |
| FIGURE_CASE_REVSN_NUM | Revision |
| FIGURE_CASE_AREA | Case area |
| FIGURE_CASE_STATUS | Status |
| FIGURE_CASE_REASON | Why |
| FIGURE_CASE_RANK | Place in line |
| RUN_TYPE_COMPARE_ROW_KIND | Row kind |
| RUN_TYPE_COMPARE_PAIR | Comparison |
| RUN_TYPE_COMPARE_LATER_BTCH_ID | Later batch ID |
| RUN_TYPE_COMPARE_START_DT | Later report start |
| RUN_TYPE_COMPARE_END_DT | Later report end |
| RUN_TYPE_COMPARE_PERIOD | Later report |
| RUN_TYPE_COMPARE_RECORD_KEY | Record key |
| RUN_TYPE_COMPARE_AUTHZN_ID | Authorization ID |
| RUN_TYPE_COMPARE_REVSN_NUM | Revision number |
| RUN_TYPE_COMPARE_SERVICE_AREA | Service area |
| RUN_TYPE_COMPARE_EARLIER_DETERMINATION | Earlier determination |
| RUN_TYPE_COMPARE_LATER_DETERMINATION | Later determination |
| RUN_TYPE_COMPARE_RECORD_OUTCOME | Record outcome |
| RUN_TYPE_COMPARE_EXCEPTION_OUTCOME | Exception outcome |
| RUN_TYPE_COMPARE_RULE_ID | Rule ID |
| RUN_TYPE_COMPARE_RULE_NM | Rule name |
| RUN_TYPE_COMPARE_ELEMENT_NAME | Element |
| RUN_TYPE_COMPARE_DGR_NBR | DGR number |
| RUN_TYPE_COMPARE_RISK_CATEGORY | Risk category |
| RUN_TYPE_COMPARE_RISK_LEVEL | Risk level |
| RUN_TYPE_COMPARE_EARLIER_RECORD_CNT | Earlier records |
| RUN_TYPE_COMPARE_LATER_RECORD_CNT | Later records |
| RUN_TYPE_COMPARE_EARLIER_EXCEPTION_CNT | Earlier exceptions |
| RUN_TYPE_COMPARE_LATER_EXCEPTION_CNT | Later exceptions |
| RUN_TYPE_COMPARE_RECORD_KIND | Record kind |
| RUN_TYPE_COMPARE_EXC_PAIR | Exception comparison |
| RUN_TYPE_COMPARE_EXC_LATER_BTCH_ID | Exception later batch ID |
| RUN_TYPE_COMPARE_EXC_RECORD_KEY | Exception record key |
| RUN_TYPE_COMPARE_EXC_EARLIER_IND | Failed in earlier report |
| RUN_TYPE_COMPARE_EXC_LATER_IND | Failed in later report |
| RUN_TYPE_COMPARE_EXC_INSIDE_IND | Exception inside the period |
| RUN_TYPE_COMPARE_RULE_KEY | Compared rule ID |
| RUN_TYPE_COMPARE_SEVERITY | Rule severity text |
| RUN_TYPE_COMPARE_RULE_RUN_IND | Rule ran |
