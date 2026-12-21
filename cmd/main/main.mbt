///|
fn usage() -> Unit {
  println("Usage: comfy-preflight PROMPT.json [--catalog OBJECT_INFO.json]")
  println(
    "Outputs JSON. Exit 0 = no detected issues, 1 = findings, 2 = usage or I/O error.",
  )
}

///|
async fn read_small(path : String) -> String {
  let size = @fs.file_size(path)
  if size > 32L * 1024L * 1024L {
    fail("Input exceeds the 32 MiB limit")
  }
  @fs.read_text(path)
}

///|
async fn main {
  let args = @env.args()
  match args {
    [_, "--help"] | [_] => usage()
    [_, prompt, "--catalog", catalog] =>
      try {
        let report = @lib.audit(read_small(prompt), catalog=read_small(catalog))
        println(@json.to_json(report).stringify(indent=2))
        if report.diagnostics.length() > 0 {
          @env.exit(1)
        }
      } catch {
        _ => {
          println(
            "Unable to read input JSON file (missing, inaccessible, or too large)",
          )
          @env.exit(2)
        }
      }
    [_, prompt] =>
      try {
        let report = @lib.audit(read_small(prompt))
        println(@json.to_json(report).stringify(indent=2))
        if report.diagnostics.length() > 0 {
          @env.exit(1)
        }
      } catch {
        _ => {
          println(
            "Unable to read input JSON file (missing, inaccessible, or too large)",
          )
          @env.exit(2)
        }
      }
    _ => {
      usage()
      @env.exit(2)
    }
  }
}
