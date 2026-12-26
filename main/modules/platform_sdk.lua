local sound_manager = require("main.modules.sound_manager")

local M = {}

local INTERSTITIAL_COOLDOWN = 180.0
local MIN_ELAPSED_BY_PLACEMENT = {
	biome_transition = 60.0,
	run_restart = 60.0,
	new_run = 60.0,
}

local active_driver = nil
local platform_id = "web"
local is_gameplay_active = false
local ad_in_progress = false
local last_interstitial_time = -999.0
local mute_change_callback = nil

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
	mute_change_callback = on_mute_change
	return resolve_driver().init(function(muted)
		if mute_change_callback then
			pcall(mute_change_callback, muted)
		end
	end)
end

function M.set_mute_change_callback(cb)
	mute_change_callback = cb
end

function M.gameplay_start()
	if is_gameplay_active then
		return
	end
	is_gameplay_active = true
	resolve_driver().gameplay_start()
end

function M.gameplay_stop()
	if not is_gameplay_active then
		return
	end
	is_gameplay_active = false
	resolve_driver().gameplay_stop()
end

function M.force_reset_state()
	if is_gameplay_active then
		M.gameplay_stop()
	end
	ad_in_progress = false
end

function M.happytime()
	return resolve_driver().happytime()
end

function M.report_progress(percentage)
	return resolve_driver().report_progress(percentage)
end

function M.is_ad_in_progress()
	return ad_in_progress
end

-- Unified placement-based interstitial/midgame ad router.
-- Game code passes placement ("biome_transition", "run_restart", "new_run") and callback;
-- policy (cooldowns, min run time, mute lock, single-fire guarantee) lives here across ALL platforms.
function M.show_interstitial(placement, elapsed_seconds, on_done)
	local finish = function()
		if on_done then
			on_done()
		end
	end

	local driver = resolve_driver()
	if ad_in_progress or not driver.is_available() or not driver.request_ad then
		finish()
		return false
	end

	local min_elapsed = MIN_ELAPSED_BY_PLACEMENT[placement] or 60.0
	local now = os.clock() or 0
	if (elapsed_seconds or 0) < min_elapsed or (now - last_interstitial_time) < INTERSTITIAL_COOLDOWN then
		finish()
		return false
	end

	M.gameplay_stop()
	ad_in_progress = true
	last_interstitial_time = now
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

	local ok = pcall(driver.request_ad, "interstitial", placement or "interstitial", function()
		done_once()
	end)
	if not ok then
		done_once()
		return false
	end
	return true
end

-- Unified placement-based rewarded ad router ("revive", future "reroll_chest", "double_gold", etc.).
function M.show_rewarded(placement, on_reward, on_fail)
	local driver = resolve_driver()
	if ad_in_progress or not driver.is_available() or not driver.request_ad then
		if on_fail then
			on_fail()
		end
		return false
	end

	M.gameplay_stop()
	ad_in_progress = true
	sound_manager.set_ad_mute(true)

	local completed = false
	local function done_once(success)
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

	local ok = pcall(driver.request_ad, "rewarded", placement or "rewarded", function(success)
		done_once(success == true)
	end)
	if not ok then
		done_once(false)
		return false
	end
	return true
end

-- Backward-compatible wrappers
function M.show_midgame_ad(elapsed_seconds, on_done)
	return M.show_interstitial("biome_transition", elapsed_seconds, on_done)
end

function M.show_rewarded_ad(on_reward, on_fail)
	return M.show_rewarded("revive", on_reward, on_fail)
end

return M
