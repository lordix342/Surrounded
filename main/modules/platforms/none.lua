local meta_progression = require("main.modules.meta_progression")
local sound_manager = require("main.modules.sound_manager")

local M = {}

function M.is_available()
	return false
end

function M.init(_)
	meta_progression.set_cloud_adapter(nil)
	sound_manager.set_platform_mute(false)
	return false
end

function M.set_mute_change_callback(_)
end

function M.gameplay_start()
end

function M.gameplay_stop()
end

function M.force_reset_state()
end

function M.happytime()
end

function M.report_progress(_)
end

function M.is_ad_in_progress()
	return false
end

function M.show_midgame_ad(_, on_done)
	if on_done then
		on_done()
	end
	return false
end

function M.show_rewarded_ad(_, on_fail)
	if on_fail then
		on_fail()
	end
	return false
end

return M
