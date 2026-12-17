extends AutoworkTest

var _temp_files: Array[String] = []


func _after_each() -> void:
	for path in _temp_files:
		var abs_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_path):
			DirAccess.remove_absolute(abs_path)
	_temp_files.clear()


func test_recognized_extensions_include_jsonc_and_jsonl() -> void:
	var load_exts := ResourceLoader.get_recognized_extensions_for_type("JSON")
	assert_true(load_exts.has("json"), "ResourceLoader should recognize .json for JSON")
	assert_true(load_exts.has("jsonc"), "ResourceLoader should recognize .jsonc for JSON")
	assert_true(load_exts.has("jsonl"), "ResourceLoader should recognize .jsonl for JSON")

	var sample_res := JSON.new()
	var save_exts := ResourceSaver.get_recognized_extensions(sample_res)
	assert_true(save_exts.has("json"), "ResourceSaver should recognize .json for JSON")
	assert_true(save_exts.has("jsonc"), "ResourceSaver should recognize .jsonc for JSON")
	assert_true(save_exts.has("jsonl"), "ResourceSaver should recognize .jsonl for JSON")


func test_resource_loader_loads_json_jsonc_and_jsonl_fixtures() -> void:
	var json_res := ResourceLoader.load("res://tests/fixtures/sample.json", "JSON", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(json_res, "sample.json should load via ResourceLoader")
	assert_is(json_res, "JSON")
	assert_eq((json_res as JSON).data["app"], "blazium")

	var jsonc_res := ResourceLoader.load("res://tests/fixtures/sample.jsonc", "JSON", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(jsonc_res, "sample.jsonc should load via ResourceLoader")
	assert_is(jsonc_res, "JSON")
	assert_eq(int((jsonc_res as JSON).data["count"]), 42)
	assert_eq((jsonc_res as JSON).data["url"], "https://example.test/api//v1")

	var jsonl_res := ResourceLoader.load("res://tests/fixtures/sample.jsonl", "JSON", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(jsonl_res, "sample.jsonl should load via ResourceLoader")
	assert_is(jsonl_res, "JSON")
	var records: Array = (jsonl_res as JSON).data
	assert_eq(records.size(), 3, "sample.jsonl should load 3 JSONL records")
	assert_eq(records[2]["event"], "logout")


func test_resource_saver_and_loader_round_trip() -> void:
	var stamp := Time.get_ticks_usec()

	var jsonc_path := "user://aw_rt_%d.jsonc" % stamp
	_temp_files.append(jsonc_path)
	var src_jsonc := JSON.new()
	src_jsonc.parse("{\n// saved comment\n\"mode\": \"editor\",\n\"level\": 5\n}", true)
	assert_eq(ResourceSaver.save(src_jsonc, jsonc_path), OK, "ResourceSaver should save .jsonc")
	var loaded_jsonc := ResourceLoader.load(jsonc_path, "JSON", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(loaded_jsonc, "saved .jsonc should reload via ResourceLoader")
	assert_eq((loaded_jsonc as JSON).data["mode"], "editor")
	assert_eq(int((loaded_jsonc as JSON).data["level"]), 5)

	var jsonl_path := "user://aw_rt_%d.jsonl" % stamp
	_temp_files.append(jsonl_path)
	var src_jsonl := JSON.new()
	src_jsonl.parse("{\"k\":1}\n{\"k\":2}\n", true)
	assert_eq(ResourceSaver.save(src_jsonl, jsonl_path), OK, "ResourceSaver should save .jsonl")
	var loaded_jsonl := ResourceLoader.load(jsonl_path, "JSON", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(loaded_jsonl, "saved .jsonl should reload via ResourceLoader")
	var arr: Array = (loaded_jsonl as JSON).data
	assert_eq(arr.size(), 2, "reloaded .jsonl should contain 2 records")
	assert_eq(int(arr[1]["k"]), 2)
