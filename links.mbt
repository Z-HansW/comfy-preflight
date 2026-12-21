///|
#derive(Eq, Debug, ToJson)
pub(all) struct Link {
  source : String
  slot : Int32
  target : String
  input : String
}

///|
/// ComfyUI represents an API link as a two-element array with a string node ID
/// and numeric output slot. Other JSON values remain literal inputs.
pub fn scan_links(graph : Graph) -> (Array[Link], Array[Diagnostic]) {
  let links = []
  let problems = []
  for id, node in graph.nodes {
    for input, value in node.inputs {
      match value {
        Array([String(source), Number(number, ..)]) =>
          if number < 0.0 ||
            number > 2147483647.0 ||
            number != number.to_int().to_double() {
            problems.push(
              diag(
                "invalid_slot", id, input, "Output slot must be a nonnegative integer",
              ),
            )
          } else if not(graph.nodes.contains(source)) {
            problems.push(
              diag(
                "missing_source",
                id,
                input,
                "Referenced node \{source} does not exist",
              ),
            )
          } else {
            links.push({ source, slot: number.to_int(), target: id, input, })
          }
        _ => ()
      }
    }
  }
  (links, problems)
}
