local M = {}

M.MAX_SKILL_LEVEL = 5
M.BASE_MAGNET_RADIUS = 50

M.SKILL_IDS = {
	"fire_aura",
	"frost_aura",
	"aura_radiance",
	"lightning",
	"chain_lightning",
	"thunderstorm",
	"magnet",
	"vitality",
	"haste",
}

local FIRE_AURA_DMG = { 2, 3, 4, 5, 7 }
local FIRE_AURA_COOLDOWN = { 0.60, 0.55, 0.50, 0.45, 0.40 }

local FROST_AURA_DMG = { 1, 2, 2, 3, 4 }
local FROST_AURA_COOLDOWN = { 0.65, 0.60, 0.55, 0.50, 0.45 }
local FROST_AURA_SLOW_PCT = { 30, 38, 45, 52, 60 }

local RADIANCE_DMG_BONUS = { 0, 0, 1, 2, 3 }

local LIGHTNING_COOLDOWN = { 2.8, 2.4, 2.0, 1.6, 1.2 }
local LIGHTNING_DMG = { 25, 34, 43, 52, 65 }

local THUNDER_COOLDOWN = { 3.5, 3.1, 2.7, 2.3, 1.8 }
local THUNDER_DMG = { 21, 28, 35, 42, 50 }

local HASTE_SPIN_PCT = { 15, 25, 35, 45, 60 }

local function clamp_level(lvl)
	lvl = math.floor(lvl or 0)
	if lvl < 0 then
		return 0
	end
	if lvl > M.MAX_SKILL_LEVEL then
		return M.MAX_SKILL_LEVEL
	end
	return lvl
end

function M.get_stats(skill_id, level)
	local lvl = clamp_level(level)
	if lvl <= 0 then
		return nil
	end

	if skill_id == "fire_aura" then
		return {
			damage = FIRE_AURA_DMG[lvl],
			cooldown = FIRE_AURA_COOLDOWN[lvl],
			radius = 55 + lvl * 8,
		}
	elseif skill_id == "frost_aura" then
		local slow_pct = FROST_AURA_SLOW_PCT[lvl]
		return {
			damage = FROST_AURA_DMG[lvl],
			cooldown = FROST_AURA_COOLDOWN[lvl],
			radius = 58 + lvl * 8,
			slow_pct = slow_pct,
			slow_factor = 1.0 - (slow_pct / 100.0),
			slow_duration = 1.0 + lvl * 0.2,
		}
	elseif skill_id == "aura_radiance" then
		local tick_pct = lvl * 5
		return {
			radius_bonus = lvl * 8,
			tick_speed_pct = tick_pct,
			tick_mult = 1.0 - (tick_pct / 100.0),
			damage_bonus = RADIANCE_DMG_BONUS[lvl],
		}
	elseif skill_id == "lightning" then
		return {
			cooldown = LIGHTNING_COOLDOWN[lvl],
			damage = LIGHTNING_DMG[lvl],
			range = 360,
		}
	elseif skill_id == "chain_lightning" then
		local dmg_pct = 50 + lvl * 10
		return {
			extra_targets = lvl,
			damage_pct = dmg_pct,
			damage_mult = dmg_pct / 100.0,
		}
	elseif skill_id == "thunderstorm" then
		return {
			bolts = 1 + lvl,
			cooldown = THUNDER_COOLDOWN[lvl],
			damage = THUNDER_DMG[lvl],
		}
	elseif skill_id == "magnet" then
		return {
			bonus_pct = lvl * 70,
			radius = M.BASE_MAGNET_RADIUS + lvl * 35,
		}
	elseif skill_id == "vitality" then
		return {
			max_hp_bonus = lvl * 20,
			regen_rate = lvl * 0.75,
		}
	elseif skill_id == "haste" then
		local move_pct = lvl * 4
		local spin_pct = HASTE_SPIN_PCT[lvl]
		return {
			move_speed_pct = move_pct,
			move_speed_mult = 1.0 + (move_pct / 100.0),
			spin_speed_pct = spin_pct,
			spin_speed_mult = 1.0 + (spin_pct / 100.0),
		}
	end

	return nil
end

function M.format_level_desc(skill_id, level)
	local s = M.get_stats(skill_id, level)
	if not s then
		return ""
	end

	if skill_id == "fire_aura" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Inferno Blaze]!" or "."
		return string.format("Deals %d fire damage every %.2gs (radius %dpx)%s", s.damage, s.cooldown, s.radius, suffix)
	elseif skill_id == "frost_aura" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Absolute Zero]!" or "."
		return string.format("Deals %d frost damage every %.2gs & slows by %d%% (radius %dpx)%s", s.damage, s.cooldown, s.slow_pct, s.radius, suffix)
	elseif skill_id == "aura_radiance" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Cosmic Domain]!" or "."
		if s.damage_bonus > 0 then
			return string.format("+%dpx Aura radius, +%d%% tick speed & +%d bonus damage%s", s.radius_bonus, s.tick_speed_pct, s.damage_bonus, suffix)
		end
		return string.format("+%dpx Aura radius and +%d%% faster tick speed%s", s.radius_bonus, s.tick_speed_pct, suffix)
	elseif skill_id == "lightning" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Divine Wrath]!" or "."
		return string.format("Strikes nearest enemy every %.1fs for %d shock damage%s", s.cooldown, s.damage, suffix)
	elseif skill_id == "chain_lightning" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Tesla Cascade]!" or "."
		local target_word = (s.extra_targets == 1) and "enemy" or "enemies"
		return string.format("Arcs to %d additional %s for %d%% damage%s", s.extra_targets, target_word, s.damage_pct, suffix)
	elseif skill_id == "thunderstorm" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Tempest Cataclysm]!" or "."
		return string.format("Calls down %d thunderbolts every %.1fs for %d damage each%s", s.bolts, s.cooldown, s.damage, suffix)
	elseif skill_id == "magnet" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Vacuum Singularity]!" or "."
		return string.format("+%d%% magnet pickup radius (%dpx)%s", s.bonus_pct, s.radius, suffix)
	elseif skill_id == "vitality" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Immortal Heart]!" or "."
		return string.format("+%d Max HP & %.2g HP/sec regeneration%s", s.max_hp_bonus, s.regen_rate, suffix)
	elseif skill_id == "haste" then
		local suffix = (level == M.MAX_SKILL_LEVEL) and " [Lightning Reflexes]!" or "."
		return string.format("+%d%% movement speed & +%d%% sword rotation speed%s", s.move_speed_pct, s.spin_speed_pct, suffix)
	end

	return ""
end

M.CATALOG = {
	fire_aura = {
		id = "fire_aura",
		title = "Fire Aura",
		branch = "AURAS",
		tier = "Tier 1 - Elemental Choice",
		desc = "Ignites a burning aura pulling flames into the hero, dealing continuous fire damage to surrounding monsters.",
		icon = "skill_fire_aura",
		requires = nil,
		exclusive_with = "frost_aura",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	frost_aura = {
		id = "frost_aura",
		title = "Frost Aura",
		branch = "AURAS",
		tier = "Tier 1 - Elemental Choice",
		desc = "Summons an icy blizzard radiating outward in shockwaves, chilling and slowing surrounding monsters.",
		icon = "skill_frost_aura",
		requires = nil,
		exclusive_with = "fire_aura",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	aura_radiance = {
		id = "aura_radiance",
		title = "Aura Radiance",
		branch = "AURAS",
		tier = "Tier 2 - Area Amplification",
		desc = "Drastically enhances the radius, pulsation speed, and power of your chosen active elemental aura.",
		icon = "aura_circle",
		requires_aura = true,
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	lightning = {
		id = "lightning",
		title = "Lightning Strike",
		branch = "LIGHTNING",
		tier = "Tier 1 - Celestial Shock",
		desc = "Periodically calls down a powerful electric strike from the heavens on the closest threat.",
		icon = "skill_lightning",
		requires = nil,
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	chain_lightning = {
		id = "chain_lightning",
		title = "Chain Bolt",
		branch = "LIGHTNING",
		tier = "Tier 2 - Multi-Target Zap",
		desc = "Empowers your lightning strike to arc and fork to multiple surrounding enemies simultaneously.",
		icon = "skill_lightning",
		requires = "lightning",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	thunderstorm = {
		id = "thunderstorm",
		title = "Thunderstorm",
		branch = "LIGHTNING",
		tier = "Tier 3 - Cataclysmic Storm",
		desc = "Summons violent storm clouds that bombard random clusters of monsters with devastating thunder.",
		icon = "skill_thunder",
		requires = "chain_lightning",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	magnet = {
		id = "magnet",
		title = "Magnetism",
		branch = "MASTERY",
		tier = "Tier 1 - Crystal Attraction",
		desc = "Extends your magnetic energy field to pull distant XP crystals directly into your hero.",
		icon = "skill_magnet",
		requires = nil,
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	vitality = {
		id = "vitality",
		title = "Titan Blood",
		branch = "MASTERY",
		tier = "Tier 2 - Survival Mastery",
		desc = "Hardens your vital essence, permanently increasing Max HP and providing continuous health regeneration.",
		icon = "skill_regen",
		requires = "magnet",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
	haste = {
		id = "haste",
		title = "Swift Fury",
		branch = "MASTERY",
		tier = "Tier 3 - Agility Mastery",
		desc = "Imbues your hero with furious agility, boosting movement speed and accelerating orbital blades.",
		icon = "skill_haste",
		requires = "vitality",
		max_level = M.MAX_SKILL_LEVEL,
		cost = 1,
	},
}

return M
