///|
/// One node in ComfyUI's API-format prompt. Inputs may contain literal values
/// or references to outputs of earlier nodes.
pub(all) struct Node {
  id : String
  class_type : String
  inputs : Map[String, Json]
}

///|
#derive(Eq, Debug, ToJson)
pub(all) struct Diagnostic {
  code : String
  node : String
  input : String
  message : String
}

///|
pub(all) struct Graph {
  nodes : Map[String, Node]
  diagnostics : Array[Diagnostic]
}

///|
fn diag(
  code : String,
  node : String,
  input : String,
  message : String,
) -> Diagnostic {
  { code, node, input, message, }
}

///|
/// Parse an exported API prompt, not a visual editor graph. Malformed records
/// are reported individually so healthy records remain available to inspect.
pub fn parse_prompt(source : String) -> Graph {
  let graph : Graph = { nodes: {}, diagnostics: [], }
  let parsed = Some(@json.parse(source, reject_duplicate_keys=true)) catch {
    _ => None
  }
  match parsed {
    None =>
      graph.diagnostics.push(
        diag("invalid_json", "", "", "Invalid or duplicate-key JSON"),
      )
    Some(Object(root)) => {
      if root.contains("nodes") && root.contains("links") {
        graph.diagnostics.push(
          diag(
            "editor_format", "", "", "Export the workflow in API format first",
          ),
        )
        return graph
      }
      if root.is_empty() {
        graph.diagnostics.push(
          diag("empty_prompt", "", "", "Prompt has no nodes"),
        )
      }
      for id, raw in root {
        match raw {
          Object(record) =>
            match (record.get("class_type"), record.get("inputs")) {
              (Some(String(class_type)), Some(Object(inputs))) if class_type !=
                "" => graph.nodes[id] = { id, class_type, inputs, }
              _ =>
                graph.diagnostics.push(
                  diag(
                    "invalid_node", id, "", "Expected nonempty class_type and inputs object",
                  ),
                )
            }
          _ =>
            graph.diagnostics.push(
              diag("invalid_node", id, "", "Expected node object"),
            )
        }
      }
    }
    Some(_) =>
      graph.diagnostics.push(
        diag("invalid_root", "", "", "API prompt must be a JSON object"),
      )
  }
  graph
}
