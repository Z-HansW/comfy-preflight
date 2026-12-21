///|
#derive(Eq, Debug, ToJson)
pub(all) struct Report {
  schema_version : Int32
  node_count : Int32
  link_count : Int32
  topology : Topology
  coverage : Coverage?
  diagnostics : Array[Diagnostic]
}

///|
/// Run structural and optional offline capability checks. The report is not a
/// rendering guarantee: custom validation, runtime resources and stale catalog
/// data remain outside its scope.
pub fn audit(prompt : String, catalog? : String) -> Report {
  let graph = parse_prompt(prompt)
  let (links, link_issues) = scan_links(graph)
  let topology = topology(graph, links)
  let issues = graph.diagnostics.copy()
  for issue in link_issues {
    issues.push(issue)
  }
  for node in topology.unresolved {
    issues.push(
      diag(
        "cycle_or_blocked", node, "", "Node is in a structural cycle or depends on one",
      ),
    )
  }
  let coverage = match catalog {
    Some(source) => {
      let metadata = parse_catalog(source)
      for issue in metadata.diagnostics {
        issues.push(issue)
      }
      if metadata.diagnostics.length() == 0 && graph.nodes.length() > 0 {
        for issue in compare_catalog(graph, metadata) {
          issues.push(issue)
        }
        for issue in check_sockets(graph, links, metadata) {
          issues.push(issue)
        }
        for issue in check_choices(graph, metadata) {
          issues.push(issue)
        }
        let coverage = output_coverage(graph, links, metadata)
        if coverage.complete_catalog && coverage.outputs.length() == 0 {
          issues.push(
            diag(
              "no_output", "", "", "No declared output node found in target snapshot",
            ),
          )
        }
        Some(coverage)
      } else {
        None
      }
    }
    None => None
  }
  issues.sort_by((a, b) => {
    let x = (a.node, a.input, a.code)
    let y = (b.node, b.input, b.code)
    x.compare(y)
  })
  {
    schema_version: 1,
    node_count: graph.nodes.length(),
    link_count: links.length(),
    topology,
    coverage,
    diagnostics: issues,
  }
}
