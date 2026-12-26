local M = {}

M.ORDER = { "crypt", "desert", "swamp", "frost", "void" }

M.BY_ID = {
	crypt = {
		id = "crypt",
		index = 1,
		name = "DARK CRYPT",
		subtitle = "Stage 1 / 5  -  Haunted Catacombs",
		duration = 120, -- 2:00
		arena_go = "/arena",
		tilemap_url = "/arena#game_arena",
		clear_color = { 0.078, 0.063, 0.11, 1.0 },
		accent = { 0.68, 0.48, 0.96 },
		gold_mult = 1.0,
		chest_chance_bonus = 0.0,
		clear_reward = 100,
		first_clear_bonus = 150,
		spawn_points = {
			{ -33, 0 }, { 33, 0 }, { 0, 22 }, { 0, -24 }, { -28, -23 }, { 28, -23 },
		},
		mid_bosses = {
			{ id = "crypt_mb1", offset = 35, boss = "boss_hound",       hp = 115, spd = 62, dmg = 12 },
			{ id = "crypt_mb2", offset = 75, boss = "boss_necromancer", hp = 230, spd = 55, dmg = 16 },
		},
		boss = {
			type = "boss_death_knight",
			name = "DEATH KNIGHT",
			hp = 480,
			spd = 56,
			dmg = 22,
			is_final = false,
			has_volley = false,
			label_id = 0,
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
		subtitle = "Stage 2 / 5  -  Sun-Baked Colosseum",
		duration = 120, -- 2:00
		arena_go = "/arena_desert",
		tilemap_url = "/arena_desert#game_arena",
		clear_color = { 0.16, 0.07, 0.04, 1.0 },
		accent = { 1.0, 0.62, 0.22 },
		gold_mult = 1.25,
		chest_chance_bonus = -0.025,
		clear_reward = 140,
		first_clear_bonus = 180,
		spawn_points = {
			{ -33, 0 }, { 33, 0 }, { 0, 25 }, { 0, -25 }, { 28, -20 },
		},
		mid_bosses = {
			{ id = "desert_mb1", offset = 35, boss = "boss_hound",       hp = 420, spd = 72, dmg = 22 },
			{ id = "desert_mb2", offset = 75, boss = "boss_necromancer", hp = 560, spd = 62, dmg = 26 },
		},
		boss = {
			type = "boss_death_knight",
			name = "INFERNO WARLORD",
			hp = 980,
			spd = 62,
			dmg = 30,
			is_final = false,
			has_volley = true,
			label_id = 2,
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
			hero_damage = 16,
			enemy_damage = 30,
		},
		enemies = {
			normal = 0.16, slime = 0.08, bat = 0.20, skeleton = 0.10,
			eye = 0.16, zombie = 0.06, golem = 0.08, archer = 0.16,
		},
	},
	swamp = {
		id = "swamp",
		index = 3,
		name = "TOXIC SWAMP",
		subtitle = "Stage 3 / 5  -  Venom Mire",
		duration = 120, -- 2:00
		arena_go = "/arena_swamp",
		tilemap_url = "/arena_swamp#game_arena",
		clear_color = { 0.047, 0.10, 0.067, 1.0 },
		accent = { 0.48, 0.96, 0.36 },
		gold_mult = 1.45,
		chest_chance_bonus = -0.040,
		clear_reward = 180,
		first_clear_bonus = 240,
		spawn_points = {
			{ -28, 0 }, { 28, 0 }, { 0, 23 }, { 0, -23 }, { 25, 11 },
		},
		mid_bosses = {
			{ id = "swamp_mb1", offset = 35, boss = "boss_necromancer", hp = 680, spd = 62, dmg = 28 },
			{ id = "swamp_mb2", offset = 75, boss = "boss_hound",       hp = 640, spd = 76, dmg = 30 },
		},
		boss = {
			type = "boss_death_knight",
			name = "PLAGUE LORD",
			hp = 1450,
			spd = 62,
			dmg = 35,
			is_final = false,
			has_volley = true,
			label_id = 4,
		},
		particle = {
			r = 0.55, g = 1.7, b = 0.42, alpha = 0.58,
			vx = 8, vy = 22, scale = 1.0, interval = 0.22,
		},
		hazard = {
			kind = "poison_pool",
			interval = 5.2,
			warning_time = 1.25,
			radius = 48,
			hero_damage = 12,
			enemy_damage = 28,
		},
		enemies = {
			normal = 0.10, slime = 0.22, bat = 0.14, skeleton = 0.10,
			eye = 0.10, zombie = 0.16, golem = 0.10, archer = 0.08,
		},
	},
	frost = {
		id = "frost",
		index = 4,
		name = "FROZEN CITADEL",
		subtitle = "Stage 4 / 5  -  Glacial Cathedral",
		duration = 120, -- 2:00
		arena_go = "/arena_frost",
		tilemap_url = "/arena_frost#game_arena",
		clear_color = { 0.04, 0.09, 0.15, 1.0 },
		accent = { 0.36, 0.88, 1.0 },
		gold_mult = 1.65,
		chest_chance_bonus = -0.053,
		clear_reward = 220,
		first_clear_bonus = 280,
		spawn_points = {
			{ 0, 24 }, { 0, -28 }, { -35, 0 }, { 35, 0 }, { 0, -19 },
		},
		mid_bosses = {
			{ id = "frost_mb1", offset = 35, boss = "boss_death_knight", hp = 950, spd = 62, dmg = 34 },
			{ id = "frost_mb2", offset = 75, boss = "boss_hound",        hp = 780, spd = 76, dmg = 34, dual = "boss_necromancer" },
		},
		boss = {
			type = "boss_death_knight",
			name = "GLACIAL TYRANT",
			hp = 1950,
			spd = 64,
			dmg = 40,
			is_final = false,
			has_volley = true,
			label_id = 3,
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
			hero_damage = 12,
			enemy_damage = 26,
		},
		enemies = {
			normal = 0.08, slime = 0.08, bat = 0.12, skeleton = 0.18,
			eye = 0.10, zombie = 0.12, golem = 0.20, archer = 0.12,
		},
	},
	void = {
		id = "void",
		index = 5,
		name = "ASTRAL VOID",
		subtitle = "Stage 5 / 5  -  Cosmic Throne",
		duration = 120, -- 2:00
		arena_go = "/arena_void",
		tilemap_url = "/arena_void#game_arena",
		clear_color = { 0.03, 0.02, 0.07, 1.0 },
		accent = { 0.94, 0.36, 1.0 },
		gold_mult = 2.0,
		chest_chance_bonus = -0.063,
		clear_reward = 300,
		first_clear_bonus = 400,
		spawn_points = {
			{ 0, 26 }, { 0, -26 }, { -32, 0 }, { 32, 0 }, { 30, 3 },
		},
		boss_spawn_tile = { 0, 26 },
		mid_bosses = {
			{ id = "void_mb1", offset = 35, boss = "boss_death_knight", hp = 1250, spd = 66, dmg = 38 },
			{ id = "void_mb2", offset = 75, boss = "boss_necromancer",  hp = 980,  spd = 66, dmg = 38, dual = "boss_hound" },
		},
		boss = {
			type = "boss_final",
			name = "OVERLORD MALAKOR",
			hp = 3200,
			spd = 66,
			dmg = 45,
			is_final = true,
			has_volley = true,
			label_id = 0,
		},
		particle = {
			r = 1.65, g = 0.58, b = 2.2, alpha = 0.72,
			vx = -14, vy = 26, scale = 1.05, interval = 0.16,
		},
		hazard = {
			kind = "gravity_rift",
			interval = 5.4,
			warning_time = 1.35,
			radius = 48,
			hero_damage = 16,
			enemy_damage = 38,
		},
		enemies = {
			normal = 0.06, slime = 0.06, bat = 0.18, skeleton = 0.14,
			eye = 0.18, zombie = 0.08, golem = 0.14, archer = 0.16,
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
