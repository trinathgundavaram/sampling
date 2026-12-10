import re
import xml.etree.ElementTree as ET
from pathlib import Path

DOCS = Path(__file__).parent.parent / "airflow_resources" / "docs" / "tableau"
TWB = DOCS / "ODAG1_Sampling_Dashboard.twb"
SQL = DOCS / "custom_sql"
TABLE_NAMES = {"01": "Universe sample", "02": "Sampling runs", "03": "Sampling rules", "04": "Sample",
               "05": "Sampling run figures", "06": "Universe sample issues", "07": "Sampling revalidation",
               "08": "Sampling refinement", "09": "Request batches",
               "10": "Retention", "11": "GRE rules", "12": "GRE results", "13": "GRE exceptions",
               "14": "GRE rule audit", "15": "GRE rule errors", "16": "Universe ODAG1", "17": "Sample selection",
               "18": "Report periods"}


def _root():
    return ET.parse(TWB).getroot()


def _retention():
    return next(d for d in _root().iter("datasource") if d.get("name") == "federated.odag1_retention")


def _report_periods():
    return next(d for d in _root().iter("datasource") if d.get("name") == "federated.odag1_report_periods")


def _tables():
    ds = next(d for d in _root().iter("datasource") if d.get("name") == "federated.odag1_sampling")
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    return {o.get("caption"): o.find("properties/relation").text for o in graph.iter("object")}, ds


def test_custom_sql_has_no_angle_brackets():
    found = {f.name: sorted(set(re.findall(r"[<>]", f.read_text()))) for f in SQL.glob("*.sql")
             if re.search(r"[<>]", f.read_text())}
    assert not found, found


def test_every_copy_of_a_table_sql_is_the_same():
    tables, ds = _tables()
    for rel in ds.iter():
        if rel.tag.endswith("relation") and rel.get("type") == "text":
            assert rel.text == tables[rel.get("name")], rel.get("name")


def test_each_table_file_is_a_named_table_in_the_workbook():
    tables, _ = _tables()
    retention = _retention()
    files = sorted(SQL.glob("*.sql"))
    assert len(files) == 18 and len(tables) == 16 and "Retention" not in tables and "Report periods" not in tables
    tables["Retention"] = retention.find("connection").find("_.fcp.ObjectModelEncapsulateLegacy.true...relation").text
    tables["Report periods"] = _report_periods().find("connection").find(
        "_.fcp.ObjectModelEncapsulateLegacy.true...relation").text
    for f in files:
        assert f.read_text().strip() == tables[TABLE_NAMES[f.name[:2]]].strip(), f.name


def test_retention_is_its_own_data_source_with_no_link():
    retention = _retention()
    graph = next(e for e in retention if e.tag.endswith("object-graph"))
    assert [o.get("caption") for o in graph.iter("object")] == ["Retention"]
    assert graph.find("relationships") is None
    sheet = next(w for w in _root().find("worksheets") if w.get("name") == "Retention")
    assert [d.get("name") for d in sheet.find("table/view/datasources")] == ["federated.odag1_retention"]


def test_no_table_is_tied_on_by_a_made_up_constant():
    for f in SQL.glob("*.sql"):
        assert "_Link" not in f.read_text(), f.name
    assert "_Link]" not in TWB.read_text()


def test_the_model_starts_from_all_odag1_data_and_ties_gre_to_it_by_record_key():
    _, ds = _tables()
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    ids = {o.get("id"): o.get("caption") for o in graph.iter("object")}
    assert next(graph.iter("object")).get("caption") == "Universe ODAG1"
    edges = {(ids[r.find("first-end-point").get("object-id")], ids[r.find("second-end-point").get("object-id")]):
             [(e[0].get("op"), e[1].get("op")) for e in r.iter("expression") if e.get("op") == "="]
             for r in graph.find("relationships")}
    assert edges[("Universe ODAG1", "GRE exceptions")] == [("[UNIVERSE_ODAG1_RECORD_KEY]", "[GRE_EXCEPTION_RECORD_KEY]"),
                                                          ("[UNIVERSE_ODAG1_BTCH_ID]", "[GRE_EXCEPTION_RUN_KEY]")]
    assert edges[("GRE exceptions", "GRE rules")] == [("[GRE_EXCEPTION_RULE_ID]", "[GRE_RULE_ID]")]
    assert ("Universe ODAG1", "Universe sample") in edges
    weekly = {"Sample selection", "Sampling runs", "Sample", "Universe sample issues", "Sampling run figures",
              "Request batches", "Sampling revalidation", "Sampling rules", "Sampling refinement"}
    gre = {"GRE rules", "GRE results", "GRE exceptions", "GRE rule audit", "GRE rule errors"}
    for a, b in edges:
        assert not ({a, b} & gre and {a, b} & weekly), (a, b)


def test_every_field_is_mapped_to_its_table():
    _, ds = _tables()
    conn = ds.find("connection")
    maps = {m.get("key"): m.get("value") for m in conn.find("cols")}
    records = [m for m in conn.find("metadata-records") if m.get("class") == "column"]
    assert len(maps) == len(records)
    for m in records:
        assert maps[m.findtext("local-name")] == f"{m.findtext('parent-name')}.[{m.findtext('remote-name')}]"


def test_the_workbook_has_every_sheet_dashboard_parameter_and_calculation():
    root = _root()
    params = next(d for d in root.iter("datasource") if d.get("name") == "Parameters")
    _, ds = _tables()
    calcs = [c for c in ds.findall("column") if c.find("calculation") is not None]
    sheets = [w.get("name") for w in root.find("worksheets")]
    assert len(params.findall("column")) == 14
    assert len(calcs) == 41
    assert len(sheets) == 33
    assert [d.get("name") for d in root.find("dashboards")] == [
        "0 Start here", "1 Overview", "2 Universe data", "3 Universe risks and errors", "4 Weekly sample",
        "5 Sample metrics and CPT trends", "6 Operations and configuration", "7 Rule exceptions"]
    on_dashboards = {z.get("name") for d in root.find("dashboards") for z in d.iter("zone")
                     if z.get("name") and z.get("type") is None}
    assert on_dashboards == set(sheets)
    assert {w.get("name") for w in root.find("windows") if w.get("hidden") == "true"} == set(sheets)


def test_calculations_only_use_fields_calculations_and_parameters_that_exist():
    root = _root()
    _, ds = _tables()
    names = {c.get("name") for c in ds.findall("column")} | {m.get("key") for m in ds.find("connection").find("cols")}
    params = {c.get("name") for c in next(d for d in root.iter("datasource") if d.get("name") == "Parameters")}
    for c in ds.findall("column"):
        calc = c.find("calculation")
        if calc is None:
            continue
        formula = re.sub(r"'[^']*'", "''", calc.get("formula"))
        for p in re.findall(r"\[Parameters\]\.(\[[^\]]+\])", formula):
            assert p in params, (c.get("caption"), p)
        for ref in re.findall(r"\[[^\[\]]+\]", re.sub(r"\[Parameters\]\.\[[^\]]+\]", "", formula)):
            assert ref in names, (c.get("caption"), ref)


def test_the_workbook_keeps_the_server_name_out():
    text = TWB.read_text()
    assert 'server="TERADATA_SERVER"' in text
    assert "hstntd" not in text.lower()


def test_the_big_tables_read_one_table_with_no_join_window_or_cross_join():
    for name in ("01_Universe.sql", "06_Universe_risks_and_errors.sql", "17_Selection.sql"):
        text = (SQL / name).read_text().upper()
        assert " JOIN " not in text and " OVER " not in text and "SYS_CALENDAR" not in text, name
        assert len(set(re.findall(r"FROM (HSLABBOSS\.\w+)", text))) == 1, name


def test_universe_and_selection_share_the_relationship_keys():
    universe = (SQL / "01_Universe.sql").read_text()
    selection = (SQL / "17_Selection.sql").read_text()
    for field in ("AS UNIVERSE_SAMPLE_BTCH_ID", "AS UNIVERSE_SAMPLE_CASE_KEY"):
        assert field in universe, field
    for field in ("AS SAMPLE_SELECTION_RUN_KEY", "AS SAMPLE_SELECTION_CASE_KEY", "AS SAMPLE_SELECTION_SAMPLE_STATUS",
                  "AS SAMPLE_SELECTION_EXCLUSION_CHECK", "x.Selected_Ind", "AS SAMPLE_SELECTION_SMPL_RUN_ID"):
        assert field in selection, field


def test_risks_has_one_branch_per_row_level_issue():
    text = (SQL / "06_Universe_risks_and_errors.sql").read_text()
    assert text.count("\nUNION ALL\n") == 9
    assert "DQ_Sample_Status" not in text


def test_gre_files_have_unique_columns():
    names = []
    for f in sorted(SQL.glob("*_GRE_*.sql")):
        names += re.findall(r" AS (GRE_\w+)\b", f.read_text().split("\nFROM ")[0])
    assert len(names) == 53
    assert len(names) == len(set(n.upper() for n in names))


def test_odag1_data_file_has_the_record_key():
    text = (SQL / "16_ODAG1_data.sql").read_text()
    assert "AS UNIVERSE_ODAG1_SRC_DATA_KEY_TXT" in text and "HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 o" in text


def test_odag1_data_file_takes_report_dates_from_request_control():
    text = (SQL / "16_ODAG1_data.sql").read_text()
    assert "LEFT JOIN (" in text and "FROM HSLABBOSS.GOVT_RGLTRY_RequestControl" in text
    assert "c.Rc_Btch_ID = TRIM(o.BTCH_ID) AND c.Rc_Run_Ty = UPPER(TRIM(o.RUN_TY))" in text
    for a in ("UNIVERSE_ODAG1_RPT_START_DT", "UNIVERSE_ODAG1_RPT_END_DT", "UNIVERSE_ODAG1_RPT_VERSION", "UNIVERSE_ODAG1_REQ_DT"):
        assert f" AS {a}" in text, a


def test_gre_files_read_hsabc_v():
    for f in sorted(SQL.glob("*_GRE_*.sql")):
        text = f.read_text().replace("HSLABBOSS.GOVT_RGLTRY_RequestControl", "") if f.name.startswith("13_") else f.read_text()
        assert set(re.findall(r"\b(HS\w+)\.", text)) == {"HSABC_V"}, f.name


def test_the_workbook_opens_on_a_start_page_that_runs_no_queries():
    root = _root()
    start = next(d for d in root.find("dashboards") if d.get("name") == "0 Start here")
    assert all(z.get("type") in ("text", "layout-basic") for z in start.iter("zone"))
    opened = [w.get("name") for w in root.find("windows") if w.get("maximized") == "true" and w.get("class") == "dashboard"]
    assert opened == ["0 Start here"]


def test_each_universe_field_is_worked_out_once_per_query():
    functional_area = "CASE WHEN UPPER(TRIM(b.AUTHZN_STAT_RSN)) = 'CONCURRENT REVIEW'"
    determination = "CASE WHEN UPPER(TRIM(b.AUTHZN_REQ_DETRMTN_TY)) = 'APPROVED'"
    for name, copies in (("01_Universe.sql", 1), ("04_Sample.sql", 1), ("06_Universe_risks_and_errors.sql", 10)):
        text = (SQL / name).read_text()
        assert text.count(functional_area) == copies and text.count(determination) == copies, name


def test_no_two_tables_share_a_column_name_so_tableau_never_renames_one():
    _, ds = _tables()
    records = [m for m in ds.find("connection").find("metadata-records") if m.get("class") == "column"]
    remote = [m.findtext("remote-name").upper() for m in records]
    assert len(remote) == len(set(remote))
    for m in records:
        assert m.findtext("local-name") == f"[{m.findtext('remote-name')}]"


def test_tables_are_listed_in_the_order_tableau_walks_the_relationships():
    _, ds = _tables()
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    objects = [o.get("caption") for o in graph.iter("object")]
    ids = {o.get("id"): o.get("caption") for o in graph.iter("object")}
    edges = [(ids[r.find("first-end-point").get("object-id")], ids[r.find("second-end-point").get("object-id")])
             for r in graph.find("relationships").findall("relationship")]
    collection = next(e for e in ds.find("connection") if e.get("type") == "collection")
    walked = []

    def walk(n):
        walked.append(n)
        linked = [b for a, b in edges if a == n] + [a for a, b in edges if b == n]
        assert sorted(linked, key=str.lower) == sorted(linked)
        for k in sorted(linked, key=str.lower):
            if k not in walked:
                walk(k)

    walk(objects[0])
    assert objects == walked
    assert [r.get("name") for r in collection] == walked


def test_every_sheet_dashboard_and_window_carries_the_id_tableau_tracks_it_by():
    root = _root()
    manifest = {e.tag for e in root.find("document-format-change-manifest")}
    assert {"SheetIdentifierTracking", "WindowsPersistSimpleIdentifiers",
            "_.fcp.ObjectModelTableType.true...ObjectModelTableType"} <= manifest
    ids = {}
    for e in list(root.find("worksheets")) + list(root.find("dashboards")):
        ids[e.get("name")] = e.find("simple-id").get("uuid")
    assert len(set(ids.values())) == len(ids) == 41
    for w in root.find("windows"):
        assert w.find("simple-id").get("uuid") == ids[w.get("name")], w.get("name")


def test_every_table_has_its_table_column():
    tables, ds = _tables()
    cols = [e.get("caption") for e in ds if e.tag == "_.fcp.ObjectModelTableType.true...column"]
    assert sorted(cols) == sorted(tables)


def test_the_data_source_has_no_layout_tableau_would_reject():
    _, ds = _tables()
    assert ds.find("layout") is None


def test_the_workbook_signs_in_to_teradata_with_ldap():
    _, ds = _tables()
    td = next(c for c in ds.iter("connection") if c.get("class") == "teradata")
    assert td.get("authentication") == "auth-ldap"


def test_the_step_by_step_test_workbooks_read_each_table_on_its_own():
    files = sorted((DOCS / "test").glob("*.twb"))
    assert files
    by_table = {TABLE_NAMES[f.name[:2]]: f for f in SQL.glob("*.sql")}
    for test in files:
        text = test.read_text()
        assert "hstntd" not in text.lower() and "federated.odag1_sampling" not in text, test.name
        root = ET.fromstring(text.encode())
        sources = {d.get("name"): d for d in root.find("datasources")}
        for name, d in sources.items():
            if name != "Parameters":
                rel = d.find("connection/relation")
                assert rel.text.strip() == by_table[rel.get("name")].read_text().strip(), test.name
        for w in root.find("worksheets"):
            for d in w.find("table/view/datasources"):
                assert d.get("name") in sources, (test.name, w.get("name"), d.get("name"))


def test_the_complete_guide_lists_the_workbook_relationships_in_order():
    text = (DOCS / "BUILD_COMPLETE_WORKBOOK.md").read_text()
    section = text[text.index("### 2.3 Every relationship, in order"):text.index("### 2.4 ")]
    listed = []
    for row in re.findall(r"^\| \d+ \| ([^|]+) \| ([^|]+) \| ([^|]+) \|", section, re.M):
        pairs = re.findall(r"`(\w+)` = [^`]+`(\w+)`", row[2])
        listed.append((row[0].strip(), row[1].strip(), [(f"[{a}]", f"[{b}]") for a, b in pairs]))
    _, ds = _tables()
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    ids = {o.get("id"): o.get("caption") for o in graph.iter("object")}
    actual = [(ids[r.find("first-end-point").get("object-id")], ids[r.find("second-end-point").get("object-id")],
               [(e[0].get("op"), e[1].get("op")) for e in r.iter("expression") if e.get("op") == "="])
              for r in graph.find("relationships")]
    assert sorted(listed) == sorted(actual)
    assert "_Link" not in text


def test_the_sdo_tables_read_only_current_rows_that_are_not_deleted():
    for name in ("01_Universe.sql", "04_Sample.sql", "06_Universe_risks_and_errors.sql", "16_ODAG1_data.sql"):
        text = (SQL / name).read_text()
        assert "ETL_IS_CURR_IND)) = 'Y'" in text and "ETL_IS_DEL_IND)) = 'N'" in text, name
    retention = (SQL / "10_Retention.sql").read_text()
    assert retention.count("UPPER(TRIM(ETL_IS_CURR_IND)) = 'Y' AND UPPER(TRIM(ETL_IS_DEL_IND)) = 'N'") == 2


def test_gre_exceptions_read_the_record_key_from_the_key_values_by_name():
    gre = (SQL / "13_GRE_exceptions.sql").read_text()
    odag1 = (SQL / "16_ODAG1_data.sql").read_text()
    assert " AS GRE_EXCEPTION_RECORD_KEY" in gre and "STRTOK" not in gre
    for col in ("AUTHZN_ID", "AUTHZN_REVSN_NUM"):
        assert f"REGEXP_SUBSTR(x.src_key_value, '{col} *=[^|]*', 1, 1, 'i')" in gre, col
    assert " AS UNIVERSE_ODAG1_RECORD_KEY" in odag1 and "o.AUTHZN_ID" in odag1 and "o.AUTHZN_REVSN_NUM" in odag1


def test_report_periods_come_from_request_control_and_drive_every_period_filter():
    text = (SQL / "18_Report_periods.sql").read_text()
    assert "FROM HSLABBOSS.GOVT_RGLTRY_RequestControl" in text
    assert "'All report periods'" in text and "'Latest report period'" in text
    for name, prefix in (("02_Runs.sql", "Runs_"), ("04_Sample.sql", "Smp_"), ("05_Run_figures.sql", "Stat_"),
                         ("09_Batches.sql", "Batch_")):
        t = (SQL / name).read_text()
        assert "LEFT JOIN (SELECT TRIM(Btch_ID) AS Rc_Btch_ID" in t, name
        for c in ("Rpt_Start_Dt", "Rpt_End_Dt", "Rpt_Run_Ty", "Rpt_Period"):
            assert f"t.{prefix}{c}" in t, (name, c)
    root = _root()
    params = {c.get("caption"): c for c in next(d for d in root.iter("datasource") if d.get("name") == "Parameters")}
    assert "Batch" not in params and params["Report period"].get("param-domain-type") == "list"
    assert params["Run type"].get("param-domain-type") == "list"
    _, ds = _tables()
    calcs = {c.get("caption"): c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    assert not [k for k in calcs if k.startswith("In batch")]
    for k in ("In report period (ODAG1)", "In report period (Sample)", "In report period (Run figures)",
              "In report period (Issues)", "In report period (Runs)", "In report period (Batches)"):
        assert "[Parameters].[Parameter 6]" in calcs[k] and "[Parameters].[Parameter 14]" in calcs[k], k
    rps = _report_periods()
    assert [o.get("caption") for o in next(e for e in rps if e.tag.endswith("object-graph")).iter("object")] == [
        "Report periods"]


def test_src_data_key_drives_no_count_or_link():
    root = _root()
    _, ds = _tables()
    for c in ds.findall("column"):
        calc = c.find("calculation")
        if calc is not None:
            f = calc.get("formula")
            assert "Src_Data_Key" not in f and "SRC_DATA_KEY" not in f and "GX_Src_Key_Value" not in f, c.get("caption")
    for w in root.find("worksheets"):
        text = ET.tostring(w, encoding="unicode")
        assert "Src_Data_Key_Txt" not in text and "Odag1_Curr_Ind" not in text, w.get("name")


def test_a_rule_drills_to_its_exceptions_with_the_odag1_record():
    root = _root()
    sheet = next(w for w in root.find("worksheets") if w.get("name") == "Rule exceptions")
    rows = sheet.find("table/rows").text
    assert "GRE_EXCEPTION_RULE_ID" in rows and "GRE_EXCEPTION_RECORD_KEY" in rows and "UNIVERSE_ODAG1_AUTHZN_ID" in rows


def test_every_column_is_named_after_its_table():
    prefix = {"01": "UNIVERSE_SAMPLE_", "02": "SAMPLING_RUN_", "03": "SAMPLING_RULE_", "04": "SAMPLE_",
              "05": "SAMPLING_RUN_FIGURE_", "06": "UNIVERSE_SAMPLE_ISSUE_", "07": "SAMPLING_REVALIDATION_",
              "08": "SAMPLING_REFINEMENT_", "09": "REQUEST_BATCH_", "10": "RETENTION_", "11": "GRE_RULE_",
              "12": "GRE_RESULT_", "13": "GRE_EXCEPTION_", "14": "GRE_RUN_", "15": "GRE_RULE_ERROR_",
              "16": "UNIVERSE_ODAG1_", "17": "SAMPLE_SELECTION_", "18": "REPORT_PERIOD_"}
    root = _root()
    for d in root.iter("datasource"):
        conn = d.find("connection")
        if conn is None or conn.find("metadata-records") is None:
            continue
        for m in conn.find("metadata-records"):
            if m.get("class") != "column":
                continue
            table = m.findtext("parent-name")[1:-1]
            num = next(k for k, v in TABLE_NAMES.items() if v == table)
            name = m.findtext("remote-name")
            assert name.startswith(prefix[num]) and name == name.upper(), (table, name)


def test_gre_files_read_the_umcm1_rule_group():
    for f in sorted(SQL.glob("1[1-5]_GRE_*.sql")):
        text = f.read_text()
        assert "rule_group)) LIKE 'UMCM1%'" in text, f.name
        assert "'ODAG1%'" not in text, f.name


def test_gre_sheets_filter_by_the_exceptions_batch_run_type_and_report_period():
    gre = (SQL / "13_GRE_exceptions.sql").read_text()
    for col in ("batch_schedule", "exception_flag"):
        assert col not in gre, col
    root = _root()
    assert "rp ON rp.Rc_Btch_ID = TRIM(x.run_key)" in gre and " AS GRE_EXCEPTION_RPT_PERIOD" in gre
    want = {"Risk KPIs": "Calculation_041", "Results by type": "Calculation_041", "Risk and error list": "Calculation_041",
            "Risk trends": "Calculation_040"}
    for w in root.find("worksheets"):
        text = ET.tostring(w, encoding="unicode")
        assert "GRE_EXCEPTION_BATCH" not in text and "GRE_EXCEPTION_FLAG" not in text, w.get("name")
        if w.get("name") in want:
            assert f"[none:{want[w.get('name')]}:nk]" in text, w.get("name")
            assert "UNIVERSE_ODAG1_" not in text, w.get("name")
    dash = next(d for d in root.find("dashboards") if d.get("name") == "3 Universe risks and errors")
    params = {z.get("param") for z in dash.iter("zone")}
    assert "[Parameters].[Parameter 14]" in params and "[Parameters].[Parameter 6]" in params


def test_gre_reads_active_rules_current_exceptions_and_types_by_severity():
    rules = (SQL / "11_GRE_rules.sql").read_text()
    gre = (SQL / "13_GRE_exceptions.sql").read_text()
    assert "WHERE r.act_ind = 1 AND" in rules
    assert "ON r.rule_id = x.rule_id AND r.act_ind = 1" in gre and "x.etl_is_curr_ind = 'Y'" in gre
    assert "issue_category" not in rules and "issue_category" not in gre
    assert "r.severity AS GRE_EXCEPTION_SEVERITY" in gre


def test_no_query_derives_a_date_from_the_batch_id():
    for f in sorted(SQL.glob("*.sql")):
        assert "Batch_Dt" not in f.read_text() and "BATCH_DT" not in f.read_text(), f.name


def test_report_periods_union_branches_have_the_same_columns():
    text = (SQL / "18_Report_periods.sql").read_text()
    inner = text[text.index("FROM (\n") + 7:text.rindex(") p")]
    widths = []
    for branch in inner.split("\nUNION ALL\n"):
        head = branch[len("SELECT "):branch.index("\nFROM")]
        depth, n = 0, 1
        for c in head:
            depth += c == "("
            depth -= c == ")"
            n += c == "," and depth == 0
        widths.append(n)
    assert widths == [4, 4, 4]
