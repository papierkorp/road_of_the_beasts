extends SceneTree
## Measuring tool for the statue battle (a test, godot/README.md): the AI sets the Statues and plays both
## sides; one line per run with the sums. See tools/README.md.
# -- <copy hp> <team> <size> <moves> <battles> <seed> [<rank> [<copies> <at start> <rounds> <hits>]]
# <rank>: 0 to 15, or `a:b` for side one at rank a against side two at rank b.
# <copy hp>: `hit` (a Copy falls to one hit), `small` or `cards` (NxBattle.copy_hp). <team>: monsters per side, or `3:1`. <size>: the side of the board, 5 or
# 7. <moves>: 1 when Statues can be pushed and pulled (1 square), else 0.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var hp := StringName("" if a[0] == "hit" else a[0])
	var sizes: Array = [int(a[1].get_slice(":", 0)), int(a[1].get_slice(":", 1)) if ":" in a[1] else int(a[1])]
	NxBattle.SIZE = int(a[2])
	var moves := a[3] == "1"
	var count := int(a[4])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(a[5])
	var ranks: Array = [2, 2]                 # `<rank>` may be `a:b`: side one at rank a, side two at rank b
	if a.size() > 6:
		ranks = [int(a[6].get_slice(":", 0)), int(a[6].get_slice(":", 1)) if ":" in a[6] else int(a[6])]
	var stats: Array = [2, 1, 2, 1]
	if a.size() > 10:
		stats = [int(a[7]), int(a[8]), int(a[9]), int(a[10])]
	var ids := NxContent.species_ids()
	var sum := {rounds = 0, under3 = 0, over5 = 0, win0 = 0, win1 = 0, draw = 0, open = 0, first = 0, firsts = 0, announced = 0, hits = 0, copies = 0, pushed = 0, lastwin = 0, set = 0, fastwin = 0}
	for n in count:
		var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
		for side in 2:
			for i in sizes[side]:
				var u := NxBuild.monster(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), ranks[side], rng, NxBuild.SKILLS_FIRST), NxBuild.tamer_stage(ranks[side]))
				u.copies = stats[0]; u.copies_start = stats[1]; u.copy_rounds = stats[2]; u.statue_hits = stats[3]; u.statue_moves = moves
				teams[side].append(u)
		var b := NxBattle.create_statues(teams[0], teams[1], rng.randi(), hp)
		var last := -1                          # the side that set last
		var fast := -1                          # the side of the fastest monster: the last of the order as the battle made it
		if not b.placing.is_empty():
			fast = b.placing[-1].side
		while not b.placing.is_empty():
			last = b.placing[0].side
			b.place(NxAi.place(b))
		b.events.clear()
		b.start()
		var first := 0
		var guard := 0
		while not b.over and guard < 1500:
			guard += 1
			var me := b.serial
			for act in NxAi.plan(b):
				NxAi.act(b, act)
				if b.over or b.serial != me:
					break
			if not b.over and b.serial == me:
				b.end_turn()
			for e in b.events:
				match e.type:
					"announce": sum.announced += 1
					"damage": sum.hits += 1
					"fall":
						if b.units[e.unit].statue and first == 0:
							first = b.round_no
						elif b.units[e.unit].copy_of >= 0:
							sum.copies += 1
					"push":
						if b.units[e.unit].statue:
							sum.pushed += 1
			b.events.clear()
		sum.rounds += b.round_no
		sum.under3 += 1 if b.round_no < 3 else 0
		sum.over5 += 1 if b.round_no > 5 else 0
		if not b.over:
			sum.open += 1
		elif b.winner == 2:
			sum.draw += 1
		else:
			sum["win%d" % b.winner] += 1
			if b.winner == last:
				sum.lastwin += 1
			if b.winner == fast:
				sum.fastwin += 1
		if last >= 0:
			sum.set += 1
		if first > 0:
			sum.first += first
			sum.firsts += 1
	var c := float(count)
	print("ROW | %s | %s | %s | %d | %s | %d | %.1f | %d | %d | %d / %d / %d | %d | %.1f | %.1f | %.1f | %.1f | %.1f | %s | %s |" % [a[0], a[6] if a.size() > 6 else "2", a[1].replace(":", " against ") if ":" in a[1] else "%s against %s" % [a[1], a[1]], NxBattle.SIZE, "yes" if moves else "no", count, sum.rounds / c, sum.under3, sum.over5, sum.win0, sum.win1, sum.draw, sum.open, float(sum.first) / maxi(1, sum.firsts), sum.announced / c, sum.hits / c, sum.copies / c, sum.pushed / c, ("%d of %d" % [sum.lastwin, sum.set]) if sum.set > 0 else "—", ("%d of %d" % [sum.fastwin, sum.set]) if sum.set > 0 else "—"])
	quit()
