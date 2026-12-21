///|
test "trace only upstream nodes needed for declared output" {
  let prompt =
    #|{"1":{"class_type":"Loader","inputs":{}},"2":{"class_type":"Save","inputs":{"image":["1",0]}},"3":{"class_type":"Loader","inputs":{}}}
  let meta =
    #|{"Loader":{"output_node":false},"Save":{"output_node":true}}
  let graph = parse_prompt(prompt)
  let (links, _) = scan_links(graph)
  let result = output_coverage(graph, links, parse_catalog(meta))
  assert_true(result.complete_catalog)
  assert_eq(result.outputs, ["2"])
  assert_eq(result.reachable, ["1", "2"])
  assert_eq(result.disconnected, ["3"])
}

///|
test "incomplete snapshots do not make unsupported disconnected claims" {
  let graph = parse_prompt("{\"1\":{\"class_type\":\"A\",\"inputs\":{}}}")
  let result = output_coverage(graph, [], parse_catalog("{}"))
  assert_true(!result.complete_catalog)
  assert_eq(result.disconnected.length(), 0)
}
