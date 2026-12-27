// 240: a Stairs variation of the Damage branch for 232-6 (234's Notes): Stairs' shape, offers and copies owned (read from its object), with the plain upgrades on the spine.
// Slots, the root at [0, 0], x out along the arm, y down. Every parent is owned by its child's offer, and each key gates everything offered after it.
(() => {
 const stairs = (window.V232 ??= []).find(v => v.branch === 'Damage' && v.name === 'Stairs');
 const pos = {damage_percent: [2, 1], ball_speed: [4, 2], damage_2: [6, 3], damage_percent_2: [8, 4], damage_3: [10, 5], damage_percent_3: [12, 6], damage_4: [14, 7],
  boss_damage: [2,-1], boss_rush: [3,-2], boss_damage_2: [4,-3],
  opener: [3, 0], execute: [4,-1], deep_strike: [5,-2],
  crit: [5, 1], crit_damage: [6, 0],
  combo_damage: [7, 2], execute_2: [8, 1],
  crit_damage_2: [9, 3],
  boss_damage_3: [11, 4], opener_2: [12, 3], boss_rush_2: [13, 2],
  combo_damage_2: [13, 5], overkill: [14, 4],
  deep_strike_2: [15, 6], boss_damage_4: [16, 5]};
 const parent = {damage_percent: 'damage', ball_speed: 'damage_percent', damage_2: 'ball_speed', damage_percent_2: 'damage_2', damage_3: 'damage_percent_2', damage_percent_3: 'damage_3', damage_4: 'damage_percent_3',
  boss_damage: 'damage', boss_rush: 'boss_damage', boss_damage_2: 'boss_rush',
  opener: 'damage_percent', execute: 'opener', deep_strike: 'execute',
  crit: 'ball_speed', crit_damage: 'crit',
  combo_damage: 'damage_2', execute_2: 'combo_damage',
  crit_damage_2: 'damage_percent_2',
  boss_damage_3: 'damage_3', opener_2: 'boss_damage_3', boss_rush_2: 'opener_2',
  combo_damage_2: 'damage_percent_3', overkill: 'combo_damage_2',
  deep_strike_2: 'damage_4', boss_damage_4: 'deep_strike_2'};
 const at = id => pos[id] || [0, 0]; // every line straight from parent to child
 window.V232.push({branch: 'Damage', name: 'Ladder',
  about: "Stairs with only the plain numbers on the main path: Damage and Damage % taking turns, the keys among them, and Ball Speed. Every condition, crit and boss upgrade sits on the diagonals, in offer order.",
  pos, parent, spine: ['damage_percent', 'ball_speed', 'damage_2', 'damage_percent_2', 'damage_3', 'damage_percent_3', 'damage_4'],
  lines: Object.fromEntries(Object.keys(parent).map(id => [id, [at(parent[id]), at(id)]])),
  offer: stairs?.offer, owned: stairs?.owned});
})();
