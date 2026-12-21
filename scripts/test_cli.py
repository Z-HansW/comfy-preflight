"""Integration test of the native executable, without network access."""
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
EXE = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "_build/native/debug/build/cmd/main/main.exe"

def run(*args):
    return subprocess.run([str(EXE), *args], cwd=ROOT, text=True, capture_output=True, check=False)

valid = run("examples/valid.json", "--catalog", "examples/object_info.json")
assert valid.returncode == 0, valid
report = json.loads(valid.stdout)
assert report["node_count"] == 3 and report["link_count"] == 2
assert report["diagnostics"] == []

broken = run("examples/broken.json", "--catalog", "examples/object_info.json")
assert broken.returncode == 1, broken
assert {d["code"] for d in json.loads(broken.stdout)["diagnostics"]} == {
    "missing_required_input", "type_mismatch", "selection_unavailable", "missing_source", "unknown_class"
}
assert "absent.png" not in broken.stdout
assert run("examples/not-present.json").returncode == 2
assert run("--help").returncode == 0
assert run("examples/valid.json", "--bad").returncode == 2
print("CLI integration: valid, invalid, private values, missing file, help and invalid arguments passed")
