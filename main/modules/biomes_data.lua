local M = {}

M.ORDER = { "crypt", "desert", "frost" }

M.BY_ID = {
	crypt = {
		id = "crypt",
		index = 1,
		name = "DARK CRYPT",
		subtitle = "Stage 1 / 3  -  Haunted Catacombs",
		duration = 180, -- 3:00
		arena_go = "/arena",
		tilemap_url = "/arena#game_arena",
		clear_color = { 0.078, 0.063, 0.11, 1.0 },
		gold_mult = 1.0,
		chest_chance_bonus = 0.0,
		clear_reward = 100,
		first_clear_bonus = 150,
		spawn_points = {
			{ -33, 0 }, { 33, 0 }, { 0, 22 }, { 0, -24 }, { -28, -23 }, { 28, -23 },
		},
		mid_bosses = {
			{ id = "crypt_mb1", offset = 45,  boss = "boss_hound",       hp = 115, spd = 62, dmg = 12 },
			{ id = "crypt_mb2", offset = 110, boss = "boss_necromancer", hp = 240, spd = 55, dmg = 16 },
		},
		boss = {
			type = "boss_death_knight",
			name = "DEATH KNIGHT",
			hp = 520,
			spd = 56,
			dmg = 22,
			is_final = false,
			has_volley = false,
		},
		particle = {
			r = 0.72, g = 0.68, b = 0.92, alpha = 0.42,
			vx = 10, vy = -14, scale = 0.9, interval = 0.28,
		},
		hazard = nil,
		enemies = {
			normal = 0.28, slime = 0.14, bat = 0.14, skeleton = 0.12,
			eye = 0.09, zombie = 0.09, golem = 0.07, archer = 0.07,
		},
	},
	desert = {
		id = "desert",
		index = 2,
		name = "SCORCHED RUINS",
		subtitle = "Stage 2 / 3  -  Sun-Baked Canyon",
		duration = 180, -- 3:00
		arena_go = "/arena_desert",
		tilemap_url = "/arena_desert#game_arena",
		clear_color = { 0.16, 0.07, 0.04, 1.0 },
		gold_mult = 1.35,
		chest_chance_bonus = 0.015,
		clear_reward = 150,
		first_clear_bonus = 200,
		mid_bosses = {
			{ id = "desert_mb1", offset = 45,  boss = "boss_hound",       hp = 360, spd = 68, dmg = 19 },
			{ id = "desert_mb2", offset = 110, boss = "boss_necromancer", hp = 480, spd = 58, dmg = 22 },
		},
		boss = {
			type = "boss_death_knight",
			name = "INFERNO WARLORD",
			hp = 880,
			spd = 58,
			dmg = 26,
			is_final = false,
			has_volley = true,
			volley_color = { 2.5, 0.65, 0.2 },
		},
		particle = {
			r = 1.9, g = 0.85, b = 0.22, alpha = 0.65,
			vx = 14, vy = 32, scale = 1.1, interval = 0.20,
		},
		hazard = {
			kind = "lava_geyser",
			interval = 5.5,
			warning_time = 1.25,
			radius = 44,
			hero_damage = 18,
			enemy_damage = 30,
		},
		spawn_points = {
			{ -33, 0 }, { 33, 0 }, { 0, 25 }, { 0, -25 }, { 28, -20 },
		},
		enemies = {
			normal = 0.14, slime = 0.08, bat = 0.20, skeleton = 0.10,
			eye = 0.18, zombie = 0.06, golem = 0.08, archer = 0.16,
		},
	},
	frost = {
		id = "frost",
		index = 3,
		name = "FROZEN CITADEL",
		subtitle = "Stage 3 / 3  -  Glacial Throne",
		duration = 180, -- 3:00
		arena_go = "/arena_frost",
		tilemap_url = "/arena_frost#game_arena",
		clear_color = { 0.04, 0.09, 0.15, 1.0 },
		gold_mult = 1.65,
		chest_chance_bonus = 0.03,
		clear_reward = 250,
		first_clear_bonus = 300,
		mid_bosses = {
			{ id = "frost_mb1", offset = 45,  boss = "boss_death_knight", hp = 680, spd = 56, dmg = 24 },
			{ id = "frost_mb2", offset = 110, boss = "boss_hound",        hp = 540, spd = 66, dmg = 25, dual = "boss_necromancer" },
		},
		boss = {
			type = "boss_final",
			name = "OVERLORD MALAKOR",
			hp = 2100,
			spd = 58,
			dmg = 34,
			is_final = true,
			has_volley = true,
		},
		particle = {
			r = 0.92, g = 1.25, b = 1.6, alpha = 0.72,
			vx = -22, vy = -34, scale = 1.0, interval = 0.16,
		},
		hazard = {
			kind = "frost_storm",
			interval = 5.0,
			warning_time = 1.25,
			radius = 52,
			hero_damage = 10,
			enemy_damage = 22,
		},
		spawn_points = {
			{ 0, 24 }, { 0, -28 }, { -35, 0 }, { 35, 0 }, { 0, -19 },
		},
		boss_spawn_tile = { 0, 24 },
		enemies = {
			normal = 0.10, slime = 0.08, bat = 0.12, skeleton = 0.16,
			eye = 0.10, zombie = 0.12, golem = 0.20, archer = 0.12,
		},
	},
}

function M.get(id_or_index)
	if type(id_or_index) == "number" then
		return M.BY_ID[M.ORDER[id_or_index]] or M.BY_ID.crypt
	end
	return M.BY_ID[id_or_index] or M.BY_ID.crypt
end

function M.get_next(id_or_index)
	local cur = M.get(id_or_index)
	local next_id = M.ORDER[(cur.index or 1) + 1]
	return next_id and M.BY_ID[next_id] or nil
end

return M
