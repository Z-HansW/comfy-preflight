///|
#derive(Eq, Debug, ToJson)
pub(all) struct Coverage {
  outputs : Array[String]
  reachable : Array[String]
  disconnected : Array[String]
  complete_catalog : Bool
}

///|
/// Trace backwards from declared output nodes. Never label nodes disconnected
/// if the snapshot is missing classes or their output-node flag.
pub fn output_coverage(
  graph : Graph,
  links : Array[Link],
  catalog : Catalog,
) -> Coverage {
  let outputs = []
  let reached : Map[String, Bool] = Map([])
  let parents : Map[String, Array[String]] = Map([])
  let mut complete_catalog = true
  for id, node in graph.nodes {
    parents[id] = []
    match catalog.classes.get(node.class_type) {
      Some(class) =>
        match field(class, "output_node") {
          Some(True) => outputs.push(id)
          Some(False) => ()
          _ => complete_catalog = false
        }
      None => complete_catalog = false
    }
  }
  for link in links {
    if parents.contains(link.target) && graph.nodes.contains(link.source) {
      parents[link.target].push(link.source)
    }
  }
  let stack = outputs.copy()
  while stack.length() > 0 {
    match stack.pop() {
      Some(id) =>
        if !reached.contains(id) {
          reached[id] = true
          for parent in parents[id] {
            stack.push(parent)
          }
        }
      None => ()
    }
  }
  let reachable = []
  let disconnected = []
  for id, _ in graph.nodes {
    if reached.contains(id) {
      reachable.push(id)
    } else if complete_catalog {
      disconnected.push(id)
    }
  }
  outputs.sort()
  reachable.sort()
  disconnected.sort()
  { outputs, reachable, disconnected, complete_catalog, }
}
