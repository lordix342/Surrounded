local M = {}

M.CATALOG = {
	{
		id = "extra_sword",
		title = "Extra Blade",
		desc = "+1 orbital sword around your hero",
		icon = "card_sword",
		repeatable = false,
		max_level = 4, -- 2 base + 4 upgrades = 6 max swords
	},
	{
		id = "move_speed",
		title = "Wind Boots",
		desc = "+12 hero movement speed",
		icon = "card_boots",
		repeatable = false,
		max_level = 3, -- +12 speed * 3 = +36 max speed
		speed_add = 12,
	},
	{
		id = "max_hp",
		title = "Ruby Heart",
		desc = "+25 Max HP & full health restore",
		icon = "card_heart",
		repeatable = false,
		max_level = 4, -- +25 max HP * 4 = +100 max HP
		max_hp_add = 25,
	},
	{
		id = "spin_speed",
		title = "Blade Fury",
		desc = "+20% sword rotation speed",
		icon = "card_speed",
		repeatable = false,
		max_level = 3, -- +20% spin * 3 = +60% max spin
		spin_pct_add = 20,
	},
	{
		id = "shield_barrier",
		title = "Iron Shield",
		desc = "+2 sword damage & +3 knockback",
		icon = "card_shield",
		repeatable = false,
		max_level = 4, -- +2 dmg * 4 = +8 max dmg, +3 kb * 4 = +12 kb
		damage_add = 2,
		knockback_add = 3,
	},
	{
		id = "heal_potion",
		title = "Health Potion",
		desc = "Instantly restores +40 HP",
		icon = "card_potion",
		repeatable = true,
		heal_amount = 40,
	},
	{
		id = "xp_surge",
		title = "Ancient Crystal",
		desc = "Instantly awards +50 bonus XP",
		icon = "xp_gem",
		repeatable = true,
		xp_amount = 50,
	},
	{
		id = "sunfire_blast",
		title = "Sunfire Blast",
		desc = "Deals 35 holy damage to all monsters",
		icon = "card_shield",
		repeatable = true,
		damage = 35,
	},
}

M.BY_ID = {}
M.MAX_LEVELS = {}

for _, entry in ipairs(M.CATALOG) do
	M.BY_ID[entry.id] = entry
	if entry.max_level then
		M.MAX_LEVELS[entry.id] = entry.max_level
	end
end

return M
