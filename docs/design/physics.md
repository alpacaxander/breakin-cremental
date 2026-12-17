# Ball and paddle

How the ball and paddle behave during Play. Every value is provisional. Where no number is given, the implementation picks a starting value and keeps it easy to tune.

See also: [overview.md](overview.md), [levels.md](levels.md), [bricks.md](bricks.md).

## Ball

- **Its speed is Ball Speed plus its boosts.** The ball never speeds up or slows down on its own. A bounce off the paddle, a brick, a wall or the Shield changes its direction only. *(Planned, 140.)* Two boosts raise one ball's speed for the rest of the round, each by a flat amount (units a second, not a share of its speed) and with no cap: Boss Rush and the booster brick.
- **Ball Speed.** The base speed is 500 units/s, and each Ball Speed copy adds 10% of it, to 1,500 units/s (×3) with all twenty *(planned, 142; today eight, to 900)*. It holds for the whole round, every ball alike, except in the Return Lane and with the boosts.
- **Boss Rush.** Each of a ball's own hits on the boss (not a proc's) makes that ball 10 units/s faster per Boss Rush copy, with no cap *(planned, 140; today 2% of its Ball Speed a copy, to ×1.5, `boost_cap`)*. The ball keeps it for the rest of the round, through the paddle; a ball lost takes it with it. The Return Lane still caps it on its way in. Nothing marks it but the trail, which lengthens with the speed ([art.md](../art.md#level-screen)).
- **The booster brick** *(planned, 140)*. A ball passes through a booster ([bricks.md](bricks.md#booster-bricks)) without bouncing and keeps going its way, faster by its flat boost, kept as Boss Rush's is.
- **The Return Lane.** With a Return Lane copy, a band by the paddle caps a ball moving toward the paddle at 1, 0.75 or 0.5 times the base speed, for 1, 2 or 3 copies, so a fast ball stays returnable. The band runs from the open side to 80 units right of the arena's left edge (the paddle's face is at 30, the loss line on a 16-row level at 94). The speed changes at the band's edge, a step and not eased, and only inbound: a ball moving away from the paddle, in the band or not, goes at its full speed, so it leaves the paddle fast. With no copy there is no band. It is drawn as edge marks ([art.md](../art.md#level-screen)).
- **Start position.** A round opens with the paddle vertically centred and the ball resting on its face. The mouse or the keys move the paddle and the ball rides along; the field, the clock and the combo wait. The aim sways from 45° above level to 45° below and back, once every 3 s (`launch_sway`), slowing at each end like a pendulum, and starting each round at a random point of the swing; a click or Space launches the ball along the aim of that moment, never flatter than the minimum angle.
- **Paddle bounce.** The angle the ball leaves at depends only on where it hits along the paddle, as in classic Breakout: the centre sends it straight back toward the board, and the ends send it up or down at 45°. No steeper: on level 3, where the wall is close, a ball sent off at 60° comes back further along the lane than the paddle can follow. The angle it came in at doesn't matter. The minimum angle applies here too, so the exact centre sends the ball back at the minimum angle below level, not dead level.
- **Minimum angles.** After any bounce the direction is nudged so it is never within a small angle of vertical (the ball would bounce between the top and bottom walls and never come back) or of horizontal (it would go back and forth along one line). The launch follows them too (the opening volley follows the first ball). One exception: a ball wedged between two surfaces, where they close to a gap narrower than it or in a slot barely wider than it (the paddle's end can stop just over a ball's width from a wall), leaves along the line between them, flat along a slot, until its next bounce, rather than bounce on the spot hundreds of times.
- **Collision.** Movement is swept, so a fast ball can't pass through a brick or the paddle. A hit on a brick resolves against exactly one of its edges. There are no corner bounces: a hit on a corner picks one edge. The boss is one brick over its cells.
- **Damage.** Each hit deals the ball's damage, and may crit and set off procs ([bricks.md](bricks.md#damage)). Every hit bounces, but a pass through a booster.
- **Several balls.** Whatever adds balls (Multiball, a splitter), each one follows the same rules. The round ends when the last ball is lost, no ball waits on the paddle, no chain is still to land ([bricks.md](bricks.md#chains)) and the opening volley has no ball still to come ([overview.md](overview.md#level-phases)).
- **Multiball.** The round's first launch is followed by one more ball per copy of Multiball owned (`multiball`), 0.15 s apart (`multiball_gap`). Each starts at the point the first ball launched from and goes the same way, so the volley runs down one line.
- **Split.** A ball that hits a splitter ([bricks.md](bricks.md#splitters)) bounces as usual, and a copy of it goes on the way the ball came in, at its speed and its boosts, kept to the minimum angles: out of the far side of the splitter's cell, as if it had passed through, whether or not the splitter still stands. If the far side is a brick or past a wall, the copy leaves the near side instead, mirrored to the bounced ball along the face and 2 ball sizes from it along the face the way it goes, so the two go apart; if that is a brick or past a wall too, it starts 2 ball sizes the other way along the face, going the bounced ball's way. It never starts on the ball (unless there is no room for any of these), so a bounce that sends the two the same way leaves them on tracks apart and they never look like one ball. A splitter a proc breaks lets the copy out of its cell's centre along the hit. No split while 8 balls are in play. The copy starts with no static charge and no Frag charges: it has not touched the paddle.
- **Carried balls.** A ball is never left inside a brick by the field moving. A Shove carries a ball that the field's way back overlaps back with it by the same distance, stopping short of the back wall; balls elsewhere stay put. A step of the advance waits for a ball in its way, and once it has waited 2 s it carries it a column toward the paddle ([levels.md](levels.md#the-advance)).

## Paddle

- The paddle sits on the left edge, moves only up and down, and its centre stays inside the arena: half of it can go past the top or bottom wall, so the ends of the board are as easy to aim at as the middle. The part past a wall is hidden.
- **Slow at first.** Paddle Speed upgrades raise its speed, and Paddle Size its length, to half the arena's height at most *(planned, 142)*.
- **Its length is its HP.** Paddle Size sets the full length. Each level brick that crosses the loss line takes 12 units off (`Round.CROSS_TAKE`, an eighth of the base length), however many cross at once, down to 0; see [levels.md](levels.md#the-advance). So a fresh paddle survives 8 crossing bricks, and each Paddle Size copy about 1.6 more. At 0 the paddle is gone: nothing catches a ball, and a ball that reaches the open side is lost unless the Shield sends it back, which is how the bricks end a round early. 3 s of play after the last crossing (`paddle_regen_delay`) it grows back 2% of the full length a second (`paddle_regen`), from 0 too, up to the full length; Regen adds 2% a second a copy and Recovery takes 0.5 s off the pause a copy *(planned, 142; today 1 s)*. A ball the paddle shrinks under goes on as it was. The length lasts only the round.
- **Keys** (W/S or the up/down arrows) move it at paddle speed.
- **Mouse:** the paddle chases the cursor's vertical position at paddle speed. It doesn't jump to the cursor, so Paddle Speed matters with either control.
- **Only its face bounces.** A ball moving left onto the paddle's face bounces; a ball moving right, such as one the Shield sent back, passes through the paddle from behind.
- **It charges the ball.** A ball the paddle's face touches, or one waiting on it to launch, has its static charge put back to 0 and is loaded with Frag's charges ([bricks.md](bricks.md#procs)). A Shield bounce does neither.
- A ball that reaches the paddle always bounces.

## The Shield

A failsafe behind the paddle: layers that each send back one ball the paddle missed, then come back by themselves.

- **Where.** The board's full height, in the 18 units between the arena's left edge and the paddle's back: three strips 3 units wide on a 4.5 unit pitch, the outermost (the face) on the right, its face 3 units behind the paddle. It fits there on every level, so the paddle and the loss line stay where they are.
- **Layers.** Each Shield copy is one layer (3 at most), the front strips first, so the face of a full Shield is always 3 units behind the paddle. A round starts with every layer up.
- **Bounce.** A ball moving left that reaches the Shield's face bounces off it as off a wall, kept to the minimum angles, and the face layer breaks; the layer behind it is the face now. A ball moving right passes through it. With no layer up the side is open, as without the Shield.
- **Recharge.** A broken layer grows back on its own, in front of those still up, one layer at a time, over 10 s each of play (`shield_recharge`, a first value).
- **Only balls.** It guards against lost balls only: a brick crossing the loss line still shrinks the paddle, and the boss crossing it still loses the round.
- It stays put: the advance and a Shove pass it by.

## Arena edges

- The top wall, bottom wall and back wall bounce the ball.
- The back wall stays at the grid's edge until the boss's back face is nearer, then rides on it, Shoves included; the top and bottom walls end at it. A step that would move it over a ball waits for the ball, as for a brick ([levels.md](levels.md#the-advance)).
- The paddle side is open. A ball that gets past the paddle and the Shield and leaves the arena is lost.
