local M = {}

local SAVE_APP_NAME = "Surrounded"
local SAVE_FILE_NAME = "save_v1"

M.UPGRADE_ORDER = { "hp", "damage", "speed", "magnet", "luck" }

M.UPGRADES = {
	hp = {
		id = "hp",
		title = "Vitality Relic",
		desc = "+15 Max HP per level",
		max_level = 5,
		costs = { 40, 80, 140, 220, 320 },
		per_level = 15,
	},
	damage = {
		id = "damage",
		title = "Sharpened Steel",
		desc = "+1 Blade & Dagger damage per level",
		max_level = 5,
		costs = { 50, 100, 175, 275, 400 },
		per_level = 1,
	},
	speed = {
		id = "speed",
		title = "Fleet Boots",
		desc = "+6 Move Speed per level",
		max_level = 5,
		costs = { 45, 90, 160, 250, 360 },
		per_level = 6,
	},
	magnet = {
		id = "magnet",
		title = "Lodestone",
		desc = "+20px Magnet radius per level",
		max_level = 5,
		costs = { 35, 70, 120, 190, 280 },
		per_level = 20,
	},
	luck = {
		id = "luck",
		title = "Golden Charm",
		desc = "+2% Chest chance & +15% Gold per level",
		max_level = 5,
		costs = { 60, 120, 200, 300, 450 },
		per_level = 1,
	},
}

local loaded = false
local cloud_adapter = nil
local data = {
	gold = 0,
	best_time = 0,
	best_kills = 0,
	total_runs = 0,
	total_kills = 0,
	victories = 0,
	muted = false,
	cleared_biomes = {},
	upgrades = {
		hp = 0,
		damage = 0,
		speed = 0,
		magnet = 0,
		luck = 0,
	},
}

local function reset_defaults()
	data.gold = 0
	data.best_time = 0
	data.best_kills = 0
	data.total_runs = 0
	data.total_kills = 0
	data.victories = 0
	data.muted = false
	data.cleared_biomes = {}
	data.upgrades = {
		hp = 0,
		damage = 0,
		speed = 0,
		magnet = 0,
		luck = 0,
	}
end

local function sanitize_number(val, fallback)
	if type(val) == "number" and val == val and val >= 0 then
		return val
	end
	return fallback or 0
end

local function apply_loaded_table(saved)
	reset_defaults()
	if type(saved) ~= "table" or next(saved) == nil then
		return
	end
	data.gold = math.floor(sanitize_number(saved.gold, 0))
	data.best_time = sanitize_number(saved.best_time, 0)
	data.best_kills = math.floor(sanitize_number(saved.best_kills, 0))
	data.total_runs = math.floor(sanitize_number(saved.total_runs, 0))
	data.total_kills = math.floor(sanitize_number(saved.total_kills, 0))
	data.victories = math.floor(sanitize_number(saved.victories, 0))
	data.muted = saved.muted == true
	if type(saved.cleared_biomes) == "table" then
		data.cleared_biomes = {}
		for k, v in pairs(saved.cleared_biomes) do
			if v == true then
				data.cleared_biomes[k] = true
			end
		end
	end

	if type(saved.upgrades) == "table" then
		for _, id in ipairs(M.UPGRADE_ORDER) do
			local def = M.UPGRADES[id]
			local lvl = math.floor(sanitize_number(saved.upgrades[id], 0))
			data.upgrades[id] = math.min(def.max_level, lvl)
		end
	end
end

local function load_local()
	local ok_path, save_path = pcall(sys.get_save_file, SAVE_APP_NAME, SAVE_FILE_NAME)
	if not ok_path or not save_path then
		return nil
	end
	local ok_load, saved = pcall(sys.load, save_path)
	if ok_load and type(saved) == "table" then
		return saved
	end
	return nil
end

local function save_local()
	local ok_path, save_path = pcall(sys.get_save_file, SAVE_APP_NAME, SAVE_FILE_NAME)
	if ok_path and save_path then
		pcall(sys.save, save_path, data)
	end
end

local function ensure_loaded()
	if loaded then
		return
	end
	loaded = true

	if cloud_adapter and cloud_adapter.load then
		local ok, raw = cloud_adapter.load()
		if ok then
			if type(raw) == "string" and raw ~= "" then
				local ok_dec, decoded = pcall(json.decode, raw)
				if ok_dec and type(decoded) == "table" then
					apply_loaded_table(decoded)
					return
				end
			end
			-- Empty or invalid cloud slot means fresh save (do not mix with local sys.save on CrazyGames)
			reset_defaults()
			return
		end
	end

	apply_loaded_table(load_local())
end

function M.set_cloud_adapter(adapter)
	cloud_adapter = adapter
	loaded = false
	ensure_loaded()
end

function M.save()
	ensure_loaded()
	if cloud_adapter and cloud_adapter.save then
		local ok_enc, encoded = pcall(json.encode, data)
		if ok_enc and type(encoded) == "string" then
			local ok_save = cloud_adapter.save(encoded)
			if ok_save then
				return
			end
		end
	end
	save_local()
end

function M.get_data()
	ensure_loaded()
	return data
end

function M.get_gold()
	ensure_loaded()
	return data.gold or 0
end

function M.get_upgrade_level(id)
	ensure_loaded()
	return (data.upgrades and data.upgrades[id]) or 0
end

function M.get_upgrade_cost(id)
	ensure_loaded()
	local def = M.UPGRADES[id]
	if not def then
		return nil
	end
	local lvl = M.get_upgrade_level(id)
	if lvl >= def.max_level then
		return nil
	end
	return def.costs[lvl + 1]
end

function M.can_buy_upgrade(id)
	local cost = M.get_upgrade_cost(id)
	if not cost then
		return false, "MAX"
	end
	if M.get_gold() < cost then
		return false, "NEED_GOLD"
	end
	return true, cost
end

function M.buy_upgrade(id)
	local ok, cost_or_reason = M.can_buy_upgrade(id)
	if not ok then
		return false, cost_or_reason
	end
	data.gold = data.gold - cost_or_reason
	data.upgrades[id] = M.get_upgrade_level(id) + 1
	M.save()
	return true, data.upgrades[id]
end

function M.get_bonuses()
	ensure_loaded()
	local hp_lvl = M.get_upgrade_level("hp")
	local dmg_lvl = M.get_upgrade_level("damage")
	local spd_lvl = M.get_upgrade_level("speed")
	local mag_lvl = M.get_upgrade_level("magnet")
	local luck_lvl = M.get_upgrade_level("luck")

	return {
		max_hp = hp_lvl * 15,
		damage = dmg_lvl * 1,
		speed = spd_lvl * 6,
		magnet = mag_lvl * 20,
		chest_chance_bonus = luck_lvl * 0.02,
		gold_mult = 1.0 + luck_lvl * 0.15,
	}
end

function M.is_biome_cleared(biome_id)
	ensure_loaded()
	return data.cleared_biomes and data.cleared_biomes[biome_id] == true
end

function M.get_cleared_biomes_count()
	ensure_loaded()
	local n = 0
	for _, v in pairs(data.cleared_biomes or {}) do
		if v then
			n = n + 1
		end
	end
	return n
end

function M.claim_biome_reward(biome_id, clear_reward, first_clear_bonus)
	ensure_loaded()
	if not data.cleared_biomes then
		data.cleared_biomes = {}
	end
	local is_first = not data.cleared_biomes[biome_id]
	if is_first then
		data.cleared_biomes[biome_id] = true
	end
	local total = math.floor(clear_reward or 0) + (is_first and math.floor(first_clear_bonus or 0) or 0)
	data.gold = (data.gold or 0) + total
	M.save()
	return {
		is_first_clear = is_first,
		reward_gold = total,
		first_bonus = is_first and math.floor(first_clear_bonus or 0) or 0,
		base_reward = math.floor(clear_reward or 0),
		total_gold = data.gold,
	}
end

function M.is_muted()
	ensure_loaded()
	return data.muted == true
end

function M.set_muted(muted)
	ensure_loaded()
	data.muted = not not muted
	M.save()
	return data.muted
end

function M.finalize_run(stats)
	ensure_loaded()
	local run_time = sanitize_number(stats and stats.time, 0)
	local run_kills = math.floor(sanitize_number(stats and stats.kills, 0))
	local run_gold = math.floor(sanitize_number(stats and stats.gold, 0))
	local is_victory = (stats and stats.is_victory) == true

	local is_new_best_time = run_time > (data.best_time or 0)
	local is_new_best_kills = run_kills > (data.best_kills or 0)

	if is_new_best_time then
		data.best_time = run_time
	end
	if is_new_best_kills then
		data.best_kills = run_kills
	end

	data.gold = (data.gold or 0) + run_gold
	data.total_runs = (data.total_runs or 0) + 1
	data.total_kills = (data.total_kills or 0) + run_kills
	if is_victory then
		data.victories = (data.victories or 0) + 1
	end
	M.save()

	return {
		is_new_best_time = is_new_best_time,
		is_new_best_kills = is_new_best_kills,
		best_time = data.best_time,
		best_kills = data.best_kills,
		total_gold = data.gold,
		total_runs = data.total_runs,
		total_kills = data.total_kills,
		victories = data.victories,
	}
end

function M.commit_endless_progress(stats)
	ensure_loaded()
	local run_time = sanitize_number(stats and stats.time, 0)
	local run_kills = math.floor(sanitize_number(stats and stats.kills, 0))
	local extra_gold = math.floor(sanitize_number(stats and stats.extra_gold, 0))
	local extra_kills = math.floor(sanitize_number(stats and stats.extra_kills, 0))

	local is_new_best_time = run_time > (data.best_time or 0)
	local is_new_best_kills = run_kills > (data.best_kills or 0)
	if is_new_best_time then
		data.best_time = run_time
	end
	if is_new_best_kills then
		data.best_kills = run_kills
	end
	data.gold = (data.gold or 0) + extra_gold
	data.total_kills = (data.total_kills or 0) + extra_kills
	M.save()

	return {
		is_new_best_time = is_new_best_time,
		is_new_best_kills = is_new_best_kills,
		best_time = data.best_time,
		best_kills = data.best_kills,
		total_gold = data.gold,
		victories = data.victories or 0,
	}
end

return M
