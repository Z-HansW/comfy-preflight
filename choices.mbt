///|
fn choices(spec : Json) -> Array[Json]? {
  match spec {
    Array([Array(options), ..]) => Some(options)
    Array([String("COMBO"), Object(config), ..]) =>
      match config.get("options") {
        Some(Array(options)) => Some(options)
        _ => None
      }
    _ => None
  }
}

///|
/// Compare literal string selections against captured COMBO choices (including
/// model names). Do not echo private prompts, filenames or arbitrary input
/// values in diagnostics. A snapshot may be stale or omit dynamic options.
pub fn check_choices(graph : Graph, catalog : Catalog) -> Array[Diagnostic] {
  let issues = []
  for id, node in graph.nodes {
    match catalog.classes.get(node.class_type) {
      Some(class) =>
        for input, value in node.inputs {
          match (value, lookup_input(class, input)) {
            (String(_), Some(spec)) =>
              match choices(spec) {
                Some(options) => {
                  let mut comparable = true
                  for option in options {
                    if !(option is String(_)) {
                      comparable = false
                    }
                  }
                  if comparable && !options.contains(value) {
                    issues.push(
                      diag(
                        "selection_unavailable", id, input, "Selected value is not listed in target snapshot",
                      ),
                    )
                  }
                }
                None => ()
              }
            _ => ()
          }
        }
      None => ()
    }
  }
  issues
}
