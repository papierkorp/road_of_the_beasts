extends RefCounted
## The shapes the rules are tested with, whatever shape the skills begin with in the game: tests of rules do not
## change when numbers and shapes are tuned.

const SMALL := {
	&"blaze": &"arc", &"needles": &"arc", &"wave": &"line2", &"wail": &"ring", &"upheaval": &"ring",
	&"windblade": &"far", &"thunderstrike": &"far", &"lash": &"front", &"voidgaze": &"front",
	&"clawgrip": &"far", &"skateshock": &"front", &"wingbeat": &"wings", &"antcolumn": &"front", &"coneburst": &"line2", &"riverrun": &"line2",
	&"reedmaze": &"ring", &"thunderhead": &"front",
}


## Skills that stay in the data though no tree offers them: what they do is still tested here.
const STRIKES: Array[StringName] = [&"dragbite", &"teardown", &"thornwhip", &"fangrush", &"ghosttouch", &"stonefist", &"stings", &"rift", &"talonpass"]
const SURGES: Array[StringName] = [&"upheaval", &"blaze", &"needles", &"wail", &"thunderstrike", &"wave", &"windblade", &"lash"]
const OF_KINS: Array[StringName] = [&"clawgrip", &"eddy", &"drag", &"maul", &"pounce", &"drive", &"takeroot", &"rootbond", &"runner", &"ram", &"slither", &"shed",
		&"shift", &"mirrorwalk", &"passage", &"shove", &"tremor", &"throw", &"usher", &"regroup", &"split", &"hover", &"swoop", &"vault"]


static func small(m: NxUnit) -> void:
	for card in m.skills:
		card.shape = SMALL.get(card.id, card.shape)


## Damage as an announced attack deals it: a blow at once is held to 1.
static func blow(x: NxBattle, u: NxUnit, amount: int) -> void:
	x._announced = true
	x._damage(u, amount, "test", &"skill")
	x._announced = false


## Leaves every Statue room for Copies up to `most`, the next one `copy_rounds` rounds off: what is called in the fight
## can be seen without a fall first.
static func room(x: NxBattle, most: int) -> void:
	for st in x.units:
		if st.statue and st.copies < most:
			st.copies = most
			st.next_copy = x.round_no + st.copy_rounds


## The entries `ids` of what a species has of its own: upgrades of its own thing and masteries.
static func own(species: StringName, ids: Array) -> Array:
	var sp := NxContent.species(species)
	return NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id in ids).map(NxDrawnTree._entry.bind("own", sp.signature))
