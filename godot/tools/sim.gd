extends SceneTree
## Measuring tool: the AI plays both sides of battles with monsters and tamers drawn at random at one rank, and
## writes one JSON line per battle (who had what, who won, rounds, uses and damage by cause). See tools/README.md.
# -- <rank> <battles> <seed> <outfile> [<team> [<catch> [<size> [<skills first>]]]]
# <team>: monsters per side, 1 to 3 (3 without it), or `3:1` for three against one. <skills first>: so many of
# the first rises of every monster learn a skill. <catch>: `new` or `old`: side 1 are wild monsters without a tamer
# and side 0 tries to catch with the Seal; `old` plays the Seal as one square for 2 rounds, `none` is a battle of two
# tamers. <size>: the side of the board, 5 or 7 (without it the one the game takes for that team).

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var rank := int(a[0]); var count := int(a[1]); var seed := int(a[2])
	var f := FileAccess.open(a[3], FileAccess.WRITE)
	var sizes: Array = [3, 3]
	if a.size() > 4:
		sizes = [int(a[4].get_slice(":", 0)), int(a[4].get_slice(":", 1)) if ":" in a[4] else int(a[4])]
	var team: int = maxi(sizes[0], sizes[1])
	var skills_first := int(a[7]) if a.size() > 7 else 0
	var catching: String = a[5] if a.size() > 5 and a[5] != "none" else ""
	NxBattle.SIZE = int(a[6]) if a.size() > 6 else NxBattle.board_size(team)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var ids := NxContent.species_ids()
	var stage := NxBuild.tamer_stage(rank)
	for n in count:
		var rec := {rank = rank, sides = []}
		var teams := [[], []]
		for side in 2:
			var info := {species = [], blueprint = [], nature = [], nodes = [], skills = [], tempo = 0, hp = 0, ap = 0}
			for i in sizes[side]:
				var sp := NxContent.species(ids[rng.randi_range(0, ids.size() - 1)])
				var m := NxBuild.random_monster(sp, rank, rng, skills_first)
				var u := NxBuild.monster(m, stage)
				teams[side].append(u)
				info.species.append(String(sp.id)); info.blueprint.append(String(m.blueprint)); info.nature.append(String(m.nature))
				for id in m.nodes:
					info.nodes.append((String(sp.id) + ":" + id) if id == "own_mastery" else String(id))
				info["talent"] = info.get("talent", []) + [m.talent]
				for c in u.skills:
					info.skills.append(String(c.id))
				info.tempo += u.tempo; info.hp += u.max_hp; info.ap += u.max_ap
			rec.sides.append(info)
		var ta: Array[NxUnit] = []; ta.assign(teams[0])
		var tb: Array[NxUnit] = []; tb.assign(teams[1])
		var b := NxBattle.create(ta, tb, rng.randi(), true, NxContent.species(tb[0].species).element if catching != "" else &"")
		b.wild = catching != ""
		for side in 2:
			if b.wild and side == 1:
				rec.sides[side]["tamer_skills"] = []; rec.sides[side]["tamer_nodes"] = []
				b.tamers[side].stage = stage
				continue
			b.tamers[side] = NxBuild.random_tamer(rank, rng, b.wild)
			if catching == "old":
				b.tamers[side].skills[0].shape = &"single"
				b.tamers[side].skills[0].reach = 2
			rec.sides[side]["tamer_skills"] = b.tamers[side].skills.map(func(c): return String(c.id))
			rec.sides[side]["tamer_nodes"] = b.tamers[side].nodes.map(func(x): return String(x))
		b.start()
		var uses := [{}, {}]; var dmg := {}; var tused := [{}, {}]; var steps := [0, 0]; var fell_by := {}
		var seen := 0
		var last_cause := ""
		while not b.over and b.round_no <= 40:
			var serial := b.serial
			for act in NxAi.plan(b):
				NxAi.act(b, act)
				if b.over or b.serial != serial:
					break
			if not b.over and b.serial == serial:
				b.end_turn()
			while seen < b.events.size():
				var e: Dictionary = b.events[seen]; seen += 1
				var side: int = b.units[e.unit].side if e.unit >= 0 else -1
				match e.type:
					"use", "announce":
						if side >= 0 and " uses " in e.text or " announces " in e.text:
							var name: String = e.text.get_slice(" uses ", 1) if " uses " in e.text else e.text.get_slice(" announces ", 1)
							name = name.get_slice(":", 0)
							if side >= 0:
								uses[side][name] = uses[side].get(name, 0) + 1
					"tamer":
						if " uses " in e.text:
							var s := int(e.text.get_slice("side ", 1).get_slice(" ", 0)) - 1
							var name: String = e.text.get_slice(" uses ", 1)
							tused[s][name] = tused[s].get(name, 0) + 1
					"move":
						steps[side] += 1
					"damage":
						var cause: String = e.text.get_slice("(", 1).get_slice(")", 0).get_slice(",", 0)
						if " of " in cause:
							cause = cause.get_slice(" of ", 0)
						if cause.begins_with("collision"):
							cause = "collision"
						dmg[cause] = dmg.get(cause, 0) + int(e.amount)
						last_cause = cause
					"fall":
						if "Tree of Life" in e.text:
							fell_by["TREE"] = fell_by.get("TREE", 0) + 1
						else:
							fell_by[last_cause] = fell_by.get(last_cause, 0) + 1
		rec["caught"] = b.caught.size()
		rec["team"] = sizes
		rec["size"] = NxBattle.SIZE
		rec["rounds"] = b.round_no
		rec["ended"] = b.over
		rec["winner"] = b.winner if b.over else 2
		rec["uses"] = uses; rec["dmg"] = dmg; rec["tamer_used"] = tused; rec["steps"] = steps; rec["fell_by"] = fell_by
		rec["pace_left"] = [0, 0]
		for u in b.units:
			if not u.sprite:
				rec.pace_left[u.side] += u.pace
		f.store_line(JSON.stringify(rec))
		f.flush()
	quit()
