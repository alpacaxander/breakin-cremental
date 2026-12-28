// 246: the Braid layout of the Damage branch for 232-6 (234's Notes). Slots, the root at [0, 0], x out along the arm, y down.
// Two strands, each a chain: plain (a number on every hit, or every boss hit) and conditional (a roll, or the brick's or round's state).
// They leave a knot at Boss Damage, one slot out, and swap sides at each key: the plain strand feeds Damage II, the conditional one Damage III; the other's tip stops a slot short.
// Offers are Stairs' (235, round 2) with Boss Rush one phase later (L3 P2 to P3); owned is Stairs' with that copy moved to Crit Damage.
(window.V232 ??= []).push(
 {branch: 'Damage', name: 'Braid',
  about: "Two strands, plain and conditional, weave across the axis and cross at each key: you climb the plain one to Damage II, the conditional one to Damage III.",
  // Boss Damage, the one L1 node, is a knot a slot out on the axis that both strands leave, so the braid starts beside the root.
  pos: {boss_damage: [1, 0], damage_percent: [2,-1], ball_speed: [3,-2], crit_damage: [4,-2], boss_rush: [5,-2], boss_damage_2: [6,-1],
   opener: [2, 1], crit: [3, 2], execute: [5, 2], deep_strike: [6, 1],
   damage_2: [7, 0], combo_damage: [8,-1], execute_2: [9,-1], damage_percent_2: [8, 1], crit_damage_2: [9, 1],
   damage_3: [10, 0], boss_damage_3: [11,-1], boss_rush_2: [12,-2], damage_percent_3: [13,-2], damage_4: [14,-2], boss_damage_4: [15,-1],
   opener_2: [11, 1], combo_damage_2: [12, 2], deep_strike_2: [14, 2], overkill: [15, 1]},
  parent: {boss_damage: "damage", damage_percent: "boss_damage", ball_speed: "damage_percent", crit_damage: "ball_speed", boss_rush: "crit_damage", boss_damage_2: "boss_rush",
   opener: "boss_damage", crit: "opener", execute: "crit", deep_strike: "execute",
   damage_2: "boss_damage_2", combo_damage: "damage_2", execute_2: "combo_damage", damage_percent_2: "damage_2", crit_damage_2: "damage_percent_2",
   damage_3: "execute_2", boss_damage_3: "damage_3", boss_rush_2: "boss_damage_3", damage_percent_3: "boss_rush_2", damage_4: "damage_percent_3", boss_damage_4: "damage_4",
   opener_2: "damage_3", combo_damage_2: "opener_2", deep_strike_2: "combo_damage_2", overkill: "deep_strike_2"},
  lines: {boss_damage: [[0, 0],[1, 0]], damage_percent: [[1, 0],[2, -1]], ball_speed: [[2, -1],[3, -2]], crit_damage: [[3, -2],[4, -2]], boss_rush: [[4, -2],[5, -2]], boss_damage_2: [[5, -2],[6, -1]],
   opener: [[1, 0],[2, 1]], crit: [[2, 1],[3, 2]], execute: [[3, 2],[5, 2]], deep_strike: [[5, 2],[6, 1]],
   damage_2: [[6, -1],[7, 0]], combo_damage: [[7, 0],[8, -1]], execute_2: [[8, -1],[9, -1]], damage_percent_2: [[7, 0],[8, 1]], crit_damage_2: [[8, 1],[9, 1]],
   damage_3: [[9, -1],[10, 0]], boss_damage_3: [[10, 0],[11, -1]], boss_rush_2: [[11, -1],[12, -2]], damage_percent_3: [[12, -2],[13, -2]], damage_4: [[13, -2],[14, -2]], boss_damage_4: [[14, -2],[15, -1]],
   opener_2: [[10, 0],[11, 1]], combo_damage_2: [[11, 1],[12, 2]], deep_strike_2: [[12, 2],[14, 2]], overkill: [[14, 2],[15, 1]]},
  // The way to the keys: the plain strand to Damage II, then the conditional one to Damage III.
  spine: ['boss_damage', 'damage_percent', 'ball_speed', 'crit_damage', 'boss_rush', 'boss_damage_2', 'damage_2', 'combo_damage', 'execute_2', 'damage_3'],
  offer: {opener: {level: 2, phase: 3}, boss_rush: {level: 3, phase: 3}, deep_strike: {level: 4, phase: 1}, combo_damage: {level: 5, phase: 2}, boss_rush_2: {level: 7, phase: 3},
   combo_damage_2: {level: 8, phase: 2}, deep_strike_2: {level: 9, phase: 2}, overkill: {level: 10, phase: 1}},
  owned: {
   boss_damage: [0, 0, 6, 8, 10, 10, 10, 12, 12, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 14, 14, 15, 15, 15, 15, 15, 16],
   damage_percent: [0, 0, 0, 0, 0, 7, 7, 10, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 12, 12, 12, 13, 13, 13, 13, 13, 14],
   ball_speed: [0, 0, 0, 0, 0, 0, 3, 5, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7],
   crit: [0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5],
   opener: [0, 0, 0, 0, 0, 0, 3, 5, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7],
   crit_damage: [0, 0, 0, 0, 0, 0, 0, 0, 5, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 8, 8, 8, 8, 8],
   execute: [0, 0, 0, 0, 0, 0, 0, 0, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6],
   boss_rush: [0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3],
   deep_strike: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6],
   combo_damage: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 3, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 6, 6, 6],
   boss_damage_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 6, 6, 6, 6, 6, 6, 7, 7, 7, 8, 8, 8, 8, 8, 8, 9, 9, 9, 9],
   damage_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 7, 10, 10, 10, 10, 12, 12, 13, 13, 14, 15, 15, 15, 15, 16, 16, 16, 17],
   damage_percent_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 6, 6, 7, 7, 7, 7, 8, 8, 8, 8, 9, 9, 9, 9],
   crit_damage_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 3, 4, 4, 4, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6],
   execute_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4],
   damage_3: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 7, 7, 8, 8, 9, 9, 9, 9, 9, 10, 10, 11],
   boss_damage_3: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 4, 4, 4, 4, 4, 4, 4, 5, 5, 5],
   boss_rush_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1],
   combo_damage_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 3, 3, 3],
   opener_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3],
   overkill: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
   damage_percent_3: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 4, 4],
   deep_strike_2: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
   damage_4: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 3, 4, 5],
   boss_damage_4: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2]}}
);
