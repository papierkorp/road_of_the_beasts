extends RefCounted
## The shapes the rules are tested with, whatever shape the skills begin with in the game: tests of rules do not
## change when numbers and shapes are tuned.

const SMALL := {
	&"blaze": &"arc", &"needles": &"arc", &"wave": &"line2", &"wail": &"ring", &"upheaval": &"ring",
	&"windblade": &"far", &"thunderstrike": &"far", &"lash": &"front", &"voidgaze": &"front",
	&"clawgrip": &"far", &"skateshock": &"front", &"wingbeat": &"wings", &"antcolumn": &"front", &"coneburst": &"line2", &"riverrun": &"line2",
	&"reedmaze": &"ring", &"thunderhead": &"front",
}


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
