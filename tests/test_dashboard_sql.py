import re
import xml.etree.ElementTree as ET
from pathlib import Path

DOCS = Path(__file__).parent.parent / "airflow_resources" / "docs" / "tableau"
TWB = DOCS / "ODAG1_Sampling_Dashboard.twb"
SQL = DOCS / "custom_sql"
TABLE_NAMES = {"01": "Universe sample", "02": "Sampling runs", "03": "Sampling rules", "04": "Sample",
               "05": "Sampling run figures", "06": "Universe sample issues", "07": "Sampling revalidation",
               "08": "Sampling refinement", "09": "Request batches",
               "11": "GRE rules", "12": "GRE results", "13": "GRE exceptions",
               "14": "GRE rule audit", "16": "Universe ODAG1", "17": "Selection", "18": "Compared records", "19": "Figure cases",
               "20": "Compared exceptions", "21": "Compared rules", "22": "Universe reports",
               "23": "Exception reports", "24": "Sample exceptions"}


def _flat(text):
    text = re.sub(r"\s+", " ", text)
    return text.replace("( ", "(").replace(" )", ")")


def _sql(name):
    return _flat((SQL / name).read_text())

def _root():
    return ET.parse(TWB).getroot()


def _compare():
    return next(d for d in _root().iter("datasource") if d.get("name") == "federated.odag1_compare")


def _compare_calcs():
    return {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in _compare().findall("column") if c.find("calculation") is not None}


def _compare_sql():
    return " ".join(_sql(next(SQL.glob(f"{n}_*.sql")).name) for n in ("18", "20", "21"))


def _field(name):
    _, ds = _tables()
    return next(c.find("calculation").get("formula") for c in ds.findall("column") if c.get("name") == f"[{name}]")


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
    files = sorted(SQL.glob("*.sql"))
    assert len(files) == 22 and len(tables) == 19
    copies = [(e.get("name"), e.text) for e in _compare().iter() if e.tag.endswith("relation") and e.get("type") == "text"]
    assert len(copies) == 9 and len(set(copies)) == 3
    tables.update(copies)
    for f in files:
        assert f.read_text().strip() == tables[TABLE_NAMES[f.name[:2]]].strip(), f.name


PICKS = {"UNIVERSE_ODAG1_RUN_TY": "Calculation_065", "GRE_EXCEPTION_RPT_RUN_TY": "Calculation_066",
         "GRE_RUN_RPT_RUN_TY": "Calculation_068"}
FIRST = {"Calculation_065": "Calculation_093", "Calculation_066": "Calculation_094", "Calculation_068": "Calculation_096"}
NEWEST = {"Calculation_070": "Calculation_101",
          "Calculation_044": "Calculation_102", "Calculation_046": "Calculation_104", "Calculation_047": "Calculation_105"}
SHOWS = {"Calculation_042": "Calculation_109", "Calculation_043": "Calculation_110", "Calculation_044": "Calculation_111",
         "Calculation_070": "Calculation_112", "Calculation_046": "Calculation_113", "Calculation_047": "Calculation_114"}
RECORD_LISTS = {"Overview records": ("Calculation_065", "Calculation_166"), "Universe records": ("Calculation_065", "Calculation_166"),
                "Overview exceptions": ("Calculation_066", "Calculation_167"), "Risk and error list": ("Calculation_066", "Calculation_167"),
                "Overview samples": ("SAMPLE_RPT_RUN_TY", "Calculation_168"),
                "Universe sample records": ("UNIVERSE_SAMPLE_RUN_TY", "Calculation_169")}
UNIVERSE_TILES = ["Determination KPIs", "Processing KPIs", "Network KPIs", "Part B KPIs", "Extension KPIs", "Medical necessity KPIs"]
SAMPLE_TILES = ["Sample determination KPIs", "Sample processing KPIs", "Sample network KPIs", "Sample auditor KPIs", "Sample area KPIs",
                "Sample exception KPIs"]
RISK_TILES = ["Timeliness KPIs", "Decision making error KPIs", "Data validation error KPIs", "Compliance flag KPIs"]
COMPARISON = "10 Daily vs weekly vs monthly"
PERIODS = "11 Counts by report period"
HEADER = "Data as of"
LISTS = {"Calculation_042": "Calculation_106", "Calculation_043": "Calculation_107", "Calculation_044": "Calculation_108"}
RUN_TYPE_SHOWS = {"Calculation_065": "Calculation_115", "Calculation_066": "Calculation_116", "Calculation_068": "Calculation_117"}
LIST_PAGES = {"All records", "All exceptions", "All samples", "Exceptions on sampled cases"}


def test_gre_runs_and_revalidations_show_one_run_type():
    root = _root()
    sheets = {w.get("name"): w for w in root.find("worksheets")}
    cards = {d.get("name").split()[0]: {(z.get("name"), z.get("param")) for z in d.iter("zone") if z.get("type") == "filter"}
             for d in root.find("dashboards")}
    for sheet, field, picked, dash in (("GRE run log", "GRE_RUN_RPT_RUN_TY", None, "9"),
                                       ("Revalidation", "SAMPLING_REVALIDATION_RUN_TY", "WKLY", "9")):
        pill = f"[federated.odag1_sampling].[none:{field}:nk]"
        rows = sheets[sheet].find("table/rows").text
        assert rows.startswith(f"({pill} / ") and ("RUN_KEY:nk]" in rows or "RPT_START_DT:ok]" in rows), sheet
        pill = f"[federated.odag1_sampling].[none:{PICKS.get(field, field)}:nk]"
        chosen = next(f for f in sheets[sheet].iter("filter") if f.get("column") == pill)
        assert [g.get("member") for g in chosen.iter("groupfilter")] == [picked and f'"{picked}"'], sheet
        assert (sheet, pill) in cards[dash], sheet
    for name in ("12_GRE_results.sql", "23_Exception_reports.sql", "14_GRE_rule_audit.sql"):
        assert "COALESCE(report_period.Rc_Run_Ty, 'No run type')" in _sql(name), name
        assert "PARTITION BY batch_run_type.Rc_Btch_ID ORDER BY CASE batch_run_type.Rc_Run_Ty WHEN 'DLY' THEN 1 WHEN 'WKLY' THEN 2 WHEN 'MNTH' THEN 3 ELSE 4 END" in _sql(name), name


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
    assert edges[("GRE exceptions", "GRE results")] == [("[GRE_EXCEPTION_RULE_ID]", "[GRE_RESULT_RULE_ID]"),
                                                       ("[GRE_EXCEPTION_RUN_KEY]", "[GRE_RESULT_RUN_KEY]")]
    assert edges[("GRE results", "GRE rule audit")] == [("[GRE_RESULT_RUN_ID]", "[GRE_RUN_ID]")]
    assert ("GRE rules", "GRE results") not in edges
    assert edges[("GRE exceptions", "GRE rules")] == [("[GRE_EXCEPTION_RULE_ID]", "[GRE_RULE_ID]")]
    assert ("Universe ODAG1", "Universe sample") in edges
    weekly = {"Selection", "Sampling runs", "Sample", "Universe sample issues", "Sampling run figures",
              "Request batches", "Sampling revalidation", "Sampling rules", "Sampling refinement"}
    gre = {"GRE rules", "GRE results", "GRE exceptions", "GRE rule audit"}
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
    assert len(params.findall("column")) == 8
    assert len(calcs) == 134
    assert len(sheets) == 86
    assert [d.get("name") for d in root.find("dashboards")] == [
        "1 All records", "2 All exceptions", "3 All samples", "4 Overview", "5 Universe data",
        "6 Universe risks and errors", "7 Weekly sample", "8 Sample metrics and CPT trends",
        "9 Operations and configuration", COMPARISON, PERIODS]
    on_dashboards = {z.get("name") for d in root.find("dashboards") for z in d.iter("zone")
                     if z.get("name") and z.get("type") is None}
    assert on_dashboards == set(sheets)
    assert {w.get("name") for w in root.find("windows") if w.get("hidden") == "true"} == set(sheets)


def test_calculations_only_use_fields_calculations_and_parameters_that_exist():
    root = _root()
    params = {c.get("name") for c in next(d for d in root.iter("datasource") if d.get("name") == "Parameters")}
    for ds in (_tables()[1], _compare()):
        names = {c.get("name") for c in ds.findall("column")} | {m.get("key") for m in ds.find("connection").find("cols")}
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
        text = _sql(name).upper()
        lookup = "LEFT JOIN (SELECT TRIM(BTCH_ID) AS RC_BTCH_ID,"
        checks = "CROSS JOIN (SELECT DAY_OF_MONTH AS CHECK_NBR FROM SYS_CALENDAR.CALENDAR WHERE CALENDAR_DATE BETWEEN"
        assert text.count(lookup) == (1 if name == "01_Universe.sql" else 0), name
        assert text.count(checks) == (1 if name.startswith("06") else 0), name
        assert text.count(" JOIN ") == text.count(lookup) + text.count(checks), name
        assert " OVER " not in text, name
        assert text.count("FROM HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 ") == (0 if name.startswith("17") else 1), name
        tables = set(re.findall(r"FROM (HSLABBOSS\.\w+)", text))
        big = {t for t in tables if t not in ("HSLABBOSS.GOVT_RGLTRY_SAMPLINGRUN", "HSLABBOSS.GOVT_RGLTRY_REQUESTCONTROL")}
        assert len(big) == 1, name
        if name != "17_Selection.sql":
            assert "HSLABBOSS.GOVT_RGLTRY_SAMPLINGRUN" in tables and ") IN (SELECT TRIM(RUN_KEY)" in text, name


def test_universe_and_selection_share_the_relationship_keys():
    universe = _sql("01_Universe.sql")
    selection = _sql("17_Selection.sql")
    for field in ("AS UNIVERSE_SAMPLE_BTCH_ID", "AS UNIVERSE_SAMPLE_CASE_KEY"):
        assert field in universe, field
    for field in ("AS SAMPLE_SELECTION_RUN_KEY", "AS SAMPLE_SELECTION_CASE_KEY", "AS SAMPLE_SELECTION_SAMPLE_STATUS",
                  "AS SAMPLE_SELECTION_EXCLUSION_CHECK", "sample_selection.Selected_Ind", "AS SAMPLE_SELECTION_SMPL_RUN_ID"):
        assert field in selection, field


def test_risks_reads_the_universe_once_and_makes_all_ten_checks():
    text = (SQL / "06_Universe_risks_and_errors.sql").read_text()
    assert "UNION" not in text
    assert {int(n) for n in re.findall(r"\(check_list\.Check_Nbr = (\d+) AND", text)} == set(range(1, 11))
    assert "DQ_Sample_Status" not in text


def test_gre_files_have_unique_columns():
    names = []
    for f in sorted(SQL.glob("*_GRE_*.sql")) + [SQL / "23_Exception_reports.sql"]:
        names += re.findall(r" AS (GRE_\w+)\b", f.read_text().split("\nFROM ")[0])
    assert len(names) == 57
    assert len(names) == len(set(n.upper() for n in names))


def test_odag1_data_file_has_the_record_key():
    text = _sql("16_ODAG1_data.sql")
    assert " AS UNIVERSE_ODAG1_RECORD_KEY" in text and "HSLABBOSS.SDO_GOVT_RGLTRY_CLNCL_AUD_UM_AUTHZN_ODAG1 o" in text


def test_report_dates_come_from_request_control_in_a_table_of_their_own():
    text = _sql("22_Universe_reports.sql")
    assert "LEFT JOIN (" in text and "FROM HSLABBOSS.GOVT_RGLTRY_RequestControl" in text
    assert "request_period.Period_Btch_ID = batch_list.Rc_Btch_ID AND request_period.Period_Run_Ty = batch_list.Rc_Run_Ty" in text
    for a in ("UNIVERSE_ODAG1_RPT_START_DT", "UNIVERSE_ODAG1_RPT_END_DT", "UNIVERSE_ODAG1_RPT_VERSION", "UNIVERSE_ODAG1_REQ_DT"):
        assert f" AS {a}" in text, a


def test_gre_files_read_hsabc_v():
    allowed = {"11": set(), "12": {"GOVT_RGLTRY_RequestControl"}, "14": {"GOVT_RGLTRY_RequestControl"},
               "13": {"GOVT_RGLTRY_RequestControl"}}
    for f in sorted(SQL.glob("*_GRE_*.sql")):
        text = f.read_text()
        assert set(re.findall(r"\b(HS\w+)\.", text)) <= {"HSABC_V", "HSLABBOSS"}, f.name
        assert set(re.findall(r"HSLABBOSS\.(\w+)", text)) == allowed[f.name[:2]], f.name


def test_the_workbook_opens_on_all_records_with_no_instruction_text():
    root = _root()
    for d in root.find("dashboards"):
        for z in d.iter("zone"):
            if z.get("type") == "text":
                assert all(r.get("bold") == "true" for r in z.iter("run")), (d.get("name"), "".join(z.itertext())[:60])
    opened = [w.get("name") for w in root.find("windows") if w.get("maximized") == "true" and w.get("class") == "dashboard"]
    assert opened == ["1 All records"]


def test_each_universe_field_is_worked_out_once_per_query():
    for name in ("01_Universe.sql", "04_Sample.sql", "06_Universe_risks_and_errors.sql", "16_ODAG1_data.sql", "18_Compared_records.sql"):
        text = _sql(name)
        assert text.count("'CONCURRENTREVIEW'") == 1 and text.count("WHEN 'APPROVED' THEN 'Approved'") == 1, name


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
    by_id = []

    def walk_ids(n):
        by_id.append(ids[n])
        for r in sorted(r.find("second-end-point").get("object-id") for r in graph.find("relationships")
                        if r.find("first-end-point").get("object-id") == n):
            walk_ids(r)

    walk_ids(next(i for i in ids if ids[i] == objects[0]))
    assert by_id == walked


def test_every_sheet_dashboard_and_window_carries_the_id_tableau_tracks_it_by():
    root = _root()
    manifest = {e.tag for e in root.find("document-format-change-manifest")}
    assert {"SheetIdentifierTracking", "WindowsPersistSimpleIdentifiers",
            "_.fcp.ObjectModelTableType.true...ObjectModelTableType"} <= manifest
    ids = {}
    for e in list(root.find("worksheets")) + list(root.find("dashboards")):
        ids[e.get("name")] = e.find("simple-id").get("uuid")
    assert len(set(ids.values())) == len(ids) == 97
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
        text = _sql(name)
        assert "ETL_IS_CURR_IND)) = 'Y'" in text and "ETL_IS_DEL_IND)) = 'N'" in text, name


def test_gre_exceptions_read_the_record_key_from_the_key_values_by_name():
    gre = _sql("13_GRE_exceptions.sql")
    odag1 = _sql("16_ODAG1_data.sql")
    assert " AS GRE_EXCEPTION_RECORD_KEY" in gre
    for col in ("AUTHZN_ID", "AUTHZN_REVSN_NUM"):
        assert f"REGEXP_SUBSTR(gre_exception.src_key_value, '{col} *=[^|]*', 1, 1, 'i')" in gre, col
    assert " AS UNIVERSE_ODAG1_RECORD_KEY" in odag1 and "odag1.AUTHZN_ID" in odag1 and "odag1.AUTHZN_REVSN_NUM" in odag1


def test_report_periods_come_from_request_control():
    for name, prefix in (("02_Runs.sql", "SAMPLING_RUN_"), ("04_Sample.sql", "SAMPLE_"), ("09_Batches.sql", "REQUEST_BATCH_")):
        t = _sql(name)
        assert "FROM HSLABBOSS.GOVT_RGLTRY_RequestControl" in t, name
        for c in ("RPT_START_DT", "RPT_END_DT", "RPT_RUN_TY"):
            assert f" AS {prefix}{c}" in t, (name, c)
    assert "report_period.Rc_Btch_ID = TRIM(gre_result.run_key)" in _flat(_sql("12_GRE_results.sql"))


def test_no_calendar_or_run_parameter_drives_the_dates():
    root = _root()
    params = {c.get("caption") for c in next(d for d in root.iter("datasource") if d.get("name") == "Parameters")}
    assert not params & {"Report from", "Report to", "GRE run", "Batch", "Report period", "Run type"}
    assert {d.get("name") for d in root.find("datasources")} == {
        "Parameters", "federated.odag1_sampling", "federated.odag1_compare"}
    text = TWB.read_text()
    for gone in ("Parameter 7]", "Parameter 10]", "Parameter 11]", "odag1_report_periods"):
        assert gone not in text, gone


def test_src_data_key_drives_no_count_or_link():
    root = _root()
    _, ds = _tables()
    for c in ds.findall("column"):
        calc = c.find("calculation")
        if calc is not None:
            f = re.sub(r"\{ EXCLUDE [^:]*:", "", calc.get("formula"))
            assert "Src_Data_Key" not in f and "SRC_DATA_KEY" not in f and "GX_Src_Key_Value" not in f, c.get("caption")
    for w in root.find("worksheets"):
        text = ET.tostring(w, encoding="unicode")
        assert "Src_Data_Key_Txt" not in text and "Odag1_Curr_Ind" not in text, w.get("name")


def _actions():
    root = _root()
    boards = {d.get("name"): [z.get("name") for z in d.iter("zone") if z.get("name") and z.get("type") is None] for d in root.find("dashboards")}
    found = []
    for a in root.find("actions"):
        source = a.find("source")
        board = source.get("dashboard")
        param = {p.get("name"): p.get("value") for p in a.iter("param")}
        left_out = param["exclude"].split(",")
        not_source = [e.get("name") for e in source.findall("exclude-sheet")]
        sources = [source.get("worksheet")] if source.get("worksheet") else [s for s in boards[board] if s not in not_source]
        assert set(sources) | set(not_source) <= set(boards[board]), a.get("caption")
        assert set(left_out) - {""} <= set(boards[param["target"]]), a.get("caption")
        assert param["target"] == board and a.find("activation").get("type") == "on-select", a.get("caption")
        found.append((board, sources, [s for s in boards[board] if s not in left_out], param.get("on-empty")))
    return found


def test_a_clicked_rule_filters_the_exceptions_and_the_rule_library():
    risks = [(s, t) for d, s, t, _ in _actions() if d == "6 Universe risks and errors"]
    for rule in ("GRE results by rule", "Top failing rules by period"):
        assert [t for s, t in risks if rule in s] == [["Risk and error list"], ["GRE rules"]], rule
    assert [t for s, t in risks if "Risk and error list" in s] == [["ODAG1 record"]]


def test_the_workbook_uses_only_actions_tableau_loads():
    assert {a.tag for a in _root().find("actions")} == {"action"}
    assert "nav-action" not in TWB.read_text()


def test_clicks_open_the_records_behind_them():
    clicks = {(d, s): t for d, sources, t, _ in _actions() for s in sources}
    assert clicks[("5 Universe data", "Determination by request type")] == ["Universe records"]
    assert clicks[("5 Universe data", "Universe by area")] == ["Universe records"]
    assert clicks[("7 Weekly sample", "Case list")] == ["Exceptions of a case"]
    assert clicks[("3 All samples", "All samples")] == ["Exceptions on sampled cases"]
    names = [a.get("name") for a in _root().find("actions")]
    assert names == [f"[Action{i}]" for i in range(1, len(names) + 1)]


def test_every_column_is_named_after_its_table():
    prefix = {"01": "UNIVERSE_SAMPLE_", "02": "SAMPLING_RUN_", "03": "SAMPLING_RULE_", "04": "SAMPLE_",
              "05": "SAMPLING_RUN_FIGURE_", "06": "UNIVERSE_SAMPLE_ISSUE_", "07": "SAMPLING_REVALIDATION_",
              "08": "SAMPLING_REFINEMENT_", "09": "REQUEST_BATCH_", "11": "GRE_RULE_",
              "12": "GRE_RESULT_", "13": "GRE_EXCEPTION_", "14": "GRE_RUN_",
              "16": "UNIVERSE_ODAG1_", "17": "SAMPLE_SELECTION_", "18": "RUN_TYPE_COMPARE_", "19": "FIGURE_CASE_",
              "20": "RUN_TYPE_COMPARE_", "21": "RUN_TYPE_COMPARE_", "22": "UNIVERSE_ODAG1_",
              "23": "GRE_EXCEPTION_", "24": "SAMPLE_"}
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
        assert "rule_group, ' -_/&.,()', '')) LIKE 'UMCM1%'" in text, f.name
        assert "'ODAG1%'" not in text, f.name


def test_gre_sheets_filter_by_the_exceptions_batch_run_type_and_report_period():
    gre = _sql("13_GRE_exceptions.sql")
    for col in ("batch_schedule", "exception_flag"):
        assert col not in gre, col
    root = _root()
    assert " AS GRE_EXCEPTION_RPT_START_DT" in _sql("23_Exception_reports.sql")
    want = {"Risk KPIs": "Calculation_043", "Timeliness KPIs": "Calculation_043", "Exceptions by service type": "Calculation_043",
            "Risk trends": "Calculation_040"}
    joined = {"Risk KPIs", "Exceptions by service type"}
    for w in root.find("worksheets"):
        text = ET.tostring(w, encoding="unicode")
        assert "GRE_EXCEPTION_BATCH_ID" not in text and "GRE_EXCEPTION_FLAG" not in text, w.get("name")
        if w.get("name") in want:
            assert f"[none:{want[w.get('name')]}:nk]" in text, w.get("name")
            assert w.get("name") in joined or "UNIVERSE_ODAG1_" not in text, w.get("name")
    dash = next(d for d in root.find("dashboards") if d.get("name") == "6 Universe risks and errors")
    params = {z.get("param") for z in dash.iter("zone")}
    assert "[federated.odag1_sampling].[none:Calculation_066:nk]" in params
    assert "[federated.odag1_sampling].[none:Calculation_043:nk]" in params


def test_gre_reads_active_rules_current_exceptions_and_types_by_severity():
    rules = _sql("11_GRE_rules.sql")
    gre = _sql("13_GRE_exceptions.sql")
    assert "WHERE gre_rule.act_ind = 1 AND" in rules
    assert "QUALIFY ROW_NUMBER() OVER (PARTITION BY rule_id ORDER BY act_ind DESC, seq_no DESC) = 1" in gre and "gre_exception.etl_is_curr_ind = 'Y'" in gre
    assert "issue_category" not in rules and "issue_category" not in gre
    assert "UPPER(TRIM(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(severity, '[[:space:]]*-[[:space:]]*', ' - ', 1, 0, 'c'), '[[:space:]]*,[[:space:]]*', ', ', 1, 0, 'c'), '[[:space:]]+', ' ', 1, 0, 'c'))) AS VARCHAR(500)) AS Severity_Txt" in gre and "gre_rule.Severity_Txt AS GRE_EXCEPTION_SEVERITY" in gre


def test_no_query_derives_a_date_from_the_batch_id():
    for f in sorted(SQL.glob("*.sql")):
        assert "Batch_Dt" not in f.read_text() and "BATCH_DT" not in f.read_text(), f.name


def test_text_is_compared_with_case_spacing_and_punctuation_ignored():
    pattern = re.compile(r"(?:UPPER\(TRIM\([\w.]+\)\)|UPPER\([\w.]+\)|TRIM\([\w.]+\))\s*(?:=|LIKE|IN)\s*\(?'([^']*)'")
    for f in sorted(SQL.glob("*.sql")):
        text = f.read_text()
        for lit in pattern.findall(text):
            assert len(lit) <= 1 or lit.startswith("%"), (f.name, lit)
        for lit in re.findall(r"(?:OTRANSLATE\([\w.]+, ' -_/&\.,\(\)', ''\)\)|\w+_Txt) (?:=|LIKE) '([A-Z][^a-z']*)'", text):
            assert re.fullmatch(r"[A-Z0-9%]+", lit), (f.name, lit)
    assert "'DRUGSBIOLOGICSPARTB'" in _sql("01_Universe.sql")


def test_odag1_rows_are_classified_the_same_way_as_the_sampling_universe():
    flat = lambda t: re.sub(r"\s+", " ", t)
    universe, odag1 = flat(_sql("01_Universe.sql")), flat(_sql("16_ODAG1_data.sql"))
    for name, column in (("DETERMINATION", "DETERMINATION"), ("PROCESSING", "PROCESSING"), ("FUNCTIONAL_AREA", "SERVICE_AREA")):
        rule = universe[:universe.index(f" END AS UNIVERSE_SAMPLE_{name}")]
        rule = rule[max(rule.rfind(", CASE WHEN"), rule.rfind(", CASE odag1_case"), rule.rfind(", CASE UPPER")) + 2:]
        rule = rule.replace("odag1_case.", "odag1.")
        assert f"{rule} END AS UNIVERSE_ODAG1_{column}" in odag1, name


def test_no_query_is_limited_to_one_run_type():
    for f in sorted(SQL.glob("*.sql")):
        assert not re.search(r"(?:=|IN \()\s*'(?:DLY|WKLY|MNTH|ADH)'\)?(?!,)", _flat(f.read_text())), f.name
    batches = _sql("09_Batches.sql")
    assert "sampling_run ON sampling_run.Run_Key = request_control.Btch_ID AND sampling_run.Run_Ty = request_control.Run_Ty" in batches


SECTIONS = {
    "Calculation_065": ("Calculation_042", UNIVERSE_TILES + ["Universe KPIs", "Determination by request type", "Days to decision",
                                                               "Universe by area", "Late records KPIs", "All records"]),
    "UNIVERSE_SAMPLE_RUN_TY": ("Calculation_070", ["Universe funnel", "Top CPT codes", "Engine checks", "Sample vs universe"]),
    "Calculation_066": ("Calculation_043", RISK_TILES + ["Risk KPIs", "Records by risk KPIs", "Exceptions by service type",
                                                           "GRE results by rule", "All exceptions"]),
    "SAMPLE_RPT_RUN_TY": ("Calculation_044", SAMPLE_TILES + ["Sample KPIs", "Sample mix", "Case list", "Target vs picked", "Caps", "Cases left out",
                                                "Exceptions on sampled cases", "All samples"]),
    "SAMPLING_RUN_RPT_RUN_TY": ("Calculation_046", ["Run log"]),
    "REQUEST_BATCH_RPT_RUN_TY": ("Calculation_047", ["Batches"]),
}
TRENDS = {"Universe trends": ("Calculation_065", "Calculation_118"), "Record trends": ("Calculation_065", "Calculation_118"),
          "CPT trends": ("UNIVERSE_SAMPLE_RUN_TY", "Calculation_048"), "Risk trends": ("Calculation_066", "Calculation_040"),
          "Sample trends": ("SAMPLE_RPT_RUN_TY", "Calculation_049")}


def test_each_section_filters_on_its_own_run_type_and_report_period():
    root = _root()
    sheets = {w.get("name"): ET.tostring(w, encoding="unicode") for w in root.find("worksheets")}
    for rt, (period, names) in SECTIONS.items():
        for n in names:
            assert f'column="[federated.odag1_sampling].[none:{rt}:nk]"' in sheets[n], (n, rt)
            assert f'column="[federated.odag1_sampling].[none:{period}:nk]"' in sheets[n], (n, period)
    _, ds = _tables()
    calcs = {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    table_field = {v: k for k, v in PICKS.items()}
    for rt, (period, _) in SECTIONS.items():
        newest = "_REPORT_RANK] % 100000 = 1 THEN" if rt in table_field else f"FIXED [{rt}]"
        assert newest in calcs[period] and "+ ' (Latest Batch)' ELSE" in calcs[period], period
    for w in root.find("worksheets"):
        text = ET.tostring(w, encoding="unicode")
        assert "Parameter 6]" not in text and "Parameter 14]" not in text, w.get("name")


def test_trends_compare_scheduled_run_types_each_on_its_own_line():
    root = _root()
    _, ds = _tables()
    calcs = {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    sheets = {w.get("name"): w for w in root.find("worksheets")}
    table_field = {v: k for k, v in PICKS.items()}
    for n, (rt, sched) in TRENDS.items():
        rt = table_field.get(rt, rt)
        text = ET.tostring(sheets[n], encoding="unicode")
        assert all(f"'{v}'" in calcs[sched] for v in ("DLY", "WKLY", "MNTH")), sched
        assert f'column="[federated.odag1_sampling].[none:{sched}:nk]"' in text, n
        assert f'<lod column="[federated.odag1_sampling].[none:{rt}:nk]"' in text, n
        assert ("[none:Calculation_059:ok]" if n == "CPT trends" else "[tdy:") in sheets[n].find("table/cols").text and "tmn:" not in text and "twk:" not in text, n


def test_overview_keeps_odag1_exceptions_and_sampling_apart():
    root = _root()
    dash = next(d for d in root.find("dashboards") if d.get("name") == "4 Overview")
    cards = {z.get("param") for z in dash.iter("zone") if z.get("type") == "filter"}
    for f in ("Calculation_065", "Calculation_042", "Calculation_066", "Calculation_043",
              "SAMPLE_RPT_RUN_TY", "Calculation_044"):
        assert f"[federated.odag1_sampling].[none:{f}:nk]" in cards, f
    heads = ["".join(r.text or "" for r in z.iter("run")) for z in dash.iter("zone") if z.get("type") == "text"]
    for h in ("ODAG1 data", "GRE exceptions", "Sampling", "Trends"):
        assert h in heads, h
    top = {z.get("name") or z.get("param"): int(z.get("y")) for z in dash.iter("zone") if z.get("type") in (None, "paramctrl")}
    assert top["Sample KPIs"] < top["[Parameters].[Parameter 15]"] < top["Universe trends"] == top["Risk trends"] == top["Sample trends"]


def test_every_sheet_loads_with_its_shelves_and_fields():
    root = _root()
    dsmap = {d.get("name"): d for d in root.find("datasources")}
    for w in root.find("worksheets"):
        for tag in ("rows", "cols"):
            t = w.find("table/" + tag)
            if t is not None and t.text and t.text.count("].[") > 1:
                assert t.text.startswith("(") and t.text.endswith(")"), (w.get("name"), tag)
        deps = {d.get("datasource"): d for d in w.iter("datasource-dependencies")}
        params = {c.get("name") for c in deps["Parameters"].findall("column")} if "Parameters" in deps else set()
        for name, dep in deps.items():
            if name == "Parameters":
                assert dep.findall("column"), w.get("name")
                continue
            have = {c.get("name") for c in dep.findall("column")}
            for ci in dep.findall("column-instance"):
                assert ci.get("column") in have, (w.get("name"), ci.get("column"))
            allc = {c.get("name"): c for c in dsmap[name].findall("column")}
            for c in dep.findall("column"):
                calc = c.find("calculation")
                if calc is None:
                    continue
                f = calc.get("formula")
                for p in re.findall(r"\[Parameters\]\.\[([^\]]+)\]", f):
                    assert f"[{p}]" in params, (w.get("name"), c.get("caption"), p)
                f = re.sub(r"'[^']*'", "", re.sub(r"\[Parameters\]\.\[[^\]]+\]", "", f))
                for ref in re.findall(r"\[([^\]]+)\]", f):
                    if f"[{ref}]" in allc:
                        assert f"[{ref}]" in have, (w.get("name"), c.get("caption"), ref)
        text = ET.tostring(w, encoding="unicode")
        for ds, f in re.findall(r"\[(federated\.\w+)\]\.\[([^\]:][^\]]*)\]", text):
            if f != "Multiple Values":
                inst = {ci.get("name") for ci in deps[ds].findall("column-instance")}
                assert f"[{f}]" in inst or f"[{f}]" in {c.get("name") for c in deps[ds].findall("column")}, (w.get("name"), f)


def test_rows_without_a_report_period_are_not_filtered_out():
    _, ds = _tables()
    calcs = {c.get("caption"): c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    for k, f in calcs.items():
        if k.startswith(("Report start (", "Report end (")):
            assert re.search(r"ISNULL\(|IFNULL\(", f) and "'No report period" in f, k


def test_every_sheet_view_lists_its_parts_in_the_order_tableau_requires():
    order = ["datasources", "mapsources", "datasource-dependencies", "filter", "computed-sort", "perspectives", "slices", "aggregation"]
    for w in _root().find("worksheets"):
        tags = ["computed-sort" if c.tag in ("natural-sort", "manual-sort") else c.tag for c in w.find("table/view")]
        assert all(t in order for t in tags), (w.get("name"), tags)
        idx = [order.index(t) for t in tags]
        assert idx == sorted(idx), (w.get("name"), tags)


def test_mark_encodings_keep_tableaus_order():
    order = ["color", "size", "shape", "text", "lod", "tooltip"]
    for e in _root().iter("encodings"):
        idx = [order.index(c.tag) for c in e]
        assert idx == sorted(idx), [c.tag for c in e]


def test_the_workbook_declares_every_format_feature_it_uses():
    text = TWB.read_text()
    manifest = _root().find("document-format-change-manifest")
    have = {c.tag for c in manifest}
    needs = {"-sort column=": {"SortTagCleanup"},
             "<simple-id ": {"SheetIdentifierTracking", "WindowsPersistSimpleIdentifiers"},
             "object-graph>": {"_.fcp.ObjectModelEncapsulateLegacy.true...ObjectModelEncapsulateLegacy"},
             "ObjectModelTableType.true...column": {"_.fcp.ObjectModelTableType.true...ObjectModelTableType"}}
    for used, tags in needs.items():
        if used in text:
            assert tags <= have, (used, tags - have)


def test_the_workbook_has_no_markup_tableau_rejected_before():
    text = TWB.read_text()
    for bad in ("fontstyle=", "<sort ", "visual-id-pres-model", "dim-percentage", "measure-percentage"):
        assert (bad in text) is False, bad


def test_every_sheet_reads_a_data_source_the_workbook_has():
    root = _root()
    names = {d.get("name") for d in root.find("datasources")}
    for w in root.find("worksheets"):
        for d in w.find("table/view/datasources"):
            assert d.get("name") in names, (w.get("name"), d.get("name"))
        for d in w.iter("datasource-dependencies"):
            assert d.get("datasource") in names, (w.get("name"), d.get("datasource"))


def test_every_data_source_connects_to_teradata_through_one_named_connection():
    for d in _root().find("datasources"):
        if d.get("name") == "Parameters":
            continue
        named = d.findall("connection/named-connections/named-connection")
        assert len(named) == 1, d.get("name")
        conn = named[0].find("connection")
        assert conn.get("class") == "teradata" and conn.get("server") == "TERADATA_SERVER", d.get("name")
        rels = {r.get("connection") for r in d.iter("relation") if r.get("type") == "text"}
        assert rels == {named[0].get("name")}, d.get("name")


def test_functional_areas_stay_apart_under_their_parent_group():
    for f in ("01_Universe.sql", "04_Sample.sql"):
        t = _sql(f)
        for area in ("'OP Medical'", "'IP Medical'", "'DME'", "'HHC'", "'IP PAC'", "'Part B'", "'BH'"):
            assert f"THEN {area}" in t or f"ELSE {area}" in t, (f, area)
    group = _field("SAMPLE_AREA_GROUP")
    assert "WHEN 'OP Medical' THEN 'Medical' WHEN 'IP Medical' THEN 'Medical'" in group
    assert "WHEN 'DME' THEN 'OP PAC' WHEN 'HHC' THEN 'OP PAC'" in group
    sheets = {w.get("name"): w.find("table/rows").text for w in _root().find("worksheets")}
    for sheet, rt, pre in (("Sample mix", "SAMPLE_RPT_RUN_TY", "SAMPLE"),):
        assert sheets[sheet] == (f"([federated.odag1_sampling].[none:{rt}:nk] / "
                                 f"([federated.odag1_sampling].[none:{pre}_AREA_GROUP:nk] / "
                                 f"[federated.odag1_sampling].[none:{pre}_FUNCTIONAL_AREA:nk]))"), sheet


def test_both_relation_variants_list_every_table_of_the_model():
    for d in _root().find("datasources"):
        graph = next((e for e in d if e.tag.endswith("object-graph")), None)
        if graph is None:
            continue
        tables = sorted(o.get("caption") for o in graph.iter("object"))
        conn = d.find("connection")
        for variant in ("false", "true"):
            rel = conn.find(f"_.fcp.ObjectModelEncapsulateLegacy.{variant}...relation")
            names = sorted(r.get("name") for r in rel.iter("relation")) if rel.get("type") == "collection" else [rel.get("name")]
            assert names == tables, (d.get("name"), variant)


BATCHES = {"UNIVERSE_SAMPLE_RUN_TY": ("UNIVERSE_SAMPLE_BTCH_ID", "Calculation_071"),
           "Calculation_065": ("UNIVERSE_ODAG1_BTCH_ID", "Calculation_051"),
           "Calculation_066": ("GRE_EXCEPTION_RUN_KEY", "Calculation_052"),
           "SAMPLE_RPT_RUN_TY": ("SAMPLE_SMPL_RUN_KEY", "Calculation_053"),
           "SAMPLING_RUN_RPT_RUN_TY": ("SAMPLING_RUN_KEY", "Calculation_055"),
           "REQUEST_BATCH_RPT_RUN_TY": ("REQUEST_BATCH_BTCH_ID", "Calculation_056")}


def _filters(sheet):
    return {f.get("column").split(":")[1]: f for f in sheet.iter("filter")}


def _opens_on(run_type_field):
    if run_type_field in ("Calculation_065", "Calculation_066"):
        return ("member", '"Daily"')
    return ("level-members", None) if run_type_field.startswith("Calculation_") else ("member", '"WKLY"')


def _only_true(sheet, calc):
    f = _filters(sheet)[calc]
    return f.get("context") is None and (f[0].get("function"), f[0].get("member")) == ("member", "true")


def test_every_count_and_trend_opens_on_one_run_type():
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    for rt, (start, names) in SECTIONS.items():
        for n in names:
            f = _filters(sheets[n])
            assert (f[rt][0].get("function"), f[rt][0].get("member")) == _opens_on(rt), n
            assert f[start][0].get("function") == f[BATCHES[rt][1]][0].get("function") == "level-members", n
            assert all(f[c].get("context") == "true" for c in (rt, start, BATCHES[rt][1])), n
            assert _only_true(sheets[n], (LISTS if n in LIST_PAGES else SHOWS)[start]), n
    for n, (rt, _) in TRENDS.items():
        f = _filters(sheets[n])[rt]
        assert (f[0].get("function"), f[0].get("member")) == _opens_on(rt) and f.get("context") == "true", n
        assert rt not in FIRST or _only_true(sheets[n], RUN_TYPE_SHOWS[rt]), n


def test_latest_is_one_batch_of_each_run_type():
    _, ds = _tables()
    calcs = {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    for rt, (start, _) in SECTIONS.items():
        batch, end = BATCHES[rt]
        by_time = {v: k for k, v in PICKS.items()}.get(rt)
        rt = by_time or rt
        if by_time:
            assert re.match(r"IF \[\w+_REPORT_RANK\] % 100000 = 1 THEN IFNULL\(MID\(\[", calcs[start]), start
            assert "_PERIOD_BATCHES]" in calcs[end] and "FIXED" not in calcs[start] + calcs[end], end
        else:
            assert calcs[start].startswith(f"IF [{batch}] = {{ FIXED [{rt}] : MAX("), start
            assert f"COUNTD([{batch}])" in calcs[end] and f"FIXED [{rt}], " in calcs[end], end
        assert not re.search(r"\{ *FIXED *:|\{ *MAX", calcs[start] + calcs[end]), start


def test_every_filter_card_lists_only_what_goes_with_the_others():
    root = _root()
    for d in root.find("dashboards"):
        several = d.get("name")[:2] in ("1 ", "2 ", "3 ")
        for z in d.iter("zone"):
            if z.get("type") == "filter":
                opens_daily = z.get("param").endswith(("Calculation_065:nk]", "Calculation_066:nk]"))
                assert z.get("values") == ("database" if opens_daily else "relevant"), (d.get("name"), z.get("param"))
                field = z.get("param").split(":")[1]
                if field in SECTIONS or field in FIRST:
                    assert z.get("mode") == "dropdown", (d.get("name"), field)
                elif field in SHOWS or field in {v[1] for v in BATCHES.values()}:
                    assert z.get("mode") == ("checkdropdown" if several else "dropdown"), (d.get("name"), field)
    for w in root.find("worksheets"):
        for f in w.iter("filter"):
            if f.get("filter-group"):
                opens_daily = f.get("column").endswith(("Calculation_065:nk]", "Calculation_066:nk]"))
                assert f[0].get("{http://www.tableausoftware.com/xml/user}ui-domain") == ("database" if opens_daily else "relevant"), (w.get("name"), f.get("column"))


def test_the_list_pages_filter_by_run_type_dates_batch_and_search():
    boards = {d.get("name"): d for d in _root().find("dashboards")}
    for page, start, batch in (("1 All records", "Calculation_042", "UNIVERSE_ODAG1_BTCH_ID"), ("2 All exceptions", "Calculation_043", "GRE_EXCEPTION_RUN_KEY"),
                               ("3 All samples", "Calculation_044", "SAMPLE_SMPL_RUN_KEY")):
        cards = {z.get("param").split(":")[1] for z in boards[page].iter("zone") if z.get("type") == "filter"}
        assert {start, batch} <= cards and cards & set(SECTIONS), page
        assert {"[Parameters].[Parameter 18]", "[Parameters].[Parameter 19]"} <= {z.get("param") for z in boards[page].iter("zone")}, page
    calcs = {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in _tables()[1].findall("column") if c.find("calculation") is not None}
    for calc in LISTS.values():
        assert calcs[calc].endswith("OR [Parameters].[Parameter 18] = 'Every report picked' THEN 1 ELSE 0 END) = 1"), calc


def test_a_report_filter_always_has_one_batch_per_mark():
    for w in _root().find("worksheets"):
        if set(_filters(w)) & (set(SHOWS.values()) | set(LISTS.values())):
            rows = w.find("table/rows").text or ""
            for p in w.iter("pane"):
                assert re.search(r"(BTCH_ID|RUN_KEY):", rows + "".join(e.get("column") for e in p.iter("lod"))), w.get("name")


def test_numbers_are_split_by_the_run_they_belong_to():
    rows = {w.get("name"): w.find("table/rows").text for w in _root().find("worksheets")}
    for n, f in (("Universe KPIs", "UNIVERSE_ODAG1_RPT_START_DT"), ("Risk KPIs", "GRE_EXCEPTION_RPT_START_DT"),
                 ("Sample KPIs", "SAMPLE_RPT_START_DT"),
                 ("Determination by request type", "UNIVERSE_ODAG1_RUN_TY"), ("Days to decision", "UNIVERSE_ODAG1_RUN_TY"),
                 ("Exceptions by service type", "GRE_EXCEPTION_RPT_RUN_TY"),
                 ("Universe funnel", "UNIVERSE_SAMPLE_RUN_TY"), ("Top CPT codes", "UNIVERSE_SAMPLE_RUN_TY"),
                 ("GRE results by rule", "GRE_RESULT_RPT_RUN_TY"),
                 ("Universe by area", "UNIVERSE_ODAG1_RUN_TY")):
        assert rows[n].lstrip("(").startswith((f"[federated.odag1_sampling].[none:{f}:nk]", f"[federated.odag1_sampling].[none:{f}:ok]")), n


def test_top_cpt_codes_are_ranked_within_the_run_type():
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    for n in ("Top CPT codes", "CPT trends"):
        assert _filters(sheets[n])["UNIVERSE_SAMPLE_RUN_TY"].get("context") == "true", n


def test_the_record_key_is_labelled_the_same_everywhere():
    for f in ("13_GRE_exceptions.sql", "16_ODAG1_data.sql"):
        t = _flat(_sql(f))
        assert "'AUTHZN_ID=' ||" in t and "'|AUTHZN_REVSN_NUM=' ||" in t, f
    _, ds = _tables()
    calcs = {c.get("name"): c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    for c in ("[Calculation_027]", "[Calculation_028]"):
        assert calcs[c].startswith("'AUTHZN_ID=' + ") and "'|AUTHZN_REVSN_NUM=' + " in calcs[c], c


def test_the_guides_show_every_calculation_and_dashboard_item_as_built():
    _, ds = _tables()
    calcs = [c.find("calculation").get("formula") for c in ds.findall("column") if c.find("calculation") is not None]
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        text = (TWB.parent / g).read_text()
        assert not [c for c in calcs if "[Parameters]" not in c and "[Calculation_" not in c and c not in text], g
        for gone in ("Report from", "Report to**", "In GRE run", "ODAG1 Report periods"):
            assert gone not in text, (g, gone)


def test_a_batch_with_no_report_period_keeps_its_run_type():
    for f in ("02_Runs.sql", "04_Sample.sql", "05_Run_figures.sql"):
        text = _sql(f)
        item = text[:re.search(r" AS \w+_RPT_RUN_TY\b", text).start()].rsplit(" AS ", 2)[-2:]
        assert "report_period.Rc_Run_Ty" not in " ".join(item), f
    assert "COALESCE(request_control.Run_Ty, sampling_run.Run_Ty) AS REQUEST_BATCH_RPT_RUN_TY" in _sql("09_Batches.sql")


def test_no_calculation_takes_a_date_across_run_types():
    _, ds = _tables()
    for c in ds.findall("column"):
        f = c.find("calculation")
        assert f is None or not re.search(r"\{ *(FIXED *:|MAX)", f.get("formula")), c.get("caption")


def _calcs():
    _, ds = _tables()
    return {c.get("caption"): c.find("calculation").get("formula") for c in ds.findall("column")
            if c.find("calculation") is not None}


def test_every_measure_names_sheet_says_which_measures_it_shows():
    for w in _root().find("worksheets"):
        if ":Measure Names]" in (w.find("table/cols").text or ""):
            f = [x for x in w.iter("filter") if x.get("column").endswith("[:Measure Names]")]
            assert f, w.get("name")
            names = {i.get("name") for i in w.iter("column-instance")}
            for g in f[0].iter("groupfilter"):
                if g.get("member"):
                    assert g.get("member").split("].", 1)[1].strip('"') in names, (w.get("name"), g.get("member"))


def test_record_sheets_show_every_odag1_column():
    cols = re.findall(r" AS (UNIVERSE_ODAG1_\w+)", _sql("16_ODAG1_data.sql"))
    cols = cols[:cols.index("UNIVERSE_ODAG1_RUN_TY")]
    assert len(cols) == 42
    cols.remove("UNIVERSE_ODAG1_BTCH_ID")
    rows = {w.get("name"): w.find("table/rows").text for w in _root().find("worksheets")}
    for n in ("All records", "ODAG1 record"):
        assert not [c for c in cols if f"[none:{c}:" not in rows[n]], n
    for n in LIST_PAGES - {"Exceptions on sampled cases"}:
        assert len(re.findall(r"\[(?:none|usr):", rows[n])) <= 50, n


def test_trends_can_be_read_by_period_month_quarter_or_year():
    root = _root()
    params = next(d for d in root.iter("datasource") if d.get("name") == "Parameters")
    trend_by = next(c for c in params if c.get("caption") == "Trend by")
    assert [m.get("value").strip('"') for m in trend_by.iter("member")] == ["Report period", "Month", "Quarter", "Year"]
    calcs = _calcs()
    for k in ("ODAG1", "Universe sample", "Exceptions", "Sample", "Runs"):
        assert all(f"DATETRUNC('{p}'" in calcs[f"Trend date ({k})"] for p in ("month", "quarter", "year")), k
    sheets = {w.get("name"): w.find("table/cols").text for w in root.find("worksheets")}
    for n in TRENDS:
        assert re.search(r"tdy:Calculation_(059|060|061|062|119):qk|none:Calculation_059:ok", sheets[n]), n
    for d in root.find("dashboards"):
        zones = list(d.iter("zone"))
        if {z.get("name") for z in zones} & set(TRENDS):
            assert "[Parameters].[Parameter 15]" in {z.get("param") for z in zones}, d.get("name")


def test_a_rerun_period_counts_once_in_the_trends():
    for k, f in _calcs().items():
        if k.startswith("Scheduled run type ("):
            assert "= 'MNTH' OR " in f and "= 'MNT')" in f, k
            if k in ("Scheduled run type (Exceptions)", "Scheduled run type (ODAG1)"):
                assert re.search(r"AND \[\w+_NEWEST_LOAD_IND\] = 1$", f), k
            else:
                assert re.search(r"AND \[(\w+)\] = \{ FIXED \[\w+_RUN_TY\], \[\w+_PERIOD\] : MAX\(\[\1\]\) \}$", f), k


def test_weekly_measures_apply_to_weekly_runs_only():
    calcs = _calcs()
    assert calcs["Selected vs target"] == "SUM([SAMPLE_CASE_CNT]) - MAX([SAMPLE_TARGET_CNT])"
    assert "sampling_run.Target_Cnt" in (SQL / "04_Sample.sql").read_text()
    assert calcs["Delivery"].startswith("IF [SAMPLING_RUN_RPT_RUN_TY] <> 'WKLY' THEN 'No deadline'")


def test_results_about_the_decision_make_a_record_high_risk():
    gre, flag = _sql("13_GRE_exceptions.sql"), _calcs()["Decision making error flag"]
    assert " AS GRE_EXCEPTION_RECORD_DECISION_CNT" in gre
    for word in ("DECISION", "DETERMINATION", "DETRMTN"):
        assert f"'{word}'" in flag and word in gre, word
    assert "[GRE_EXCEPTION_RECORD_DECISION_CNT] >= 1" in _calcs()["Record risk"]


def test_late_means_a_failed_gre_timeliness_rule_everywhere():
    calcs = _calcs()
    assert [k for k in calcs if "late" in k.lower().split()] == ["Late (GRE timeliness rules)", "Late %"]
    assert calcs["Late %"] == "[Calculation_085] / COUNT([UNIVERSE_ODAG1_RECORD_KEY])"
    params = {c.get("caption") for c in next(d for d in _root().iter("datasource") if d.get("name") == "Parameters")}
    assert not params & {"Standard decision days", "Expedited decision days"}


def test_severity_trends_cover_daily_weekly_and_monthly_runs():
    w = {w.get("name"): w for w in _root().find("worksheets")}["Severity trends by run type"]
    rows = w.find("table/rows").text
    assert rows.startswith("([federated.odag1_sampling].[none:GRE_EXCEPTION_RPT_RUN_TY:nk] / (")
    assert "[sum:GRE_EXCEPTION_CNT:qk]" in rows and "[usr:Calculation_063:qk]" in rows
    assert w.find("table/panes/pane/encodings/color").get("column") == "[federated.odag1_sampling].[none:Calculation_136:nk]"
    assert _filters(w)["Calculation_040"][0].get("member") == "true"
    assert _filters(w)["Calculation_066"].get("context") == "true"
    assert _only_true(w, "Calculation_116") and _only_true(w, "Calculation_163")
    tip = next(p for p in w.iter("pane") if p.get("id") == "3").find("customized-tooltip")
    assert tip.get("show-buttons") == "false"
    for line in ("Exceptions: ", "Prior report: ", "Change", "Alert threshold", "Status"):
        assert line in "".join(tip.itertext()), line


def test_the_dashboard_shows_current_exceptions_only():
    gre = _sql("13_GRE_exceptions.sql")
    assert "WHERE gre_exception.etl_is_curr_ind = 'Y' AND" in gre
    assert "orrected" not in TWB.read_text() and "orrected" not in gre


def test_the_dashboard_stays_in_scope():
    text = TWB.read_text()
    for gone in ("CMS submission", "Blocks CMS", "Result category", "alert check", "issue_category"):
        assert gone not in text, gone


def test_run_types_open_on_daily_then_weekly_monthly_and_ad_hoc():
    _, ds = _tables()
    calcs = {c.get("name")[1:-1]: c.find("calculation").get("formula") for c in ds.findall("column")
             if c.find("calculation") is not None}
    for calc, first in FIRST.items():
        label = re.match(r"CASE LEFT\((\[\w+_RUN_TY_LABEL\]), 1\) WHEN '1' THEN 'Daily' WHEN '2' THEN 'Weekly' WHEN '3' THEN 'Monthly' ELSE ", calcs[calc]).group(1)
        rank = f"(IF {label} = '4 No run type' THEN '5' ELSE LEFT({label}, 1) END)"
        table = {"Calculation_065": "UNIVERSE_ODAG1", "Calculation_066": "GRE_EXCEPTION"}.get(calc)
        if table:
            rank = f"INT([{table}_REPORT_RANK] / 100000)"
        assert calcs[first] == f"{rank} = {{ MIN({rank}) }}", first
    for start, newest in NEWEST.items():
        assert calcs[newest] == f"ENDSWITH([{start}], '(Latest Batch)')", newest
    assert "1 Default" not in TWB.read_text()
    for name in ("GRE_EXCEPTION_RUN_TY_LABEL", "GRE_RUN_RUN_TY_LABEL", "UNIVERSE_ODAG1_RUN_TY_LABEL"):
        assert "WHEN 'DLY' THEN '1 ' WHEN 'WKLY' THEN '2 ' WHEN 'MNTH' THEN '3 ' ELSE '4 ' END + " in _field(name), name


def test_sampling_sheets_offer_only_the_run_types_that_were_sampled():
    root = _root()
    for d in root.find("dashboards"):
        for z in d.iter("zone"):
            if z.get("type") == "filter" and d.get("name")[0] in "789":
                assert "UNIVERSE_ODAG1_" not in z.get("param") and "Calculation_065" not in z.get("param"), (d.get("name"), z.get("param"))
    for w in root.find("worksheets"):
        used = {i.get("column") for i in w.iter("column-instance")}
        if "[UNIVERSE_SAMPLE_CASE_CNT]" in used or "[UNIVERSE_SAMPLE_ISSUE_CNT]" in used:
            assert "UNIVERSE_SAMPLE_RUN_TY" in _filters(w), w.get("name")
            assert "UNIVERSE_ODAG1_" not in ET.tostring(w, encoding="unicode"), w.get("name")


def test_shared_filters_hold_the_same_field_and_pick_everywhere():
    groups = {}
    for w in _root().find("worksheets"):
        for f in w.iter("filter"):
            if f.get("filter-group"):
                picked = tuple(g.get("member") for g in f.iter("groupfilter"))
                groups.setdefault(f.get("filter-group"), set()).add((f.get("column"), picked))
    for g, uses in groups.items():
        assert len(uses) == 1, (g, uses)


def _sheet(name):
    return next(w for w in _root().find("worksheets") if w.get("name") == name)


def _on_dashboard(name):
    dash = next(d for d in _root().find("dashboards") if d.get("name") == name)
    return {z.get("name") for z in dash.iter("zone")}, {z.get("param") for z in dash.iter("zone")}


def test_exceptions_over_the_alert_threshold_are_flagged_on_the_exception_trends():
    assert _calcs()["Aberration (Exceptions)"] == (
        "IF ABS([Calculation_063]) > [Parameters].[Parameter 1] THEN 'Over threshold' ELSE 'Within threshold' END")
    for n in ("Risk trends", "Severity trends by run type"):
        pane = next(p for p in _sheet(n).iter("pane") if (p.get("y-axis-name") or "").endswith("[usr:Calculation_063:qk]"))
        assert pane.find("encodings/color").get("column").endswith("[usr:Calculation_079:nk]"), n
    assert "[Parameters].[Parameter 1]" in _on_dashboard("6 Universe risks and errors")[1]


def test_panes_with_their_own_marks_point_at_the_right_axis():
    for w in _root().find("worksheets"):
        axes = re.findall(r"\.\[((?:sum|usr|avg|cnt|ctd|min|max):\w+:qk)\]", w.find("table/rows").text or "")
        for p in w.iter("pane"):
            if p.get("y-axis-name"):
                assert axes[int(p.get("id")) - 1] in p.get("y-axis-name"), (w.get("name"), p.get("id"))
        across = re.findall(r"\.\[((?:sum|usr|avg|cnt|ctd|min|max):\w+:qk)\]", w.find("table/cols").text or "")
        for p in w.iter("pane"):
            if p.get("x-axis-name"):
                assert across[int(p.get("id")) - 1] in p.get("x-axis-name"), (w.get("name"), p.get("id"))


def test_every_chart_axis_has_a_title():
    for w in _root().find("worksheets"):
        shelves = (w.find("table/rows").text or "") + (w.find("table/cols").text or "")
        titled = {f.get("field") for f in w.iter("format") if f.get("attr") == "title"}
        for axis in re.findall(r"\[federated\.\w+\]\.\[\w+:\w+:qk\]", shelves):
            assert axis in titled, (w.get("name"), axis)


def test_the_exception_rate_counts_every_record_of_the_batch():
    f = _calcs()["Exception rate"]
    assert f == "COUNTD([GRE_EXCEPTION_RECORD_KEY]) / MAX([GRE_EXCEPTION_BATCH_RECORDS])"
    gre = _sql("23_Exception_reports.sql")
    assert "COUNT(DISTINCT " in gre and "AS Batch_Records" in gre and "total_records" not in gre
    assert "batch_total ON batch_total.Batch_Run_Key = report_period.Rc_Btch_ID" in gre
    assert "usr:Calculation_078:qk" in ET.tostring(_sheet("Risk KPIs"), encoding="unicode")


def test_late_decisions_on_the_universe_page_come_from_the_gre_rules():
    assert _calcs()["Late (GRE timeliness rules)"] == (
        "COUNTD(IF CONTAINS(UPPER([GRE_EXCEPTION_SEVERITY]), 'TIMELI') THEN [GRE_EXCEPTION_RECORD_KEY] END)")
    text = ET.tostring(_sheet("Days to decision"), encoding="unicode")
    assert "Calculation_085" in text and "Calculation_009" not in text


def test_the_pulls_list_shows_every_batch_of_the_run_type():
    fields = set(_filters(_sheet("Universe pulls"))) - {"Measure Names]"}
    assert fields == {"Calculation_065", "Calculation_115"}


def test_the_case_list_shows_risk_and_keeps_cases_without_exceptions():
    w = _sheet("Case list")
    rows = w.find("table/rows").text
    assert "Calculation_081" in rows and "STRATUM_PATH" in rows and "SELECTION_STAT" not in rows
    text = ET.tostring(w, encoding="unicode")
    assert "DESIGN_WEIGHT" not in text
    shown = {e.get("column").split("].", 1)[1] for e in w.find("table/panes/pane/encodings")}
    assert {"[usr:Calculation_082:qk]", "[sum:SAMPLE_CASE_CNT:qk]", "[none:Calculation_027:nk]"} <= shown
    assert w.find("table/view/natural-sort").get("column").endswith("[none:SAMPLE_SMPL_ORDER_NBR:ok]")


def test_sample_and_issue_rows_join_within_their_own_batch():
    _, ds = _tables()
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    pairs = {(e[0].get("op"), e[1].get("op")) for e in graph.iter("expression") if e.get("op") == "="}
    assert ("[UNIVERSE_SAMPLE_BTCH_ID]", "[SAMPLE_SMPL_RUN_KEY]") in pairs
    assert ("[UNIVERSE_SAMPLE_BTCH_ID]", "[UNIVERSE_SAMPLE_ISSUE_BTCH_ID]") in pairs


def test_top_failing_rules_are_ranked_within_the_run_type():
    w = _sheet("Top failing rules by period")
    f = _filters(w)
    assert f["Calculation_066"].get("context") == "true"
    assert f["GRE_EXCEPTION_DGR_NBR"][0].get("count") == "15"
    assert "[Calculation_094]" in f["GRE_EXCEPTION_DGR_NBR"][0][0].get("expression")
    assert "RULE_NM" not in w.find("table/rows").text + _sheet("GRE results by rule").find("table/rows").text


def test_dashboard_items_do_not_overlap_or_leave_the_page():
    for d in _root().find("dashboards"):
        boxes = [(z.get("name") or z.get("param") or z.get("id"), *(int(z.get(k)) for k in "xywh"))
                 for z in d.iter("zone") if z.get("type") != "layout-basic"]
        for n, x, y, w, h in boxes:
            assert x + w <= 100000 and y + h <= 100000, (d.get("name"), n)
        for i, (n, x, y, w, h) in enumerate(boxes):
            for m, a, b, c, e in boxes[i + 1:]:
                inside = min(x + w, a + c) - max(x, a), min(y + h, b + e) - max(y, b)
                assert min(inside) <= 100, (d.get("name"), n, m)


def test_the_guides_place_every_dashboard_item_where_the_workbook_does():
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        text = (DOCS / g).read_text()
        for d in _root().find("dashboards"):
            height = int(d.find("size").get("maxheight"))
            for z in d.iter("zone"):
                if z.get("name") and z.get("type") is None:
                    x, w = (int(z.get(k)) * 0.016 for k in "xw")
                    y, h = (int(z.get(k)) * height / 100000 for k in "yh")
                    rows = re.findall(rf"\| Sheet \*\*{re.escape(z.get('name'))}\*\* \([A-Z][A-Za-z ]+\) \| (\d+) \| (\d+) \| (\d+) \| (\d+) \|", text)
                    assert any(all(abs(int(v) - e) <= 1 for v, e in zip(r, (x, y, w, h))) for r in rows), (g, d.get("name"), z.get("name"))


def test_the_guides_have_a_section_for_every_sheet():
    names = [w.get("name") for w in _root().find("worksheets")]
    complete = re.findall(r"(?m)^#### 5\.\d+ (.+)$", (DOCS / "BUILD_COMPLETE_WORKBOOK.md").read_text())
    scratch = re.findall(r"(?m)^#### Sheet: (.+)$", (DOCS / "BUILD_FROM_SCRATCH.md").read_text())
    assert sorted(complete) == sorted(scratch) == sorted(names)


def test_every_metric_can_open_the_records_behind_it():
    boards = {d.get("name"): {z.get("name") for z in d.iter("zone") if z.get("name") and z.get("type") is None} for d in _root().find("dashboards")}
    lists = set(RECORD_LISTS) | {"Case list", "Compared records", "Figure cases", "Period record list", "Period exception list"}
    explained = {"4 Overview": set(), "5 Universe data": set(), "6 Universe risks and errors": {"GRE rules", "ODAG1 record"},
                 "7 Weekly sample": {"Exceptions of a case"}, "8 Sample metrics and CPT trends": set(), COMPARISON: set(), PERIODS: set()}
    for d, rest in explained.items():
        opens = {s for b, sources, target, _ in _actions() if b == d and set(target) <= lists for s in sources}
        assert opens == boards[d] - lists - rest - {HEADER}, d
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        text = (DOCS / g).read_text()
        for d, sources, target, _ in _actions():
            assert f"| {d} | Filter | {', '.join(sources)} | Select | {', '.join(target)} | " in text, (g, d)


def test_a_records_list_shows_one_report_and_at_most_1000_rows():
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    calcs = _calcs()
    assert calcs["First 1,000 rows"] == "INDEX() <= 1000"
    for n, (run_type, report) in RECORD_LISTS.items():
        f = _filters(sheets[n])
        assert f[run_type].get("context") == "true" and _only_true(sheets[n], report) and _only_true(sheets[n], "Calculation_165"), n
        assert not set(f) & set(SHOWS), n
        rows = re.findall(r"none:(\w+):", sheets[n].find("table/rows").text)
        assert len(rows) <= 16, n
        formula = next(c.find("calculation").get("formula") for c in _tables()[1].findall("column") if c.get("name") == f"[{report}]")
        detail = [e.get("column").split(":")[1] for e in sheets[n].iter("lod")]
        assert not [x for x in rows + detail if f"[{x}]" not in formula], n
    empties = [target for _, _, target, empty in _actions() if empty == "none"]
    assert [t[0] for t in empties] == ["Overview records", "Overview exceptions", "Overview samples", "Universe records", "Risk and error list",
                                       "Figure cases", "Universe sample records", "Compared records", "Period record list",
                                       "Period exception list"]


def test_every_query_reads_the_last_13_months_except_the_settings():
    window = re.compile(r"ADD_MONTHS\(CURRENT_DATE - \(EXTRACT\(DAY FROM CURRENT_DATE\) - 1\), -13\)")
    for f in SQL.glob("*.sql"):
        assert bool(window.search(_flat(f.read_text()))) == (f.name[:2] not in ("03", "11", "21")), f.name


def test_daily_trends_open_on_the_last_30_days():
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    params = {c.get("caption"): c for c in next(d for d in _root().iter("datasource") if d.get("name") == "Parameters")}
    shown = params["Daily trend shows"]
    assert shown.get("value") == '"Last 30 days"'
    assert [m.get("value").strip('"') for m in shown.iter("member")] == ["Last 30 days", "Last 60 days", "Last 90 days", "Full year"]
    for n, c in (("Universe trends", "162"), ("Record trends", "162"), ("Risk trends", "163"), ("Severity trends by run type", "163"),
                 ("Top failing rules by period", "163")):
        assert _only_true(sheets[n], f"Calculation_{c}"), n
    for c in ("Daily trend days (ODAG1)", "Daily trend days (Exceptions)"):
        assert "<> 'DLY' OR [Parameters].[Parameter 15] <> 'Report period' OR " in _calcs()[c], c


def test_the_comparison_page_shows_what_later_reports_fixed():
    sql = " ".join(_compare_calcs().values())
    for outcome in ("Fixed", "Still open", "New in later report", "Not in later report", "Rule not run", "Same decision", "Decision changed",
                    "Added in later report"):
        assert f"'{outcome}'" in sql, outcome
    board = next(d for d in _root().find("dashboards") if d.get("name") == COMPARISON)
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    names = {z.get("name") for z in board.iter("zone") if z.get("name")} - {HEADER}
    for n in names:
        assert [d.get("name") for d in sheets[n].find("table/view/datasources")] == ["federated.odag1_compare"], n
        assert _filters(sheets[n])["RUN_TYPE_COMPARE_PAIR"][0].get("member") == '"Daily to weekly"', n
    assert "SAMPLE" not in " ".join(ET.tostring(sheets[n], encoding="unicode") for n in names).upper()


def test_top_lists_have_no_keep_only_button_and_number_tables_line_up():
    for n in ("Top failing rules by period", "Top CPT codes", "CPT trends", "Rules by outcome"):
        assert _sheet(n).find("table/panes/pane/customized-tooltip").get("show-buttons") == "false", n
    for n in ("Target vs picked", "Caps", "Cases left out", "Days to decision", "Universe pulls", "GRE run log", "Batches", "Revalidation", "Sampling rules"):
        assert any(f.get("attr") == "text-align" and f.get("value") == "right" for f in _sheet(n).iter("format")), n


def test_only_kpis_and_charts_are_squeezed_into_their_box():
    squeezed = {*UNIVERSE_TILES, *SAMPLE_TILES, *RISK_TILES, "Records by risk KPIs", "Late records KPIs", "Comparison KPIs",
                "Exceptions by outcome", "Records by outcome", "Records earlier and later", "Exceptions per 100 records",
                "Fixed exceptions trend", "Areas by outcome", "Decision changes", HEADER,
                "Universe KPIs", "Risk KPIs", "Sample KPIs", "Universe trends", "Risk trends",
                "Sample trends", "Run trends", "Severity trends by run type", "Determination by request type",
                "Days to decision", "Sample vs universe", "Universe by area", "Record trends",
                "Exceptions by service type", "Sample mix", "Universe funnel", "Top CPT codes"}
    names = {"entire-view": "Entire View", "fit-width": "Fit Width", None: "Standard"}
    guides = [(DOCS / g).read_text() for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md")]
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    for d in _root().find("windows"):
        for v in d.iter("viewpoint") if d.get("class") == "dashboard" else ():
            n, zoom = v.get("name"), v.find("zoom")
            fit = zoom.get("type") if zoom is not None else None
            assert (fit == "entire-view") == (n in squeezed), (d.get("name"), n)
            if len(re.findall(r"\[none:", sheets[n].find("table/rows").text or "")) > 16:
                assert fit is None, n
            for t in guides:
                assert f"| Sheet **{n}** ({names[fit]}) |" in t, n


def test_two_severities_on_one_rule_get_one_spelling():
    def clean(v):
        for a, b in ((r"\s*-\s*", " - "), (r"\s*,\s*", ", "), (r"\s+", " ")):
            v = re.sub(a, b, v)
        return v.strip().upper()
    for v in ("compliance flag , Timeliness", "compliance flag ,Timeliness", "compliance flag,Timeliness"):
        assert clean(v) == "COMPLIANCE FLAG, TIMELINESS"
    for q in ("11_GRE_rules.sql", "12_GRE_results.sql", "13_GRE_exceptions.sql"):
        text = (DOCS / "custom_sql" / q).read_text()
        for part in ("'[[:space:]]*-[[:space:]]*', ' - '", "'[[:space:]]*,[[:space:]]*', ', '", "'[[:space:]]+', ' '"):
            assert part in text, (q, part)


def test_odag1_record_lists_100_records_until_one_is_clicked():
    w = _sheet("ODAG1 record")
    assert _calcs()["First 100 rows"] == "INDEX() <= 100"
    assert {"Calculation_167", "Calculation_132", "Calculation_066"} <= set(_filters(w))
    inst = next(i for i in w.iter("column-instance") if i.get("column") == "[Calculation_132]")
    assert inst.find("table-calc").get("ordering-type") == "Columns"
    assert w.find("table/view/computed-sort").get("direction") == "DESC"
    assert "Parameter 8]" not in TWB.read_text()


def test_every_field_has_a_short_name_of_its_own_and_the_guides_list_it():
    guides = [(DOCS / g).read_text() for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md")]
    for ds in _root().find("datasources"):
        if ds.get("name") == "Parameters":
            continue
        cols = [c for c in ds.findall("column") if ":" not in c.get("name")]
        names = [c.get("caption").lower() for c in cols]
        assert len(names) == len(set(names))
        for c in cols:
            if c.find("calculation") is None:
                assert all(f"| {c.get('name')[1:-1]} | {c.get('caption')} |" in t for t in guides), c.get("name")


def test_pages_are_spacious_and_titles_are_short():
    for w in _root().find("worksheets"):
        if w.get("name") != "ODAG1 record":
            assert len("".join(w.find("layout-options/title").itertext())) <= 80, w.get("name")
    for d in _root().find("dashboards"):
        height = int(d.find("size").get("maxheight"))
        boxes = [(z.get("name"), int(z.get("x")) * 0.016, int(z.get("y")) * height / 100000, int(z.get("w")) * 0.016,
                  int(z.get("h")) * height / 100000) for z in d.iter("zone") if z.get("name") not in (None, HEADER) and z.get("type") is None]
        for n, x, y, w, h in boxes:
            assert h >= (125 if "KPIs" in n else 275), (d.get("name"), n)
            for m, a, b, c, e in boxes:
                if m != n:
                    assert max(a - x - w, x - a - c, b - y - h, y - b - e) >= 18, (d.get("name"), n, m)


def test_business_pages_show_report_dates_and_keep_the_batch_id_on_detail():
    root = _root()
    internal = {z.get("name") for d in root.find("dashboards") if d.get("name")[0] in "1239" for z in d.iter("zone")}
    for w in root.find("worksheets"):
        if w.get("name") not in internal:
            assert not re.search(r"(BTCH_ID|RUN_KEY):", w.find("table/rows").text or ""), w.get("name")
    assert not [z for z in root.iter("zone") if z.get("type") == "filter" and re.search(r"BTCH_ID|RUN_KEY", z.get("param")) and z.get("name") not in LIST_PAGES]
    sheets = {w.get("name"): w for w in root.find("worksheets")}
    for n, p, key in (("Universe KPIs", "UNIVERSE_ODAG1", "UNIVERSE_ODAG1_BTCH_ID"),
                      ("Risk KPIs", "GRE_EXCEPTION", "GRE_EXCEPTION_RUN_KEY"), ("Sample KPIs", "SAMPLE", "SAMPLE_SMPL_RUN_KEY"),
                      ("GRE run log", "GRE_RUN", "GRE_RUN_KEY")):
        rows = sheets[n].find("table/rows").text
        assert f":{p}_RPT_START_DT:ok]" in rows and f":{p}_RPT_END_DT:ok]" in rows, n
        assert any(f":{key}:" in e.get("column") for e in sheets[n].iter("lod")), n


def test_every_colored_sheet_has_its_legend_below_it():
    root = _root()
    used = {w.get("name"): {c.get("column") for c in w.iter("color") if c.get("column")} for w in root.find("worksheets")}
    for d in root.find("dashboards"):
        zones = list(d.iter("zone"))
        for z in zones:
            if z.get("name") and z.get("type") is None:
                legends = [l for l in zones if l.get("type") == "color" and l.get("name") == z.get("name")]
                assert {l.get("param") for l in legends} == used[z.get("name")], (d.get("name"), z.get("name"))
                for l in legends:
                    gap = int(l.get("y")) - int(z.get("y")) - int(z.get("h"))
                    assert abs(gap) <= 3 and int(l.get("x")) >= int(z.get("x")) - 1, (d.get("name"), z.get("name"))


def test_sample_by_area_can_be_colored_by_determination_or_expedited():
    root = _root()
    params = next(d for d in root.iter("datasource") if d.get("name") == "Parameters")
    by = next(c for c in params if c.get("caption") == "Color bars by")
    assert [m.get("value").strip('"') for m in by.iter("member")] == ["Determination", "Standard or expedited"]
    f = _calcs()["Bar color"]
    assert "[SAMPLE_PROCESSING]" in f and "[SAMPLE_DETERMINATION]" in f
    board = next(d for d in root.find("dashboards") if d.get("name") == "7 Weekly sample")
    assert "[Parameters].[Parameter 17]" in {z.get("param") for z in board.iter("zone")}
    colors = {m.findtext("bucket").strip('"') for e in root.iter("encoding") if e.get("field") == "[none:Calculation_090:nk]" for m in e.iter("map")}
    assert {"Approved", "Denied", "Dismissed", "Standard", "Expedited"} <= colors


def test_the_guides_explain_how_to_export_every_list():
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        text = (DOCS / g).read_text()
        assert ": Export the data\n" in text and "Crosstab to Excel" in text and "Download Summary Data" in text, g


def test_measure_values_hold_numbers_only():
    root = _root()
    kinds = {c.get("name"): c.get("datatype") for d in root.find("datasources") for c in d.findall("column")}
    for w in root.find("worksheets"):
        for g in w.iter("groupfilter"):
            m = re.search(r"\.\[(\w+):(\w+):\w+\]", g.get("member") or "")
            if "Measure Names" in (g.get("level") or "") and m and m.group(1) not in ("cnt", "ctd"):
                assert kinds[f"[{m.group(2)}]"] in ("integer", "real"), (w.get("name"), m.group(2))


def test_the_kpis_and_the_case_list_read_one_table_each():
    calcs = {c.get("name"): c.find("calculation").get("formula") or "" for d in _root().find("datasources")
             for c in d.findall("column") if c.find("calculation") is not None}

    def fields(text):
        found = set(re.findall(r"\[((?:Calculation_\d+|[A-Z][A-Z0-9]+_[A-Z0-9_]+))\]", text))
        return found | {f for c in found if f"[{c}]" in calcs for f in fields(calcs[f"[{c}]"])}

    for name, prefix in (("Risk KPIs", "GRE_EXCEPTION_"), ("Case list", "SAMPLE_"), ("Sample KPIs", "SAMPLE_")):
        w = _sheet(name)
        used = {i.get("column") for i in w.iter("column-instance")} - {"[Calculation_131]"}
        for f in fields(" ".join(used)):
            assert f.startswith((prefix, "Calculation_")), (name, f)


def test_sampled_cases_carry_their_exception_counts():
    text = _sql("24_Sample_exceptions.sql")
    for col in ("SAMPLE_EXCEPTION_CNT", "SAMPLE_COMPLIANCE_CNT", "SAMPLE_TIMELINESS_CNT", "SAMPLE_VALIDATION_CNT", "SAMPLE_DECISION_CNT"):
        assert f" AS {col}" in text, col
    assert re.search(r"GROUP BY 1, 2\) case_exception ON case_exception\.\w+ = sample_case\.Sample_Run_Key", text)
    assert "Calculation_157" in ET.tostring(_sheet("Sample exception KPIs"), encoding="unicode")


def test_rules_that_did_not_run_is_gone():
    assert not (SQL / "15_GRE_rule_errors.sql").exists()
    assert "GRE_RULE_ERROR" not in TWB.read_text() and "gre_rule_errors" not in TWB.read_text()


def test_the_rule_library_shows_active_rules_by_dgr_number_and_description():
    assert "gre_rule.act_ind = 1" in _sql("11_GRE_rules.sql")
    rows = re.findall(r"GRE_RULE_\w+", _sheet("GRE rules").find("table/rows").text)
    assert rows == ["GRE_RULE_DGR_NBR", "GRE_RULE_SEVERITY", "GRE_RULE_BUSINESS_RULE", "GRE_RULE_DESCRIPTION", "GRE_RULE_ELEMENT_NAME"]


def test_dismissed_is_shown_beside_approved_and_denied():
    text = ET.tostring(_sheet("Universe pulls"), encoding="unicode")
    assert all(f"usr:Calculation_{c}:qk" in text for c in ("120", "072", "121"))
    for n, field in (("Determination KPIs", "UNIVERSE_ODAG1_DETERMINATION"), ("Sample determination KPIs", "SAMPLE_DETERMINATION")):
        assert _sheet(n).find("table/rows").text == f"[federated.odag1_sampling].[none:{field}:nk]", n


def test_run_types_are_matched_however_they_are_spelled():
    rule = re.compile(r"CASE (UPPER\(OTRANSLATE\([\w.]+, ' -_/&\.,\(\)', ''\)\)) WHEN 'DAILY' THEN 'DLY' WHEN 'WEEKLY' THEN 'WKLY' "
                      r"WHEN 'MONTHLY' THEN 'MNTH' WHEN 'MONTH' THEN 'MNTH' WHEN 'MNTHLY' THEN 'MNTH' WHEN 'MNT' THEN 'MNTH' "
                      r"WHEN 'ADHOC' THEN 'ADH' ELSE \1 END")
    for n in ("01", "02", "04", "05", "06", "07", "09", "12", "13", "14", "16"):
        text = _sql(next(SQL.glob(f"{n}_*.sql")).name)
        assert rule.search(text), n
        assert not re.search(r"OTRANSLATE\((\w+\.)?Run_Ty,", rule.sub("", text), re.I), n


def test_regex_is_used_only_where_the_text_needs_it():
    used = {f.name[:2]: f.read_text().count("REGEXP_") for f in SQL.glob("*.sql")}
    assert {n: c for n, c in used.items() if c} == {"11": 3, "12": 3, "13": 5, "18": 2, "20": 2, "24": 2}


def test_rule_syntax_is_not_shown():
    for w in _root().find("worksheets"):
        assert "GRE_RULE_SYNTAX" not in ET.tostring(w, encoding="unicode"), w.get("name")
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        assert "ATTR(GRE_RULE_SYNTAX)" not in (DOCS / g).read_text(), g


def _aggregated():
    formulas = {c.get("name")[1:-1]: re.sub(r"\{[^{}]*\}", "", re.sub(r"\{[^{}]*\}", "", c.find("calculation").get("formula") or ""))
                for d in _root().find("datasources") if d.get("name") != "Parameters"
                for c in d.findall("column") if c.find("calculation") is not None}

    def total(n):
        f = formulas.get(n, "")
        return bool(re.search(r"\b(SUM|COUNTD?|MIN|MAX|AVG|ATTR|TOTAL|LOOKUP|INDEX)\s*\(", f)) or any(
            total(x) for x in re.findall(r"\[(\w+)\]", f) if x != n and x in formulas)

    return {n for n in formulas if total(n)}


def test_total_level_calculations_are_never_used_as_plain_fields():
    aggregated = _aggregated()
    for w in _root().find("worksheets"):
        for i in w.iter("column-instance"):
            assert (i.get("derivation") == "User") == (i.get("column")[1:-1] in aggregated), (w.get("name"), i.get("column"))


def test_every_table_calculation_says_how_it_is_computed():
    for c in list(_root().iter("column")) + list(_root().iter("column-instance")):
        calc = c.find("calculation")
        if calc is not None and re.search(r"\b(TOTAL|LOOKUP|INDEX)\(", calc.get("formula") or ""):
            assert calc.find("table-calc") is not None, c.get("name")
    for i in _root().iter("column-instance"):
        if i.get("column")[13:-1] in ("007", "011", "012", "015", "016", "063", "079", "083", "084", "132", "149", "150", "151", "164", "165", "208"):
            assert i.find("table-calc") is not None, i.get("name")


def test_measure_names_have_no_alias_twice():
    for c in _root().iter("column"):
        if c.get("name") == "[:Measure Names]":
            values = [a.get("value") for a in c.iter("alias")]
            assert len(values) == len(set(values))


def test_data_check_counts_every_table_with_no_filter():
    w = _sheet("Data check")
    assert set(_filters(w)) == {"Measure Names]"}
    _, ds = _tables()
    parent = {m.get("key"): m.get("value").split("].")[0][1:] for m in ds.find("connection").find("cols")}
    counted = {parent[i.get("column")] for i in w.iter("column-instance")}
    assert counted == set(parent.values()) and len(counted) == 19


def test_every_record_exception_and_sample_has_a_page_of_its_own():
    boards = {d.get("name"): {z.get("name") for z in d.iter("zone") if z.get("name")} - {HEADER} for d in _root().find("dashboards")}
    assert boards["1 All records"] == {"All records"} and boards["2 All exceptions"] == {"All exceptions"}
    assert boards["3 All samples"] == {"All samples", "Exceptions on sampled cases"}


def test_revalidation_and_refinement_say_no_records_when_empty():
    assert "'NO RECORDS'," in _sql("07_Revalidation.sql") and "checked_type.Checked_Run_Ty IS NULL" in _sql("07_Revalidation.sql")
    assert "'No records'," in _sql("08_Refinement.sql") and "refinement_total.Row_Cnt = 0" in _sql("08_Refinement.sql")


def test_shelves_nest_their_fields_in_pairs_the_way_tableau_saves_them():
    for w in _root().find("worksheets"):
        for tag in ("rows", "cols"):
            text = re.sub(r"\[[^\]]*\]\.\[[^\]]*\]", "F", w.findtext(f"table/{tag}") or "")
            while re.search(r"\(F [/+] F\)", text):
                text = re.sub(r"\(F [/+] F\)", "F", text)
            assert text in ("", "F"), (w.get("name"), tag)


def test_every_cleaned_text_column_has_a_set_width():
    for f in sorted(SQL.glob("*.sql")):
        for line in f.read_text().splitlines():
            item = re.match(r"\s+(.+) AS \w+,?$", line)
            if item and "REGEXP_" in item.group(1):
                assert re.match(r"CAST\(.* AS \w+(\(\d+\))?\)$|TRYCAST\(|CASE INDEX\(", item.group(1)), (f.name, line.strip()[:80])


def test_parameters_come_last_among_a_sheets_data_sources_and_carry_no_value_list():
    used = 0
    for w in _root().find("worksheets"):
        names = [d.get("name") for d in w.find("table/view/datasources")]
        deps = [d.get("datasource") for d in w.findall("table/view/datasource-dependencies")]
        assert names[0] != "Parameters" and set(names) == set(deps), w.get("name")
        if "Parameters" in names:
            used += 1
            assert names[-1] == "Parameters" and deps[0] == "Parameters", w.get("name")
            assert w.find("table/view/datasource-dependencies").find(".//members") is None, w.get("name")
        for d in w.findall("table/view/datasource-dependencies"):
            columns = [c.get("name") for c in d.findall("column")]
            assert columns == sorted(set(columns)), (w.get("name"), d.get("datasource"))
    assert used >= 16


def test_dashboards_declare_the_parameters_they_show():
    for d in _root().find("dashboards"):
        shown = {z.get("param").split("].")[1] for z in d.iter("zone") if z.get("type") == "paramctrl"}
        declared = {c.get("name") for c in d.findall("datasource-dependencies/column")}
        assert shown == declared, d.get("name")


def test_sheets_with_measure_values_show_the_measure_values_card():
    root = _root()
    cards = {w.get("name"): [c.get("type") for c in w.iter("card")] for w in root.iter("window") if w.get("class") == "worksheet"}
    for w in root.find("worksheets"):
        uses = "[Multiple Values]" in ET.tostring(w.find("table"), encoding="unicode")
        assert uses == ("measures" in cards[w.get("name")]), w.get("name")


def test_counts_in_measure_values_show_no_decimals():
    for w in _root().find("worksheets"):
        formats = {f.get("field"): f.get("value") for f in w.iter("format") if f.get("attr") == "text-format"}
        for f in w.iter("filter"):
            if not f.get("column").endswith("[:Measure Names]"):
                continue
            for g in f.iter("groupfilter"):
                member = (g.get("member") or "").strip('"')
                if re.search(r"\.\[(cnt|ctd):", member):
                    assert formats.get(member) == "n#,##0;-#,##0", (w.get("name"), member)


def test_run_types_read_daily_weekly_monthly_ad_hoc_in_that_order():
    for ds in _root().find("datasources"):
        sorts = {m.get("column")[6:-4]: [b.text for b in m.iter("bucket")] for m in ds.iter("manual-sort")}
        for c in ds.findall("column"):
            name = c.get("name")[1:-1]
            if name.endswith("RUN_TY"):
                alias = {a.get("key"): a.get("value") for a in c.iter("alias")}
                assert [alias['"DLY"'], alias['"WKLY"'], alias['"MNTH"'], alias['"ADH"']] == ["Daily", "Weekly", "Monthly", "Ad hoc"], name
                assert sorts[name][:3] == ['"DLY"', '"WKLY"', '"MNTH"'], name
            if name in FIRST:
                assert sorts[name] == ['"Daily"', '"Weekly"', '"Monthly"', '"Ad hoc"', '"No run type"'], name
    for w in _root().find("worksheets"):
        for c in w.iter("column"):
            if (c.get("name") or "").endswith("RUN_TY]"):
                assert c.find("aliases") is not None, (w.get("name"), c.get("name"))


def test_clicks_never_carry_the_report_start_label():
    for w in _root().find("worksheets"):
        assert not [e for e in w.iter("lod") if e.get("column").split(":")[1] in NEWEST], w.get("name")


def test_there_is_one_workbook_and_no_page_repeats_another():
    assert [f.name for f in DOCS.rglob("*.twb")] == [TWB.name]
    root = _root()
    boards = {d.get("name"): {z.get("name") for z in d.iter("zone") if z.get("name") and not z.get("param")} for d in root.find("dashboards")}
    assert boards["8 Sample metrics and CPT trends"] & boards["4 Overview"] == {HEADER}
    assert {w.get("name") for w in root.find("worksheets")} == set().union(*boards.values())
    shown = {w.get("name"): {v.get("name") for v in w.iter("viewpoint")} for w in root.find("windows") if w.get("class") == "dashboard"}
    for n, sheets in boards.items():
        assert shown[n] == sheets, n
    for g in ("BUILD_COMPLETE_WORKBOOK.md", "BUILD_FROM_SCRATCH.md"):
        text = (DOCS / g).read_text()
        assert "Rule exceptions" not in text and "8 Authorization records" not in text, g
        numbers = [int(x) for x in re.findall(r"(?m)^\| (\d+) \| \d+ [^|]+ \| (?:Filter|Go to Sheet) \|", text)]
        assert numbers == list(range(1, len(_root().find("actions")) + 1)), g


def test_the_data_source_lists_no_pill_of_a_field_that_is_gone():
    for d in _root().find("datasources"):
        names = {c.get("name") for c in d.findall("column")}
        for i in d.findall("column-instance"):
            assert i.get("column") in names, (d.get("name"), i.get("column"))


def test_default_sorts_name_only_fields_that_exist():
    for d in _root().find("datasources"):
        names = {c.get("name") for c in d.findall("column")} | {m.get("key") for m in d.iter("map")}
        for s in d.iter("manual-sort"):
            field = re.fullmatch(r"\[\w+:(.+):\w+\]", s.get("column"))[1]
            assert f"[{field}]" in names, (d.get("name"), field)


def test_risk_follows_the_priority_of_requirement_2_04():
    calcs = _calcs()
    assert calcs["Risk level"].startswith("CASE [Calculation_135] WHEN 'Timeliness' THEN 'Critical' WHEN 'Decision Making Error' THEN 'Critical' WHEN 'Data Validation Error' THEN 'High' WHEN 'Compliance Flag' THEN 'Medium'")
    order = [calcs["Risk category"].index(w) for w in ("'TIMELI'", "'DETRMTN'", "'VALIDATION'", "'COMPLIANCE'")]
    assert order == sorted(order)
    assert calcs["Record risk"].startswith(
        "IF [GRE_EXCEPTION_RECORD_TIMELINESS_CNT] >= 1 OR [GRE_EXCEPTION_RECORD_DECISION_CNT] >= 1 THEN 'Critical'\n"
        "ELSEIF [GRE_EXCEPTION_RECORD_VALIDATION_CNT] >= 1 THEN 'High'\nELSEIF [GRE_EXCEPTION_RECORD_COMPLIANCE_CNT] >= 1 THEN 'Medium'")
    assert calcs["Risk order"] == (
        "[GRE_EXCEPTION_RECORD_TIMELINESS_CNT] * 1000000 + [GRE_EXCEPTION_RECORD_DECISION_CNT] * 10000 + "
        "[GRE_EXCEPTION_RECORD_VALIDATION_CNT] * 100 + [GRE_EXCEPTION_RECORD_COMPLIANCE_CNT]")
    assert calcs["Case risk"].startswith("IF [SAMPLE_TIMELINESS_CNT] >= 1 OR [SAMPLE_DECISION_CNT] >= 1 THEN 'Critical' ELSEIF [SAMPLE_VALIDATION_CNT] >= 1 THEN 'High'")
    assert "Parameter 9]" not in TWB.read_text() and "High-risk" not in TWB.read_text()


def test_risk_charts_count_by_risk_level():
    level = "[federated.odag1_sampling].[none:Calculation_136:nk]"
    for n, flag, value in zip(RISK_TILES, ("158", "159", "160", "161"), ("Timeliness", "Decision making error", "Data validation error", "Compliance flag")):
        assert _filters(_sheet(n))[f"Calculation_{flag}"][0].get("member") == f'"{value}"', n
    for n in ("Severity trends by run type", "Risk trends"):
        assert level in {c.get("column") for c in _sheet(n).iter("color")}, n
    assert _sheet("Records by risk KPIs").find("table/rows").text == "[federated.odag1_sampling].[none:Calculation_032:nk]"


def test_changes_asked_for_on_the_record_pages():
    calcs = _calcs()
    for c in ("Matches the search (ODAG1)", "Matches the search (Exceptions)", "Matches the search (Sample)"):
        assert "IFNULL(MIN([UNIVERSE_ODAG1_REQUEST_TYPE]), '')), UPPER(TRIM(" in calcs[c], c
    area = _sheet("Universe by area")
    assert area.find("table/cols").text == "[federated.odag1_sampling].[none:UNIVERSE_ODAG1_DETERMINATION:nk]"
    assert area.find("table/rows").text.endswith(" / [federated.odag1_sampling].[none:UNIVERSE_ODAG1_SERVICE_AREA:nk])")
    days = ET.tostring(_sheet("Days to decision"), encoding="unicode")
    assert "Avg days: " in days and "Max days: " in days and "Late %: " in days


def test_every_page_names_the_team_and_the_data_date():
    for d in _root().find("dashboards"):
        height = int(d.find("size").get("maxheight"))
        top = [z for z in d.iter("zone") if z.get("type") != "layout-basic" and int(z.get("y")) == 0]
        assert "HealthSpring UM" in ["".join(r.text or "" for r in z.iter("run")) for z in top], d.get("name")
        assert sum(int(z.get("w")) for z in top) == 100000, d.get("name")
        assert all(abs(int(z.get("h")) * height / 100000 - 104) <= 1 for z in top), d.get("name")
        assert [z.get("name") for z in top if z.get("name")] == [HEADER], d.get("name")
        assert any("Utilization Management Care Management" in "".join(r.text or "" for r in z.iter("run")) for z in top), d.get("name")
        rest = [round(int(z.get("y")) * height / 100000) for z in d.iter("zone") if z.get("type") != "layout-basic" and z not in top]
        assert min(rest) == 104 and sorted(rest)[1] >= 130, d.get("name")
    assert not _filters(_sheet(HEADER)) and "[max:UNIVERSE_ODAG1_ETL_LOAD_DT_TM:qk]" in ET.tostring(_sheet(HEADER), encoding="unicode")
    for a in _root().find("actions"):
        assert HEADER in next(p.get("value") for p in a.iter("param") if p.get("name") == "exclude").split(","), a.get("caption")
        source = a.find("source")
        assert source.get("worksheet") or HEADER in {e.get("name") for e in source.findall("exclude-sheet")}, a.get("caption")


def test_targets_caps_and_left_out_cases_are_three_plain_tables():
    root = _root()
    board = next(d for d in root.find("dashboards") if d.get("name") == "7 Weekly sample")
    on_board = {z.get("name") for z in board.iter("zone")}
    assert "Targets and caps" not in on_board and "Targets and caps" not in {w.get("name") for w in root.find("worksheets")}
    calcs = {c.get("caption"): c for c in _tables()[1].findall("column") if c.find("calculation") is not None}
    want = {"Target vs picked": ("Area", ["Available", "Target", "Picked", "Difference"], ["Leaf bucket"]),
            "Caps": ("Cap", ["Limit", "Blocked", "Replaced", "Not filled"], ["CAP"]),
            "Cases left out": ("Reason", ["Cases"], ["EXCLUSION", "NOT_PICKED"])}
    for n, (row, shown, kinds) in want.items():
        assert n in on_board, n
        s = _sheet(n)
        first = f"[federated.odag1_sampling].[none:{calcs[row].get('name')[1:-1]}:nk]"
        area = f"[federated.odag1_sampling].[none:{calcs['Applies to'].get('name')[1:-1]}:nk]"
        assert s.find("table/rows").text == (f"({first} / {area})" if n == "Caps" else first), n
        assert calcs[row].find("calculation").get("formula") == "[SAMPLING_RUN_FIGURE_LABEL]", n
        names = [g.get("member") for f in s.iter("filter") if f.get("column", "").endswith("[:Measure Names]")
                 for g in f.iter("groupfilter") if g.get("member")]
        assert names == [f'"[federated.odag1_sampling].[usr:{calcs[m].get("name")[1:-1]}:qk]"' for m in shown], n
        kind = [g.get("member") for f in s.iter("filter") if "SAMPLING_RUN_FIGURE_KIND" in f.get("column", "")
                for g in f.iter("groupfilter") if g.get("member")]
        assert kind == [f'"{k}"' for k in kinds], n
        assert "[federated.odag1_sampling].[none:SAMPLING_RUN_FIGURE_RPT_RUN_TY:nk]" in [e.get("column") for e in s.iter("lod")], n
        assert "RULE_ID" not in ET.tostring(s.find("table/panes"), encoding="unicode"), n
    sql = _flat(_sql("05_Run_figures.sql"))
    assert "COALESCE(NULLIF(TRIM(rule_text.Rule_Desc), ''), run_stat.Stat_Nm)" in sql
    assert " AS SAMPLING_RUN_FIGURE_LABEL" in sql and " AS SAMPLING_RUN_FIGURE_AREA" in sql and "THEN 'Whole sample'" in sql
    assert calcs["Not filled"].find("calculation").get("formula") == "SUM([SAMPLING_RUN_FIGURE_OVER_CNT]) - SUM([SAMPLING_RUN_FIGURE_REPLACED_CNT])"
    assert calcs["Difference"].find("calculation").get("formula") == "SUM([SAMPLING_RUN_FIGURE_SELECTED_CNT]) - SUM([SAMPLING_RUN_FIGURE_TARGET_CNT])"


def test_a_click_on_any_target_cap_or_reason_lists_its_cases():
    root = _root()
    acts = [a for a in root.find("actions") if a.get("caption") == "List the cases behind the number"]
    assert len(acts) == 1
    src = acts[0].find("source")
    board = next(d for d in root.find("dashboards") if d.get("name") == "7 Weekly sample")
    on_board = {z.get("name") for z in board.iter("zone") if z.get("name")}
    assert on_board - {x.get("name") for x in src.iter("exclude-sheet")} == {"Target vs picked", "Caps", "Cases left out"}
    excluded = next(p.get("value") for p in acts[0].iter("param") if p.get("name") == "exclude").split(",")
    assert "Figure cases" not in excluded and "Case list" in excluded
    _, ds = _tables()
    graph = next(e for e in ds if e.tag.endswith("object-graph"))
    ids = {o.get("id"): o.get("caption") for o in graph.iter("object")}
    link = [r for r in graph.find("relationships").findall("relationship") if ids[r.find("second-end-point").get("object-id")] == "Figure cases"]
    assert len(link) == 1 and ids[link[0].find("first-end-point").get("object-id")] == "Sampling run figures"
    pairs = {(e[0].get("op"), e[1].get("op")) for e in link[0].iter("expression") if e.get("op") == "="}
    assert pairs == {("[SAMPLING_RUN_FIGURE_SMPL_RUN_ID]", "[FIGURE_CASE_SMPL_RUN_ID]"), ("[SAMPLING_RUN_FIGURE_STAT_SEQ_NBR]", "[FIGURE_CASE_STAT_SEQ_NBR]")}
    sql = _flat(_sql("19_Figure_cases.sql"))
    for kind in ("'BUCKET'", "'EXCLUSION'", "'NOTPICKED'", "'CAP'"):
        assert kind in sql, kind
    assert "THEN 'Over cap ' || TRIM(stat_row.Stat_Nm) || ':%'" in sql and "': bucket '" in sql
    assert "case_row.Not_Selected_Rsn_Txt LIKE run_stat.Cap_Pattern" in sql
    assert _only_true(_sheet("Figure cases"), "Calculation_165")


def test_the_period_page_shows_daily_weekly_and_monthly_counts_side_by_side():
    sheets = {w.get("name"): w for w in _root().find("worksheets")}
    calcs = {c.get("caption"): c.find("calculation").get("formula") for c in _compare().findall("column") if c.find("calculation") is not None}
    ids = {c.get("name")[1:-1]: c.get("caption") for c in _compare().findall("column")}
    pairs = {"Monthly": {"Daily to monthly", "Weekly to monthly"}, "Weekly": {"Daily to weekly"}}
    for s in ("records", "exceptions", "records with exceptions", "denied records"):
        for period, kinds in pairs.items():
            sheet = sheets[f"{period} {s}"]
            view = sheet.find("table/view")
            pair = next(f for f in view.findall("filter") if f.get("column").endswith("[none:RUN_TYPE_COMPARE_PAIR:nk]"))
            assert {g.get("member").strip('"') for g in pair.iter("groupfilter") if g.get("function") == "member"} == kinds
            shown = [ids[re.search(r"usr:(\w+):", b.text).group(1)] for b in view.find("manual-sort").iter("bucket")]
            wanted = ["Daily", "Weekly", "Monthly", "Monthly vs daily", "Monthly vs weekly"] if period == "Monthly" else ["Daily", "Weekly", "Weekly vs daily"]
            assert shown == [f"{w} {s}" for w in wanted], (period, s)
            assert view.find("natural-sort").get("direction") == "DESC"
        for w in ("Daily", "Weekly", "Monthly"):
            assert calcs[f"{w} {s}"].startswith("IFNULL("), (w, s)


def test_the_dashboard_has_no_retention_and_the_comparison_query_has_no_substr():
    for f in (TWB, DOCS / "BUILD_COMPLETE_WORKBOOK.md", DOCS / "BUILD_FROM_SCRATCH.md"):
        assert "retention" not in f.read_text().lower(), f.name
    assert not (SQL / "10_Retention.sql").exists()
    assert not re.search(r"(?<!_)SUBSTR(ING)?\(", _compare_sql())
    assert "POSITION(': ' IN run_stat.Stat_Nm) - 1" not in _sql("19_Figure_cases.sql")


def test_the_comparison_never_fails_on_text_in_a_rule_id_or_dgr_number():
    sql = _compare_sql()
    assert not re.search(r"(?<!TRY)CAST\((\w+\.)?(rule_id|dgr_nbr) AS (INTEGER|BIGINT|DECIMAL)", sql, re.I)
    assert sql.count("TRYCAST(TRIM(TRAILING '.' FROM TRIM(CAST(") == 3
    columns = [c for c in _root().iter("column") if c.get("name") == "[RUN_TYPE_COMPARE_DGR_NBR]"]
    assert columns and {c.get("datatype") for c in columns} == {"string"}


def test_the_comparison_is_three_small_tables_joined_in_tableau():
    graph = next(e for e in _compare() if e.tag.endswith("object-graph"))
    ids = {o.get("id"): o.get("caption") for o in graph.iter("object")}
    links = {}
    for r in graph.find("relationships"):
        ends = ids[r.find("first-end-point").get("object-id")], ids[r.find("second-end-point").get("object-id")]
        links[ends] = [(e[0].get("op")[18:-1], e[1].get("op")[18:-1]) for e in r.iter("expression") if e.get("op") == "="]
    assert links == {
        ("Compared records", "Compared exceptions"): [("PAIR", "EXC_PAIR"), ("LATER_BTCH_ID", "EXC_LATER_BTCH_ID"), ("RECORD_KEY", "EXC_RECORD_KEY")],
        ("Compared exceptions", "Compared rules"): [("RULE_ID", "RULE_KEY")]}
    calcs = _compare_calcs()
    assert "[RUN_TYPE_COMPARE_RULE_RUN_IND] = 0 THEN 'Rule not run'" in calcs["RUN_TYPE_COMPARE_EXCEPTION_OUTCOME"]
    for f in ("ROW_KIND", "RECORD_OUTCOME", "EXCEPTION_OUTCOME", "RISK_CATEGORY", "EARLIER_EXCEPTION_CNT", "LATER_EXCEPTION_CNT"):
        assert f"RUN_TYPE_COMPARE_{f}" in calcs, f
    for n in ("Records by outcome", "Decision changes", "Period record list"):
        assert _filters(_sheet(n))["RUN_TYPE_COMPARE_RECORD_KIND"][0].get("member") == '"Record"', n


def test_reports_and_sample_exceptions_are_tables_of_their_own_and_no_formula_mixes_them():
    _, ds = _tables()
    parent = {m.get("key"): m.get("value").split("].")[0][1:] for m in ds.find("connection").find("cols")}
    calcs = {c.get("name"): c.find("calculation").get("formula") for c in ds.findall("column") if c.find("calculation") is not None}

    def read(name, seen):
        if name in seen:
            return set()
        seen.add(name)
        if name in parent:
            return {parent[name]}
        return set().union(*(read(f, seen) for f in re.findall(r"\[\w+\]", calcs.get(name, ""))))

    for name, table in (("UNIVERSE_ODAG1_RPT_PERIOD", "Universe reports"), ("Calculation_042", "Universe reports"),
                        ("Calculation_051", "Universe reports"), ("Calculation_118", "Universe reports"), ("Calculation_162", "Universe reports"),
                        ("Calculation_043", "Exception reports"), ("Calculation_052", "Exception reports"), ("Calculation_040", "Exception reports"),
                        ("Calculation_081", "Sample exceptions"), ("Calculation_157", "Sample exceptions")):
        assert read(f"[{name}]", set()) == {table}, name
    assert re.search(r"NOT IN \( ?SELECT", _sql("16_ODAG1_data.sql")) and "NOT BETWEEN ADD_MONTHS" in _sql("16_ODAG1_data.sql")
    assert "older_report.Rc_Btch_ID IS NULL" in _sql("13_GRE_exceptions.sql") and "NOT BETWEEN ADD_MONTHS" in _sql("13_GRE_exceptions.sql")


def test_no_ranking_sits_inside_an_in_or_exists_subquery():
    found = 0
    for f in SQL.glob("*.sql"):
        text = _flat(f.read_text())
        for m in re.finditer(r"\b(?:IN|EXISTS|ANY|ALL|SOME) ?\( ?SELECT\b", text):
            start, depth = text.index("(", m.start()), 0
            for end in range(start, len(text)):
                depth += (text[end] == "(") - (text[end] == ")")
                if depth == 0:
                    break
            found += 1
            assert not re.search(r"\bOVER ?\(|\bQUALIFY\b", text[start:end]), f.name
    assert found
