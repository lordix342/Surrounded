local meta_progression = require("main.modules.meta_progression")

local M = {}

local cooldowns = {}
local platform_muted = false
local ad_muted = false
local MIN_SLASH_INTERVAL = 0.05
local MIN_DEATH_INTERVAL = 0.05
local MIN_HURT_INTERVAL = 0.15
local MIN_LIGHTNING_INTERVAL = 0.12
local MIN_BOSS_WARN_INTERVAL = 1.0
local MIN_DAGGER_INTERVAL = 0.08
local MIN_COIN_INTERVAL = 0.06

function M.apply_mute_state()
	-- CrazyGames muteAudio and active ads ALWAYS override the player's internal mute setting
	local effective_muted = platform_muted or ad_muted or meta_progression.is_muted()
	local gain = effective_muted and 0.0 or 1.0
	pcall(sound.set_group_gain, hash("master"), gain)
end

function M.is_platform_muted()
	return platform_muted
end

function M.set_platform_mute(muted)
	platform_muted = not not muted
	M.apply_mute_state()
end

function M.set_ad_mute(muted)
	ad_muted = not not muted
	M.apply_mute_state()
end

function M.is_muted()
	return platform_muted or ad_muted or meta_progression.is_muted()
end

function M.toggle_mute()
	if platform_muted then
		-- Respect CrazyGames muteAudio priority; keep audio muted
		M.apply_mute_state()
		return true
	end
	local next_muted = not meta_progression.is_muted()
	meta_progression.set_muted(next_muted)
	M.apply_mute_state()
	return next_muted
end

function M.play_music()
	M.apply_mute_state()
	pcall(sound.stop, "/sound_manager#music")
	pcall(sound.play, "/sound_manager#music", { gain = 0.55 })
end

function M.stop_music()
	pcall(sound.stop, "/sound_manager#music")
end

function M.play_slash()
	local now = os.clock()
	if not cooldowns.slash or (now - cooldowns.slash) > MIN_SLASH_INTERVAL then
		cooldowns.slash = now
		local pitch = 0.95 + math.random() * 0.1
		local vol = 0.7 + math.random() * 0.1
		pcall(sound.play, "/sound_manager#sound_slash", { gain = vol, speed = pitch })
	end
end

function M.play_hero_hurt()
	local now = os.clock()
	if not cooldowns.hero_hurt or (now - cooldowns.hero_hurt) > MIN_HURT_INTERVAL then
		cooldowns.hero_hurt = now
		pcall(sound.play, "/sound_manager#sound_hero_hurt", { gain = 0.9 })
	end
end

function M.play_enemy_death()
	local now = os.clock()
	if not cooldowns.enemy_death or (now - cooldowns.enemy_death) > MIN_DEATH_INTERVAL then
		cooldowns.enemy_death = now
		local pitch = 0.9 + math.random() * 0.2
		pcall(sound.play, "/sound_manager#sound_enemy_death", { gain = 0.8, speed = pitch })
	end
end

function M.play_chest_open()
	pcall(sound.play, "/sound_manager#sound_chest_open", { gain = 0.95 })
end

function M.play_lightning()
	local now = os.clock()
	if not cooldowns.lightning or (now - cooldowns.lightning) > MIN_LIGHTNING_INTERVAL then
		cooldowns.lightning = now
		local pitch = 0.90 + math.random() * 0.22
		pcall(sound.play, "/sound_manager#sound_lightning", { gain = 0.70, speed = pitch })
	end
end

function M.play_level_up()
	pcall(sound.play, "/sound_manager#sound_level_up", { gain = 0.85 })
end

function M.play_boss_warning()
	local now = os.clock()
	if not cooldowns.boss_warn or (now - cooldowns.boss_warn) > MIN_BOSS_WARN_INTERVAL then
		cooldowns.boss_warn = now
		pcall(sound.play, "/sound_manager#sound_boss_warning", { gain = 0.90 })
	end
end

function M.play_dagger()
	local now = os.clock()
	if not cooldowns.dagger or (now - cooldowns.dagger) > MIN_DAGGER_INTERVAL then
		cooldowns.dagger = now
		local pitch = 0.92 + math.random() * 0.18
		pcall(sound.play, "/sound_manager#sound_dagger", { gain = 0.60, speed = pitch })
	end
end

function M.play_coin()
	local now = os.clock()
	if not cooldowns.coin or (now - cooldowns.coin) > MIN_COIN_INTERVAL then
		cooldowns.coin = now
		local pitch = 0.95 + math.random() * 0.16
		pcall(sound.play, "/sound_manager#sound_coin", { gain = 0.58, speed = pitch })
	end
end

function M.play_evolution()
	pcall(sound.play, "/sound_manager#sound_evolution", { gain = 0.92 })
end

function M.play_shrine()
	pcall(sound.play, "/sound_manager#sound_shrine", { gain = 0.88 })
end

return M
