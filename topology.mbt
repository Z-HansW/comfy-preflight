///|
/// A structural order for simple API graphs. Remaining nodes are in a cycle
/// or depend on one; custom control-flow nodes may need ComfyUI validation.
#derive(Eq, Debug, ToJson)
pub(all) struct Topology {
  order : Array[String]
  unresolved : Array[String]
}

///|
pub fn topology(graph : Graph, links : Array[Link]) -> Topology {
  let incoming : Map[String, Int32] = Map([])
  let children : Map[String, Array[String]] = Map([])
  for id, _ in graph.nodes {
    incoming[id] = 0
    children[id] = []
  }
  for link in links {
    if graph.nodes.contains(link.source) && graph.nodes.contains(link.target) {
      incoming[link.target] = incoming[link.target] + 1
      children[link.source].push(link.target)
    }
  }
  let ready = []
  for id, count in incoming {
    if count == 0 {
      ready.push(id)
    }
  }
  ready.sort()
  let order = []
  let mut cursor = 0
  while cursor < ready.length() {
    let id = ready[cursor]
    cursor += 1
    order.push(id)
    let next = children[id]
    next.sort()
    for child in next {
      let count = incoming[child] - 1
      incoming[child] = count
      if count == 0 {
        ready.push(child)
      }
    }
  }
  let unresolved = []
  for id, count in incoming {
    if count > 0 {
      unresolved.push(id)
    }
  }
  unresolved.sort()
  { order, unresolved, }
}
