local meta_progression = require("main.modules.meta_progression")
local sound_manager = require("main.modules.sound_manager")

local M = {}

local CLOUD_SAVE_KEY = "surrounded_save_v1"

local initialized = false
local data_module_failed = false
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

function M.gameplay_start()
	if M.is_available() and crazygames.gameplay_start then
		pcall(crazygames.gameplay_start)
	end
end

function M.gameplay_stop()
	if M.is_available() and crazygames.gameplay_stop then
		pcall(crazygames.gameplay_stop)
	end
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

-- Unified driver contract called by platform_sdk.lua (ad_type: "interstitial" | "rewarded")
function M.request_ad(ad_type, _, on_complete)
	if not M.is_available() then
		if on_complete then on_complete(false) end
		return false
	end

	if ad_type == "rewarded" and crazygames.show_rewarded_ad then
		local ok = pcall(crazygames.show_rewarded_ad, function(_, success)
			if on_complete then on_complete(success == true) end
		end)
		if not ok and on_complete then on_complete(false) end
		return ok
	elseif ad_type == "interstitial" and crazygames.show_midgame_ad then
		local ok = pcall(crazygames.show_midgame_ad, function()
			if on_complete then on_complete(true) end
		end)
		if not ok and on_complete then on_complete(false) end
		return ok
	end

	if on_complete then on_complete(false) end
	return false
end

return M
