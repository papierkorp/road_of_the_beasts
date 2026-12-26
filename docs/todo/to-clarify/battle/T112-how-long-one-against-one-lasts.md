# T112 · How Long One Against One Lasts

**Decided:** a Statue stands 1 hit at first; 2 to 4 rounds are right; acting first is no fault in itself, and the race for Speed is wanted ([decisions.md](../../../decisions.md), Battle).
**Measured:** [S072](../../../simulation_log.md): 39 to 53 of 100 battles end in round 2, with tamers 59: the loser had one turn. With one hit more for every Statue 4 of 100 end in round 2, the mean is 4.4 rounds instead of 2.8, 338 of 1600 last over 5. With the same monster on both sides the side that acts first wins 1095 to 434.
**Prerequisites:** —
**Sources:** [battle.md §2](../../../battle/battle.md#2-statue-and-copies), [battle.md §3](../../../battle/battle.md#3-round-and-turn), S072.

## For the user to decide

1. **Does every Statue stand 2 hits at first?** The new cause is the measurement; the user wants that nobody loses without having acted. The draft of the agent: yes, and Firm Stone gives the third. Against it: the decision for 1 hit, and longer battles. The AI may defend worse than a human, so the user may play first.
2. **Who acts first on a tie in Speed?** Now always side one, the player. Draft of the agent: leave it, but whoever acts second on a tie has 1 AP more in its first turn (not measured).

**Done when:** both are decided and built.
