local skills_data = require("main.modules.skills_data")
local upgrades_data = require("main.modules.upgrades_data")
local heroes_data = require("main.modules.heroes_data")
local meta_progression = require("main.modules.meta_progression")
local evolutions_data = require("main.modules.evolutions_data")
local biomes_data = require("main.modules.biomes_data")

local M = {}

local BASE_MAX_HEALTH = 100

M.enemies = {}
M.pickups = {}
M.active_bosses = {}
M.boss_order_counter = 0

M.selecting_hero = true
M.selected_hero_id = heroes_data.DEFAULT_HERO
M.paused = false
M.dead = false
M.health = BASE_MAX_HEALTH
M.max_health = BASE_MAX_HEALTH

-- Hero class base stats (populated via apply_hero)
M.hero_base_max_hp = BASE_MAX_HEALTH
M.hero_base_speed = 160
M.hero_max_speed = 230
M.hero_start_swords = 2
M.hero_weapon_damage_bonus = 0
M.hero_weapon_spin_mult = 1.0
M.hero_weapon_radius_mult = 1.0
M.hero_knockback_bonus = 0
M.crit_chance = 0.08
M.crit_mult = 1.75
M.skill_cd_mult = 1.0

-- XP & Skill Tree Progression
M.level = 1
M.xp = 0
M.xp_next = 65
M.skill_points = 0
M.skills = {}

-- Card Chest Upgrades tracking
M.card_upgrades = {
	extra_sword = 0,
	dagger_volley = 0,
	move_speed = 0,
	max_hp = 0,
	spin_speed = 0,
	shield_barrier = 0,
}
M.CARD_MAX_LEVELS = upgrades_data.MAX_LEVELS
M.card_max_hp_bonus = 0
M.card_weapon_damage_bonus = 0
M.card_weapon_spin_mult = 1.0
M.card_knockback_bonus = 0
M.dagger_level = 0

-- Skill Tree Max Levels
M.SKILL_MAX_LEVELS = {}
for _, skill_id in ipairs(skills_data.SKILL_IDS) do
	M.SKILL_MAX_LEVELS[skill_id] = skills_data.MAX_SKILL_LEVEL
end

-- Active Skill Effect Stats
M.magnet_radius = skills_data.BASE_MAGNET_RADIUS
M.fire_aura_level = 0
M.frost_aura_level = 0
M.aura_radiance_level = 0
M.lightning_level = 0
M.chain_level = 0
M.thunder_level = 0
M.regen_rate = 0
M.swift_speed_mult = 1.0
M.sword_spin_mult = 1.0

-- Per-run stats (persisted to meta_progression on death)
M.run_gold = 0
M.run_kills = 0
M.run_bosses_killed = 0
M.run_damage_dealt = 0
M.run_time = 0
M.combo_count = 0
M.combo_timer = 0
M.combo_max_time = 3.2
M.best_combo = 0
M.free_rerolls = 1
M.run_finalized = false
M.banked_run_gold = 0
M.banked_run_kills = 0
M.victory = false
M.endless_mode = false
M.final_boss_defeated = false
M.stage_clear_showing = false
M.current_biome_id = "crypt"
M.current_biome_index = 1
M.biome_gold_mult = 1.0
M.biome_chest_chance_bonus = 0.0
M.biome_claimed_gold = 0
M.hero_slow_timer = 0
M.hero_slow_factor = 1.0
M.hero_invuln_timer = 0
M.dash_cd = 0
M.dash_max_cd = 3.2
M.biome_stage_time = 0
M.biome_duration = 120
M.biome_boss_active = false
M.meta_damage_bonus = 0
M.meta_magnet_bonus = 0
M.meta_chest_chance_bonus = 0
M.meta_gold_mult = 1.0
M.evolutions = {}

function M.has_evolution(id)
	return M.evolutions and M.evolutions[id] == true
end

function M.get_evolution_count()
	local n = 0
	for _, v in pairs(M.evolutions or {}) do
		if v then
			n = n + 1
		end
	end
	return n
end

function M.check_evolutions()
	if not M.evolutions then
		M.evolutions = {}
	end
	local newly_unlocked = {}
	for _, evo_id in ipairs(evolutions_data.ORDER) do
		if not M.evolutions[evo_id] then
			local def = evolutions_data.BY_ID[evo_id]
			if def and def.check and def.check(M) then
				M.evolutions[evo_id] = true
				table.insert(newly_unlocked, def)
			end
		end
	end
	return newly_unlocked
end

function M.apply_hero(hero_id)
	local h = heroes_data.get(hero_id)
	local meta = meta_progression.get_bonuses()

	M.selected_hero_id = h.id
	M.hero_base_max_hp = h.max_hp + meta.max_hp
	M.hero_base_speed = h.move_speed + meta.speed
	M.hero_max_speed = h.max_move_speed + meta.speed
	M.hero_start_swords = h.start_swords
	M.hero_weapon_damage_bonus = h.weapon_damage_bonus + meta.damage
	M.hero_weapon_spin_mult = h.weapon_spin_mult
	M.hero_weapon_radius_mult = h.weapon_radius_mult
	M.hero_knockback_bonus = h.knockback_bonus
	M.crit_chance = h.crit_chance
	M.crit_mult = h.crit_mult
	M.skill_cd_mult = h.skill_cd_mult

	M.meta_damage_bonus = meta.damage
	M.meta_magnet_bonus = meta.magnet
	M.meta_chest_chance_bonus = meta.chest_chance_bonus
	M.meta_gold_mult = meta.gold_mult

	M.skills = {}
	if h.starting_skill then
		M.skills[h.starting_skill] = 1
	end

	M.dagger_level = h.starting_dagger_level or 0
	if not M.card_upgrades then
		M.card_upgrades = {}
	end
	M.card_upgrades.dagger_volley = M.dagger_level

	M.max_health = M.hero_base_max_hp
	M.health = M.hero_base_max_hp
	M.apply_skill_effects()
	return h
end

function M.add_run_gold(amount)
	M.run_gold = (M.run_gold or 0) + math.max(0, math.floor(amount or 0))
end

function M.add_run_damage(amount)
	M.run_damage_dealt = (M.run_damage_dealt or 0) + math.max(0, math.floor(amount or 0))
end

function M.get_combo_info(count)
	local c = count or M.combo_count or 0
	if c >= 35 then
		return c, 4, "GODLIKE!", 1.75
	elseif c >= 20 then
		return c, 3, "UNSTOPPABLE!", 1.50
	elseif c >= 10 then
		return c, 2, "RAMPAGE!", 1.30
	elseif c >= 5 then
		return c, 1, "STREAK!", 1.15
	end
	return c, 0, "", 1.0
end

function M.register_combo_kill()
	M.combo_count = (M.combo_count or 0) + 1
	M.combo_timer = M.combo_max_time or 3.2
	if M.combo_count > (M.best_combo or 0) then
		M.best_combo = M.combo_count
	end
	return M.get_combo_info(M.combo_count)
end

function M.tick_combo(dt)
	if (M.combo_count or 0) <= 0 then
		return
	end
	M.combo_timer = math.max(0, (M.combo_timer or 0) - dt)
	if M.combo_timer <= 0 then
		M.combo_count = 0
	end
end

function M.get_hero()
	return heroes_data.get(M.selected_hero_id)
end

function M.start_run()
	M.selecting_hero = false
	M.paused = false
	M.dead = false
end

function M.roll_crit(base_damage)
	local dmg = base_damage or 1
	if math.random() < (M.crit_chance or 0) then
		return math.max(1, math.floor(dmg * (M.crit_mult or 1.75) + 0.5)), true
	end
	return dmg, false
end

function M.register_enemy(id)
	if id then
		M.enemies[id] = true
	end
end

function M.unregister_enemy(id)
	if id then
		M.enemies[id] = nil
	end
end

function M.for_each_enemy(callback)
	for id, _ in pairs(M.enemies) do
		callback(id)
	end
end

function M.register_pickup(id)
	if id then
		M.pickups[id] = true
	end
end

function M.unregister_pickup(id)
	if id then
		M.pickups[id] = nil
	end
end

function M.for_each_pickup(callback)
	for id, _ in pairs(M.pickups) do
		callback(id)
	end
end

function M.register_boss(id, name, sprite, hp, max_hp)
	if not id then
		return
	end
	M.boss_order_counter = (M.boss_order_counter or 0) + 1
	M.active_bosses[id] = {
		id = id,
		name = name or "BOSS",
		sprite = sprite or "boss_death_knight",
		hp = math.max(0, hp or 0),
		max_hp = math.max(1, max_hp or 1),
		order = M.boss_order_counter,
	}
end

function M.update_boss_hp(id, hp)
	local entry = id and M.active_bosses[id]
	if entry then
		entry.hp = math.max(0, hp or 0)
	end
end

function M.unregister_boss(id)
	if id then
		M.active_bosses[id] = nil
	end
end

function M.get_active_bosses_list()
	local list = {}
	for _, entry in pairs(M.active_bosses) do
		table.insert(list, entry)
	end
	table.sort(list, function(a, b) return a.order < b.order end)
	return list
end

function M.set_biome(biome_id)
	local b = biomes_data.get(biome_id)
	M.current_biome_id = b.id
	M.current_biome_index = b.index or 1
	M.biome_gold_mult = b.gold_mult or 1.0
	M.biome_chest_chance_bonus = b.chest_chance_bonus or 0.0
	return b
end

function M.refresh_meta_bonuses()
	local h = heroes_data.get(M.selected_hero_id)
	local meta = meta_progression.get_bonuses()
	local old_max = M.max_health or h.max_hp

	M.hero_base_max_hp = h.max_hp + meta.max_hp
	M.hero_base_speed = h.move_speed + meta.speed
	M.hero_max_speed = h.max_move_speed + meta.speed
	M.hero_weapon_damage_bonus = h.weapon_damage_bonus + meta.damage
	M.meta_damage_bonus = meta.damage
	M.meta_magnet_bonus = meta.magnet
	M.meta_chest_chance_bonus = meta.chest_chance_bonus
	M.meta_gold_mult = meta.gold_mult
	M.apply_skill_effects()

	if M.max_health > old_max then
		M.health = math.min(M.max_health, (M.health or old_max) + (M.max_health - old_max))
	end
end

function M.is_running()
	return (not M.selecting_hero) and (not M.paused) and (not M.dead) and (not M.stage_clear_showing)
end

function M.set_paused(paused)
	M.paused = not not paused
end

function M.set_dead(dead)
	M.dead = not not dead
	if M.dead then
		M.paused = true
	end
end

function M.set_health(health, max_health)
	if max_health then
		M.max_health = math.max(1, max_health)
	end
	M.health = math.max(0, math.min(health, M.max_health))
end

function M.get_card_upgrade_count(id)
	return (M.card_upgrades and M.card_upgrades[id]) or 0
end

function M.is_card_maxed(id)
	local max_lvl = M.CARD_MAX_LEVELS[id]
	if not max_lvl then
		return false
	end
	return M.get_card_upgrade_count(id) >= max_lvl
end

function M.record_card_upgrade(id)
	if not M.card_upgrades then
		M.card_upgrades = {}
	end
	local count = (M.card_upgrades[id] or 0) + 1
	M.card_upgrades[id] = count

	local card = upgrades_data.BY_ID[id]
	if id == "max_hp" then
		local hp_add = (card and card.max_hp_add) or 25
		M.card_max_hp_bonus = (M.card_max_hp_bonus or 0) + hp_add
		M.apply_skill_effects()
	elseif id == "spin_speed" then
		local spin_pct = (card and card.spin_pct_add) or 20
		M.card_weapon_spin_mult = 1.0 + count * (spin_pct / 100.0)
	elseif id == "shield_barrier" then
		local dmg_add = (card and card.damage_add) or 2
		local kb_add = (card and card.knockback_add) or 3
		M.card_weapon_damage_bonus = count * dmg_add
		M.card_knockback_bonus = count * kb_add
	elseif id == "dagger_volley" then
		local max_lvl = M.CARD_MAX_LEVELS.dagger_volley or 5
		M.dagger_level = math.min(max_lvl, count)
	end
end

function M.get_remaining_skill_points_needed()
	local needed = 0
	local has_fire = (M.get_skill_level("fire_aura") > 0)
	local has_frost = (M.get_skill_level("frost_aura") > 0)

	for skill_id, max_lvl in pairs(M.SKILL_MAX_LEVELS) do
		local skip = false
		if skill_id == "fire_aura" and has_frost then
			skip = true
		elseif skill_id == "frost_aura" and has_fire then
			skip = true
		end

		if not skip then
			local cur = M.get_skill_level(skill_id)
			if cur < max_lvl then
				needed = needed + (max_lvl - cur)
			end
		end
	end

	if not has_fire and not has_frost then
		needed = math.max(0, needed - skills_data.MAX_SKILL_LEVEL)
	end

	return needed
end

function M.is_skill_tree_maxed()
	local needed = M.get_remaining_skill_points_needed()
	return (needed <= 0) or (M.skill_points >= needed)
end

function M.add_xp(amount)
	if M.is_skill_tree_maxed() then
		M.xp = M.xp_next
		return false
	end

	M.xp = M.xp + (amount or 10)
	local leveled_up = false
	while M.xp >= M.xp_next do
		if M.is_skill_tree_maxed() then
			M.xp = M.xp_next
			break
		end
		M.xp = M.xp - M.xp_next
		M.level = M.level + 1
		M.skill_points = M.skill_points + 1
		M.xp_next = math.floor(35 + M.level * 22 + (M.level ^ 1.45) * 9)
		leveled_up = true
	end
	return leveled_up
end

function M.get_skill_level(id)
	return M.skills[id] or 0
end

function M.has_skill(id)
	return (M.skills[id] or 0) > 0
end

local REQUIRES_REASON = {
	lightning = "REQUIRES_LIGHTNING",
	chain_lightning = "REQUIRES_CHAIN",
	magnet = "REQUIRES_MAGNET",
	vitality = "REQUIRES_VITALITY",
}

function M.can_unlock_skill(id)
	local skill = skills_data.CATALOG[id]
	if not skill then
		return false, "INVALID"
	end

	local cur_lvl = M.get_skill_level(id)
	local max_lvl = skill.max_level or skills_data.MAX_SKILL_LEVEL
	if cur_lvl >= max_lvl then
		return false, "MAX"
	end

	if id == "fire_aura" and M.get_skill_level("frost_aura") > 0 then
		return false, "EXCLUSIVE_FROST"
	end
	if id == "frost_aura" and M.get_skill_level("fire_aura") > 0 then
		return false, "EXCLUSIVE_FIRE"
	end

	if skill.requires_aura then
		if M.get_skill_level("fire_aura") == 0 and M.get_skill_level("frost_aura") == 0 then
			return false, "REQUIRES_AURA"
		end
	elseif skill.requires and M.get_skill_level(skill.requires) == 0 then
		return false, REQUIRES_REASON[skill.requires] or "LOCKED"
	end

	local cost = skill.cost or 1
	if M.skill_points < cost then
		return false, "NEED_SP"
	end

	return true, "READY"
end

function M.apply_skill_effects()
	M.fire_aura_level = M.get_skill_level("fire_aura")
	M.frost_aura_level = M.get_skill_level("frost_aura")
	M.aura_radiance_level = M.get_skill_level("aura_radiance")

	M.lightning_level = M.get_skill_level("lightning")
	M.chain_level = M.get_skill_level("chain_lightning")
	M.thunder_level = M.get_skill_level("thunderstorm")

	local mag_stats = skills_data.get_stats("magnet", M.get_skill_level("magnet"))
	M.magnet_radius = ((mag_stats and mag_stats.radius) or skills_data.BASE_MAGNET_RADIUS) + (M.meta_magnet_bonus or 0)

	local vit_stats = skills_data.get_stats("vitality", M.get_skill_level("vitality"))
	M.regen_rate = (vit_stats and vit_stats.regen_rate) or 0
	local vit_hp_bonus = (vit_stats and vit_stats.max_hp_bonus) or 0

	local target_max = (M.hero_base_max_hp or BASE_MAX_HEALTH) + (M.card_max_hp_bonus or 0) + vit_hp_bonus
	if target_max > M.max_health then
		local diff = target_max - M.max_health
		M.max_health = target_max
		M.health = math.min(M.max_health, M.health + diff)
	else
		M.max_health = target_max
		M.health = math.min(M.max_health, M.health)
	end

	local haste_stats = skills_data.get_stats("haste", M.get_skill_level("haste"))
	M.swift_speed_mult = (haste_stats and haste_stats.move_speed_mult) or 1.0
	M.sword_spin_mult = (haste_stats and haste_stats.spin_speed_mult) or 1.0
end

function M.unlock_skill(id)
	local can, reason = M.can_unlock_skill(id)
	if not can then
		return false, reason
	end

	local skill = skills_data.CATALOG[id]
	local cost = (skill and skill.cost) or 1
	M.skill_points = M.skill_points - cost
	local next_lvl = M.get_skill_level(id) + 1
	M.skills[id] = next_lvl

	M.apply_skill_effects()
	return true, next_lvl
end

function M.reset()
	M.enemies = {}
	M.pickups = {}
	M.active_bosses = {}
	M.boss_order_counter = 0
	M.selecting_hero = true
	M.selected_hero_id = heroes_data.DEFAULT_HERO
	M.paused = false
	M.dead = false
	M.level = 1
	M.xp = 0
	M.xp_next = 65
	M.skill_points = 0
	M.skills = {}
	M.card_upgrades = {
		extra_sword = 0,
		dagger_volley = 0,
		move_speed = 0,
		max_hp = 0,
		spin_speed = 0,
		shield_barrier = 0,
	}
	M.card_max_hp_bonus = 0
	M.card_weapon_damage_bonus = 0
	M.card_weapon_spin_mult = 1.0
	M.card_knockback_bonus = 0
	M.dagger_level = 0
	M.magnet_radius = skills_data.BASE_MAGNET_RADIUS
	M.fire_aura_level = 0
	M.frost_aura_level = 0
	M.aura_radiance_level = 0
	M.lightning_level = 0
	M.chain_level = 0
	M.thunder_level = 0
	M.regen_rate = 0
	M.swift_speed_mult = 1.0
	M.sword_spin_mult = 1.0
	M.run_gold = 0
	M.run_kills = 0
	M.run_bosses_killed = 0
	M.run_damage_dealt = 0
	M.run_time = 0
	M.combo_count = 0
	M.combo_timer = 0
	M.best_combo = 0
	M.free_rerolls = 1
	M.run_finalized = false
	M.banked_run_gold = 0
	M.banked_run_kills = 0
	M.victory = false
	M.endless_mode = false
	M.final_boss_defeated = false
	M.stage_clear_showing = false
	M.current_biome_id = "crypt"
	M.current_biome_index = 1
	M.biome_gold_mult = 1.0
	M.biome_chest_chance_bonus = 0.0
	M.biome_claimed_gold = 0
	M.hero_slow_timer = 0
	M.hero_slow_factor = 1.0
	M.hero_invuln_timer = 0
	M.dash_cd = 0
	M.dash_max_cd = 3.2
	M.biome_stage_time = 0
	M.biome_duration = 120
	M.biome_boss_active = false
	M.evolutions = {}
	M.apply_hero(heroes_data.DEFAULT_HERO)
end

return M
