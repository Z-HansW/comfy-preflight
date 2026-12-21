///|
/// A captured /object_info response. No network calls are made by this library.
pub(all) struct Catalog {
  classes : Map[String, Json]
  diagnostics : Array[Diagnostic]
}

///|
pub fn parse_catalog(source : String) -> Catalog {
  let classes : Map[String, Json] = Map([])
  let diagnostics = []
  let parsed = Some(@json.parse(source, reject_duplicate_keys=true)) catch {
    _ => None
  }
  match parsed {
    Some(Object(root)) =>
      for name, raw in root {
        match raw {
          Object(_) => classes[name] = raw
          _ =>
            diagnostics.push(
              diag(
                "invalid_class_schema", "", name, "Expected a node class definition object",
              ),
            )
        }
      }
    _ =>
      diagnostics.push(
        diag(
          "invalid_catalog", "", "", "object_info must be a valid JSON object",
        ),
      )
  }
  { classes, diagnostics, }
}

///|
fn field(value : Json, name : String) -> Json? {
  match value {
    Object(obj) => obj.get(name)
    _ => None
  }
}

///|
fn input_schema(class : Json, group : String) -> Map[String, Json] {
  match field(class, "input") {
    Some(Object(input)) =>
      match input.get(group) {
        Some(Object(group)) => group
        _ => Map([])
      }
    _ => Map([])
  }
}

///|
/// Check node installation and declared required fields against a snapshot of
/// the target ComfyUI. Custom/dynamic validation remains the server's job.
pub fn compare_catalog(graph : Graph, catalog : Catalog) -> Array[Diagnostic] {
  let issues = []
  for id, node in graph.nodes {
    match catalog.classes.get(node.class_type) {
      None =>
        issues.push(
          diag(
            "unknown_class",
            id,
            "",
            "Node class not in target catalog: \{node.class_type}",
          ),
        )
      Some(class) =>
        for key, _ in input_schema(class, "required") {
          if !node.inputs.contains(key) {
            issues.push(
              diag(
                "missing_required_input", id, key, "Required input is not present in API prompt",
              ),
            )
          }
        }
    }
  }
  issues
}
