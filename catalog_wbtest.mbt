///|
test "catalog catches missing node packages and required inputs" {
  let prompt =
    #|{"1":{"class_type":"CustomMissing","inputs":{}},"2":{"class_type":"LoadImage","inputs":{}},"3":{"class_type":"LoadImage","inputs":{"image":"x.png"}}}
  let metadata =
    #|{"LoadImage":{"input":{"required":{"image":[["x.png"]]},"optional":{"mode":["STRING"]},"hidden":{"seed":["PROMPT"]}},"output":["IMAGE","MASK"]}}
  let catalog = parse_catalog(metadata)
  assert_eq(catalog.diagnostics.length(), 0)
  let issues = compare_catalog(parse_prompt(prompt), catalog)
  assert_eq(issues.length(), 2)
  assert_eq(issues[0].code, "unknown_class")
  assert_eq(issues[1].code, "missing_required_input")
  assert_eq(issues[1].input, "image")
}

///|
test "invalid schema is surfaced before comparison" {
  assert_eq(parse_catalog("[]").diagnostics[0].code, "invalid_catalog")
  let source =
    #|{"Invalid":null,"Valid":{"output":[]}}
  let catalog = parse_catalog(source)
  assert_eq(catalog.diagnostics[0].code, "invalid_class_schema")
  assert_eq(catalog.classes.length(), 1)
}
