///|
test "shared source and parallel edges are counted correctly" {
  let source =
    #|{"3":{"class_type":"Save","inputs":{"a":["1",0],"b":["1",1],"c":["2",0]}},"1":{"class_type":"A","inputs":{}},"2":{"class_type":"B","inputs":{}}}
  let graph = parse_prompt(source)
  let (links, _) = scan_links(graph)
  let result = topology(graph, links)
  assert_eq(result.order, ["1", "2", "3"])
  assert_eq(result.unresolved.length(), 0)
}

///|
test "cycle and downstream nodes are unresolved, independent nodes are not" {
  let source =
    #|{"1":{"class_type":"A","inputs":{"x":["2",0]}},"2":{"class_type":"B","inputs":{"x":["1",0]}},"3":{"class_type":"C","inputs":{"x":["2",0]}},"9":{"class_type":"D","inputs":{}}}
  let graph = parse_prompt(source)
  let (links, _) = scan_links(graph)
  let result = topology(graph, links)
  assert_eq(result.order, ["9"])
  assert_eq(result.unresolved, ["1", "2", "3"])
}

///|
test "self-link produces unresolved node" {
  let graph = parse_prompt(
    "{\"1\":{\"class_type\":\"A\",\"inputs\":{\"x\":[\"1\",0]}}}",
  )
  let (links, _) = scan_links(graph)
  assert_eq(topology(graph, links).unresolved, ["1"])
}
