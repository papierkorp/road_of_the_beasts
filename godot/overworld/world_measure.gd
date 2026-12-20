class_name WorldMeasure
extends RefCounted
## The measures every place of the overworld shares (the map, a room, the monster room), by the ground rules on trial.

## The ground rules on trial ([concept_art/overworld.md](../../docs/concept_art/overworld.md#ground-rules)): one
## oblique view at 45°, in which the figures are rendered straight from the front and stretched upright.
const VIEW_PITCH := 45.0
const VIEW_YAW := 0.0
## The size of a person's model, as a figure of so many squares: the tamer stands about 1 square high.
const PERSON_SIZE := 0.86
## A monster of the medium size as a figure of so many squares; the four sizes are shares of it.
const MONSTER_SIZE := 0.9
const SIZES := {"small": 0.6, "medium": 1.0, "large": 1.6, "huge": 2.5}
## The size of each species with a model, a draft; a species not named is medium.
const SPECIES_SIZE := {&"abysskraken": "huge", &"bloomwing": "small", &"driftwisp": "small", &"leechtide": "small",
		&"reedtoad": "small", &"gravecrawler": "large", &"kilnguard": "large", &"magmascale": "large",
		&"mistray": "large", &"mossback": "large"}
## Squares of a place the window shows from top to bottom.
const ROWS_SEEN := 7.0
## Squares wide the shadow under a figure: a person, a monster.
const SHADOW_PERSON := 0.55
const SHADOW_MONSTER := 0.8
