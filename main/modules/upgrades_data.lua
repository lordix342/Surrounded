local M = {}

M.DAGGER_STATS = {
	[1] = { count = 1, cooldown = 1.35, damage = 14, pierce = 1, speed = 300, spread_deg = 0,  range = 380 },
	[2] = { count = 2, cooldown = 1.20, damage = 17, pierce = 1, speed = 320, spread_deg = 9,  range = 390 },
	[3] = { count = 2, cooldown = 1.05, damage = 21, pierce = 2, speed = 340, spread_deg = 10, range = 400 },
	[4] = { count = 3, cooldown = 0.92, damage = 25, pierce = 2, speed = 360, spread_deg = 12, range = 420 },
	[5] = { count = 4, cooldown = 0.80, damage = 30, pierce = 3, speed = 390, spread_deg = 11, range = 440 },
}

function M.get_dagger_stats(level)
	local lvl = math.floor(level or 0)
	if lvl < 1 then
		return nil
	end
	if lvl > #M.DAGGER_STATS then
		lvl = #M.DAGGER_STATS
	end
	return M.DAGGER_STATS[lvl]
end

M.CATALOG = {
	{
		id = "extra_sword",
		title = "Extra Blade",
		desc = "+1 orbital sword around your hero",
		icon = "card_sword",
		repeatable = false,
		max_level = 4, -- +4 swords on top of starting count
	},
	{
		id = "dagger_volley",
		title = "Throwing Daggers",
		desc = "Auto-throws piercing daggers at nearest foe",
		icon = "card_dagger",
		repeatable = false,
		max_level = 5,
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
		icon = "card_sunfire",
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

function M.format_card_desc(card_id, current_count)
	local card = M.BY_ID[card_id]
	if not card then
		return ""
	end
	if card_id == "dagger_volley" then
		local next_lvl = math.min(#M.DAGGER_STATS, (current_count or 0) + 1)
		local s = M.DAGGER_STATS[next_lvl]
		local word = (s.count == 1) and "dagger" or "daggers"
		return string.format("Lv %d: %d %s / %.2gs, %d dmg, %d pierce", next_lvl, s.count, word, s.cooldown, s.damage, s.pierce)
	end
	return card.desc
end

return M
