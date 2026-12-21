///|
fn lookup_input(class : Json, key : String) -> Json? {
  match input_schema(class, "required").get(key) {
    Some(spec) => Some(spec)
    None => input_schema(class, "optional").get(key)
  }
}

///|
fn is_raw_link(spec : Json) -> Bool {
  match spec {
    Array([_, Object(options), ..]) => options.get("rawLink") is Some(True)
    _ => false
  }
}

///|
fn basic_type(name : String) -> Bool {
  // Deliberately conservative: custom types, unions and wildcards may use
  // ComfyUI-specific matching. Warn only for unambiguous known categories.
  [
    "IMAGE", "MASK", "LATENT", "MODEL", "CLIP", "VAE", "CONDITIONING", "AUDIO", "STRING",
    "INT", "FLOAT", "BOOLEAN",
  ].contains(name)
}

///|
pub fn check_sockets(
  graph : Graph,
  links : Array[Link],
  catalog : Catalog,
) -> Array[Diagnostic] {
  let issues = []
  for link in links {
    match (graph.nodes.get(link.source), graph.nodes.get(link.target)) {
      (Some(source), Some(target)) =>
        match
          (
            catalog.classes.get(source.class_type),
            catalog.classes.get(target.class_type),
          ) {
          (Some(source_class), Some(target_class)) => {
            let spec = lookup_input(target_class, link.input)
            if spec is Some(s) && is_raw_link(s) {
              continue
            }
            match field(source_class, "output") {
              Some(Array(outputs)) =>
                if link.slot >= outputs.length() || link.slot < 0 {
                  issues.push(
                    diag(
                      "slot_out_of_range",
                      link.target,
                      link.input,
                      "Source has no output at index \{link.slot}",
                    ),
                  )
                } else {
                  match (outputs[link.slot], spec) {
                    (String(actual), Some(Array([String(expected), ..]))) if basic_type(
                        actual,
                      ) &&
                      basic_type(expected) &&
                      actual != expected =>
                      issues.push(
                        diag(
                          "type_mismatch",
                          link.target,
                          link.input,
                          "Declared source type \{actual} differs from input type \{expected}",
                        ),
                      )
                    _ => ()
                  }
                }
              _ => ()
            }
          }
          _ => ()
        }
      _ => ()
    }
  }
  issues
}
