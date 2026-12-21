///|
test "extract references and preserve literal arrays" {
  let source =
    #|{"src":{"class_type":"Source","inputs":{}},"dst":{"class_type":"Target","inputs":{"image":["src",0],"color":[12,20],"text":["x","y"]}}}
  let (links, problems) = scan_links(parse_prompt(source))
  assert_eq(links.length(), 1)
  assert_eq(links[0], { source: "src", slot: 0, target: "dst", input: "image", })
  assert_eq(problems.length(), 0)
}

///|
test "broken references and invalid output slots" {
  let source =
    #|{"1":{"class_type":"Node","inputs":{"bad":["missing",0],"negative":["1",-1],"fraction":["1",0.5],"huge":["1",99999999999]}}}
  let (links, problems) = scan_links(parse_prompt(source))
  assert_eq(links.length(), 0)
  assert_eq(problems.length(), 4)
  assert_eq(problems[0].code, "missing_source")
  assert_eq(problems[1].code, "invalid_slot")
}
