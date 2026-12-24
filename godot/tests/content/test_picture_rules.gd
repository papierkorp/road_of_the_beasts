extends GdUnitTestSuite
## Guards the one look of the inner world (docs/concept_art/overworld.md, Ground Rules, rule 14): every picture of a
## thing and every prompt it is made from is held to `PictureRules` (the same as `tools/picture_check.gd`). A new picture
## that is off the rules (its view, margins, density, light, outline) or a prompt without a required sentence fails here,
## before it is placed. `KNOWN` are the pictures that are off and not yet made again (task T98); a picture that no longer
## needs its entry fails too, so the list only shrinks.

## picture id: the part of the reason that is accepted for now.
const KNOWN := {
	"array_anchor": "density",
	"building_drying_loft": "lit from the right",
	"deco_bamboo": "no dark rim",
	"deco_bench_side": "margin",
	"deco_bonsai": "density",
	"deco_fence_side": "margin",
	"landmark_winged": "margin",
}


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
		var why: String = ", ".join(p.why)
		if KNOWN.has(p.file):
			if why == "":
				off.append("%s is fine now: take it out of KNOWN" % p.file)
			elif not why.contains(KNOWN[p.file]):
				off.append("%s: %s (accepted only: %s)" % [p.file, why, KNOWN[p.file]])
		elif why != "":
			off.append("%s: %s" % [p.file, why])
	assert_int(seen).is_greater(30)
	assert_str("\n".join(off)).is_empty()
