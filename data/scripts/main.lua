local fadespeed = 7.5

-- KEYS

	keys = {"a", "b", "c", "d", "l", "r", "up", "down", "left", "right", "start", "back", "misc1", "misc2", "misc3", "misc4"}

	gamepadkeys = {
		["a"] = "a",
		["b"] = "x",
		["c"] = "y",
		["d"] = "b",
		["l"] = "triggerleft",
		["r"] = "triggerright",
		["misc1"] = "leftshoulder",
		["misc2"] = "rightshoulder",
		["misc3"] = "leftstick",
		["misc4"] = "rightstick"
	}

	local defaultsettings = {
		["key.a"] = "a",
		["key.b"] = "s",
		["key.c"] = "d",
		["key.d"] = "q",
		["key.up"] = "up",
		["key.down"] = "down",
		["key.left"] = "left",
		["key.right"] = "right",
		["key.l"] = "w",
		["key.r"] = "e",
		["key.start"] = "return",
		["key.back"] = "escape",
		["key.misc1"] = "tab",
		["key.misc2"] = "lshift",
		["key.misc3"] = "r",
		["key.misc4"] = "v"
	}

	keynames_keyboard = {
		["return"] = "enter"
	}

	keynames_gamepad = {
		["triggerleft"] = "lt",
		["triggerright"] = "rt"
	}

function SettingsReset()
	ini_settings = Destroy(ini_settings)
	ini_settings = Create("ini")

	for item, value in pairs(defaultsettings) do
		ini_settings:Set("", item, value)
	end

	FileSave(ini_settings, "/settings.ini")
end

function OnStart()
	if not FileExists("scripts/frame_" .. GetVar("frame") .. ".lua") then FrameLoad("main") return end

	-- GLOBAL CAMERA

	_camera = Create("camera", 640, 352) -- you can create several cameras
	_camera["padding"] = 16 -- padding is important for the correct display of shaders

	-- SETTINGS

	ini_settings = Create("ini")

	if FileExists("/settings.ini") then
		ini_settings:FileLoad("/settings.ini")
	else
		SettingsReset()
	end
	for name, value in pairs(defaultsettings) do
		if not ini_settings:Exists("", name) then
			ini_settings:Set("", name, value)
		end
	end
	FileSave(ini_settings, "/settings.ini")
end

function OnUpdate(dt)
end

function OnKeyPress(key, source, index, isrepeat)
end

function KeyPressed(key, source, index)
	if source == "keyboard" then
		return InputPressed(ini_settings:Get("string", "", "key." .. key, ""), "keyboard")
	elseif source == "gamepad" then
		return InputPressed(gamepadkeys[key] or key, "gamepad", index)
	elseif not source then
		return InputPressed(ini_settings:Get("string", "", "key." .. key, ""), "keyboard") 
		or InputPressed(gamepadkeys[key] or key, "gamepad")
	end
end

last_input_index = last_input_index or 0

function OnInput(key, source, index, scancode, isrepeat)
	if source == "keyboard" and key == "f12" then
		FrameLoad(GetVar("frame"))
		return
	end
	if source == "keyboard" and key == "f1" then
		FrameLoad("menu")
		return
	end
	if source == "keyboard" and key == "f3" then
		FrameLoad("main")
		return
	end
	if source == "keyboard" and key == "9" then
		PrintClear()
		return
	end
	last_input_index = index
	if source == "keyboard" and key == "0" and _camera then
		_camera["view.entity"] = not _camera["view.entity"]
		_camera["view.hitbox"] = not _camera["view.hitbox"]
		_camera["view.collisionbox"] = not _camera["view.collisionbox"]
		_camera["view.platform"] = not _camera["view.platform"]
		return
	end
	if source == "keyboard" then
		for k = 1, table.getn(keys) do
			if key == ini_settings:Get("string", "", "key." .. keys[k], "") then
				OnKeyPress(keys[k], source, index, isrepeat)
			end
		end
	elseif source == "gamepad" then
		if key == "a" then
			key = "a"
		elseif key == "x" then
			key = "b"
		elseif key == "y" then
			key = "c"
		elseif key == "b" then
			key = "d"
		elseif key == "dpup" or key == "rsup" or key == "lsup" then
			key = "up"
		elseif key == "dpdown" or key == "rsdown" or key == "lsdown" then
			key = "down"
		elseif key == "dpleft" or key == "rsleft" or key == "lsleft" then
			key = "left"
		elseif key == "dpright" or key == "rsright" or key == "lsright" then
			key = "right"
		elseif key == "triggerleft" then
			key = "l"
		elseif key == "triggerright" then
			key = "r"
		elseif key == "leftshoulder" then
			key = "misc1"
		elseif key == "rightshoulder" then
			key = "misc2"
		elseif key == "leftstick" then
			key = "misc3"
		elseif key == "rightstick" then
			key = "misc4"
		end
		OnKeyPress(key, source, index, isrepeat)
	end
end

function OnLuaReload()
	if GetVar("frame") and FileExists("scripts/frame_" .. GetVar("frame") .. ".lua") then
		LuaExecute("scripts/frame_" .. GetVar("frame"))
	end
end