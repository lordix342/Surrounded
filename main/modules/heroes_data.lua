local M = {}

M.DEFAULT_HERO = "paladin"

M.ORDER = {
	"paladin",
	"rogue",
	"mage",
	"barbarian",
}

M.BOSS_INFO = {
	boss_hound = {
		name = "HELL HOUND",
		sprite = "boss_hound",
	},
	boss_necromancer = {
		name = "NECROMANCER",
		sprite = "boss_necromancer",
	},
	boss_death_knight = {
		name = "DEATH KNIGHT",
		sprite = "boss_death_knight",
	},
	boss_crypt = {
		name = "GRAVEWARD MALGRIM",
		sprite = "boss_crypt",
	},
	boss_inferno = {
		name = "PYROCLAST IGNIS",
		sprite = "boss_inferno",
	},
	boss_plague = {
		name = "MIREFIEND VORGOTH",
		sprite = "boss_plague",
	},
	boss_glacial = {
		name = "FROSTKING BOREALIS",
		sprite = "boss_glacial",
	},
	boss_final = {
		name = "OVERLORD MALAKOR",
		sprite = "boss_final",
	},
}

M.BY_ID = {
	paladin = {
		id = "paladin",
		name = "PALADIN",
		role = "Iron Bulwark",
		sprite = "hero_paladin",
		accent = { 0.95, 0.80, 0.30 },
		max_hp = 135,
		move_speed = 155,
		max_move_speed = 225,
		start_swords = 2,
		weapon_damage_bonus = 1,
		weapon_spin_mult = 1.0,
		weapon_radius_mult = 1.0,
		knockback_bonus = 6,
		crit_chance = 0.08,
		crit_mult = 1.75,
		skill_cd_mult = 1.0,
		starting_skill = nil,
		passive = "+35 HP  |  +6 Knockback",
		stats_text = "HP: 135\nSPD: 155\nDMG: +1\nCRIT: 8%\nBLADES: 2\nCD: 100%",
	},
	rogue = {
		id = "rogue",
		name = "ROGUE",
		role = "Shadow Blade",
		sprite = "hero_rogue",
		accent = { 0.30, 0.92, 0.88 },
		max_hp = 90,
		move_speed = 185,
		max_move_speed = 255,
		start_swords = 2,
		weapon_damage_bonus = 1,
		weapon_spin_mult = 1.25,
		weapon_radius_mult = 1.0,
		knockback_bonus = 0,
		crit_chance = 0.25,
		crit_mult = 1.9,
		skill_cd_mult = 0.95,
		starting_skill = nil,
		starting_dagger_level = 1,
		passive = "Daggers Lv1  |  25% Crit  |  +25% Spin",
		stats_text = "HP: 90\nSPD: 185\nDMG: +1\nCRIT: 25%\nBLADES: 2\nDAGGERS: LV1",
	},
	mage = {
		id = "mage",
		name = "MAGE",
		role = "Storm Caller",
		sprite = "hero_mage",
		accent = { 0.72, 0.45, 1.00 },
		max_hp = 95,
		move_speed = 160,
		max_move_speed = 230,
		start_swords = 2,
		weapon_damage_bonus = 0,
		weapon_spin_mult = 1.0,
		weapon_radius_mult = 1.0,
		knockback_bonus = 0,
		crit_chance = 0.12,
		crit_mult = 1.8,
		skill_cd_mult = 0.78,
		starting_skill = "lightning",
		passive = "Lightning Lv1  |  -22% CD",
		stats_text = "HP: 95\nSPD: 160\nDMG: +0\nCRIT: 12%\nBLADES: 2\nCD: 78%",
	},
	barbarian = {
		id = "barbarian",
		name = "BARBARIAN",
		role = "Warlord",
		sprite = "hero_barbarian",
		accent = { 0.95, 0.42, 0.25 },
		max_hp = 120,
		move_speed = 158,
		max_move_speed = 228,
		start_swords = 3,
		weapon_damage_bonus = 3,
		weapon_spin_mult = 0.95,
		weapon_radius_mult = 1.15,
		knockback_bonus = 4,
		crit_chance = 0.14,
		crit_mult = 1.85,
		skill_cd_mult = 1.0,
		starting_skill = nil,
		passive = "3 Blades  |  +3 DMG  |  +15% Reach",
		stats_text = "HP: 120\nSPD: 158\nDMG: +3\nCRIT: 14%\nBLADES: 3\nREACH: 115%",
	},
}

function M.get(hero_id)
	return M.BY_ID[hero_id] or M.BY_ID[M.DEFAULT_HERO]
end

return M
