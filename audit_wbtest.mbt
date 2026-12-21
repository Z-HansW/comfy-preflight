///|
test "unified report counts, structural errors and catalog errors" {
  let prompt =
    #|{"1":{"class_type":"Loader","inputs":{"name":"absent"}},"2":{"class_type":"Save","inputs":{"image":["99",0]}}}
  let meta =
    #|{"Loader":{"input":{"required":{"name":[["available"]]}},"output":["IMAGE"],"output_node":false},"Save":{"input":{"required":{"image":["IMAGE"]}},"output":[],"output_node":true}}
  let report = audit(prompt, catalog=meta)
  assert_eq(report.schema_version, 1)
  assert_eq(report.node_count, 2)
  assert_eq(report.link_count, 0)
  assert_eq(report.diagnostics.length(), 2)
  assert_eq(report.diagnostics[0].code, "selection_unavailable")
  assert_eq(report.diagnostics[1].code, "missing_source")
  assert_true(report.coverage is Some(_))
}

///|
test "invalid catalog does not falsely mark every class unknown" {
  let prompt =
    #|{"1":{"class_type":"A","inputs":{}}}
  let report = audit(prompt, catalog="bad-json")
  assert_eq(report.diagnostics.length(), 1)
  assert_eq(report.diagnostics[0].code, "invalid_catalog")
  assert_true(report.coverage is None)
}

///|
test "graph-only check never claims unknown installed classes" {
  let prompt =
    #|{"1":{"class_type":"Custom","inputs":{}}}
  let report = audit(prompt)
  assert_eq(report.diagnostics.length(), 0)
  assert_true(report.coverage is None)
}
