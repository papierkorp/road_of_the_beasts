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
