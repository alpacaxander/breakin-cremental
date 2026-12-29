---
id: 096
title: Measure the ball build's stages
status: done
kind: explore
parent: 078
blocked_by: [095]
---

## Original ask
> 72: ... Use this default but keep the mockup around somewhere for later iteration after I get to play with it.

## Intent
Run the bot's campaign and phase table on the ball build and report where each level's stages end against the goals and against 072's model, so the user can judge the numbers before playing it by hand. Don't change any numbers.

## Done when
- A page in the ball build gallery shows the stages table, the phase table and what a round pays, beside 072's predictions, with the questions for the user.

## Decided
- See 078.

## Your call
- How many campaigns to run.

## Pointers
- `docs/design.md` ("Progression", "How it is measured"), `tests/balance.gd`.
- `plan/070-ball-build-mockups.md`: the gallery's standing rules.

## Feedback
- "Mark 96 as backlog. It is good work but needs a second pass later after more changes."

> Mark 127, 126, 096 as cancelled or done

(Done: the report was delivered; it measured the old ball build, since superseded by 288's balance work.)

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m096-1 (`plan/mockups-ball/r/096-1-measured.html`). Measured on 247994d; no numbers changed.
- Runs (my call): one probed campaign (`bot campaign skill=average`, base 0) for the stages table and the pays on arrival; 20 campaigns (`bases=5` at base 0, 500, 1000, 1500 in four worktrees, then `bot merge`) for the progression table; `bot phases level=all skill=all seeds=20`; `bot batch level=all ranks=max skill=all seeds=20`. For the boss HP left at a round's end, a throwaway worktree's bot also wrote `round.boss.hp / boss_hp` into each round's result; not committed. 072's model is its page's own campaign run in node.
- Findings: stages end 3/7 on level 1 (goals 2/6, model 2/5), 8/13 on level 2 (4/10, model 7/10), never on level 3 (6/16, model 9/14). Over 20 campaigns the median clears level 1 on round 5.5 (model 3) and level 2 on 18.5 (model 10), after 13.5 rounds on it (goal 5 to 10); level 3 is cleared 0 of 20. Maxed, levels 1 and 2 clear 100% for every skill; level 3 clears 0%, 0%, 5% (clumsy, average, good), the boss reaching the line with 45%, 33%, 32% of its 80,000 HP left. Level 2's rounds 11 to 17 all end with its boss at the line, 7% to 52% alive. Level 3's rounds pay about 1M against a 4.5M web, so all 114 copies are owned by round 24 with 449k left. Reaching level 2 pays 16,042 a round against level 1's 1,086 (model 569 against 328); level 3, 236,255 against 20,062 (model 10,340 against 6,486). The first round pays 72, enough for Paddle Speed, Combo and two Damage.
- Questions:
  1. Level 3's boss is the wall. Rebalance level 3 now from these numbers, or play it first?
  2. Level 2 takes 13.5 rounds (goal 5 to 10), mostly lost at the boss. Shorten it before you play?
  3. Level 3 pays outrun the prices (every copy by round 24). Raise late prices, cut level 3's pay, or leave it until the boss can die?
  4. Reaching level 2 pays 15 times a level 1 round, and its first round buys 16 copies. Is that jump wanted?
