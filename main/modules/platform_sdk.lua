local M = {}

local active_driver = nil
local platform_id = "web"

local function resolve_driver()
	if active_driver then
		return active_driver
	end
	local ok, cfg = pcall(sys.get_config_string, "surrounded.platform", "web")
	platform_id = (ok and type(cfg) == "string" and cfg ~= "") and cfg or "web"

	if platform_id == "crazygames" then
		active_driver = require("main.modules.platforms.crazygames")
	else
		active_driver = require("main.modules.platforms.none")
	end
	return active_driver
end

function M.get_id()
	resolve_driver()
	return platform_id
end

function M.is_available()
	return resolve_driver().is_available()
end

function M.init(on_mute_change)
	return resolve_driver().init(on_mute_change)
end

function M.set_mute_change_callback(cb)
	return resolve_driver().set_mute_change_callback(cb)
end

function M.gameplay_start()
	return resolve_driver().gameplay_start()
end

function M.gameplay_stop()
	return resolve_driver().gameplay_stop()
end

function M.force_reset_state()
	return resolve_driver().force_reset_state()
end

function M.happytime()
	return resolve_driver().happytime()
end

function M.report_progress(percentage)
	return resolve_driver().report_progress(percentage)
end

function M.is_ad_in_progress()
	return resolve_driver().is_ad_in_progress()
end

function M.show_midgame_ad(elapsed_seconds, on_done)
	return resolve_driver().show_midgame_ad(elapsed_seconds, on_done)
end

function M.show_rewarded_ad(on_reward, on_fail)
	return resolve_driver().show_rewarded_ad(on_reward, on_fail)
end

return M
