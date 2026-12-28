// 247: the Evolutions layout of the Damage branch for 232-6 (234's Notes). Slots, the root at [0, 0], x out along the arm, y down.
// A row a stat: its plain tiers along the row, each joined to the next by a straight line; what makes that stat interesting
// (its conditional) one slot out and one along, on a short diagonal. The flat Damage tiers (the keys) run on the axis.
// Offers and copies owned are Stairs' (235, round 2: seven offers moved to mix the kinds by level). Every parent is owned by its child's offer.
(window.V232 ??= []).push(
 {branch: 'Damage', name: 'Evolutions',
  about: "Every conditional upgrade hangs off the plain one it grows from, on a short diagonal: Damage to Opener, Damage % to Execute, Crit to Overkill, Boss Damage to Boss Rush. A row a stat, its tiers along it.",
  pos: {
   // axis: the flat Damage tiers; row -1 Opener off them
   damage_2: [8, 0], damage_3: [12, 0], damage_4: [15, 0], opener: [2, -1], opener_2: [13, -1],
   // north: Damage % (row -2) with Execute (-3); Crit (row -4) with Overkill (-5)
   damage_percent: [3, -2], damage_percent_2: [8, -2], damage_percent_3: [11, -2], execute: [4, -3], execute_2: [9, -3],
   crit: [5, -4], crit_damage: [7, -4], crit_damage_2: [10, -4], overkill: [6, -5],
   // south: Boss Damage (row 1) with Boss Rush and Deep Strike (2); Ball Speed (row 3) with Combo Damage (4)
   boss_damage: [2, 1], boss_damage_2: [7, 1], boss_damage_3: [11, 1], boss_damage_4: [14, 1],
   boss_rush: [3, 2], deep_strike: [4, 2], boss_rush_2: [8, 2], deep_strike_2: [12, 2],
   ball_speed: [5, 3], combo_damage: [6, 4], combo_damage_2: [7, 4]},
  parent: {
   damage_2: 'damage', damage_3: 'damage_2', damage_4: 'damage_3', opener: 'damage', opener_2: 'damage_3',
   damage_percent: 'damage', damage_percent_2: 'damage_percent', damage_percent_3: 'damage_percent_2', execute: 'damage_percent', execute_2: 'damage_percent_2',
   crit: 'damage_percent', crit_damage: 'crit', crit_damage_2: 'crit_damage', overkill: 'crit',
   boss_damage: 'damage', boss_damage_2: 'boss_damage', boss_damage_3: 'boss_damage_2', boss_damage_4: 'boss_damage_3',
   boss_rush: 'boss_damage', deep_strike: 'boss_damage', boss_rush_2: 'boss_damage_2', deep_strike_2: 'boss_damage_3',
   ball_speed: 'boss_damage', combo_damage: 'ball_speed', combo_damage_2: 'ball_speed'},
  spine: ['damage_2', 'damage_3', 'damage_4'],
  lines: {
   damage_2: [[0, 0], [8, 0]], damage_3: [[8, 0], [12, 0]], damage_4: [[12, 0], [15, 0]],
   opener: [[0, 0], [1, 0], [2, -1]], opener_2: [[12, 0], [13, -1]],
   damage_percent: [[0, 0], [3, 0], [3, -2]], damage_percent_2: [[3, -2], [8, -2]], damage_percent_3: [[8, -2], [11, -2]],
   execute: [[3, -2], [4, -3]], execute_2: [[8, -2], [9, -3]],
   crit: [[3, -2], [5, -2], [5, -4]], crit_damage: [[5, -4], [7, -4]], crit_damage_2: [[7, -4], [10, -4]], overkill: [[5, -4], [6, -5]],
   boss_damage: [[0, 0], [1, 0], [1, 1], [2, 1]], boss_damage_2: [[2, 1], [7, 1]], boss_damage_3: [[7, 1], [11, 1]], boss_damage_4: [[11, 1], [14, 1]],
   boss_rush: [[2, 1], [3, 2]], deep_strike: [[2, 1], [3, 1], [4, 2]], boss_rush_2: [[7, 1], [8, 2]], deep_strike_2: [[11, 1], [12, 2]],
   ball_speed: [[2, 1], [5, 1], [5, 3]], combo_damage: [[5, 3], [6, 4]], combo_damage_2: [[5, 3], [6, 3], [7, 4]]},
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
