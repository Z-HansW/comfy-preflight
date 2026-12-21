///|
test "check output range and known mismatched types" {
  let source =
    #|{"1":{"class_type":"Producer","inputs":{}},"2":{"class_type":"Consumer","inputs":{"a":["1",0],"b":["1",2],"raw":["1",9],"wild":["1",0]}}}
  let metadata =
    #|{"Producer":{"output":["IMAGE"]},"Consumer":{"input":{"required":{"a":["MASK"],"b":["IMAGE"],"raw":["IMAGE",{"rawLink":true}],"wild":["*"]}}}}
  let graph = parse_prompt(source)
  let (links, _) = scan_links(graph)
  let issues = check_sockets(graph, links, parse_catalog(metadata))
  assert_eq(issues.length(), 2)
  assert_eq(issues[0].code, "type_mismatch")
  assert_eq(issues[1].code, "slot_out_of_range")
}

///|
test "known compatible sockets and custom types do not cause speculative errors" {
  let prompt =
    #|{"1":{"class_type":"A","inputs":{}},"2":{"class_type":"B","inputs":{"image":["1",0],"special":["1",1]}}}
  let metadata =
    #|{"A":{"output":["IMAGE","MY_CUSTOM_TYPE"]},"B":{"input":{"optional":{"image":["IMAGE"],"special":["ANOTHER_CUSTOM_TYPE"]}}}}
  let graph = parse_prompt(prompt)
  let (links, _) = scan_links(graph)
  assert_eq(check_sockets(graph, links, parse_catalog(metadata)).length(), 0)
}
