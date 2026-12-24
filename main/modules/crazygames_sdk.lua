local meta_progression = require("main.modules.meta_progression")
local sound_manager = require("main.modules.sound_manager")

local M = {}

local MIDGAME_COOLDOWN = 180.0
local MIN_RUN_TIME_FOR_MIDGAME = 60.0
local CLOUD_SAVE_KEY = "surrounded_save_v1"

local initialized = false
local is_gameplay_active = false
local ad_in_progress = false
local data_module_failed = false
local last_midgame_time = -999.0
local mute_change_callback = nil

function M.get_environment()
	if not crazygames or not crazygames.get_environment then
		return "disabled"
	end
	local ok, env = pcall(crazygames.get_environment)
	if ok and type(env) == "string" then
		return env
	end
	return "disabled"
end

function M.is_available()
	local env = M.get_environment()
	return env == "local" or env == "crazygames"
end

local function apply_settings(settings)
	if type(settings) ~= "table" then
		return
	end
	if settings.muteAudio ~= nil then
		sound_manager.set_platform_mute(settings.muteAudio == true)
		if mute_change_callback then
			pcall(mute_change_callback, settings.muteAudio == true)
		end
	end
end

function M.init(on_mute_change)
	mute_change_callback = on_mute_change
	if not M.is_available() then
		meta_progression.set_cloud_adapter(nil)
		sound_manager.set_platform_mute(false)
		return false
	end

	-- Enable CrazyGames Data Module cloud save before reading mute/meta state.
	-- Falls back to local sys.save only if the data module errors (e.g. dataModuleDisabled).
	if not initialized and not data_module_failed and crazygames.get_item and crazygames.set_item then
		meta_progression.set_cloud_adapter({
			load = function()
				if data_module_failed or not M.is_available() then
					return false, nil
				end
				local ok, val = pcall(crazygames.get_item, CLOUD_SAVE_KEY)
				if not ok then
					data_module_failed = true
					return false, nil
				end
				return true, val
			end,
			save = function(encoded)
				if data_module_failed or not M.is_available() then
					return false
				end
				local ok = pcall(crazygames.set_item, CLOUD_SAVE_KEY, encoded)
				if not ok then
					data_module_failed = true
					return false
				end
				return true
			end,
		})
	end

	-- Always apply current platform settings (muteAudio takes priority over internal mute toggle)
	if crazygames.get_game_settings then
		local ok, settings = pcall(crazygames.get_game_settings)
		if ok and settings then
			apply_settings(settings)
		end
	end

	if not initialized then
		initialized = true
		if crazygames.add_settings_change_listener then
			pcall(crazygames.add_settings_change_listener, function(_, updated_settings)
				apply_settings(updated_settings)
			end)
		end
	end
	return true
end

function M.set_mute_change_callback(cb)
	mute_change_callback = cb
end

function M.gameplay_start()
	if is_gameplay_active then
		return
	end
	is_gameplay_active = true
	if M.is_available() and crazygames.gameplay_start then
		pcall(crazygames.gameplay_start)
	end
end

function M.gameplay_stop()
	if not is_gameplay_active then
		return
	end
	is_gameplay_active = false
	if M.is_available() and crazygames.gameplay_stop then
		pcall(crazygames.gameplay_stop)
	end
end

function M.force_reset_state()
	-- Called only on clean collectionproxy reload to keep internal deduplication accurate
	if is_gameplay_active then
		M.gameplay_stop()
	end
	ad_in_progress = false
end

function M.happytime()
	if M.is_available() and crazygames.happytime then
		pcall(crazygames.happytime)
	end
end

function M.report_progress(percentage)
	if M.is_available() and crazygames.report_game_completed_percentage then
		local p = math.max(0, math.min(100, math.floor(percentage or 0)))
		pcall(crazygames.report_game_completed_percentage, p)
	end
end

function M.is_ad_in_progress()
	return ad_in_progress
end

function M.show_midgame_ad(elapsed_seconds, on_done)
	local finish = function()
		if on_done then
			on_done()
		end
	end

	if ad_in_progress or not M.is_available() or not crazygames.show_midgame_ad then
		finish()
		return false
	end

	local now = os.clock() or 0
	if (elapsed_seconds or 0) < MIN_RUN_TIME_FOR_MIDGAME or (now - last_midgame_time) < MIDGAME_COOLDOWN then
		finish()
		return false
	end

	M.gameplay_stop()
	ad_in_progress = true
	last_midgame_time = now
	sound_manager.set_ad_mute(true)

	local completed = false
	local function done_once()
		if completed then
			return
		end
		completed = true
		ad_in_progress = false
		sound_manager.set_ad_mute(false)
		if mute_change_callback then
			pcall(mute_change_callback, sound_manager.is_muted())
		end
		finish()
	end

	local ok = pcall(crazygames.show_midgame_ad, function()
		done_once()
	end)
	if not ok then
		done_once()
		return false
	end
	return true
end

function M.show_rewarded_ad(on_reward, on_fail)
	if ad_in_progress or not M.is_available() or not crazygames.show_rewarded_ad then
		if on_fail then
			on_fail()
		end
		return false
	end

	M.gameplay_stop()
	ad_in_progress = true
	sound_manager.set_ad_mute(true)

	local completed = false
	local function finish(success)
		if completed then
			return
		end
		completed = true
		ad_in_progress = false
		sound_manager.set_ad_mute(false)
		if mute_change_callback then
			pcall(mute_change_callback, sound_manager.is_muted())
		end
		if success then
			if on_reward then
				on_reward()
			end
		else
			if on_fail then
				on_fail()
			end
		end
	end

	local ok = pcall(crazygames.show_rewarded_ad, function(_, success)
		finish(success == true)
	end)
	if not ok then
		finish(false)
		return false
	end
	return true
end

return M
