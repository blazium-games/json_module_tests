extends AutoworkTest

var _jf: JSONFile = null


func _before_each() -> void:
	_jf = JSONFile.new()


func _after_each() -> void:
	_jf = null


func test_classdb_registration_and_data_property() -> void:
	assert_true(ClassDB.class_exists("JSONFile"), "JSONFile should be registered in ClassDB")
	assert_true(ClassDB.can_instantiate("JSONFile"), "JSONFile should be instantiable")

	_jf.data = {"hello": "world"}
	assert_eq(_jf.data["hello"], "world", "data property should round-trip Dictionary")


func test_parse_text_json_and_raw_text() -> void:
	var src := "{\"name\":\"blazium\",\"count\":7,\"ok\":true}"
	assert_eq(_jf.parse_text(src), OK, "valid JSON should parse with OK")
	assert_eq(_jf.get_raw_text(), src, "get_raw_text should return last parsed text")
	assert_eq(_jf.get_error_line(), 0, "error line should be 0 on success")
	assert_eq(_jf.get_error_message(), "", "error message should be empty on success")
	assert_eq(_jf.get_value_at_path("name"), "blazium")
	assert_eq(int(_jf.get_value_at_path("count")), 7)
	assert_true(bool(_jf.get_value_at_path("ok")))


func test_parse_text_jsonc_comments_and_error_reporting() -> void:
	var jsonc := "{\n// comment\n\"url\": \"https://example.test//keep\",\n/* block\ncomment */\n\"n\": 99\n}"
	assert_ne(_jf.parse_text(jsonc, false, false), OK, "JSONC should fail when allow_comments=false")
	assert_gt(_jf.get_error_line(), 0, "failed parse should record positive error line")
	assert_ne(_jf.get_error_message(), "", "failed parse should record non-empty error message")

	assert_eq(_jf.parse_text(jsonc, true, false), OK, "JSONC should succeed when allow_comments=true")
	assert_eq(_jf.get_error_line(), 0, "error line should reset to 0 after valid parse")
	assert_eq(_jf.get_error_message(), "", "error message should reset after valid parse")
	assert_eq(_jf.get_value_at_path("url"), "https://example.test//keep", "string literal '//' must be preserved")
	assert_eq(int(_jf.get_value_at_path("n")), 99)


func test_parse_text_jsonl_and_line_error() -> void:
	var good := "{\"id\":1}\n\n{\"id\":2}\n{\"id\":3}\n"
	assert_eq(_jf.parse_text(good, false, true), OK, "valid JSONL with blank lines should parse")
	var records: Array = _jf.data
	assert_eq(records.size(), 3, "JSONL should parse 3 non-empty lines")
	assert_eq(int(_jf.get_value_at_path("1.id")), 2)

	var bad := "{\"id\":1}\n{not valid json}\n{\"id\":3}\n"
	assert_ne(_jf.parse_text(bad, false, true), OK, "malformed JSONL line should fail")
	assert_eq(_jf.get_error_line(), 2, "JSONL error should pinpoint line 2")
	assert_ne(_jf.get_error_message(), "", "JSONL error message should be non-empty")


func test_strip_comments_preserves_strings_and_newlines() -> void:
	var src := "{\n// line\n\"a\": \"http://x /* y */ \\\" // z\", /* multi\nline */ \"b\": 1\n}"
	var stripped: String = JSONFile.strip_comments(src)
	assert_does_not_have(stripped, "// line", "line comment should be removed")
	assert_does_not_have(stripped, "multi", "block comment text should be removed")
	assert_string_contains(stripped, "http://x /* y */", "comment-like tokens inside strings must stay intact")
	assert_eq(stripped.count("\n"), src.count("\n"), "strip_comments should preserve newline count")


func test_validate_text_static_method() -> void:
	var ok_res: Dictionary = JSONFile.validate_text("{\"a\": 1}")
	assert_true(bool(ok_res["valid"]), "valid JSON should validate true")
	assert_eq(int(ok_res["error_line"]), 0)
	assert_eq(str(ok_res["error_message"]), "")

	var jsonc_res: Dictionary = JSONFile.validate_text("{\n// hi\n\"a\": 1\n}", true, false)
	assert_true(bool(jsonc_res["valid"]), "JSONC with allow_comments=true should validate true")

	var bad_jsonl: Dictionary = JSONFile.validate_text("{\"ok\":true}\n{broken}\n", false, true)
	assert_false(bool(bad_jsonl["valid"]), "broken JSONL should validate false")
	assert_eq(int(bad_jsonl["error_line"]), 2, "broken JSONL should report line 2")
	assert_ne(str(bad_jsonl["error_message"]), "")


func test_format_text_and_minify_text() -> void:
	var formatted: String = JSONFile.format_text("{\"b\":2,\"a\":1}", "  ", true, false)
	assert_string_contains(formatted, "\"a\": 1", "format_text should pretty-print key a")
	assert_lt(formatted.find("\"a\""), formatted.find("\"b\""), "sort_keys=true should order 'a' before 'b'")

	var formatted_jsonc: String = JSONFile.format_text("{\n// c\n\"k\": \"v\"\n}", "  ", false, true)
	assert_string_contains(formatted_jsonc, "\"k\": \"v\"", "format_text with allow_comments=true should parse JSONC")
	assert_eq(JSONFile.format_text("{bad json}"), "", "format_text on invalid input should return empty string")

	var mini: String = JSONFile.minify_text("{\n  \"x\": 1,\n  \"y\": true\n}", false)
	assert_does_not_have(mini, "\n", "minify_text should remove newlines")
	assert_string_contains(mini, "\"x\":", "minify_text should preserve keys")
	assert_eq(JSONFile.minify_text("{invalid}", false), "", "minify_text on invalid input should return empty string")

	var mini_jsonc: String = JSONFile.minify_text("{\n// note\n\"a\": \"ok\"\n}", true)
	assert_eq(mini_jsonc, "{\"a\":\"ok\"}", "minify_text with allow_comments=true should compact JSONC")
