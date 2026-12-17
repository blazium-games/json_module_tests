# json_module_tests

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
