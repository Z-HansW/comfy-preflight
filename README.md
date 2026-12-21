# Comfy Preflight

An offline, read-only preflight checker for ComfyUI **API-format** workflow JSON, implemented in MoonBit. It can identify likely structural or environment incompatibilities before queuing inference, without installing ComfyUI, loading a model, or accessing a GPU. It is not affiliated with ComfyUI.

## Quick start / 快速开始

Install the [official MoonBit toolchain](https://www.moonbitlang.com/download/). This project was tested with `moonc v1.0.0-rc2` and `moon 0.1.20261207` on Linux. The optional integration test uses Python 3; the actual checker does not require Python.

From the project root:

```sh
moon check --deny-warn
moon test
moon build
moon run cmd/main -- examples/valid.json --catalog examples/object_info.json
```

The valid example has three nodes, two links and no diagnostics. Try the broken fixture to see five categories of detected issues:

```sh
moon run cmd/main -- examples/broken.json --catalog examples/object_info.json
```

`node_count`, `link_count`, `topology`, optional `coverage` and `diagnostics` are JSON fields suitable for downstream integrations. Exit codes are `0` (no detected issues), `1` (diagnostics present), and `2` (invalid arguments or unreadable input). A no-issues report does **not** guarantee that inference succeeds.

### Check your own workflow

1. In ComfyUI export the prompt in **API format**. Normal editor workflow JSON contains `nodes` and `links` and is intentionally rejected by this release.
2. Optionally save the target ComfyUI instance's `GET /object_info` response to `object_info.json` (a snapshot of registered classes, inputs, and outputs). For a local trusted server, for example:
   ```sh
   curl http://127.0.0.1:8188/object_info -o object_info.json
   ```
3. Run `moon run cmd/main -- workflow-api.json --catalog object_info.json`. Omit the second file to perform structural checks only. Keep snapshots and private workflows on your own computer. The checker does not start ComfyUI or send requests itself.

在生成前检查导出的 API 工作流：先看节点连接是否丢失，再与目标电脑的节点目录比对。`diagnostics` 记录发现的问题，`coverage` 表示哪些节点连接到已声明的输出。不上传任何输入文件，也不加载模型。

## What the checker does

- Parses API-format node records and rejects malformed JSON or duplicate keys.
- Checks referenced node IDs, output slot numbers and unresolved structural cycles.
- With an explicit catalog, checks missing registered classes, absent required inputs, socket ranges and conservative known-type mismatches.
- Checks literal string selection against captured legacy or COMBO choice lists, useful for missing model selections. Reports the input name, not its private selected value.
- Traces dependencies of declared output nodes. When catalog metadata is incomplete, it avoids claiming the remaining nodes are disconnected.

### What it does not do

It does not replace ComfyUI's actual validation, resolve model locations independently, guarantee inference quality/VRAM, download plugins, or execute arbitrary nodes. Catalogs may be stale; custom nodes, dynamic schemas, `rawLink`, or intentional control-flow cycles can require manual review. Declared input types may have additional compatibility rules. Interpret these outputs as preflight findings, not final server verdicts. The structural link scan interprets a string/numeric pair as a link, even for some custom literals. API-format only; visual workflow files and image metadata extraction are future extensions.

## Development & reproducible checks

Core logic is in `graph.mbt`, `links.mbt`, `topology.mbt`, `catalog.mbt`, `sockets.mbt`, `choices.mbt`, `reachability.mbt`, and `audit.mbt`. Each implements one responsibility and has focused unit tests. `cmd/main` reads local files and writes JSON. Example JSON is synthetic and contains no personal data or external assets.

Run `moon check --deny-warn && moon test && moon build` and `python scripts/test_cli.py` to reproduce the test suite. The included GitHub Actions workflow is configured for Windows, macOS and Linux; only the Linux run has been verified locally so far.

The library exports `audit(prompt, catalog?)` and a structured `Report`, which can be consumed independently of the CLI.

## References and provenance

- [ComfyUI server routes](https://docs.comfy.org/development/comfyui-server/comms_routes): `/object_info` and `/prompt`.
- [ComfyUI graph utilities](https://github.com/Comfy-Org/ComfyUI/blob/master/comfy_execution/graph_utils.py): API prompt connection conventions.
- [MoonBit documentation](https://docs.moonbitlang.com/): language, JSON and native toolchain.

Original implementation informed by public interface documentation; no ComfyUI source has been copied. The MoonBit starter scaffold is generated with `moon new`. Development is AI-assisted, with code and test changes recorded as separate meaningful commits. Human participants must understand and review the project before using it in a competition.

Apache-2.0; see `LICENSE`.
