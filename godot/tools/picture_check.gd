extends SceneTree
## Prints the checks of `PictureRules` (tools/picture_rules.gd): the pictures of the inner world and the prompts they are
## made from, against the rules of the overworld look (docs/concept_art/overworld.md, Ground Rules). Changes nothing. A
## picture line starts with `ok` or `WARN`, with the reasons after it; a prompt without a required sentence is a `FAIL`
## and the exit code is 1. The same rules run as a test in `tests/content/test_picture_rules.gd`.
##
## godot --headless --path godot -s tools/picture_check.gd [-- pictures | prompts]


func _init() -> void:
	var what := "all"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		what = args[0]
	var warns := 0
	var fails := 0
	if what == "all" or what == "pictures":
		print("picture: size, margins L R T B in %, foot gap (squares), squares wide, texels a square, thing in squares (wide x high), light L-R and T-B, rim darker by, saturation")
		for p in PictureRules.pictures():
			warns += 0 if p.why.is_empty() else 1
			print("%s %-22s %s  %s" % ["ok  " if p.why.is_empty() else "WARN", p.file, p.line, ", ".join(p.why)])
	if what == "all" or what == "prompts":
		var checked := 0
		for p in PictureRules.prompts():
			checked += 1
			if p.missing.is_empty():
				print("ok   %s: %s" % [p.file, p.title])
			else:
				fails += 1
				print("FAIL %s: %s\n       missing: %s" % [p.file, p.title, " | ".join(p.missing)])
		print("%d prompts checked" % checked)
	print("\n%d failures, %d warnings" % [fails, warns])
	quit(1 if fails > 0 else 0)
