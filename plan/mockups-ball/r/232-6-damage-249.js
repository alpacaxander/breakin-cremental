// 249: the Gradient layout of the Damage branch for 232-6 (234's Notes). Slots, the root at [0, 0], x out along the arm, y down.
// x is time (about half a slot a phase); |y| is how conditional an upgrade is: 0 the Damage tiers, 1 plain multipliers, 2 a chance or a
// fixed target, 3 and 4 the brick's or the round's state. North, the ball's hits on bricks; south, the boss, the ball and the combo.
// The keys sit on the axis; each node hangs off an earlier node of its key's fan one band nearer the axis or in its own band, so the
// lines run only outward and on. Offers and copies owned are Stairs' (235's Notes, round 2; 9b851c7), which already mix the kinds by level.
(window.V232 ??= []).push(
 {branch: 'Damage', name: 'Gradient',
  about: "Left to right is time; distance from the axis is how conditional an upgrade is, plain ones on the axis and the most conditional at the edges. Each key opens a fan that runs from plain to conditional.",
  pos: {boss_damage: [3, 2], damage_percent: [5,-1], ball_speed: [5, 1], opener: [5,-3], crit: [6,-2], execute: [6,-4], boss_rush: [6, 3],
   crit_damage: [7,-2], deep_strike: [7,-3], boss_damage_2: [7, 2], damage_2: [8, 0], damage_percent_2: [9,-1], crit_damage_2: [9,-2], combo_damage: [9, 4],
   execute_2: [10,-4], damage_3: [11, 0], boss_damage_3: [12, 2], opener_2: [12,-3], boss_rush_2: [13, 3], damage_percent_3: [13,-1], combo_damage_2: [14, 4],
   damage_4: [15, 0], deep_strike_2: [15,-3], overkill: [16,-4], boss_damage_4: [16, 2]},
  parent: {boss_damage: "damage", damage_percent: "damage", ball_speed: "damage", opener: "damage_percent", crit: "damage_percent", execute: "opener", boss_rush: "boss_damage",
   crit_damage: "crit", deep_strike: "opener", boss_damage_2: "boss_damage", damage_2: "damage", damage_percent_2: "damage_2", crit_damage_2: "damage_percent_2", combo_damage: "damage_2",
   execute_2: "crit_damage_2", damage_3: "damage_2", boss_damage_3: "damage_3", opener_2: "damage_3", boss_rush_2: "boss_damage_3", damage_percent_3: "damage_3", combo_damage_2: "boss_rush_2",
   damage_4: "damage_3", deep_strike_2: "damage_4", overkill: "deep_strike_2", boss_damage_4: "damage_4"},
  spine: ['damage_2', 'damage_3', 'damage_4'],
  lines: {boss_damage: [[0,0],[3,2]], damage_percent: [[0,0],[5,-1]], ball_speed: [[0,0],[5,1]], opener: [[5,-1],[5,-3]], crit: [[5,-1],[6,-2]], execute: [[5,-3],[6,-4]], boss_rush: [[3,2],[6,3]], crit_damage: [[6,-2],[7,-2]], deep_strike: [[5,-3],[7,-3]], boss_damage_2: [[3,2],[7,2]], damage_2: [[0,0],[8,0]], damage_percent_2: [[8,0],[9,-1]], crit_damage_2: [[9,-1],[9,-2]], combo_damage: [[8,0],[9,4]], execute_2: [[9,-2],[10,-4]], damage_3: [[8,0],[11,0]], boss_damage_3: [[11,0],[12,2]], opener_2: [[11,0],[12,-3]], boss_rush_2: [[12,2],[13,3]], damage_percent_3: [[11,0],[13,-1]], combo_damage_2: [[13,3],[14,4]], damage_4: [[11,0],[15,0]], deep_strike_2: [[15,0],[15,-3]], overkill: [[15,-3],[16,-4]], boss_damage_4: [[15,0],[16,2]]},
  offer: {opener: {level: 2, phase: 3}, deep_strike: {level: 4, phase: 1}, combo_damage: {level: 5, phase: 2}, boss_rush_2: {level: 7, phase: 3}, combo_damage_2: {level: 8, phase: 2}, deep_strike_2: {level: 9, phase: 2}, overkill: {level: 10, phase: 1}},
  owned: {
   boss_damage: [0, 0, 6, 8, 10, 10, 10, 12, 12, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 13, 14, 14, 15, 15, 15, 15, 15, 16],
   damage_percent: [0, 0, 0, 0, 0, 7, 7, 10, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 12, 12, 12, 13, 13, 13, 13, 13, 14],
   ball_speed: [0, 0, 0, 0, 0, 0, 3, 5, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7],
   crit: [0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5],
   opener: [0, 0, 0, 0, 0, 0, 3, 5, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7],
   crit_damage: [0, 0, 0, 0, 0, 0, 0, 0, 4, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 8, 8, 8, 8, 8],
   execute: [0, 0, 0, 0, 0, 0, 0, 0, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6],
   boss_rush: [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3],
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
