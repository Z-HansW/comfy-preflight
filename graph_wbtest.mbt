///|
test "valid API prompt keeps inputs" {
  let graph = parse_prompt(
    "{\"1\":{\"class_type\":\"LoadImage\",\"inputs\":{\"image\":\"sample.png\"}}}",
  )
  assert_eq(graph.nodes.length(), 1)
  assert_eq(graph.nodes["1"].class_type, "LoadImage")
  assert_true(
    graph.nodes["1"].inputs.get("image") is Some(String("sample.png")),
  )
  assert_eq(graph.diagnostics.length(), 0)
}

///|
test "invalid JSON and duplicate keys fail" {
  assert_eq(parse_prompt("{").diagnostics[0].code, "invalid_json")
  assert_eq(
    parse_prompt("{\"1\":{},\"1\":{}}").diagnostics[0].code,
    "invalid_json",
  )
}

///|
test "reject nonobject and visual workflow" {
  assert_eq(parse_prompt("[]").diagnostics[0].code, "invalid_root")
  assert_eq(
    parse_prompt("{\"nodes\":[],\"links\":[]}").diagnostics[0].code,
    "editor_format",
  )
  assert_eq(parse_prompt("{}").diagnostics[0].code, "empty_prompt")
}

///|
test "a malformed node does not hide a valid node" {
  let graph = parse_prompt(
    "{\"1\":{\"class_type\":\"LoadImage\",\"inputs\":{}},\"2\":{\"class_type\":\"\",\"inputs\":{}}}",
  )
  assert_eq(graph.nodes.length(), 1)
  assert_eq(graph.diagnostics[0].node, "2")
}
