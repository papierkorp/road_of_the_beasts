# T120 · Categories of the Nodes

**Decided:** nothing yet. Wish of the user: every skill and node gets a category and a subcategory, broad ones, at least 5 nodes each; then it is looked at which nodes fit nowhere; the category is written on the nodes in the game.
**Built/Measured:** only `BattleTerms.skill_tags`, a rough form for cards (when, what, where), shown in the battle and the overview. Counted by a script from texts and effects (about 950 nodes of monsters, masteries and passives among them; trainings and the tamer left out), good to a few nodes.
**Prerequisites:** none.
**Sources:** idea of the user.

## For the user to decide

1. **The eight categories.** Draft:

| Category | Subcategories | Nodes, about |
|---|---|---|
| Attack | announced · at once · more damage · larger shape | 265 |
| Tempo | more AP · cheaper · more uses · Speed | 165 |
| Protection | no damage · less damage · not moved · more HP | 100 |
| Movement | steps · runs · leaps | 100 |
| Moving others | push · pull · change of places · taking along | 95 |
| Statue and Copies | more Copies · Copies sooner · hits of the Statue | 85 |
| Hindering | hold · steal AP · slow · turn, delay or break off an attack | 70 |
| Terrain | Block · Flow | 40 |

   The script left 42 nodes over; read one by one they fit too (Shed: Movement; Passage: change of places). Most likely to be split: Statue and Copies.
2. **One main category for a node,** by what it adds: “a push costs 1 AP less” is Tempo; a second one at most for a node that does two things. Draft: yes. A subcategory with fewer than 5 nodes is joined to another, its nodes stay.

## To do

Once decided:

- Give every node its category in the data, tamer skills too; a test that none is without one; a table of all nodes for the user.
- Show gaps and crowds by Kin, Element and monster; use them to sort the monsters into Loner, Pair and Flock (T118).
- Write sign and word on the nodes in the game (card, setup, overview), with a filter; `skill_tags` goes into it.

**Done when:** every node has a category and shows it in the game.
