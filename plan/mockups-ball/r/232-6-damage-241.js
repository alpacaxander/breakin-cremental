// 241: a Stairs variation for 232-6's Damage branch (234's Notes): Stairs' shape and offers, with the conditions on the spine. Slots, the root at [0, 0], x out along the arm, y down.
// Offers and copies owned are Stairs' (232-6-damage.js), read from its object so the two can't drift. Every parent is owned by its child's offer.
(window.V232 ??= []).push((() => {
 const stairs = window.V232.find(v => v.branch === 'Damage' && v.name === 'Stairs') || {};
 const S = ['opener', 'execute', 'deep_strike', 'damage_2', 'combo_damage', 'execute_2', 'damage_3', 'opener_2', 'combo_damage_2', 'deep_strike_2', 'overkill'];
 // Off each step (the root first), a diagonal up and right holding the plain and lightly conditional upgrades offered before the next step.
 const D = {damage: ['boss_damage', 'damage_percent', 'ball_speed', 'boss_rush'], opener: ['crit', 'crit_damage'], execute: ['boss_damage_2'],
  damage_2: ['damage_percent_2', 'crit_damage_2'], damage_3: ['boss_damage_3', 'boss_rush_2'], opener_2: ['damage_percent_3'],
  combo_damage_2: ['damage_4'], deep_strike_2: ['boss_damage_4']};
 const pos = {damage: [0, 0]}, parent = {}, lines = {};
 const put = (id, a, p) => { pos[id] = p; parent[id] = a; lines[id] = [pos[a], p]; };
 S.forEach((id, i) => put(id, i ? S[i - 1] : 'damage', [2 * i + 2, i + 1]));
 for (const s in D) D[s].forEach((id, i) => { const [x, y] = pos[s]; put(id, i ? D[s][i - 1] : s, s === 'damage' ? [i + 2, -i - 1] : [x + i + 1, y - i - 1]); });
 delete pos.damage;
 return {branch: 'Damage', name: 'Conditions',
  about: "Stairs with the conditions on the spine: Opener, Execute, Deep Strike, Combo Damage, their IIs and Overkill step down with the keys; the plain and boss upgrades run up the diagonals.",
  pos, parent, spine: S, lines, offer: stairs.offer, owned: stairs.owned};
})());
