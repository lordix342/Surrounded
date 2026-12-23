local M = {}

M.ORDER = {
	"blade_storm",
	"inferno_nova",
	"absolute_blizzard",
	"tempest_daggers",
}

M.BY_ID = {
	blade_storm = {
		id = "blade_storm",
		title = "BLADE STORM",
		short_hint = "Blades Lv3 + Haste Lv3",
		desc = "+8 Sword DMG, +35% Spin, +18% Reach",
		color = { 1.0, 0.88, 0.32 },
		damage_bonus = 8,
		spin_mult = 1.35,
		radius_mult = 1.18,
		check = function(gs)
			return gs.get_card_upgrade_count("extra_sword") >= 3 and gs.get_skill_level("haste") >= 3
		end,
	},
	inferno_nova = {
		id = "inferno_nova",
		title = "INFERNO NOVA",
		short_hint = "Fire Lv5 + Radiance Lv2",
		desc = "Solar ring blast every 4.5s (42 crit DMG)",
		color = { 1.0, 0.48, 0.16 },
		radius_bonus = 28,
		damage_bonus = 6,
		cooldown_mult = 0.80,
		pulse_cooldown = 4.5,
		pulse_radius = 145,
		pulse_damage = 42,
		check = function(gs)
			return gs.get_skill_level("fire_aura") >= 5 and gs.get_skill_level("aura_radiance") >= 2
		end,
	},
	absolute_blizzard = {
		id = "absolute_blizzard",
		title = "ABSOLUTE BLIZZARD",
		short_hint = "Frost Lv5 + Radiance Lv2",
		desc = "Flash freeze pulse every 4.5s (75% slow)",
		color = { 0.42, 0.90, 1.0 },
		radius_bonus = 32,
		damage_bonus = 4,
		cooldown_mult = 0.80,
		pulse_cooldown = 4.5,
		pulse_radius = 155,
		pulse_damage = 30,
		slow_factor = 0.25,
		slow_duration = 2.2,
		check = function(gs)
			return gs.get_skill_level("frost_aura") >= 5 and gs.get_skill_level("aura_radiance") >= 2
		end,
	},
	tempest_daggers = {
		id = "tempest_daggers",
		title = "TEMPEST DAGGERS",
		short_hint = "Daggers Lv3 + Chain Lv2",
		desc = "Shock arcs on hit, +10 DMG, +2 Pierce",
		color = { 0.72, 0.58, 1.0 },
		damage_bonus = 10,
		pierce_bonus = 2,
		cooldown_mult = 0.80,
		arc_damage = 14,
		arc_range = 125,
		check = function(gs)
			return gs.get_card_upgrade_count("dagger_volley") >= 3 and gs.get_skill_level("chain_lightning") >= 2
		end,
	},
}

return M
