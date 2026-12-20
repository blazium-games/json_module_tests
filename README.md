# json_module_tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="JSON files module tests for Blazium Engine"></p>

**JSON files:** Read, write, validate, format and query .json, .jsonc and .jsonl files, with editor syntax highlighting.

Main classes: `JSONFile`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-json-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The JSON files tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **15 tests, 119 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-json-walkthrough.mp4) (28 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --editor --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --editor --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

`--editor` is needed because the module registers editor-only classes.

Autowork test suite for the Blazium `json_module` module and editor structured syntax highlighters.

## Supported Engine Branches

- `blazium-dev` (Blazium 4.3)
- `blazium_4.8` (Blazium 4.8)

## Coverage

| Test Suite | Coverage |
|---|---|
| `tests/test_json_file_parsing.gd` | `JSONFile` ClassDB registration, `data` property, `parse_text` (`.json`, `.jsonc` comments, `.jsonl` line-delimited records), `get_raw_text`, `get_error_line` / `get_error_message`, `strip_comments`, `validate_text`, `format_text`, and `minify_text` |
| `tests/test_json_file_paths_and_io.gd` | `has_path`, `get_value_at_path` (with default fallback and array indexing), `set_value_at_path` (intermediate dict creation), `load_file` auto-detection for `.json`/`.jsonc`/`.jsonl` fixtures and missing-file error handling, and `save_file` round-trips |
| `tests/test_json_resource_loader_saver.gd` | `ResourceLoader` & `ResourceSaver` recognized extensions (`json`, `jsonc`, `jsonl`), fixture loading as `JSON` resources, and `.jsonc`/`.jsonl` save + reload round-trips |
| `tests/test_editor_syntax_highlighters.gd` | `EditorSyntaxHighlighter` base class and all 7 structured editor syntax highlighters (`EditorJSONSyntaxHighlighter`, `EditorYAMLSyntaxHighlighter`, `EditorConfigSyntaxHighlighter`, `EditorXMLSyntaxHighlighter`, `EditorEnvSyntaxHighlighter`, `EditorFGDSyntaxHighlighter`, `EditorDelimitedTextSyntaxHighlighter`) when `--editor` is active |

## Running Locally

```bash
blazium --headless --editor --path . -s run_tests.gd
```

With JUnit output:

```bash
blazium --headless --editor --path . -s run_tests.gd --aw-junit=results/junit.xml
```
