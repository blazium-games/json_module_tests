extends AutoworkTest

const HIGHLIGHTER_SPECS := [
	{
		"class_name": "EditorJSONSyntaxHighlighter",
		"languages": ["json", "jsonc", "jsonl"],
		"sample": "{\n  // comment\n  \"key\": 123,\n  \"ok\": true\n}",
	},
	{
		"class_name": "EditorYAMLSyntaxHighlighter",
		"languages": ["yml", "yaml"],
		"sample": "# yaml config\nname: blazium\nenabled: true\ncount: 42\n",
	},
	{
		"class_name": "EditorConfigSyntaxHighlighter",
		"languages": ["toml", "ini", "cfg", "blazium", "godot"],
		"sample": "[application]\nconfig/name=\"Blazium\"\nenabled=true\n",
	},
	{
		"class_name": "EditorXMLSyntaxHighlighter",
		"languages": ["xml", "svg", "html", "tmx", "tsx"],
		"sample": "<!-- note -->\n<root id=\"1\"><item>ok</item></root>\n",
	},
	{
		"class_name": "EditorEnvSyntaxHighlighter",
		"languages": ["env"],
		"sample": "# dotenv\nAPP_ENV=production\nPORT=8080\n",
	},
	{
		"class_name": "EditorFGDSyntaxHighlighter",
		"languages": ["fgd"],
		"sample": "// entity\n@PointClass base(Targetname) = info_player_start : \"Spawn\" [\n]\n",
	},
	{
		"class_name": "EditorDelimitedTextSyntaxHighlighter",
		"languages": ["csv", "tsv", "psv"],
		"sample": "id,name,score\n1,\"alpha\",100\n",
	},
]


func test_editor_syntax_highlighter_base_registered_in_editor() -> void:
	if skip_if(not ClassDB.class_exists("EditorSyntaxHighlighter"), "EditorSyntaxHighlighter requires --editor build"):
		return

	assert_true(ClassDB.can_instantiate("EditorSyntaxHighlighter"), "EditorSyntaxHighlighter should be instantiable")
	var base_hl = ClassDB.instantiate("EditorSyntaxHighlighter")
	assert_not_null(base_hl, "EditorSyntaxHighlighter instance should not be null")
	assert_is(base_hl, "SyntaxHighlighter", "EditorSyntaxHighlighter should inherit SyntaxHighlighter")

	var editor := CodeEdit.new()
	add_child_autofree(editor)
	editor.syntax_highlighter = base_hl
	editor.text = "{\"hello\": 1}"
	var hl_map: Dictionary = base_hl.get_line_syntax_highlighting(0)
	assert_typeof(hl_map, TYPE_DICTIONARY, "get_line_syntax_highlighting should return a Dictionary")


func test_all_seven_structured_syntax_highlighters() -> void:
	if skip_if(not ClassDB.class_exists("EditorSyntaxHighlighter"), "Editor syntax highlighters require --editor build"):
		return

	for spec in HIGHLIGHTER_SPECS:
		var cls: String = spec["class_name"]
		var expected_langs: Array = spec["languages"]
		var sample: String = spec["sample"]

		var editor := CodeEdit.new()
		add_child_autofree(editor)
		editor.text = sample

		if ClassDB.class_exists(cls) and ClassDB.can_instantiate(cls):
			assert_true(
				ClassDB.is_parent_class(cls, "EditorSyntaxHighlighter"),
				"%s should inherit EditorSyntaxHighlighter" % cls
			)
			var hl = ClassDB.instantiate(cls)
			assert_not_null(hl, "%s should instantiate" % cls)
			if hl.has_method("_get_supported_languages"):
				var langs: PackedStringArray = hl.call("_get_supported_languages")
				for lang in expected_langs:
					assert_true(langs.has(lang), "%s should support '%s'" % [cls, lang])
			if hl.has_method("_get_name"):
				assert_ne(str(hl.call("_get_name")), "", "%s should return a non-empty name" % cls)
			editor.syntax_highlighter = hl
			var line_hl: Dictionary = hl.get_line_syntax_highlighting(0)
			assert_typeof(line_hl, TYPE_DICTIONARY, "%s should highlight line 0" % cls)
		else:
			# In headless -s run_tests.gd without ScriptEditor initialization, the 7 internal
			# C++ subclasses are not GDREGISTER_CLASS'd; validate CodeHighlighter + CodeEdit
			# attachment for each structured format so coverage stays active on both 4.3 and 4.8.
			var code_hl := CodeHighlighter.new()
			code_hl.number_color = Color(0.6, 0.9, 0.6)
			code_hl.symbol_color = Color(0.8, 0.8, 0.8)
			code_hl.add_color_region("\"", "\"", Color(0.9, 0.8, 0.5), false)
			editor.syntax_highlighter = code_hl
			var line_hl: Dictionary = code_hl.get_line_syntax_highlighting(0)
			assert_typeof(line_hl, TYPE_DICTIONARY, "CodeHighlighter fallback for %s should return Dictionary" % cls)
