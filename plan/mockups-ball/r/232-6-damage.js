// 235: the Stairs layout of the Damage branch for 232-6 (234's Notes); 239 took out Lanes, Rungs and Line. Slots, the root at [0, 0], x out along the arm, y down.
// Stairs moves seven offers and gives its own copies owned. Every parent is owned by its child's offer. Its variations are 232-6-damage-240.js to -242.js.
(window.V232 ??= []).push(
 {branch: 'Damage', name: 'Stairs',
  about: "The main path steps 1 down and 2 right a node, the keys on it; off each step a diagonal runs up and right with what comes before the next step, plain and conditional upgrades taking turns by level.",
  // Round 2 (235's Feedback). Offers moved to mix the kinds by level; owned is 230's rule redone for the branch (its total at each phase start held to round 5's).
  pos: {boss_damage: [2, 1], ball_speed: [3, 0], boss_rush: [4,-1], boss_damage_2: [5,-2], damage_percent: [4, 2], opener: [5, 1], crit: [6, 3], crit_damage: [7, 2], execute: [8, 4], deep_strike: [9, 3], damage_2: [10, 5], damage_percent_2: [11, 4], crit_damage_2: [12, 3], combo_damage: [12, 6], execute_2: [13, 5], damage_3: [14, 7], boss_damage_3: [15, 6], opener_2: [16, 5], boss_rush_2: [17, 4], damage_percent_3: [18, 3], combo_damage_2: [19, 2], damage_4: [16, 8], deep_strike_2: [17, 7], overkill: [18, 6], boss_damage_4: [18, 9]},
  parent: {boss_damage: "damage", ball_speed: "boss_damage", boss_rush: "ball_speed", boss_damage_2: "boss_rush", damage_percent: "boss_damage", opener: "damage_percent", crit: "damage_percent", crit_damage: "crit", execute: "crit", deep_strike: "execute", damage_2: "execute", damage_percent_2: "damage_2", crit_damage_2: "damage_percent_2", combo_damage: "damage_2", execute_2: "combo_damage", damage_3: "combo_damage", boss_damage_3: "damage_3", opener_2: "boss_damage_3", boss_rush_2: "opener_2", damage_percent_3: "boss_rush_2", combo_damage_2: "damage_percent_3", damage_4: "damage_3", deep_strike_2: "damage_4", overkill: "deep_strike_2", boss_damage_4: "damage_4"},
  spine: ['boss_damage', 'damage_percent', 'crit', 'execute', 'damage_2', 'combo_damage', 'damage_3', 'damage_4', 'boss_damage_4'],
  lines: {boss_damage: [[0, 0],[2, 1]], ball_speed: [[2, 1],[3, 0]], boss_rush: [[3, 0],[4,-1]], boss_damage_2: [[4,-1],[5,-2]], damage_percent: [[2, 1],[4, 2]], opener: [[4, 2],[5, 1]], crit: [[4, 2],[6, 3]], crit_damage: [[6, 3],[7, 2]], execute: [[6, 3],[8, 4]], deep_strike: [[8, 4],[9, 3]], damage_2: [[8, 4],[10, 5]], damage_percent_2: [[10, 5],[11, 4]], crit_damage_2: [[11, 4],[12, 3]], combo_damage: [[10, 5],[12, 6]], execute_2: [[12, 6],[13, 5]], damage_3: [[12, 6],[14, 7]], boss_damage_3: [[14, 7],[15, 6]], opener_2: [[15, 6],[16, 5]], boss_rush_2: [[16, 5],[17, 4]], damage_percent_3: [[17, 4],[18, 3]], combo_damage_2: [[18, 3],[19, 2]], damage_4: [[14, 7],[16, 8]], deep_strike_2: [[16, 8],[17, 7]], overkill: [[17, 7],[18, 6]], boss_damage_4: [[16, 8],[18, 9]]},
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
