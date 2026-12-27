extends GdUnitTestSuite
## Which folder may know which (docs/architecture.md §1): the battle and the overworld know nothing of each other, the
## battle nothing of how a fighter grew, and what draws and dresses (`look`) none of them. Comments do not count, and
## a class named inside a text (“Wild Growth”) is no use of it.

## Folder → the folders it must not use, by class or by path.
const CLOSED := {
	"battle": ["progression", "overworld", "app"],
	"progression": ["overworld", "app"],
	"overworld": ["battle", "app"],
	"look": ["battle", "progression", "overworld", "app"],
}


func _files(dir: String, ending: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ending):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(d), ending))
	return out


func test_no_folder_reaches_over_its_border() -> void:
	var names := {}                                                # folder → its classes
	var find := RegEx.create_from_string("(?m)^class_name (\\w+)")
	for folder: String in ["battle", "progression", "overworld", "look", "app"]:
		names[folder] = []
		for file in _files("res://" + folder, ".gd"):
			var hit := find.search(FileAccess.get_file_as_string(file))
			if hit != null:
				names[folder].append(hit.get_string(1))
	var note := RegEx.create_from_string("(?m)#.*$")
	var words := RegEx.create_from_string("\"[^\"\\n]*\"")
	var wrong: Array[String] = []
	for folder: String in CLOSED:
		for file in _files("res://" + folder, ".gd") + _files("res://" + folder, ".tscn"):
			var text := FileAccess.get_file_as_string(file)
			if file.ends_with(".gd"):
				text = note.sub(text, "", true)
			for other: String in CLOSED[folder]:
				if text.contains("res://%s/" % other):
					wrong.append("%s names a file of %s" % [file, other])
				if not names[other].is_empty():
					var used := RegEx.create_from_string("\\b(%s)\\b" % "|".join(names[other])).search(words.sub(text, "", true))
					if used != null:
						wrong.append("%s uses %s of %s" % [file, used.get_string(1), other])
	assert_array(wrong).is_empty()
