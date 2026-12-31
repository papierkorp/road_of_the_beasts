# T123 · The Battle as It Plays

**Decided:** what is final in the battle, Statues as ghosts, natural growth the same for all, exposed in one sentence, HP gained is no healing, a slip never costs its own side ([decisions.md](../../../decisions.md)).
**Built/Measured:** all of it; bot runs S086 to S089 are of the growth before the drawn tree and of battles partly without ghosts. The user has played parts of it.
**Prerequisites:** none.
**Sources:** T127, T113, [battle](../../../battle/battle.md), [growth](../../../battle/monsters.md#6-growth).

## For the user to decide

1. **Announced attacks of 1 damage.** Wail and Mite Bite announce 1 instead of 2, against the even start. Draft: keep it for Wail, which does more besides; look at Mite Bite.
2. **Thrash** (Sweep, pulls 1) moves nobody from the square ahead, for its user stands there; only the two corners move, straight back. Draft: a line of 2, after a look at Claw Grip of Aquatic.

## Waiting for the user's battles, early and late

- Could I answer an announced attack? Why did I win or lose? What was unclear? (three notes a battle)
- **Two ways to win:** do hunting Statues and hunting Copies both win; how often can a hunter reach an exposed Statue before the Copy is replaced?
- **AI:** are Easy and Normal beatable, and at which ranks not?
- **Length:** 2 to 4 rounds; can the side behind recover?
- **Movement:** does 1 at the start reach a Copy, is 3 at most enough?
- **Acting first:** does the faster or the second side simply win; is a slow species hopeless?
- **Ghosts:** can Statue and Copy on one square be read; is the Copy on its own Statue a trap (its fall there costs 1 Power more)?
- **Exposure:** swallowed Copies, friendly fire, no Bodyguard or tamer Bond on exposed Strikes, Split requiring spare Power: are these legible?
- Strong against 2 HP: Rockfall, Backlash and light marks (1 damage), Wrath (+2), Waiting Jaws (+3), Full Run (+2), Swallow.
- **A second Copy,** a later step. It is a second turn, not only a square: two for every monster are 12 turns a round in place of 6. Draft: only for monsters whose body asks for it, at Core, paid with 2 HP of each Copy (S079).

## To confirm (chosen without the user)

- **Ghosts:** a Copy comes on its Statue first, beside it only if that is taken; a Flow vanishes where a Statue comes to stand; a Statue pushed against another stops, and a Copy standing there stays; Splinter, Fairy Ring and Answering Drum act round the Statue, not on a Copy on it; drawn half transparent, with its Power at the left edge under a Copy.
- **Numbers:** 3 Blocks and 3 Flows, the Speed of all species, Power at most 4.
- **Skills:** Crag Trunk and Bedrock give 1 HP, Bolt deals 2; which upgrades carry Speed; Eruption and Tomb Cleave cost 3 AP; foreign attacks at once stay weaker.
- **Strikes:** their names; Fang Rush reaches 3 squares; Talon Pass gives a free step in any direction; Tear Down runs 1 square also when empty; Strikes count as Kin skills.

## To do

- A probe script that went from the inner world into a practice battle and back aborted on quitting headless (“corrupted size”). Watch for a crash when closing the game after a practice battle.
- A long measurement only on the user's order. A rare hang when drawing thousands of monsters in probe scripts (cause unknown): every long run needs a `timeout`.
- Not tried since the AI moved to a thread: Quick Hand, restart by the pause menu, the phone, a window.

**Done when:** the user has played early and late battles and confirmed or replaced the numbers and the two ways to win.
