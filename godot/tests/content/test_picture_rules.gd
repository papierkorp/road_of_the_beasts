extends GdUnitTestSuite
## Guards the one look of the world (docs/concept_art/pixel_style.md; docs/concept_art/overworld.md, Ground Rules, rule
## 14): every picture of the map, the house and the inner world and every prompt it is made from is held to
## `PictureRules` (the same as `tools/picture_check.gd`). A picture off the rules fails here; there are no exceptions: a
## thing without a fitting picture shows a `Placeholder`.


func test_every_prompt_holds_the_sentences_of_the_family() -> void:
	var broken: PackedStringArray = PackedStringArray()
	var checked := 0
	for p in PictureRules.prompts():
		checked += 1
		if not p.missing.is_empty():
			broken.append("%s: %s (missing %s)" % [p.file, p.title, " | ".join(p.missing)])
	assert_int(checked).is_greater(100)
	assert_str("\n".join(broken)).is_empty()


func test_every_picture_is_as_the_rules_ask() -> void:
	var off: PackedStringArray = PackedStringArray()
	var seen := 0
	for p in PictureRules.pictures():
		seen += 1
		if not p.why.is_empty():
			off.append("%s: %s" % [p.file, ", ".join(p.why)])
	assert_int(seen).is_greater(10)
	assert_str("\n".join(off)).is_empty()


func test_a_bright_picture_off_the_middle_is_found() -> void:
	var img := Image.create(400, 400, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(200, 0, 200, 400), Color(1.0, 0.95, 0.2))
	var why: String = ", ".join(PictureRules.look_at(img, PictureRules.MAP + "rock_9.png").why)
	assert_str(why).contains("margin").contains("too bright").contains("too colourful")
