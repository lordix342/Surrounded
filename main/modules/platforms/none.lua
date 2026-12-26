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

function M.gameplay_start()
end

function M.gameplay_stop()
end

function M.happytime()
end

function M.report_progress(_)
end

function M.request_ad(_, _, on_complete)
	if on_complete then
		on_complete(false)
	end
	return false
end

return M
