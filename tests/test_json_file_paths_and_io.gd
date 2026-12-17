extends AutoworkTest

var _jf: JSONFile = null
var _temp_dirs: Array[String] = []


func _before_each() -> void:
	_jf = JSONFile.new()


func _after_each() -> void:
	for dir_path in _temp_dirs:
		_remove_dir_recursive(dir_path)
	_temp_dirs.clear()
	_jf = null


func _make_temp_dir(tag: String) -> String:
	var dir_path := OS.get_cache_dir().path_join("json_module_aw_%s_%d" % [tag, Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(dir_path)
	_temp_dirs.append(dir_path)
	return dir_path


func _remove_dir_recursive(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var entry := d.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var full := dir_path.path_join(entry)
			if d.current_is_dir():
				_remove_dir_recursive(full)
			else:
				DirAccess.remove_absolute(full)
		entry = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(dir_path)


func test_dot_path_queries_and_mutations() -> void:
	assert_eq(_jf.load_file("res://tests/fixtures/sample.json"), OK, "sample.json should load")

	assert_true(_jf.has_path(""), "empty path should be true when data is non-null")
	assert_true(_jf.has_path("app"))
	assert_true(_jf.has_path("nested.title"))
	assert_true(_jf.has_path("nested.tags.2"))
	assert_true(_jf.has_path("items.1.name"))
	assert_false(_jf.has_path("items.99.name"), "out-of-bounds index should return false")
	assert_false(_jf.has_path("nested.missing"), "missing key should return false")

	assert_eq(_jf.get_value_at_path("nested.title"), "Sample Config")
	assert_eq(_jf.get_value_at_path("nested.tags.2"), "autowork")
	assert_eq(_jf.get_value_at_path("items.1.name"), "shield")
	assert_eq(_jf.get_value_at_path("does.not.exist", "fallback"), "fallback", "missing path should return default_value")

	assert_true(_jf.set_value_at_path("deep.new.flag", true), "set_value_at_path should create intermediate dicts")
	assert_true(_jf.has_path("deep.new.flag"))
	assert_true(bool(_jf.get_value_at_path("deep.new.flag")))

	assert_true(_jf.set_value_at_path("app", "blazium-next"), "set_value_at_path should overwrite existing key")
	assert_eq(_jf.get_value_at_path("app"), "blazium-next")


func test_load_file_for_json_jsonc_jsonl_and_missing() -> void:
	assert_eq(_jf.load_file("res://tests/fixtures/sample.json"), OK)
	assert_eq(_jf.get_value_at_path("app"), "blazium")

	assert_eq(_jf.load_file("res://tests/fixtures/sample.jsonc"), OK, "load_file should auto-enable comments for .jsonc")
	assert_eq(_jf.get_value_at_path("url"), "https://example.test/api//v1")
	assert_eq(int(_jf.get_value_at_path("count")), 42)
	assert_true(bool(_jf.get_value_at_path("nested.active")))

	assert_eq(_jf.load_file("res://tests/fixtures/sample.jsonl"), OK, "load_file should auto-enable JSONL for .jsonl")
	var arr: Array = _jf.data
	assert_eq(arr.size(), 3, "sample.jsonl should yield 3 records")
	assert_eq(_jf.get_value_at_path("1.event"), "purchase")
	assert_eq(int(_jf.get_value_at_path("1.amount")), 50)

	assert_ne(_jf.load_file("res://tests/fixtures/does_not_exist.json"), OK, "missing file should fail")
	assert_eq(_jf.get_error_line(), 0, "file open failure should set error_line to 0")
	assert_ne(_jf.get_error_message(), "", "file open failure should populate error_message")


func test_save_file_round_trip_json_and_jsonl() -> void:
	var out_dir := _make_temp_dir("save_rt")

	_jf.data = {"z": 1, "a": {"k": "v"}}
	var json_path := out_dir.path_join("out.json")
	assert_eq(_jf.save_file(json_path, "  ", true), OK, "save_file .json should succeed")
	assert_file_exists(json_path)

	var text := FileAccess.get_file_as_string(json_path)
	assert_lt(text.find("\"a\""), text.find("\"z\""), "save_file sort_keys=true should sort keys")

	var reloaded := JSONFile.new()
	assert_eq(reloaded.load_file(json_path), OK, "saved .json should reload cleanly")
	assert_eq(reloaded.get_value_at_path("a.k"), "v")

	var jsonl_writer := JSONFile.new()
	jsonl_writer.data = [{"n": 1}, {"n": 2}, {"n": 3}]
	var jsonl_path := out_dir.path_join("events.jsonl")
	assert_eq(jsonl_writer.save_file(jsonl_path), OK, "save_file .jsonl should succeed")
	assert_file_exists(jsonl_path)

	var jsonl_lines := FileAccess.get_file_as_string(jsonl_path).strip_edges().split("\n")
	assert_eq(jsonl_lines.size(), 3, "saved .jsonl should write one compact JSON object per line")

	var reloaded_jsonl := JSONFile.new()
	assert_eq(reloaded_jsonl.load_file(jsonl_path), OK, "saved .jsonl should reload cleanly")
	assert_eq(int(reloaded_jsonl.get_value_at_path("2.n")), 3)
