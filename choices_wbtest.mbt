///|
test "detect unavailable model and new COMBO values without echoing private path" {
  let prompt =
    #|{"1":{"class_type":"Loader","inputs":{"ckpt_name":"private-model.safetensors","sampling":"missing","valid":"ok","numeric":1}}}
  let metadata =
    #|{"Loader":{"input":{"required":{"ckpt_name":[["public.safetensors"]],"sampling":["COMBO",{"options":["default"]}],"valid":[["ok"]],"numeric":[[0,1,2]]}}}}
  let graph = parse_prompt(prompt)
  let issues = check_choices(graph, parse_catalog(metadata))
  assert_eq(issues.length(), 2)
  assert_eq(issues[0].input, "ckpt_name")
  assert_eq(issues[1].input, "sampling")
  assert_true(!issues[0].message.contains("private-model"))
}

///|
test "linked inputs and type-only schemas are not checked as choices" {
  let prompt =
    #|{"1":{"class_type":"A","inputs":{}},"2":{"class_type":"B","inputs":{"x":["1",0],"text":"hello"}}}
  let meta =
    #|{"B":{"input":{"required":{"x":[["different"]],"text":["STRING"]}}}}
  assert_eq(
    check_choices(parse_prompt(prompt), parse_catalog(meta)).length(),
    0,
  )
}
