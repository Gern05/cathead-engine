--[[
>																					<
>	  _____		 _   _					  _   ______			_					<
>	 / ____|	| | | |					 | | |  ____|		   (_)		   			<
>	| |		__ _| |_| |__   ___  __ _  __| | | |__   _ __   __ _ _ _ __   ___ 		<
>	| |	   / _` | __| '_ \ / _ \/ _` |/ _` | |  __| | '_ \ / _` | | '_ \ / _ \		<
>	| |___| (_| | |_| | | |  __/ (_| | (_| | | |____| | | | (_| | | | | |  __/		<
>	 \_____\__,_|\__|_| |_|\___|\__,_|\__,_| |______|_| |_|\__, |_|_| |_|\___|		<
>															__/ |			 		<
>														   |___/					<
>														   			  				<
>	Created by Gern05. Assisted by Golubb, ElectroPea, & Flakerxdd.             	<
>																					<
]]

local version = "2.0.0"

local _os = string.lower(love.system.getOS())

local framedata = {}

local _CE = {}

external = true

require("modules/errorhandler")

local Spriter = require("modules.Spriter")

local LIP = require("modules.LIP")

local HC = require("modules.HC")

local SolverFactory = require("modules.solver")

local solver

local json = require("modules.dkjson") or json

local HC_cellsize = 100

local lfs = require("modules.lfs.lfs_ffi")

local discord

local discord_running = false

local discord_app_default = "0000000000000000000"

local nextPresenceUpdate = 0

local presence = {}

local steam = nil

local virtualgamepad = nil
local vpad_pressed = {}
local touches = {}
local _vpadfont

--Virtual Gamepad

	local function updateVirtualGamepad(w, h)
		if not virtualgamepad then return end
		w = w or love.graphics.getWidth()
		h = h or love.graphics.getHeight()

		-- Если экран всё ещё в портретной ориентации, принудительно меняем стороны местами
		if w < h then
			w, h = h, w
		end

		local _vpad_size = h / 704

		virtualgamepad["a"] = {
			x = w - 240 * _vpad_size,
			y = h - 120 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["x"] = {
			x = w - 360 * _vpad_size,
			y = h - 240 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["y"] = {
			x = w - 240 * _vpad_size,
			y = h - 360 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["b"] = {
			x = w - 120 * _vpad_size,
			y = h - 240 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["left"] = {
			x = 120 * _vpad_size,
			y = h - 240 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["right"] = {
			x = 360 * _vpad_size,
			y = h - 240 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["up"] = {
			x = 240 * _vpad_size,
			y = h - 360 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["down"] = {
			x = 240 * _vpad_size,
			y = h - 120 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["l"] = {
			x = 80 * _vpad_size,
			y = 80 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["r"] = {
			x = w - 80 * _vpad_size,
			y = 80 * _vpad_size,
			sx = 120 * _vpad_size,
			sy = 120 * _vpad_size,
			active = false
		}
		virtualgamepad["start"] = {
			x = w / 2 + 128 * _vpad_size,
			y = 48 * _vpad_size,
			sx = 192 * _vpad_size,
			sy = 64 * _vpad_size,
			active = false
		}
		virtualgamepad["back"] = {
			x = w / 2 - 128 * _vpad_size,
			y = 48 * _vpad_size,
			sx = 192 * _vpad_size,
			sy = 64 * _vpad_size,
			active = false
		}
	end

local print_font = love.graphics.newFont("modules/debug.ttf", 12)

if _os == "windows" and lfs.attributes("discord-rpc.dll") then

	discord = require("modules.discord.discord")

elseif _os == "android" then

	love.window.maximize()
	love.window.setFullscreen(true)
	external = false

	virtualgamepad = {}
	_vpadfont = love.filesystem.getInfo("modules/font.ttf") and love.graphics.newFont("modules/font.ttf", 32) or print_font

	local w, h = love.graphics.getDimensions()
	if w < h then
		w, h = h, w
	end

	local _vpad_size = h / 480

	updateVirtualGamepad(w, h)

else

	external = false

end

local starttime = 0

local fpscap = 60

local vsync = true

local gamespeed = 1

local updatespeed = 1

local tick = 0

local _suspend = nil

local fullscreen = false

local frame = ""

local volume = 1

local w_w, w_h, w_f = love.window.getMode()

local screen_scale_x = 640
local screen_scale_y = 480
local screen_width, screen_height = screen_scale_x, screen_scale_y

local _attenuation = math.sqrt(screen_scale_x * screen_scale_x + screen_scale_y * screen_scale_y)

local apptimer = 0
local frametimer = 0

local _private = setmetatable({}, { __mode = "k" })
local _public = setmetatable({}, { __mode = "k" })

local _instance = {}

local _instance_maxi = 1

local instance_types = {
	"camera", "image", "text", "anim", "motif", "primitive", "video", "shader", "sublayer", "ini", "json", "sound", "stream", "hitbox", "entity", "collisionbox", "platform"
}

local buffer_image, buffer_imagefont, buffer_font, buffer_motif, buffer_shader, buffer_sound, buffer_stream = {}, {}, {}, {}, {}, {}, {}

local _clearbuffers = true

local _channel = {}

local _layer = {}

local _print = {}

local _timer = {}

local _datapath_default = "data/"

local _datapaths = {"data/"}

local _antialiasing_default = false

local _joystick = {}

local pausedaudio = {}

local pauseinput = false

local _framevalues = {}

local _transform = love.math.newTransform()

local _raw = false

local _maxlayer = 1

local _layerindex = {}

local c = 0

--Math

	framedata.Deg = math.deg

	framedata.Rad = math.rad

	framedata.Max = math.max

	framedata.Min = math.min

	framedata.Floor = math.floor

	framedata.Ceil = math.ceil

	framedata.Abs = math.abs

	framedata.Sqrt = math.sqrt

	framedata.Rnd = function(input)
		return Floor(input + 0.5)
	end

	framedata.Sign = function(input)
		if input ~= 0 then
			return input / Abs(input)
		else
			return 0
		end
	end

	framedata.Sin = function(angle)
		return math.sin(Rad(angle))
	end

	framedata.Cos = function(angle)
		return math.cos(Rad(angle))
	end

	framedata.Atan = function(y, x)
		return (0 - math.deg(math.atan2(y, x)) - 90) % 360
	end

	framedata.LineToPoints = function(x, y, l, a)
		local rad = math.rad(a)
		local half = l / 2
		local dx = half * math.cos(rad)
		local dy = -half * math.sin(rad)

		local x1 = x - dx
		local y1 = y - dy
		local x2 = x + dx
		local y2 = y + dy
		return x1, y1, x2, y2
	end

	framedata.PointsToLine = function(x1, y1, x2, y2)
		local x = (x2 + x1) / 2
		local y = (y2 + y1) / 2
		local dx = x2 - x1
		local dy = y2 - y1
		local l = math.sqrt(dx * dx + dy * dy)

		local a = math.deg(math.atan2(-dy, dx)) % 360
		return x, y, l, a
	end

	framedata.Range = function(v, a, b)
		return math.max(a, math.min(v, b))
	end

	local function approx(x, precision)
		precision = precision or 1e6
		return math.floor(x * precision + 0.5) / precision
	end

	framedata.Approx = approx

	local function easeoutbounce(x)
		local n1 = 7.5625
		local d1 = 2.75
		if x < 1 / d1 then
			return n1 * x * x
		elseif x < 2 / d1 then
			x = x - 1.5 / d1
			return n1 * x * x + 0.75
		elseif x < 2.5 / d1 then
			x = x - 2.25 / d1
			return n1 * x * x + 0.9375
		else
			x = x - 2.625 / d1
			return n1 * x * x + 0.984375
		end
	end

	local ease_curves = {
		["constant"] = function(x) return 0 end,
		["linear"] = function(x) return x end,

		["easeinsine"] = function(x) return 1 - math.cos((x * math.pi) / 2) end,
		["easeoutsine"] = function(x) return math.sin((x * math.pi) / 2) end,
		["easeinoutsine"] = function(x) return -(math.cos(math.pi * x) - 1) / 2 end,

		["easeinquad"] = function(x) return x * x end,
		["easeoutquad"] = function(x) return 1 - (1 - x) * (1 - x) end,
		["easeinoutquad"] = function(x)
			if x < 0.5 then return 2 * x * x end
			return 1 - math.pow(-2 * x + 2, 2) / 2
		end,

		["easeincubic"] = function(x) return x * x * x end,
		["easeoutcubic"] = function(x) return 1 - math.pow(1 - x, 3) end,
		["easeinoutcubic"] = function(x)
			if x < 0.5 then return 4 * x * x * x end
			return 1 - math.pow(-2 * x + 2, 3) / 2
		end,

		["easeinquart"] = function(x) return x * x * x * x end,
		["easeoutquart"] = function(x) return 1 - math.pow(1 - x, 4) end,
		["easeinoutquart"] = function(x)
			if x < 0.5 then return 8 * x * x * x * x end
			return 1 - math.pow(-2 * x + 2, 4) / 2
		end,

		["easeinquint"] = function(x) return x * x * x * x * x end,
		["easeoutquint"] = function(x) return 1 - math.pow(1 - x, 5) end,
		["easeinoutquint"] = function(x)
			if x < 0.5 then return 16 * x * x * x * x * x end
			return 1 - math.pow(-2 * x + 2, 5) / 2
		end,

		["easeinexpo"] = function(x)
			if x == 0 then return 0 end
			return math.pow(2, 10 * x - 10)
		end,
		["easeoutexpo"] = function(x)
			if x == 1 then return 1 end
			return 1 - math.pow(2, -10 * x)
		end,
		["easeinoutexpo"] = function(x)
			if x == 0 then return 0
			elseif x == 1 then return 1
			elseif x < 0.5 then return math.pow(2, 20 * x - 10) / 2
			else return (2 - math.pow(2, -20 * x + 10)) / 2 end
		end,

		["easeincirc"] = function(x) return 1 - math.sqrt(1 - math.pow(x, 2)) end,
		["easeoutcirc"] = function(x) return math.sqrt(1 - math.pow(x - 1, 2)) end,
		["easeinoutcirc"] = function(x)
			if x < 0.5 then return (1 - math.sqrt(1 - math.pow(2 * x, 2))) / 2
			else return (math.sqrt(1 - math.pow(-2 * x + 2, 2)) + 1) / 2 end
		end,

		["easeinback"] = function(x)
			local c1 = 1.70158
			local c3 = c1 + 1
			return c3 * x * x * x - c1 * x * x
		end,
		["easeoutback"] = function(x)
			local c1 = 1.70158
			local c3 = c1 + 1
			return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2)
		end,
		["easeinoutback"] = function(x)
			local c1 = 1.70158
			local c2 = c1 * 1.525
			if x < 0.5 then return (math.pow(2 * x, 2) * ((c2 + 1) * 2 * x - c2)) / 2
			else return (math.pow(2 * x - 2, 2) * ((c2 + 1) * (x * 2 - 2) + c2) + 2) / 2 end
		end,

		["easeinelastic"] = function(x)
			local c4 = (2 * math.pi) / 3
			if x == 0 then return 0
			elseif x == 1 then return 1
			else return -math.pow(2, 10 * x - 10) * math.sin((x * 10 - 10.75) * c4) end
		end,
		["easeoutelastic"] = function(x)
			local c4 = (2 * math.pi) / 3
			if x == 0 then return 0
			elseif x == 1 then return 1
			else return math.pow(2, -10 * x) * math.sin((x * 10 - 0.75) * c4) + 1 end
		end,
		["easeinoutelastic"] = function(x)
			local c5 = (2 * math.pi) / 4.5
			if x == 0 then return 0
			elseif x == 1 then return 1
			elseif x < 0.5 then return -(math.pow(2, 20 * x - 10) * math.sin((20 * x - 11.125) * c5)) / 2
			else return (math.pow(2, -20 * x + 10) * math.sin((20 * x - 11.125) * c5)) / 2 + 1 end
		end,

		["easeinbounce"] = function(x) return 1 - easeoutbounce(1 - x) end,
		["easeoutbounce"] = easeoutbounce,
		["easeinoutbounce"] = function(x)
			if x < 0.5 then return (1 - easeoutbounce(1 - 2 * x)) / 2
			else return (1 + easeoutbounce(2 * x - 1)) / 2 end
		end
	}

	framedata.Ease = function(startVal, endVal, progress, mode)
		local t = math.max(0, math.min(1, progress or 0))
		local fn = ease_curves[string.lower(tostring(mode or "linear"))] or ease_curves["linear"]
		return startVal + (endVal - startVal) * fn(t)
	end

	local _rng = love.math.newRandomGenerator()
	local _rng_global_seed = os.time()
	local _rng_global_iter = 0
	local _rng_seed_iters = {}

	local function normalizeSeed(s)
		if type(s) == "number" then
			return s
		elseif type(s) == "string" then
			local hash = 5381
			for i = 1, #s do
				hash = ((hash * 33) + string.byte(s, i)) % 4294967296
			end
			return hash
		end
		return 0
	end

	local function computeRandom(a, b, seed_val, iter_val)
		local base = normalizeSeed(seed_val)
		local mix = (base + iter_val * 2654435761) % 4294967296
		mix = ((mix * 1664525) + 1013904223) % 4294967296

		_rng:setSeed(mix)
		_rng:random()

		if a == nil and b == nil then
			return _rng:random()
		elseif b == nil then
			return _rng:random(a)
		else
			return _rng:random(a, b)
		end
	end

	framedata.Random = function(a, b, iteration, seed)
		if seed == nil and iteration == nil then
			_rng_global_iter = _rng_global_iter + 1
			return computeRandom(a, b, _rng_global_seed, _rng_global_iter)
		elseif seed ~= nil and iteration == nil then
			local cur_iter = (_rng_seed_iters[seed] or 0) + 1
			_rng_seed_iters[seed] = cur_iter
			return computeRandom(a, b, seed, cur_iter)
		else
			local target_seed = (seed ~= nil) and seed or _rng_global_seed
			return computeRandom(a, b, target_seed, iteration)
		end
	end

--Misc

	framedata.RgbToHex = function(r, g, b, a)
		if a then
			return string.format("%02X%02X%02X%02X", r * 255, g * 255, b * 255, a * 255)
		else
			return string.format("%02X%02X%02X", r * 255, g * 255, b * 255)
		end
	end

	framedata.HexToRgb = function(hex)
		if #hex == 6 then
			local r = tonumber(hex:sub(1, 2), 16)
			local g = tonumber(hex:sub(3, 4), 16)
			local b = tonumber(hex:sub(5, 6), 16)
			return r / 255, g / 255, b / 255
		elseif #hex == 8 then
			local r = tonumber(hex:sub(1, 2), 16)
			local g = tonumber(hex:sub(3, 4), 16)
			local b = tonumber(hex:sub(5, 6), 16)
			local a = tonumber(hex:sub(7, 8), 16)
			return r / 255, g / 255, b / 255, a / 255
		end
	end

	framedata.Url = function(url)
		love.system.openURL(tostring(url))
	end

	framedata.Suspend = function(f)
		_suspend = f or 1
	end

	local _print_last = nil
	local _print_count = 1
	local _print_start = 1

	framedata.Print = function(...)
		local a = {...}
		for i = 1, #a do
			a[i] = tostring(a[i])
		end
		local raw_text = table.concat(a, "\t")
		local max_w = math.max(100, love.graphics.getWidth() - 20)
		local max_lines = math.max(1, Floor((love.graphics.getHeight() - 20) / 10))

		if raw_text == _print_last and #_print > 0 then
			_print_count = _print_count + 1
			local text = "> " .. raw_text .. " (" .. _print_count .. ")"
			local _, wrapped = print_font:getWrap(text, max_w)
			if #wrapped == 0 then wrapped = { "" } end

			if (_print_start - 1) + #wrapped > max_lines then
				_print = {}
				_print_start = 1
			else
				for i = #_print, _print_start, -1 do
					table.remove(_print, i)
				end
			end

			for i = 1, #wrapped do
				table.insert(_print, wrapped[i])
			end
			return
		end

		_print_last = raw_text
		_print_count = 1

		local text = "> " .. raw_text
		local _, wrapped = print_font:getWrap(text, max_w)
		if #wrapped == 0 then
			wrapped = { "" }
		end

		if #_print + #wrapped > max_lines then
			_print = {}
		end

		_print_start = #_print + 1
		for i = 1, #wrapped do
			table.insert(_print, wrapped[i])
		end
	end

	framedata.PrintClear = function()
		_print = {}
		_print_last = nil
		_print_count = 1
		_print_start = 1
	end

	framedata.Pack = function(...)
		return { n = select("#", ...), ... }
	end

	framedata.Unpack = function(t, i, j)
		if type(t) ~= "table" then return end
		return unpack(t, i or 1, j or t.n or #t)
	end

	function table.find(table, key)
		for i, v in pairs(table) do
			if table[i] == key then
				return i
			end
		end
		return nil
	end

	function table.findall(table, key)
		local r = {}
		for i, v in pairs(table) do
			if table[i] == key then
				r[#r+1] = i
			end
		end
		return r
	end

	function table.clone(t)
		if type(t) == "table" then
			local result = {}
			for key, value in pairs(t) do
				if type(value) == "table" then
					result[key] = table.clone(value)
				else
					result[key] = value
				end
			end
			return result
		else
			return t
		end
	end

	function table.merge(t1, t2)
		local result = table.clone(t1)
		for key, value in pairs(t2) do
			if type(value) == "table" and type(result[key]) == "table" then
				result[key] = table.merge(result[key], value)
			elseif value ~= nil then
				result[key] = value
			end
		end
		return result
	end

	function table.mergeself(t1, t2)
		for key, value in pairs(t2) do
			if type(value) == "table" and type(t1[key]) == "table" then
				t1[key] = table.mergeself(t1[key], value)
			elseif value ~= nil then
				t1[key] = value
			end
		end
		return t1
	end

	function table.match(t1, t2, seen)
		if t1 == t2 then return true end
		if type(t1) ~= "table" or type(t2) ~= "table" then return false end
		seen = seen or {}
		if seen[t1] and seen[t1][t2] then return true end
		seen[t1] = seen[t1] or {}
		seen[t1][t2] = true

		for k, v1 in pairs(t1) do
			local v2 = t2[k]
			if v2 == nil or not table.match(v1, v2, seen) then
				return false
			end
		end
		for k in pairs(t2) do
			if t1[k] == nil then
				return false
			end
		end
		return true
	end

	local utf8offset=require("utf8").offset
	local select = select
	string.ulen = require("utf8").len

	string._sub = string.sub

	function string.sub(s, start_in_chars, ...)
		local start_in_bytes = utf8offset(s, start_in_chars)
		if start_in_bytes == nil then
			start_in_bytes = #s + 1
			if start_in_chars < 0 then
				start_in_bytes = -start_in_bytes
			end
		end

		if select('#', ...) == 0 then
			return string._sub(s, start_in_bytes)
		end

		local end_in_chars = ...
		if end_in_chars == -1 then
			return string._sub(s, start_in_bytes)
		end

		local end_in_bytes = utf8offset(s, end_in_chars + 1)
		if end_in_bytes == nil then
			end_in_bytes = #s + 1
			if end_in_chars < 0 then
				end_in_bytes = -end_in_bytes
			end
		end
		return string._sub(s, start_in_bytes, end_in_bytes - 1)
	end

	function string.split(str, separator)
		local result = {}
		for part in str:gmatch("([^"..separator.."]+)") do
			table.insert(result, part)
		end
		return result
	end

--System Functions

	local _luahooks = {}
	local _luareqd = {}

	local function wrapAPI(fn)
		return function(...)
			return fn(...)
		end
	end

	local function nameCheck(name)
		if type(name) ~= "string" then return true end

		local clean = name:gsub("\\", "/"):gsub("%z", "")

		local parts = {}
		for part in clean:gmatch("[^/]+") do
			if part == ".." then
				if #parts > 0 then
					table.remove(parts)
				else
					return true
				end
			elseif part ~= "." and part ~= "" then
				local normalized = part:lower():gsub("[%.%s]+$", "")
				if normalized == "" then return true end
				table.insert(parts, normalized)
			end
		end

		local first = parts[1]
		if not first then return true end

		if first == "discord-rpc.dll"
		or first == "modules"
		or first == "main.lua"
		or first == "conf.lua" then
			return true
		end

		return false
	end

	local function getSystemLanguage()
		local ok, lang = pcall(function()
			local ffi = require("ffi")
			ffi.cdef[[
				typedef struct { const char *language; const char *country; } SDL_Locale;
				SDL_Locale * SDL_GetPreferredLocales(void);
				void SDL_free(void *mem);
			]]

			local osName = love.system.getOS()
			local sdl = (osName == "Windows" or osName == "Android") and ffi.load("SDL2") or ffi.C

			local locales = sdl.SDL_GetPreferredLocales()
			if locales ~= nil and locales.language ~= nil then
				local result = ffi.string(locales.language):sub(1, 2):lower()
				sdl.SDL_free(locales)
				return result
			end
		end)

		if ok and lang then
			return lang
		end

		local env = os.getenv("LANG") or os.getenv("LC_ALL")
		if env and #env >= 2 then
			return env:sub(1, 2):lower()
		end

		return "en"
	end

	local function getTextDimensions(id)
		local font = _private[id]["font"]
		if not font and _private[id]["file"] then
			if #_private[id]["file"] > 1 then
				font = _private[id]["file"][id["anim.frame"] + 1]
			else
				font = _private[id]["file"][1]
			end
		end
		font = font or _private[id]["text"]:getFont()

		local str = tostring(_public[id]["text"] or "")
		local limit = _public[id]["text.limit"]

		if type(limit) == "number" then
			local _, wrapped = font:getWrap(str, limit)
			local max_w = 0
			for _, line in ipairs(wrapped) do
				max_w = math.max(max_w, font:getWidth(line))
			end
			local lines = math.max(1, #wrapped)
			return max_w, lines * font:getHeight() * font:getLineHeight()
		else
			local max_w = 0
			local lines = 0
			for line in (str .. "\n"):gmatch("(.-)\n") do
				max_w = math.max(max_w, font:getWidth(line))
				lines = lines + 1
			end
			return max_w, math.max(1, lines) * font:getHeight() * font:getLineHeight()
		end
	end

	local function collision_sorter(cand1, cand2)
		local id1, id2 = cand1[1], cand2[1]
		local h1 = (id1["_type"] == "hitbox")
		local h2 = (id2["_type"] == "hitbox")
		if h1 ~= h2 then return h2 end
		return _public[id1]["priority"] > _public[id2]["priority"]
	end

	local function candidate_sorter(cand1, cand2)
		local id1, id2 = cand1["parent"], cand2["parent"]
		local h1 = (id1["_type"] == "hitbox")
		local h2 = (id2["_type"] == "hitbox")
		if h1 ~= h2 then return h2 end
		return _public[id1]["priority"] > _public[id2]["priority"]
	end

	local function len_sorter(cand1, cand2)
		local id1, id2 = cand1["parent"], cand2["parent"]
		local h1 = (id1["_type"] == "hitbox")
		local h2 = (id2["_type"] == "hitbox")
		if h1 ~= h2 then return h2 end
		local l1 = _private[id1]["sortlen"]
		local l2 = _private[id2]["sortlen"]
		if approx(l1 - l2) ~= 0 then return l1 > l2 end
		return _public[id1]["priority"] > _public[id2]["priority"]
	end

	local _cbuffer = {}

	local function cget(sx, sy)
		if not _cbuffer[sx] then
			_cbuffer[sx] = {}
		end
		if not _cbuffer[sx][sy] then
			_cbuffer[sx][sy] = HC.rectangle(0, 0, sx, sy)
		end
		return _cbuffer[sx][sy]
	end

	local function getPoints(id)
		local s = _public[id]["shape"]
		if s == "rectangle" then
			local x, y = _public[id]["x"], _public[id]["y"]
			local sx = _public[id]["size.x"] * 16
			local sy = _public[id]["size.y"] * 16
			local a  = _public[id]["angle"]
			local ca, sa = math.cos(a), math.sin(a)

			return {
				{x - sx * ca + sy * sa, y - sx * sa - sy * ca},
				{x + sx * ca + sy * sa, y + sx * sa - sy * ca},
				{x + sx * ca - sy * sa, y + sx * sa + sy * ca},
				{x - sx * ca - sy * sa, y - sx * sa + sy * ca}
			}
		elseif type(s) == "table" then
			local x, y = _public[id]["x"], _public[id]["y"]
			local sx = _public[id]["size.x"]
			local sy = _public[id]["size.y"]
			local a  = _public[id]["angle"]
			local ca, sa = math.cos(a), math.sin(a)
			local points = {}
			for i = 1, #s - 1, 2 do
				local lx = s[i] * sx
				local ly = s[i + 1] * sy
				points[#points + 1] = {
					x + lx * ca - ly * sa,
					y + lx * sa + ly * ca
				}
			end
			return points
		end
	end

	local function getfilename(oname)
		local name
		if external then
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				local data = lfs.attributes(name)
				if data and data.mode == "file" then
					return name
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath .. oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					local data = lfs.attributes(name)
					if data and data.mode == "file" then
						return name
					end
				end
			end
			return
		else
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				if love.filesystem.getInfo(name) then
					return name
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath..oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					if love.filesystem.getInfo(name) then
						return name
					end
				end
			end
			return nil
		end
	end

	local function tofullpath(path)
		if not path then return nil end
		if string.sub(path, 1, 1) == "/" then
			return path
		end
		return "/" .. path
	end

	local function loadImageName(filePath)
		if external then
			local f = io.open( filePath, "rb" )
			if f then
				local data = f:read( "*all" )
				f:close()
				if data then
					return filePath
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return filePath
			end
		end
	end

	local function loadImage(filePath)
		if external then
			local f = io.open( filePath, "rb" )
			if f then
				local data = f:read( "*all" )
				f:close()
				if data then
					data = love.filesystem.newFileData( data, filePath )
					data = love.image.newImageData( data )
					local image = love.graphics.newImage( data )
					return image
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return love.graphics.newImage(filePath)
			end
		end
	end

	local function loadVideo(filePath)
		if external then
			if love.filesystem.getInfo(filePath) then
				return love.graphics.newVideo(filePath)
			end
			local f = io.open(filePath, "rb")
			if f then
				local data = f:read("*all")
				f:close()
				if data then
					love.filesystem.createDirectory("_vidcache")
					local cache_name = "_vidcache/" .. filePath:gsub("[^%w%.%-_]", "_")
					if love.filesystem.write(cache_name, data) then
						return love.graphics.newVideo(cache_name)
					end
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return love.graphics.newVideo(filePath)
			end
		end
	end

	local function clearVideoCache()
		if love.filesystem.getInfo("_vidcache") then
			for _, file in ipairs(love.filesystem.getDirectoryItems("_vidcache")) do
				love.filesystem.remove("_vidcache/" .. file)
			end
			love.filesystem.remove("_vidcache")
		end
	end

	local function loadFont(filePath, size)
		if external then
			local f = io.open(filePath, "rb")
			if f then
				local data = f:read("*all")
				f:close()
				if data then
					data = love.filesystem.newFileData(data, filePath)
					return love.graphics.newFont(data, size)
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return love.graphics.newFont(filePath, size)
			end
		end
	end

	local function loadImageFont(filePath, chars)
		if external then
			local f = io.open( filePath, "rb" )
			if f then
				local data = f:read( "*all" )
				f:close()
				if data then
					data = love.filesystem.newFileData( data, filePath )
					data = love.image.newImageData( data )
					local image = love.graphics.newImageFont( data, chars )
					return image
				end
			end
			return nil
		else
			if love.filesystem.getInfo(filePath) then
				return love.graphics.newImageFont(filePath, chars)
			end
		end
	end

	local function loadSound(filePath)
		if external then
			local f = io.open( filePath, "rb" )
			if f then
				local data = f:read( "*all" )
				f:close()
				if data then
					data = love.filesystem.newFileData( data, filePath )
					data = love.sound.newSoundData( data )
					return data
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return love.sound.newSoundData(filePath)
			end
		end
	end

	local function loadStream(filePath)
		if external then
			local f = io.open( filePath, "rb" )
			if f then
				local data = f:read( "*all" )
				f:close()
				if data then
					data = love.filesystem.newFileData( data, filePath )
					data = love.sound.newDecoder( data )
					return data
				end
			end
		else
			if love.filesystem.getInfo(filePath) then
				return love.sound.newDecoder(filePath)
			end
		end
	end

	local function peakAmplitude(sounddata)
		local peak_amp = 0
		for t = 0,sounddata:getSampleCount()-1 do
			local amp = Abs(sounddata:getSample(t))
			peak_amp = math.max(peak_amp, amp)
		end
		return peak_amp
	end

	local _audio_effects_supported = love.audio.isEffectsSupported and love.audio.isEffectsSupported() or false
	local _audio_effect_cache = {}
	local _audio_effect_count = 0
	local _source_effects = setmetatable({}, { __mode = "k" })

	local function getEffectKey(tbl)
		if type(tbl) ~= "table" or not tbl.type then return nil end
		local keys = {}
		for k in pairs(tbl) do
			if k ~= "filter" then
				keys[#keys + 1] = tostring(k)
			end
		end
		table.sort(keys)
		local parts = {}
		for _, k in ipairs(keys) do
			parts[#parts + 1] = k .. "=" .. tostring(tbl[k])
		end
		if type(tbl.filter) == "table" then
			local fkeys = {}
			for k in pairs(tbl.filter) do fkeys[#fkeys + 1] = tostring(k) end
			table.sort(fkeys)
			for _, k in ipairs(fkeys) do
				parts[#parts + 1] = "f." .. k .. "=" .. tostring(tbl.filter[k])
			end
		end
		return table.concat(parts, ";")
	end

	local function resolveAudioEffect(tbl)
		if not _audio_effects_supported or type(tbl) ~= "table" or not tbl.type then return nil end
		local key = getEffectKey(tbl)
		if not key then return nil end

		local eff_name = _audio_effect_cache[key]
		if not eff_name then
			if _audio_effect_count >= 60 then
				return nil
			end
			_audio_effect_count = _audio_effect_count + 1
			eff_name = "_ce_eff_" .. _audio_effect_count
			local settings = {}
			for k, v in pairs(tbl) do
				if k ~= "filter" then
					settings[k] = v
				end
			end
			local ok, err = pcall(love.audio.setEffect, eff_name, settings)
			if not ok then
				Print("AUDIO EFFECT ERROR:", eff_name, err)
				_audio_effect_count = _audio_effect_count - 1
				return nil
			end
			_audio_effect_cache[key] = eff_name
		end
		return eff_name, tbl.filter
	end

	local function ensureChannel(ch_id)
		if ch_id == nil or ch_id == "" then return nil end
		ch_id = tostring(ch_id)
		if not _channel[ch_id] then
			_channel[ch_id] = {
				["active"] = true,
				["volume"] = 1,
				["pitch"] = 1,
				["attenuation.ref"] = 1,
				["attenuation.max"] = 1,
				["x"] = 0,
				["y"] = 0,
				["z"] = 0,
				["angle.x"] = 0,
				["angle.y"] = 0,
				["angle.z"] = 0
			}
		end
		return _channel[ch_id]
	end

	local function applySourceEffects(source, public, channel)
		if not _audio_effects_supported then return end

		local state = _source_effects[source]
		if not state then
			state = { effects = {}, filter_key = nil }
			_source_effects[source] = state
		end

		local queue = {}
		if channel then
			for i = 0, 3 do
				local slot = channel["e" .. i]
				if type(slot) == "table" and slot.type then
					queue[#queue + 1] = slot
				end
			end
		end
		if public then
			for i = 0, 3 do
				local slot = public["e" .. i]
				if type(slot) == "table" and slot.type then
					queue[#queue + 1] = slot
				end
			end
		end

		local start_idx = math.max(1, #queue - 3)
		local active_names = {}
		local active_filters = {}

		for i = start_idx, #queue do
			local name, send_filter = resolveAudioEffect(queue[i])
			if name then
				active_names[name] = true
				active_filters[name] = send_filter or false
			end
		end

		for prev_name in pairs(state.effects) do
			if not active_names[prev_name] then
				pcall(source.setEffect, source, prev_name, false)
				state.effects[prev_name] = nil
			end
		end

		for name, send_filter in pairs(active_filters) do
			local fkey = send_filter and getEffectKey(send_filter) or "none"
			if state.effects[name] ~= fkey then
				if send_filter then
					pcall(source.setEffect, source, name, send_filter)
				else
					pcall(source.setEffect, source, name, true)
				end
				state.effects[name] = fkey
			end
		end

		local flt = (public and public["filter"]) or (channel and channel["filter"])
		local new_fkey = (type(flt) == "table" and flt.type) and getEffectKey(flt) or nil
		if state.filter_key ~= new_fkey then
			if new_fkey then
				pcall(source.setFilter, source, flt)
			else
				pcall(source.setFilter, source)
			end
			state.filter_key = new_fkey
		end
	end

	local function applyAudioProperties(source, public)
		local channel = ensureChannel(public["channel"])
		local ch_vol = (channel and channel["volume"]) or 1
		local ch_pitch = (channel and channel["pitch"]) or 1

		source:setVolume((public["volume"] or 1) * ch_vol * volume)
		source:setPitch((public["pitch"] or 1) * ch_pitch)

		if source:getChannelCount() == 1 then
			if public["x"] or public["y"] or public["z"] then
				local obj_x = public["x"] or 0
				local obj_y = public["y"] or 0
				local obj_z = public["z"] or 640

				local ch_x = (channel and channel["x"]) or 0
				local ch_y = (channel and channel["y"]) or 0
				local ch_z = (channel and channel["z"]) or 0
				local ch_att_ref = (channel and channel["attenuation.ref"]) or 1
				local ch_att_max = (channel and channel["attenuation.max"]) or 1

				local rx = obj_x - ch_x
				local ry = obj_y - ch_y
				local rz = obj_z - ch_z

				local final_x, final_y, final_z = rx, ry, rz

				local ang_x = (channel and channel["angle.x"]) or 0
				if ang_x ~= 0 then
					local cos_p, sin_p = math.cos(ang_x), math.sin(ang_x)
					local dy, dz = final_y, final_z
					final_y = dy * cos_p - dz * sin_p
					final_z = dy * sin_p + dz * cos_p
				end

				local ang_y = (channel and channel["angle.y"]) or 0
				if ang_y ~= 0 then
					local cos_y, sin_y = math.cos(ang_y), math.sin(ang_y)
					local dx, dz = final_x, final_z
					final_x = dx * cos_y + dz * sin_y
					final_z = -dx * sin_y + dz * cos_y
				end

				local ang_z = (channel and channel["angle.z"]) or 0
				if ang_z ~= 0 then
					local cos_r, sin_r = math.cos(ang_z), math.sin(ang_z)
					local dx, dy = final_x, final_y
					final_x = dx * cos_r - dy * sin_r
					final_y = dx * sin_r + dy * cos_r
				end

				source:setRelative(false)
				source:setAttenuationDistances(_attenuation * (public["attenuation.ref"] or 0.5) * ch_att_ref, _attenuation * (public["attenuation.max"] or 1.5) * ch_att_max)
				source:setPosition(final_x, final_y, -final_z)
			else
				source:setRelative(true)
				source:setPosition(0, 0, 0)
			end
		end

		applySourceEffects(source, public, channel)
	end

	local function sndUpdate(id, dt)
		local private, public = _private[id], _public[id]
		if private["source"] == false then
			local raw_path = getfilename(_public[id]["_file"])
			if raw_path then
				local full_path = tofullpath(raw_path)
				if id["_type"] == "stream" then
					if not buffer_stream[full_path] then
						buffer_stream[full_path] = loadStream(raw_path)
					end
					if buffer_stream[full_path] then
						private["source"] = love.audio.newSource(buffer_stream[full_path])
						private["started"] = false
					end
				else
					if not buffer_sound[full_path] then
						buffer_sound[full_path] = loadSound(raw_path)
					end
					if buffer_sound[full_path] then
						private["source"] = love.audio.newSource(buffer_sound[full_path])
						private["started"] = false
					end
				end
			else
				Print("File \"".._public[id]["_file"].."\" was not found")
			end
		end
		if private["source"] then
			local source = private["source"]
			local channel = ensureChannel(public["channel"])
			if not public["paused"] and public["active"] and (not channel or channel["active"]) then
				if private["inactivetime"] then
					private["lasttime"] = private["inactivetime"]
					source:seek(private["inactivetime"])
					private["inactivetime"] = nil
					private["started"] = false
				end

				if not private["started"] then
					applyAudioProperties(source, public)
					source:play()
					private["started"] = true
					private["lasttime"] = source:tell()
				elseif not source:isPlaying() then
					if public["loops"] == 1 then
						Destroy(id)
						return
					else
						source:seek(0)
						private["lasttime"] = 0
						if public["loops"] > 1 then
							public["loops"] = public["loops"] - 1
						end
						applyAudioProperties(source, public)
						source:play()
					end
				else
					private["lasttime"] = source:tell()
					applyAudioProperties(source, public)
				end
			else
				if not private["inactivetime"] then
					private["inactivetime"] = source:tell()
				end
				if source:isPlaying() then
					source:stop()
				end
				private["started"] = false
			end
		else
			Destroy(id)
		end
	end

	local function getLayerTable(l)
		if type(l) == "table" and l["_type"] == "sublayer" then
			return _private[l] and _private[l]["instances"]
		end
		return _layer[l]
	end

	local function getLayerProps(l)
		if type(l) == "table" and l["_type"] == "sublayer" then
			return _public[l]
		end
		return _layer[l]
	end

	local function syncSublayerCanvas(sub, c)
		local sub_priv = _private[sub]
		local cam_pub = _public[c]
		if not sub_priv or not cam_pub then return end

		local cw = cam_pub["scale.x"] + cam_pub["padding"] * 2
		local ch = cam_pub["scale.y"] + cam_pub["padding"] * 2

		sub_priv["canvases"] = sub_priv["canvases"] or {}
		sub_priv["canvases.alt"] = sub_priv["canvases.alt"] or {}
		local entry = sub_priv["canvases"][c]
		local entry_alt = sub_priv["canvases.alt"][c]

		if not entry or not entry_alt or entry.w ~= cw or entry.h ~= ch then
			if entry and entry.canvas then
				entry.canvas:release()
			end
			if entry_alt and entry_alt.canvas then
				entry_alt.canvas:release()
			end
			if cam_pub["antialiasing"] then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			sub_priv["canvases"][c] = {
				canvas = love.graphics.newCanvas(cw, ch),
				w = cw,
				h = ch
			}
			sub_priv["canvases.alt"][c] = {
				canvas = love.graphics.newCanvas(cw, ch),
				w = cw,
				h = ch
			}
		end
		return sub_priv["canvases"][c].canvas, sub_priv["canvases.alt"][c].canvas
	end

	local function updateSublayersForCamera(c)
		if not _instance["sublayer"] then return end
		for _, sub in pairs(_instance["sublayer"]) do
			syncSublayerCanvas(sub, c)
		end
	end

	local function removeCameraFromSublayers(c)
		if not _instance["sublayer"] then return end
		for _, sub in pairs(_instance["sublayer"]) do
			local sub_priv = _private[sub]
			if sub_priv then
				if sub_priv["canvases"] and sub_priv["canvases"][c] then
					if sub_priv["canvases"][c].canvas then
						sub_priv["canvases"][c].canvas:release()
					end
					sub_priv["canvases"][c] = nil
				end
				if sub_priv["canvases.alt"] and sub_priv["canvases.alt"][c] then
					if sub_priv["canvases.alt"][c].canvas then
						sub_priv["canvases.alt"][c].canvas:release()
					end
					sub_priv["canvases.alt"][c] = nil
				end
			end
		end
	end

	local function updateorders(l)
		local list = getLayerTable(l)
		if not list then return end
		for i, id in ipairs(list) do
			_public[id]["order"] = i
		end
	end

	local function setOrder(id, pos)
		if type(id) ~= "table" or not rawget(id, "_type") then _raw = false return end
		local l = _public[id] and _public[id]["layer"]
		local list = l and getLayerTable(l)
		if not list then _raw = false return end

		local idx = table.find(list, id)
		if not idx then _raw = false return end

		local prev = _public[id]["order"]
		local target = pos or #list
		if idx == target then _raw = false return end

		table.remove(list, idx)
		table.insert(list, target, id)
		updateorders(l)

		if not _raw then
			_CE.OnVarSet(id, "order", _public[id]["order"], prev)
		end
		_raw = false
	end

	local function updateshape(id)
		if id["_type"] == "platform" then
			local shape = _private[id]["shape"]
			HC.remove(shape)
			shape = HC.polygon(
				0 - _public[id]["size.x"] * 16, 0,
				_public[id]["size.x"] * 16, 0,
				0, _public[id]["size.x"] * 2
			)
			shape["parent"] = id
			_private[id]["shape"] = shape
			_private[id]["shape.scale.x"] = 32
			local angle, offset_x, offset_y = _public[id]["angle"], shape:center()
			_private[id]["offset.x"] = offset_x
			_private[id]["offset.y"] = offset_y
			local cx, cy, r = shape:outcircle()
			_private[id]["radius"] = r
			shape:moveTo(
				_public[id]["x"] - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
				_public[id]["y"] + math.sin(angle) * offset_x + math.cos(angle) * offset_y
			)
			shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
		else
			local s = _public[id]["shape"]
			if s == "rectangle" then
				local shape = _private[id]["shape"]
				HC.remove(shape)
				shape = HC.rectangle(
					0 - _public[id]["size.x"] * 16, 
					0 - _public[id]["size.y"] * 16, 
					_public[id]["size.x"] * 32, 
					_public[id]["size.y"] * 32
				)
				shape["parent"] = id
				_private[id]["shape"] = shape
				_private[id]["shape.scale.x"] = 32
				_private[id]["shape.scale.y"] = 32
				_private[id]["offset.x"] = 0
				_private[id]["offset.y"] = 0
				local angle = _public[id]["angle"]
				local cx, cy, r = shape:outcircle()
				_private[id]["radius"] = r
				shape:moveTo(_public[id]["x"], _public[id]["y"])
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
			elseif s == "circle" then
				local shape = _private[id]["shape"]
				HC.remove(shape)
				shape = HC.circle(
					0, 
					0, 
					_public[id]["size.x"] * 16
				)
				shape["parent"] = id
				local angle = _public[id]["angle"]
				shape:moveTo(_public[id]["x"], _public[id]["y"])
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
				_private[id]["shape"] = shape
				_private[id]["shape.scale.x"] = 32
				_private[id]["shape.scale.y"] = 32
				_private[id]["offset.x"] = 0
				_private[id]["offset.y"] = 0
				_private[id]["radius"] = _public[id]["size.x"] * 16
			elseif type(s) == "table" and #s >= 6 then
				local shape = _private[id]["shape"]
				HC.remove(shape)
				local sx = _public[id]["size.x"]
				local sy = _public[id]["size.y"]
				local scaled = {}
				local min_x, max_x = math.huge, -math.huge
				local min_y, max_y = math.huge, -math.huge
				for i = 1, #s - 1, 2 do
					local vx = s[i] * sx
					local vy = s[i + 1] * sy
					scaled[#scaled + 1] = vx
					scaled[#scaled + 1] = vy
					if s[i] < min_x then min_x = s[i] end
					if s[i] > max_x then max_x = s[i] end
					if s[i + 1] < min_y then min_y = s[i + 1] end
					if s[i + 1] > max_y then max_y = s[i + 1] end
				end
				shape = HC.polygon(unpack(scaled))
				shape["parent"] = id
				local cx, cy = shape:center()
				local offset_x = -cx
				local offset_y = -cy
				_private[id]["shape"] = shape
				_private[id]["shape.scale.x"] = math.max(1, max_x - min_x)
				_private[id]["shape.scale.y"] = math.max(1, max_y - min_y)
				_private[id]["offset.x"] = offset_x
				_private[id]["offset.y"] = offset_y
				local _, _, r = shape:outcircle()
				_private[id]["radius"] = r
				local angle = _public[id]["angle"]
				shape:moveTo(
					_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
					_public[id]["y"] + math.sin(angle) * offset_x - math.cos(angle) * offset_y
				)
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
			end
		end
	end

	local function setPublicValue(id, property, value)
		local prev = _public[id][property]
		local is_tbl_val = type(value) == "table"
		local is_tbl_prev = type(prev) == "table"

		if is_tbl_val and is_tbl_prev then
			if table.match(prev, value) then
				_raw = false
				return false
			end
		elseif prev == value then
			_raw = false
			return false
		end

		_public[id][property] = is_tbl_val and table.clone(value) or value

		if not _raw then
			local cb_val = is_tbl_val and table.clone(value) or value
			local cb_prev = is_tbl_prev and table.clone(prev) or prev
			_CE.OnVarSet(id, property, cb_val, cb_prev)
		end
		_raw = false
		return true
	end

	local function setInstanceShape(id, value)
		local prev = _public[id]["shape"]
		local next_val

		if type(value) == "table" then
			if #value < 6 or #value % 2 ~= 0 then
				_raw = false
				return
			end
			next_val = {}
			for i = 1, #value do
				next_val[i] = tonumber(value[i]) or 0
			end
		elseif value == "rectangle" or value == "circle" then
			next_val = value
		else
			_raw = false
			return
		end

		if type(prev) == "table" and type(next_val) == "table" then
			if table.match(prev, next_val) then
				_raw = false
				return
			end
		elseif prev == next_val then
			_raw = false
			return
		end

		_public[id]["shape"] = type(next_val) == "table" and table.clone(next_val) or next_val
		updateshape(id)

		if not _raw then
			local cb_val = type(next_val) == "table" and table.clone(next_val) or next_val
			local cb_prev = type(prev) == "table" and table.clone(prev) or prev
			_CE.OnVarSet(id, "shape", cb_val, cb_prev)
		end
		_raw = false
	end

	local function loadFrameSequence(raw_path, loader, ...)
		local p_len = #raw_path
		if string.sub(raw_path, p_len - 4, p_len - 3) == "0." then
			local frames = {}
			local prefix = string.sub(raw_path, 1, p_len - 5)
			local ext = string.sub(raw_path, p_len - 3, p_len)
			local f = 0
			while FileExists("/" .. prefix .. f .. ext) do
				frames[f + 1] = loader(prefix .. f .. ext, ...)
				f = f + 1
			end
			return frames
		elseif string.sub(raw_path, p_len - 5, p_len - 4) == "0." then
			local frames = {}
			local prefix = string.sub(raw_path, 1, p_len - 6)
			local ext = string.sub(raw_path, p_len - 4, p_len)
			local f = 0
			while FileExists("/" .. prefix .. f .. ext) do
				frames[f + 1] = loader(prefix .. f .. ext, ...)
				f = f + 1
			end
			return frames
		end
		return {loader(raw_path, ...)}
	end

	local function updateMotifWrap(id)
		local priv = _private[id]
		local pub = _public[id]
		if not priv or not pub or not pub["_file"] then return end
		local wx = pub["wrap.x"] and "repeat" or "clampzero"
		local wy = pub["wrap.y"] and "repeat" or "clampzero"
		local buf_key = pub["_file"] .. "|" .. wx .. "|" .. wy
		if priv["_buf_key"] == buf_key then return end
		if buffer_motif[buf_key] == nil then
			local raw_path = string.sub(pub["_file"], 2)
			local frames = loadFrameSequence(raw_path, loadImage)
			for _, img in ipairs(frames) do
				img:setWrap(wx, wy)
			end
			buffer_motif[buf_key] = frames
		end
		priv["file"] = buffer_motif[buf_key]
		priv["_buf_key"] = buf_key
	end

	local function updateBlankShape(id)
		local s = _public[id]["shape"]
		_private[id]["line_points"] = nil
		if s == "rectangle" or s == "circle" then
			_private[id]["shape.scale.x"] = 32
			_private[id]["shape.scale.y"] = 32
		elseif type(s) == "table" then
			local is_line = (s[1] == "line")
			local start_idx = is_line and 2 or 1
			local min_len = is_line and 5 or 6
			if #s >= min_len then
				local min_x, max_x = math.huge, -math.huge
				local min_y, max_y = math.huge, -math.huge
				local pts = is_line and {} or nil
				for i = start_idx, #s - 1, 2 do
					local vx, vy = s[i], s[i + 1]
					if vx < min_x then min_x = vx end
					if vx > max_x then max_x = vx end
					if vy < min_y then min_y = vy end
					if vy > max_y then max_y = vy end
					if pts then
						pts[#pts + 1] = vx
						pts[#pts + 1] = vy
					end
				end
				_private[id]["line_points"] = pts
				_private[id]["shape.scale.x"] = math.max(1, max_x - min_x)
				_private[id]["shape.scale.y"] = math.max(1, max_y - min_y)
			end
		end
		local sx = math.abs(_public[id]["size.x"]) * _private[id]["shape.scale.x"]
		local sy = math.abs(_public[id]["size.y"]) * _private[id]["shape.scale.y"]
		_private[id]["renderzone"] = sx + sy + (_public[id]["line.width"] or 0) * 2
	end

	local function rebuildCameraCanvases(id)
		local priv = _private[id]
		local pub = _public[id]
		local keys = { "canvas.main", "canvas.layer", "canvas.shader", "canvas.main.alt", "canvas.layer.alt", "canvas.shader.alt", "canvas.temp" }
		for _, k in ipairs(keys) do
			if priv[k] then priv[k]:release() end
		end
		if priv["quad"] then priv["quad"]:release() end

		if pub["antialiasing"] then
			love.graphics.setDefaultFilter("linear", "linear", 1)
		else
			love.graphics.setDefaultFilter("nearest", "nearest", 0)
		end

		local cw = pub["scale.x"] + pub["padding"] * 2
		local ch = pub["scale.y"] + pub["padding"] * 2
		for _, k in ipairs(keys) do
			priv[k] = love.graphics.newCanvas(cw, ch)
		end
		priv["quad"] = love.graphics.newQuad(pub["padding"], pub["padding"], pub["scale.x"], pub["scale.y"], cw, ch)
		updateSublayersForCamera(id)
	end

	local function syncAnimActiveState(id)
		local priv = _private[id]
		if not priv then return end
		if id["active"] then
			if priv["inactivetime"] then
				priv["activetime"] = (priv["activetime"] or 0) + (apptimer - priv["inactivetime"])
				priv["inactivetime"] = nil
			end
		else
			if not priv["inactivetime"] then
				priv["inactivetime"] = apptimer
			end
		end
	end

	local specialvalues = {
		["camera"] = {
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["color"] = true,
			["bg.color"] = true,
			["meta.size"] = true,
			["meta.angle"] = true,
			["antialiasing"] = true,
			["padding"] = true,
			["Project"] = true,
			["Destroy"] = true
		},
		["image"] = {
			["active"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["color"] = true,
			["anim.time"] = true,
			["anim.speed"] = true,
			["anim.delay"] = true,
			["anim.length"] = true,
			["anim.frame"] = true,
			["layer"] = true,
			["order"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true,
			["FileLoad"] = true
		},
		["text"] = {
			["active"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["color"] = true,
			["anim.time"] = true,
			["anim.speed"] = true,
			["anim.delay"] = true,
			["anim.length"] = true,
			["anim.frame"] = true,
			["text"] = true,
			["text.limit"] = true,
			["text.align"] = true,
			["layer"] = true,
			["order"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true,
			["FileLoad"] = true
		},
		["anim"] = {
			["active"] = true,
			["size"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["color"] = true,
			["anim.time"] = true,
			["anim.speed"] = true,
			["anim.delay"] = true,
			["anim.length"] = true,
			["anim.name"] = true,
			["anim.entity"] = true,
			["anim.loops"] = true,
			["layer"] = true,
			["order"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true,
			["FileLoad"] = true,
			["Exists"] = true,
			["SetOverrides"] = true,
			["GetOverrides"] = true
		},
		["motif"] = {
			["active"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["view.size"] = true,
			["view.size.x"] = true,
			["view.size.y"] = true,
			["view.scale"] = true,
			["view.scale.x"] = true,
			["view.scale.y"] = true,
			["view.angle"] = true,
			["view.flip.x"] = true,
			["view.flip.y"] = true,
			["wrap.x"] = true,
			["wrap.y"] = true,
			["color"] = true,
			["anim.time"] = true,
			["anim.speed"] = true,
			["anim.delay"] = true,
			["anim.length"] = true,
			["anim.frame"] = true,
			["layer"] = true,
			["order"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true,
			["FileLoad"] = true
		},
		["primitive"] = {
			["active"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["color"] = true,
			["line.color"] = true,
			["line.width"] = true,
			["shape"] = true,
			["layer"] = true,
			["order"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true
		},
		["video"] = {
			["active"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["flip.x"] = true,
			["flip.y"] = true,
			["color"] = true,
			["layer"] = true,
			["order"] = true,
			["loop"] = true,
			["playing"] = true,
			["time"] = true,
			["length"] = true,
			["channel"] = true,
			["ToFront"] = true,
			["ToBack"] = true,
			["Destroy"] = true,
			["FileLoad"] = true,
		},
		["shader"] = {
			["FileLoad"] = true,
			["Destroy"] = true
		},
		["sublayer"] = {
			["active"] = true,
			["color"] = true,
			["bg.color"] = true,
			["Destroy"] = true
		},
		["ini"] = {
			["Set"] = true,
			["Get"] = true,
			["GetStr"] = true,
			["GetNum"] = true,
			["GetBool"] = true,
			["Remove"] = true,
			["Count"] = true,
			["List"] = true,
			["Exists"] = true,
			["FileSave"] = true,
			["FileLoad"] = true,
			["Destroy"] = true
		},
		["json"] = {
			["Set"] = true,
			["Get"] = true,
			["Remove"] = true,
			["Count"] = true,
			["List"] = true,
			["Exists"] = true,
			["FileSave"] = true,
			["FileLoad"] = true,
			["Destroy"] = true
		},
		["sound"] = {
			["active"] = true,
			["time"] = true,
			["length"] = true,
			["channel"] = true,
			["Destroy"] = true
		},
		["hitbox"] = {
			["active"] = true,
			["x"] = true,
			["y"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["vela"] = true,
			["angle"] = true,
			["shape"] = true,
			["Move"] = true,
			["GetMoveShift"] = true,
			["Destroy"] = true
		},
		["entity"] = {
			["active"] = true,
			["x"] = true,
			["y"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["vela"] = true,
			["angle"] = true,
			["shape"] = true,
			["Move"] = true,
			["GetMoveShift"] = true,
			["Destroy"] = true
		},
		["collisionbox"] = {
			["active"] = true,
			["x"] = true,
			["y"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["shape"] = true,
			["Move"] = true,
			["GetMoveShift"] = true,
			["Destroy"] = true
		},
		["platform"] = {
			["active"] = true,
			["x"] = true,
			["y"] = true,
			["size"] = true,
			["size.x"] = true,
			["size.y"] = true,
			["scale"] = true,
			["scale.x"] = true,
			["scale.y"] = true,
			["angle"] = true,
			["Move"] = true,
			["GetMoveShift"] = true,
			["Destroy"] = true
		}
	}

	local instance_metatables = {
		["camera"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["camera"][property] then
					if property == "_i" or property == "_type" then
						return rawget(id, property)
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "bg.color" then
						return RgbToHex(_public[id]["bg.color.r"], _public[id]["bg.color.g"], _public[id]["bg.color.b"], _public[id]["bg.alpha"])
					elseif property == "angle"
					or property == "meta.angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "Project" then
						return _CE["CameraProject"]
					elseif property == "Destroy" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["camera"][property] then
					if property == "scale" then
						id["scale.x"] = value
						id["scale.y"] = value
						return
					elseif property == "scale.x" 
					or property == "scale.y" then
						local prev = _public[id][property]
						if Ceil(prev) == Ceil(value) then _raw = false return end
						_public[id][property] = value
						rebuildCameraCanvases(id)
						updateSublayersForCamera(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle"
					or property == "meta.angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "meta.size" then
						id["meta.size.x"] = value
						id["meta.size.y"] = value
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "bg.color" then
						local r, g, b, a = HexToRgb(value)
						id["bg.color.r"] = r or id["bg.color.r"]
						id["bg.color.g"] = g or id["bg.color.g"]
						id["bg.color.b"] = b or id["bg.color.b"]
						id["bg.alpha"] = a or id["bg.alpha"]
						return
					elseif property == "antialiasing"
					or property == "padding" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						if _public[id]["antialiasing"] then
							love.graphics.setDefaultFilter("linear", "linear", 1)
						else
							love.graphics.setDefaultFilter("nearest", "nearest", 0)
						end
						rebuildCameraCanvases(id)
						updateSublayersForCamera(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["image"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["image"][property] then
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "scale.x"
					or property == "scale" then
						local file = _private[id]["file"][id["anim.frame"] + 1]
						return id["size.x"] * file:getPixelWidth()
					elseif property == "scale.y" then
						local file = _private[id]["file"][id["anim.frame"] + 1]
						return id["size.y"] * file:getPixelHeight()
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x"
					or property == "flip.y" then
						return _public[id][property] == -1
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "anim.time" then
						local t
						if _private[id]["anim.time"] then
							if _public[id]["anim.loops"] == 0 then
								return _private[id]["anim.time"] % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
							else
								return math.min(math.max(_private[id]["anim.time"], 0), id["anim.length"] - 1)
							end
						end
						if id["active"] then
							t = apptimer - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						else
							t = (_private[id]["inactivetime"] or apptimer) - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						end
						if _public[id]["anim.loops"] == 0 then
							return (t * _public[id]["anim.speed"]) % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
						else
							return math.min(math.max(t * _public[id]["anim.speed"], 0), id["anim.length"] - 1)
						end
					elseif property == "anim.delay" then
						if _public[id]["anim.speed"] == 0 then
							return 0
						else
							return 1/_public[id]["anim.speed"]
						end
					elseif property == "anim.length" then
						if _public[id]["anim.loops"] == 0 then
							return _public[id]["anim.end"] - _public[id]["anim.start"] + 1
						else
							return (_public[id]["anim.end"] - _public[id]["anim.start"] + 1) * _public[id]["anim.loops"]
						end
					elseif property == "anim.frame" then
						if _public[id]["anim.loops"] == 0 then
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"]))
						else
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"] / id["anim.loops"]))
						end
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				if specialvalues["image"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["scale.x"] = value
						id["scale.y"] = value
						return
					elseif property == "scale.x" then
						local file = _private[id]["file"][id["anim.frame"] + 1]
						id["size.x"] = value / file:getPixelWidth()
						return
					elseif property == "scale.y" then
						local file = _private[id]["file"][id["anim.frame"] + 1]
						id["size.y"] = value / file:getPixelHeight()
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local file = _private[id]["file"][id["anim.frame"] + 1]
						_public[id][property] = value
						_private[id]["renderzone"] = (file:getPixelWidth() + file:getPixelHeight()) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "flip.x"
					or property == "flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						if value then
							_public[id][property] = -1
						else
							_public[id][property] = 1
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "anim.time" then
						local prev = id[property]
						if prev == value then _raw = false return end
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						local speed = _public[id]["anim.speed"]
						if speed == 0 then
							_private[id]["anim.time"] = value
						else
							_private[id]["anim.starttime"] = base - a - value / speed
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.speed" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local t = id["anim.time"]
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						_public[id]["anim.speed"] = value
						if value == 0 then
							_private[id]["anim.time"] = t
						else
							_private[id]["anim.starttime"] = base - a - t / value
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.delay" then
						if value == 0 then
							id["anim.speed"] = 0
						else
							id["anim.speed"] = 1/value
						end
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						local prev_props = getLayerProps(prev)
						local next_props = getLayerProps(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						if _public[id]["active"] and prev_props and next_props then
							if prev_props["active"] and not next_props["active"] then
								_private[id]["inactivetime"] = apptimer
							elseif not prev_props["active"] and next_props["active"] then
								_private[id]["activetime"] = (_private[id]["activetime"] or 0) + (apptimer - (_private[id]["inactivetime"] or apptimer))
								_private[id]["inactivetime"] = nil
							end
						end
						updateorders(value)
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["text"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["text"][property] then
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "scale.x" 
					or property == "scale" then
						local w = getTextDimensions(id)
						return id["size.x"] * w
					elseif property == "scale.y" then
						local _, h = getTextDimensions(id)
						return id["size.y"] * h
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x"
					or property == "flip.y" then
						return _public[id][property] == -1
					elseif property == "anim.time" then
						if _private[id]["font"] then return 0 end
						local t
						if _private[id]["anim.time"] then
							if _public[id]["anim.loops"] == 0 then
								return _private[id]["anim.time"] % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
							else
								return math.min(math.max(_private[id]["anim.time"], 0), id["anim.length"] - 1)
							end
						end
						if id["active"] then
							t = apptimer - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						else
							t = (_private[id]["inactivetime"] or apptimer) - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						end
						if _public[id]["anim.loops"] == 0 then
							return (t * _public[id]["anim.speed"]) % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
						else
							return math.min(math.max(t * _public[id]["anim.speed"], 0), id["anim.length"] - 1)
						end
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "anim.delay" then
						if _private[id]["font"] or _public[id]["anim.speed"] == 0 then
							return 0
						else
							return 1/_public[id]["anim.speed"]
						end
					elseif property == "anim.length" then
						if _private[id]["font"] then return 1 end
						if _public[id]["anim.loops"] == 0 then
							return _public[id]["anim.end"] - _public[id]["anim.start"] + 1
						else
							return (_public[id]["anim.end"] - _public[id]["anim.start"] + 1) * _public[id]["anim.loops"]
						end
					elseif property == "anim.frame" then
						if _private[id]["font"] then return 0 end
						if _public[id]["anim.loops"] == 0 then
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"]))
						else
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"] / id["anim.loops"]))
						end
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				if specialvalues["text"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "scale" then
						id["scale.x"] = value
						id["scale.y"] = value
						return
					elseif property == "scale.x" then
						local w = getTextDimensions(id)
						id["size.x"] = value / w
						return
					elseif property == "scale.y" then
						local _, h = getTextDimensions(id)
						id["size.y"] = value / h
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						local w, h = getTextDimensions(id)
						_private[id]["renderzone"] = (w + h) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "flip.x"
					or property == "flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						if value then
							_public[id][property] = -1
						else
							_public[id][property] = 1
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "anim.time" then
						local prev = id[property]
						if prev == value then _raw = false return end
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						local speed = _public[id]["anim.speed"]
						if speed == 0 then
							_private[id]["anim.time"] = value
						else
							_private[id]["anim.starttime"] = base - a - value / speed
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.speed" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local t = id["anim.time"]
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						_public[id]["anim.speed"] = value
						if value == 0 then
							_private[id]["anim.time"] = t
						else
							_private[id]["anim.starttime"] = base - a - t / value
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.delay" then
						if value == 0 then
							id["anim.speed"] = 0
						else
							id["anim.speed"] = 1/value
						end
						return
					elseif property == "text"
					or property == "text.limit"
					or property == "text.align" then 
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value

						local font = _private[id]["font"] or (_private[id]["file"] and (_private[id]["file"][id["anim.frame"] + 1] or _private[id]["file"][1]))
						if font then
							_private[id]["text"]:setFont(font)
						end

						local w, h = getTextDimensions(id)

						if type(_public[id]["text.limit"]) == "number" then
							_private[id]["text"]:setf(_public[id]["text"], _public[id]["text.limit"], _public[id]["text.align"])
						else
							if _public[id]["text.align"] and w then
								_private[id]["text"]:setf(_public[id]["text"], w, _public[id]["text.align"])
							else
								_private[id]["text"]:set(_public[id]["text"])
							end
						end

						_private[id]["renderzone"] = (w + h) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))

						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						local prev_props = getLayerProps(prev)
						local next_props = getLayerProps(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						if _public[id]["active"] and prev_props and next_props then
							if prev_props["active"] and not next_props["active"] then
								_private[id]["inactivetime"] = apptimer
							elseif not prev_props["active"] and next_props["active"] then
								_private[id]["activetime"] = (_private[id]["activetime"] or 0) + (apptimer - (_private[id]["inactivetime"] or apptimer))
								_private[id]["inactivetime"] = nil
							end
						end
						updateorders(value)
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["anim"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["anim"][property] then
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "size" then
						return _public[id]["size.x"]
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x"
					or property == "flip.y" then
						return _public[id][property] == -1
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "anim.time" then
						local file = _private[id]["file"]
						if not file then return end
						local t
						if _private[id]["anim.time"] then
							if file:getCurrentAnimation().looping == "false" then
								return math.min(math.max(_private[id]["anim.time"], 0), id["anim.length"])
							else
								return _private[id]["anim.time"] % id["anim.length"]
							end
						end
						if id["active"] then
							t = apptimer - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						else
							t = (_private[id]["inactivetime"] or apptimer) - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						end
						if file:getCurrentAnimation().looping == "false" then
							return math.min(math.max((t) * _public[id]["anim.speed"], 0), id["anim.length"])
						else
							return ((t) * _public[id]["anim.speed"]) % id["anim.length"]
						end
					elseif property == "anim.delay" then
						if _public[id]["anim.speed"] == 0 then
							return 0
						else
							return 1/_public[id]["anim.speed"]
						end
					elseif property == "anim.length" then
						local file = _private[id]["file"]
						if not file then return end
						return file:getCurrentAnimation().length / 1000
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					elseif property == "Exists"
					or property == "GetOverrides"
					or property == "SetOverrides" then
						return _CE["Anim"..property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				if specialvalues["anim"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "flip.x"
					or property == "flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						if value then
							_public[id][property] = -1
						else
							_public[id][property] = 1
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "anim.time" then
						local prev = id[property]
						if prev == value then _raw = false return end
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						local speed = _public[id]["anim.speed"]
						if speed == 0 then
							_private[id]["anim.time"] = value
						else
							_private[id]["anim.starttime"] = base - a - value / speed
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.speed" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local t = id["anim.time"]
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						_public[id]["anim.speed"] = value
						if value == 0 then
							_private[id]["anim.time"] = t
						else
							_private[id]["anim.starttime"] = base - a - t / value
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.delay" then
						if value == 0 then
							id["anim.speed"] = 0
						else
							id["anim.speed"] = 1/value
						end
						return
					elseif property == "anim.name" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local file = _private[id]["file"]
						if not file then _raw = false return end
						_public[id][property] = value
						_private[id]["anim.starttime"] = apptimer
						file:setCurrentAnimationName(_public[id]["anim.name"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.entity" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local file = _private[id]["file"]
						if not file then _raw = false return end
						_public[id][property] = value
						file:setEntityName(_public[id]["anim.entity"])
						if AnimExists(id, _public[id]["anim.entity"], _public[id]["anim.name"]) then
							file:setCurrentAnimationName(_public[id]["anim.name"])
							_private[id]["anim.starttime"] = apptimer
						else
							id["anim.name"] = file:getAnimationNames()[1]
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						local prev_props = getLayerProps(prev)
						local next_props = getLayerProps(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						if _public[id]["active"] and prev_props and next_props then
							if prev_props["active"] and not next_props["active"] then
								_private[id]["inactivetime"] = apptimer
							elseif not prev_props["active"] and next_props["active"] then
								_private[id]["activetime"] = (_private[id]["activetime"] or 0) + (apptimer - (_private[id]["inactivetime"] or apptimer))
								_private[id]["inactivetime"] = nil
							end
						end
						updateorders(value)
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["motif"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["motif"][property] then
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "scale" then
						return _public[id]["scale.x"]
					elseif property == "size.x" or property == "size" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if not file then return 1 end
						return _public[id]["scale.x"] / file:getPixelWidth()
					elseif property == "size.y" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if not file then return 1 end
						return _public[id]["scale.y"] / file:getPixelHeight()
					elseif property == "view.scale.x" or property == "view.scale" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if not file then return 0 end
						return _public[id]["view.size.x"] * file:getPixelWidth()
					elseif property == "view.scale.y" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if not file then return 0 end
						return _public[id]["view.size.y"] * file:getPixelHeight()
					elseif property == "angle" or property == "view.angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x" or property == "flip.y"
					or property == "view.flip.x" or property == "view.flip.y" then
						return _public[id][property] == -1
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "anim.time" then
						local t
						if _private[id]["anim.time"] then
							if _public[id]["anim.loops"] == 0 then
								return _private[id]["anim.time"] % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
							else
								return math.min(math.max(_private[id]["anim.time"], 0), id["anim.length"] - 1)
							end
						end
						if id["active"] then
							t = apptimer - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						else
							t = (_private[id]["inactivetime"] or apptimer) - _private[id]["anim.starttime"] - (_private[id]["activetime"] or 0)
						end
						if _public[id]["anim.loops"] == 0 then
							return (t * _public[id]["anim.speed"]) % (_public[id]["anim.end"] - _public[id]["anim.start"] + 1)
						else
							return math.min(math.max(t * _public[id]["anim.speed"], 0), id["anim.length"] - 1)
						end
					elseif property == "anim.delay" then
						if _public[id]["anim.speed"] == 0 then
							return 0
						else
							return 1 / _public[id]["anim.speed"]
						end
					elseif property == "anim.length" then
						if _public[id]["anim.loops"] == 0 then
							return _public[id]["anim.end"] - _public[id]["anim.start"] + 1
						else
							return (_public[id]["anim.end"] - _public[id]["anim.start"] + 1) * _public[id]["anim.loops"]
						end
					elseif property == "anim.frame" then
						if _public[id]["anim.loops"] == 0 then
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"]))
						else
							return id["anim.start"] + Floor(id["anim.time"] % (id["anim.length"] / id["anim.loops"]))
						end
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				if specialvalues["motif"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["scale.x"] = value
						id["scale.y"] = value
						return
					elseif property == "scale.x" or property == "scale.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						_private[id]["renderzone"] = math.abs(_public[id]["scale.x"]) + math.abs(_public[id]["scale.y"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if file then id["scale.x"] = value * file:getPixelWidth() end
						return
					elseif property == "size.y" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if file then id["scale.y"] = value * file:getPixelHeight() end
						return
					elseif property == "view.size" then
						id["view.size.x"] = value
						id["view.size.y"] = value
						return
					elseif property == "view.scale" then
						id["view.scale.x"] = value
						id["view.scale.y"] = value
						return
					elseif property == "view.scale.x" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if file then id["view.size.x"] = value / file:getPixelWidth() end
						return
					elseif property == "view.scale.y" then
						local file = _private[id]["file"] and _private[id]["file"][id["anim.frame"] + 1]
						if file then id["view.size.y"] = value / file:getPixelHeight() end
						return
					elseif property == "angle" or property == "view.angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "flip.x" or property == "flip.y"
					or property == "view.flip.x" or property == "view.flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = value and -1 or 1
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "wrap.x" or property == "wrap.y" then
						local prev = _public[id][property]
						local bval = value and true or false
						if prev == bval then _raw = false return end
						_public[id][property] = bval
						updateMotifWrap(id)
						if not _raw then
							_CE.OnVarSet(id, property, bval, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "anim.time" then
						local prev = id[property]
						if prev == value then _raw = false return end
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						local speed = _public[id]["anim.speed"]
						if speed == 0 then
							_private[id]["anim.time"] = value
						else
							_private[id]["anim.starttime"] = base - a - value / speed
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.speed" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local t = id["anim.time"]
						local a = _private[id]["activetime"] or 0
						local base = _private[id]["inactivetime"] or apptimer
						_public[id]["anim.speed"] = value
						if value == 0 then
							_private[id]["anim.time"] = t
						else
							_private[id]["anim.starttime"] = base - a - t / value
							_private[id]["anim.time"] = nil
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "anim.delay" then
						if value == 0 then
							id["anim.speed"] = 0
						else
							id["anim.speed"] = 1 / value
						end
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						local prev_props = getLayerProps(prev)
						local next_props = getLayerProps(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						if _public[id]["active"] and prev_props and next_props then
							if prev_props["active"] and not next_props["active"] then
								_private[id]["inactivetime"] = apptimer
							elseif not prev_props["active"] and next_props["active"] then
								_private[id]["activetime"] = (_private[id]["activetime"] or 0) + (apptimer - (_private[id]["inactivetime"] or apptimer))
								_private[id]["inactivetime"] = nil
							end
						end
						updateorders(value)
						syncAnimActiveState(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["primitive"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["primitive"][property] then
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "scale.x" or property == "scale" then
						return _public[id]["size.x"] * _private[id]["shape.scale.x"]
					elseif property == "scale.y" then
						return _public[id]["size.y"] * _private[id]["shape.scale.y"]
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x" or property == "flip.y" then
						return _public[id][property] == -1
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "line.color" then
						return RgbToHex(_public[id]["line.color.r"], _public[id]["line.color.g"], _public[id]["line.color.b"], _public[id]["line.alpha"])
					elseif property == "round" then
						return _public[id]["round.x"]
					elseif property == "shape" then
						local s = _public[id]["shape"]
						return type(s) == "table" and table.clone(s) or s
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				if specialvalues["primitive"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "scale.x" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "scale.y" then
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateBlankShape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "line.width" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateBlankShape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "flip.x" or property == "flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = value and -1 or 1
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "line.color" then
						local r, g, b, a = HexToRgb(value)
						id["line.color.r"] = r or id["line.color.r"]
						id["line.color.g"] = g or id["line.color.g"]
						id["line.color.b"] = b or id["line.color.b"]
						id["line.alpha"] = a or id["line.alpha"]
						return
					elseif property == "shape" then
						local prev = _public[id]["shape"]
						local next_val
						if type(value) == "table" then
							local is_line = (value[1] == "line")
							local start_idx = is_line and 2 or 1
							local min_len = is_line and 5 or 6
							if #value < min_len or (#value - start_idx + 1) % 2 ~= 0 then
								_raw = false
								return
							end
							next_val = {}
							if is_line then
								next_val[1] = "line"
							end
							for i = start_idx, #value do
								next_val[i] = tonumber(value[i]) or 0
							end
						elseif value == "rectangle" or value == "circle" then
							next_val = value
						else
							_raw = false
							return
						end

						if type(prev) == "table" and type(next_val) == "table" then
							if table.match(prev, next_val) then
								_raw = false
								return
							end
						elseif prev == next_val then
							_raw = false
							return
						end

						_public[id]["shape"] = type(next_val) == "table" and table.clone(next_val) or next_val
						updateBlankShape(id)

						if not _raw then
							local cb_val = type(next_val) == "table" and table.clone(next_val) or next_val
							local cb_prev = type(prev) == "table" and table.clone(prev) or prev
							_CE.OnVarSet(id, "shape", cb_val, cb_prev)
						end
						_raw = false
						return
					elseif property == "round" then
						id["round.x"] = value
						id["round.y"] = value
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						updateorders(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				setPublicValue(id, property, value)
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance." .. rawget(id, "_i")
			end
		},
		["video"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["video"][property] then
					local vid = _private[id]["video"]
					if property == "active" then
						local lprops = getLayerProps(_public[id]["layer"])
						return _public[id]["active"] and (not lprops or lprops["active"])
					elseif property == "scale.x" or property == "scale" then
						return vid and (id["size.x"] * vid:getWidth()) or 0
					elseif property == "scale.y" then
						return vid and (id["size.y"] * vid:getHeight()) or 0
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "flip.x" or property == "flip.y" then
						return _public[id][property] == -1
					elseif property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "time" then
						return vid and vid:tell() or 0
					elseif property == "length" then
						return vid and vid:getSource() and vid:getSource():getDuration() or 0
					elseif property == "playing" then
						return vid and vid:isPlaying() or false
					elseif property == "Destroy"
					or property == "FileLoad"
					or property == "ToBack"
					or property == "ToFront" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local cur_lprops = getLayerProps(_public[id]["layer"])
				if not cur_lprops then _raw = false return end
				local vid = _private[id]["video"]
				if specialvalues["video"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						if vid then
							if value and _public[id]["playing"] and cur_lprops["active"] then
								vid:play()
							else
								vid:pause()
							end
						end
						if not _raw then _CE.OnVarSet(id, property, value, prev) end
						_raw = false
						return
					elseif property == "playing" then
						local prev = _public[id][property]
						_public[id][property] = value
						if vid then
							if value and id["active"] then
								vid:play()
							else
								vid:pause()
							end
						end
						if not _raw then _CE.OnVarSet(id, property, value, prev) end
						_raw = false
						return
					elseif property == "time" then
						if vid then
							local prev = vid:tell()
							if prev == value then _raw = false return end
							vid:seek(value)
							if not _raw then _CE.OnVarSet(id, property, value, prev) end
						end
						_raw = false
						return
					elseif property == "channel" then
						local prev = _public[id][property]
						local next_val = value ~= nil and tostring(value) or nil
						if prev == next_val then _raw = false return end
						_public[id][property] = next_val
						if not _raw then
						    _CE.OnVarSet(id, property, next_val, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["scale.x"] = value
						id["scale.y"] = value
						return
					elseif property == "scale.x" then
						if vid then id["size.x"] = value / vid:getWidth() end
						return
					elseif property == "scale.y" then
						if vid then id["size.y"] = value / vid:getHeight() end
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						if vid then
							_private[id]["renderzone"] = (vid:getWidth() + vid:getHeight()) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))
						end
						if not _raw then _CE.OnVarSet(id, property, value, prev) end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						if not _raw then _CE.OnVarSet(id, property, value, prev) end
						_raw = false
						return
					elseif property == "flip.x" or property == "flip.y" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = value and -1 or 1
						if not _raw then _CE.OnVarSet(id, property, value, prev) end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "layer" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local is_sub = type(value) == "table" and value["_type"] == "sublayer"
						if not is_sub and not _layer[value] then
							value = Create("layer", value)
						end
						local prev_list = getLayerTable(prev)
						local next_list = getLayerTable(value)
						local prev_props = getLayerProps(prev)
						local next_props = getLayerProps(value)
						if not next_list then _raw = false return end

						if prev_list then
							local idx = table.find(prev_list, id)
							if idx then table.remove(prev_list, idx) end
							updateorders(prev)
						end
						table.insert(next_list, id)
						_public[id][property] = value
						_public[id]["order"] = #next_list
						if _public[id]["active"] and prev_props and next_props then
							if prev_props["active"] and not next_props["active"] then
								_private[id]["inactivetime"] = apptimer
							elseif not prev_props["active"] and next_props["active"] then
								_private[id]["activetime"] = (_private[id]["activetime"] or 0) + (apptimer - (_private[id]["inactivetime"] or apptimer))
								_private[id]["inactivetime"] = nil
							end
						end
						updateorders(value)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "order" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						local l = _public[id]["layer"]
						local list = getLayerTable(l)
						if not list then _raw = false return end
						local idx = table.find(list, id)
						if idx then table.remove(list, idx) end
						if value then
							table.insert(list, value, id)
							_public[id][property] = value
						else
							table.insert(list, id)
							_public[id][property] = #list
						end
						updateorders(l)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then _CE.OnVarSet(id, property, value, prev) end
				_raw = false
			end,
			__len = function(id) return rawget(id, "_i") end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["shader"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if property == "Destroy"
				or property == "FileLoad" then
					return _CE[property]
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["sublayer"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["sublayer"][property] then
					if property == "color" then
						return RgbToHex(_public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					elseif property == "bg.color" then
						return RgbToHex(_public[id]["bg.color.r"], _public[id]["bg.color.g"], _public[id]["bg.color.b"], _public[id]["bg.alpha"])
					elseif property == "Destroy" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["sublayer"][property] then
					if property == "active" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						for _, child in ipairs(_private[id]["instances"]) do
							syncAnimActiveState(child)
						end
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "color" then
						local r, g, b, a = HexToRgb(value)
						id["color.r"] = r or id["color.r"]
						id["color.g"] = g or id["color.g"]
						id["color.b"] = b or id["color.b"]
						id["alpha"] = a or id["alpha"]
						return
					elseif property == "bg.color" then
						local r, g, b, a = HexToRgb(value)
						id["bg.color.r"] = r or id["bg.color.r"]
						id["bg.color.g"] = g or id["bg.color.g"]
						id["bg.color.b"] = b or id["bg.color.b"]
						id["bg.alpha"] = a or id["bg.alpha"]
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["ini"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["ini"][property] then
					if property == "Destroy"
					or property == "FileLoad" 
					or property == "FileSave" then
						return _CE[property]
					else
						return _CE["Ini"..property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["json"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["json"][property] then
					if property == "Destroy"
					or property == "FileLoad"
					or property == "FileSave" then
						return _CE[property]
					else
						return _CE["Json"..property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") or not _private[id] or not _private[id]["data"] then return end
				return pairs(_private[id]["data"])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["sound"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["sound"][property] then
					if property == "time" then
						if not _private[id]["source"] or _private[id]["inactivetime"] then
							return _private[id]["inactivetime"]
						else
							return _private[id]["source"]:tell()
						end
					elseif property == "length" then
						if not _private[id]["source"] then
							local raw_path = getfilename(_public[id]["_file"])
							if not raw_path then return 0 end
							local full_path = tofullpath(raw_path)
							if id["_type"] == "stream" then
								if not buffer_stream[full_path] then
									buffer_stream[full_path] = loadStream(raw_path)
								end
								if buffer_stream[full_path] then
									return buffer_stream[full_path]:getDuration()
								else
									return 0	
								end
							else
								if not buffer_sound[full_path] then
									buffer_sound[full_path] = loadSound(raw_path)
								end
								if buffer_sound[full_path] then
									return buffer_sound[full_path]:getDuration()
								else
									return 0
								end
							end
						else
							return _private[id]["source"]:getDuration()
						end
					elseif property == "Destroy" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["sound"][property] then
					if property == "time" then
						if not _private[id]["source"] or _private[id]["inactivetime"] then
							local prev = _private[id]["inactivetime"]
							if prev == value then _raw = false return end
							_private[id]["inactivetime"] = value
							if not _raw then
								_CE.OnVarSet(id, property, value, prev)
							end
							_raw = false
						else
							local prev = _private[id]["source"]:tell()
							if prev == value then _raw = false return end
							_private[id]["source"]:seek(value)
							_private[id]["source"]:play()
							if not _raw then
								_CE.OnVarSet(id, property, value, prev)
							end
							_raw = false
						end
					elseif property == "channel" then
						local prev = _public[id][property]
						local next_val = value ~= nil and tostring(value) or nil
						if prev == next_val then _raw = false return end
						_public[id][property] = next_val
						if not _raw then
						    _CE.OnVarSet(id, property, next_val, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["hitbox"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["hitbox"][property] then
					if property == "active" then
						return _public[id]["active"] and (not _layer or not _layer[_public[id]["layer"]] or _layer[_public[id]["layer"]]["active"])
					elseif property == "scale.x"
					or property == "scale" then
						return _public[id]["size.x"] * _private[id]["shape.scale.x"]
					elseif property == "scale.y" then
						return _public[id]["size.y"] * _private[id]["shape.scale.y"]
					elseif property == "angle" or property == "vela" then
						return 0 - math.deg(_public[id][property])
					elseif property == "shape" then
						local s = _public[id]["shape"]
						return type(s) == "table" and table.clone(s) or s
					elseif property == "Destroy"
					or property == "Move"
					or property == "GetMoveShift" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["hitbox"][property] then
					if property == "x" 
					or property == "y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
						_private[id]["shape"]:moveTo(
							_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
							_public[id]["y"] - math.sin(angle) * offset_x - math.cos(angle) * offset_y
						)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "scale.x" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "scale.y" then
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateshape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" or property == "vela" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						_private[id]["shape"]:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "shape" then
						setInstanceShape(id, value)
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["entity"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["entity"][property] then
					if property == "active" then
						return _public[id]["active"] and (not _layer or not _layer[_public[id]["layer"]] or _layer[_public[id]["layer"]]["active"])
					elseif property == "scale.x"
					or property == "scale" then
						return _public[id]["size.x"] * _private[id]["shape.scale.x"]
					elseif property == "scale.y" then
						return _public[id]["size.y"] * _private[id]["shape.scale.y"]
					elseif property == "angle" or property == "vela" then
						return 0 - math.deg(_public[id][property])
					elseif property == "shape" then
						local s = _public[id]["shape"]
						return type(s) == "table" and table.clone(s) or s
					elseif property == "Destroy"
					or property == "Move"
					or property == "GetMoveShift" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then return end
				if specialvalues["entity"][property] then
					if property == "x" 
					or property == "y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
						_private[id]["shape"]:moveTo(
							_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
							_public[id]["y"] - math.sin(angle) * offset_x - math.cos(angle) * offset_y
						)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "scale.x" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "scale.y" then
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateshape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" or property == "vela" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						_private[id]["shape"]:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "shape" then
						setInstanceShape(id, value)
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["collisionbox"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["collisionbox"][property] then
					if property == "active" then
						return _public[id]["active"] and (not _layer or not _layer[_public[id]["layer"]] or _layer[_public[id]["layer"]]["active"])
					elseif property == "scale.x"
					or property == "scale" then
						return _public[id]["size.x"] * _private[id]["shape.scale.x"]
					elseif property == "scale.y" then
						return _public[id]["size.y"] * _private[id]["shape.scale.y"]
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "shape" then
						local s = _public[id]["shape"]
						return type(s) == "table" and table.clone(s) or s
					elseif property == "Destroy"
					or property == "Move"
					or property == "GetMoveShift" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["collisionbox"][property] then
					if property == "x" 
					or property == "y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
						_private[id]["shape"]:moveTo(
							_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
							_public[id]["y"] - math.sin(angle) * offset_x - math.cos(angle) * offset_y
						)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "scale.x" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "scale.y" then
						id["size.y"] = value / _private[id]["shape.scale.y"]
						return
					elseif property == "size" then
						id["size.x"] = value
						id["size.y"] = value
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateshape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						_private[id]["shape"]:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "shape" then
						setInstanceShape(id, value)
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		},
		["platform"] = {
			__metatable = "locked",
			__index = function(id, property)
				if not rawget(id, "_type") then return end
				if specialvalues["platform"][property] then
					if property == "active" then
						return _public[id]["active"] and (not _layer or not _layer[_public[id]["layer"]] or _layer[_public[id]["layer"]]["active"])
					elseif property == "scale.x"
					or property == "scale" then
						return _public[id]["size.x"] * _private[id]["shape.scale.x"]
					elseif property == "scale.y" then
						return _public[id]["size.y"] * _private[id]["shape.scale.y"]
					elseif property == "angle" then
						return 0 - math.deg(_public[id][property])
					elseif property == "Destroy"
					or property == "Move"
					or property == "GetMoveShift" then
						return _CE[property]
					end
				end
				return _public[id][property]
			end,
			__newindex = function(id, property, value)
				if not rawget(id, "_type") then _raw = false return end
				if specialvalues["platform"][property] then
					if property == "x" 
					or property == "y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
						_private[id]["shape"]:moveTo(
							_public[id]["x"] - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
							_public[id]["y"] + math.sin(angle) * offset_x + math.cos(angle) * offset_y
						)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "scale" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "scale.x" then
						id["size.x"] = value / _private[id]["shape.scale.x"]
						return
					elseif property == "size" then
						id["size.x"] = value
						return
					elseif property == "size.x" 
					or property == "size.y" then
						local prev = _public[id][property]
						if prev == value then _raw = false return end
						_public[id][property] = value
						updateshape(id)
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					elseif property == "angle" then
						local prev = id[property]
						if prev == value then _raw = false return end
						_public[id][property] = 0 - math.rad(value)
						_private[id]["shape"]:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
						if not _raw then
							_CE.OnVarSet(id, property, value, prev)
						end
						_raw = false
						return
					end
				end
				local prev = _public[id][property]
				if prev == value then _raw = false return end
				_public[id][property] = value
				if not _raw then
					_CE.OnVarSet(id, property, value, prev)
				end
				_raw = false
			end,
			__len = function(id)
				return rawget(id, "_i")
			end,
			__pairs = function(id)
				if not rawget(id, "_type") then return end
				return pairs(_public[id])
			end,
			__tostring = function(id)
				if not rawget(id, "_type") then return end
				return "instance."..rawget(id, "_i")
			end
		}
	}
	instance_metatables["stream"] = instance_metatables["sound"]

	function getimagedata(id, file)
		local parent = (_private[id] and _private[id]["parent"]) or id
		local overrides = _private[parent] and _private[parent]["overrides"]

		local raw_path

		if overrides then
			local dir = _private[parent]["dir"]
			local rel_file = file
			if dir and #dir > 0 and string.sub(file, 1, #dir + 1) == dir .. "/" then
				rel_file = string.sub(file, #dir + 2)
			end

			for _, ov in ipairs(overrides) do
				if type(ov) == "table" then
					local replacement = ov[rel_file] or ov[file] or ov["/" .. file]
					if replacement then
						local resolved
						if string.sub(replacement, 1, 1) == "/" then
							resolved = getfilename(replacement)
						else
							if dir and #dir > 0 then
								resolved = getfilename("/" .. dir .. "/" .. replacement)
							end
							if not resolved then
								resolved = getfilename(replacement)
							end
						end

						if resolved then
							raw_path = resolved
							break
						end
					end
				end
			end
		end

		if not raw_path then
			local rooted = (string.sub(file, 1, 1) == "/") and file or ("/" .. file)
			if FileExists(rooted) then
				raw_path = string.sub(rooted, 2)
			else
				raw_path = getfilename(file) or file
			end
		end

		local full_path = tofullpath(raw_path)
		if not buffer_image[full_path] then
			if id["antialiasing"] then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			buffer_image[full_path] = {loadImage(raw_path)}
		end
		if buffer_image[full_path] then
			return buffer_image[full_path][1]
		else
			assert(false, raw_path)
		end
	end

--Lua

	framedata.OnLuaReload = function(id, name) end

	framedata.OnLuaExecute = function(file, chunk, ...)
		return chunk(...)
	end

	framedata.LuaChunk = function(file)
		if not file:match("%.lua$") then
			file = file .. ".lua"
		end

		local chunk_str
		local resolved_path = file

		if external then
			if string.sub(file, 1, 1) == "/" then
				local p = string.sub(file, 2)
				local fh = io.open(p, "rb")
				if fh then
					chunk_str = fh:read("*all")
					fh:close()
					resolved_path = file
				end
			else
				for _, datapath in ipairs(_datapaths) do
					local ff = io.open(datapath .. file, "rb")
					if ff then
						chunk_str = ff:read("*all")
						ff:close()
						resolved_path = datapath .. file
						break
					end
				end
			end
		else
			if string.sub(file, 1, 1) == "/" then
				local p = string.sub(file, 2)
				if love.filesystem.getInfo(p) then
					chunk_str = love.filesystem.read(p)
					resolved_path = file
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if love.filesystem.getInfo(datapath .. file) then
						chunk_str = love.filesystem.read(datapath .. file)
						resolved_path = datapath .. file
						break
					end
				end
				if not chunk_str and love.filesystem.getInfo(_datapath_default .. file) then
					chunk_str = love.filesystem.read(_datapath_default .. file)
					resolved_path = _datapath_default .. file
				end
			end
		end

		if chunk_str then
			local full_resolved = tofullpath(resolved_path)
			local chunk = assert(load(chunk_str, full_resolved, "t", _CE))
			return chunk, full_resolved
		end
	end

	framedata.LuaExecute = function(file, ...)
		local chunk, resolved_path = framedata.LuaChunk(file)
		if chunk then
			if not _raw and _CE.OnLuaExecute then
				_raw = false
				return _CE.OnLuaExecute(resolved_path, chunk, ...)
			end
			_raw = false
			return chunk(...)
		end
	end

	framedata.LuaCall = function(code)
		return load(code, nil, "t", _CE)()
	end

	framedata.LuaLoad = function(code)
		return load(code, nil, "t", _CE)
	end

	framedata.LuaHook = function(func_hook, func_main_name, arguments, priority)
		if type(func_main_name) ~= "string" or not func_main_name:match("^[%a_][%w_]*$") then
			error("Invalid hook target name")
		end
		if type(func_hook) ~= "function" then
			error("Hook must be a function")
		end

		local caller_file = framedata.LuaSelf(2) or "unknown"

		if not _luahooks[func_main_name] then
			_luahooks[func_main_name] = {
				{ fn = _CE[func_main_name], source = "engine", tag = arguments, active = true }
			}

			local hooks = _luahooks[func_main_name]
			local wrapper = function(...)
				for _, h in ipairs(hooks) do
					if h.active and type(h.fn) == "function" then
						local r = h.fn(...)
						if r ~= nil then return r end
					end
				end
			end

			if setfenv then
				setfenv(wrapper, _CE)
			end
			_CE[func_main_name] = wrapper
		end

		local hooks = _luahooks[func_main_name]
		local entry = {
			fn = func_hook,
			source = caller_file,
			tag = arguments,
			active = true
		}

		if priority then
			table.insert(hooks, priority, entry)
		else
			table.insert(hooks, entry)
		end

		return entry
	end

	framedata.LuaUnhook = function(filter, func_main_name)
		for event_name, hooks in pairs(_luahooks) do
			if not func_main_name or event_name == func_main_name then
				for i = #hooks, 1, -1 do
					local h = hooks[i]
					if h.source ~= "engine" and (h == filter or h.source == filter or h.tag == filter) then
						table.remove(hooks, i)
					end
				end
			end
		end
	end

	framedata.LuaHookList = function(func_main_name)
		local list = {}
		for event_name, hooks in pairs(_luahooks) do
			if not func_main_name or event_name == func_main_name then
				for i, h in ipairs(hooks) do
					table.insert(list, {
						event = event_name,
						index = i,
						source = h.source,
						tag = h.tag,
						active = h.active
					})
				end
			end
		end
		return list
	end

	framedata.LuaRequire = function(name)
		if type(name) ~= "string" then return nil end
		if not _luareqd[name] then
			_luareqd[name] = true
			return framedata.LuaExecute(name)
		end
	end

	framedata.LuaSelf = function(level)
		local target_skip = (level or 1) - 1
		local current_level = 2 -- начинаем с вызывающей функции (1 = сам LuaSelf)

		while true do
			local info = debug.getinfo(current_level, "S")
			if not info then break end

			local src = info.source
			if src and src ~= "sandbox" and not src:find("\n") then
				-- Убираем @, если файл был загружен через стандартный require/loadfile
				if string.sub(src, 1, 1) == "@" then
					src = string.sub(src, 2)
				end

				-- Игнорируем сам движок (main.lua и системные модули)
				if src ~= "main.lua" and not src:match("^modules/") then
					if target_skip <= 0 then
						return tofullpath(src)
					end
					target_skip = target_skip - 1
				end
			end

			current_level = current_level + 1
		end

		return nil
	end

--Instances

	framedata.Instance = function(i)
		if type(i) == "string" and string.sub(i, 1, #"instance.") == "instance." then
			i = tonumber(string.sub(i, #"instance."+1))
		end
		if _instance[i] then
			return _instance[i]
		end
	end

	framedata.InstanceList = function()
		local r = {}
		for i, id in pairs(_instance) do
			if type(i) == "number" then
				r[#r+1] = id
			end
		end
		return r
	end

	framedata.OnCreate = function(id) end

	framedata.Create = function(_type, ...)
		local args = {...}
		local l
		local is_sublayer_arg = false
		if _type == "image"
		or _type == "anim"
		or _type == "text"
		or _type == "video"
		or _type == "motif"
		or _type == "primitive" then
			if type(args[3]) == "table" and args[3]["_type"] == "sublayer" then
				l = args[3]
				is_sublayer_arg = true
			else
				l = tonumber(args[3] or 1)
			end
		elseif _type == "layer" then
			l = tonumber(args[1] or 1)
		end
		if l and not is_sublayer_arg and not _layer[l] then
			_layer[l] = {
				["active"] = true,
				["visible"] = true,
				["x"] = 0,
				["y"] = 0,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha"
			}
			_layerindex[_layer[l]] = l
			if l > _maxlayer then
				_maxlayer = l
			end
		end
		if _type == "layer" then
			_raw = false
			return l
		end
		if not table.find(instance_types, _type) then Print("Failed to spawn instance ", _type, "| Invalid type") _raw = false return end
		local snd_path
		if _type == "sound" or _type == "stream" then
			snd_path = args[1] and getfilename(args[1])
			if not snd_path then
				Print("File \"" .. tostring(args[1]) .. "\" was not found")
				_raw = false
				return nil
			end
		end
		local _i = _instance_maxi
		_instance_maxi = _instance_maxi + 1
		local id = {
			["_type"] = _type,
			["_i"] = _i
		}
		if _type == "camera" then
			_public[id] = {
				["x"] = args[1],
				["y"] = args[2],
				["scale.x"] = screen_scale_x,
				["scale.y"] = screen_scale_y,
				["zoom"] = 1,
				["angle"] = 0,
				["meta.x"] = 0,
				["meta.y"] = 0,
				["meta.angle"] = 0,
				["meta.size.x"] = 1,
				["meta.size.y"] = 1,
				["antialiasing"] = args[3],
				["padding"] = 16,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["bg.color.r"] = 0.5,
				["bg.color.g"] = 0.5,
				["bg.color.b"] = 0.5,
				["bg.alpha"] = 1,
				["visible"] = true,
				["view.hitbox"] = false,
				["view.entity"] = false,
				["view.collisionbox"] = false,
				["view.platform"] = false,
				["view.sound"] = false
			}

			_private[id] = {}

			rebuildCameraCanvases(id)
			updateSublayersForCamera(id)
		elseif _type == "image" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha",
				["anim.start"] = 0,
				["anim.end"] = 0,
				["anim.loops"] = 0,
				["anim.speed"] = 1,
				["visible"] = true,
				["layer"] = l,
				["order"] = o
			}

			_private[id] = {
				["anim.starttime"] = apptimer,
				["activetime"] = 0
			}
		elseif _type == "anim" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha",
				["anim.name"] = "",
				["anim.entity"] = "",
				["anim.speed"] = 1,
				["renderzone"] = 192,
				["visible"] = true,
				["layer"] = l,
				["order"] = o
			}	

			local lprops = getLayerProps(l)
			_private[id] = {
				["anim.starttime"] = apptimer,
				["activetime"] = 0,
				["inactivetime"] = (lprops and not lprops["active"]) and apptimer or nil
			}
		elseif _type == "text" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha",
				["anim.start"] = 0,
				["anim.end"] = 0,
				["anim.speed"] = 0,
				["anim.loops"] = 0,
				["visible"] = true,
				["text"] = "text",
				["text.align"] = "left",
				["text.limit"] = nil,
				["file.charlist"] = "",
				["layer"] = l,
				["order"] = o
			}

			local lprops = getLayerProps(l)
			_private[id] = {
				["text"] = love.graphics.newText(love.graphics.getFont(), "text"),
				["anim.starttime"] = apptimer,
				["activetime"] = 0,
				["inactivetime"] = (lprops and not lprops["active"]) and apptimer or nil
			}
		elseif _type == "motif" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1] or 0,
				["y"] = args[2] or 0,
				["scale.x"] = 32,
				["scale.y"] = 32,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["view.x"] = 0,
				["view.y"] = 0,
				["view.size.x"] = 1,
				["view.size.y"] = 1,
				["view.angle"] = 0,
				["view.flip.x"] = 1,
				["view.flip.y"] = 1,
				["view.offset.x"] = 0,
				["view.offset.y"] = 0,
				["wrap.x"] = true,
				["wrap.y"] = true,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha",
				["anim.start"] = 0,
				["anim.end"] = 0,
				["anim.loops"] = 0,
				["anim.speed"] = 1,
				["visible"] = true,
				["layer"] = l,
				["order"] = o
			}

			local lprops = getLayerProps(l)
			_private[id] = {
				["quad"] = love.graphics.newQuad(0, 0, 32, 32, 32, 32),
				["anim.starttime"] = apptimer,
				["activetime"] = 0,
				["inactivetime"] = (lprops and not lprops["active"]) and apptimer or nil,
				["renderzone"] = 64
			}
		elseif _type == "video" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["blend"] = "alpha",
				["visible"] = true,
				["loop"] = false,
				["playing"] = true,
				["volume"] = 1,
				["pitch"] = 1,
				["attenuation.ref"] = 0.5,
				["attenuation.max"] = 2,
				["layer"] = l,
				["order"] = o
			}
			_private[id] = {
				["video"] = nil,
				["activetime"] = 0
			}
		elseif _type == "primitive" then
			local target_list = getLayerTable(l)
			local o = #target_list + 1
			target_list[o] = id
			_public[id] = {
				["active"] = true,
				["x"] = args[1] or 0,
				["y"] = args[2] or 0,
				["size.x"] = 1,
				["size.y"] = 1,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["angle"] = 0,
				["flip.x"] = 1,
				["flip.y"] = 1,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["shear.x"] = 0,
				["shear.y"] = 0,
				["shape"] = "rectangle",
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["line.color.r"] = 1,
				["line.color.g"] = 1,
				["line.color.b"] = 1,
				["line.alpha"] = 1,
				["line.width"] = 0,
				["line.join"] = "miter",
				["line.style"] = nil,
				["round.x"] = 0,
				["round.y"] = 0,
				["segments"] = nil,
				["antialiasing"] = nil,
				["blend"] = "alpha",
				["visible"] = true,
				["layer"] = l,
				["order"] = o
			}

			_private[id] = {
				["shape.scale.x"] = 32,
				["shape.scale.y"] = 32,
				["renderzone"] = 64
			}
		elseif _type == "shader" then
			_public[id] = {}
			_private[id] = {}
		elseif _type == "sublayer" then
			_layerindex[id] = id
			_public[id] = {
				["active"] = true,
				["visible"] = true,
				["x"] = 0,
				["y"] = 0,
				["coeff.x"] = 1,
				["coeff.y"] = 1,
				["coeff.zoom"] = 1,
				["coeff.angle"] = 1,
				["color.r"] = 1,
				["color.g"] = 1,
				["color.b"] = 1,
				["alpha"] = 1,
				["bg.color.r"] = 0,
				["bg.color.g"] = 0,
				["bg.color.b"] = 0,
				["bg.alpha"] = 0
			}

			_private[id] = {
				["canvases"] = {},
				["canvases.alt"] = {},
				["instances"] = {},
				["rendered"] = false
			}
			if _instance["camera"] then
				for _, c in pairs(_instance["camera"]) do
					syncSublayerCanvas(id, c)
				end
			end
		elseif _type == "ini" then
			_public[id] = {
				["callbacks"] = false,
			}
			_private[id] = {
				["data"] = {}
			}
		elseif _type == "json" then
			_public[id] = {
				["indent"] = false,
				["callbacks"] = false,
			}
			_private[id] = {
				["data"] = {}
			}
		elseif _type == "sound" then
			_public[id] = {
				["active"] = true,
				["volume"] = 1,
				["pitch"] = 1,
				["loops"] = 1,
				["attenuation.ref"] = 0.5,
				["attenuation.max"] = 2,
				["_file"] = tofullpath(snd_path)
			}
			_private[id] = {
				["lasttime"] = 0,
				["source"] = false
			}
		elseif _type == "stream" then
			_public[id] = {
				["active"] = true,
				["volume"] = 1,
				["pitch"] = 1,
				["loops"] = 1,
				["attenuation.ref"] = 0.5,
				["attenuation.max"] = 2,
				["_file"] = tofullpath(snd_path)
			}
			_private[id] = {
				["lasttime"] = 0,
				["source"] = false
			}
		elseif _type == "hitbox" then
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["angle"] = 0,
				["velx"] = 0,
				["vely"] = 0,
				["vela"] = 0,
				["shape"] = "rectangle",
				["c0"] = 0,
				["c1"] = 0,
				["c2"] = 0,
				["collisions"] = {},
				["priority"] = 1,
				["layer"] = args[3] or 1,
				["callbacks"] = true
			}
			
			_private[id] = {
				["shape"] = HC.rectangle(
					0 - _public[id]["size.x"] * 16, 
					0 - _public[id]["size.y"] * 16, 
					_public[id]["size.x"] * 32, 
					_public[id]["size.y"] * 32
				),
				["shape.scale.x"] = 32,
				["shape.scale.y"] = 32,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["radius"] = 1,
				["collisions"] = {},
				["collisions.prev"] = {}
			}
			_private[id]["shape"]["parent"] = id
			local angle, offset_x, offset_y = 0 - math.rad(_public[id]["angle"]), _private[id]["offset.x"], _private[id]["offset.y"]
			_private[id]["shape"]:moveTo(
				_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
				_public[id]["y"] + math.sin(angle) * offset_x - math.cos(angle) * offset_y
			)
			local cx, cy, r = _private[id]["shape"]:outcircle()
			_private[id]["radius"] = r
		elseif _type == "entity" then
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["angle"] = 0,
				["velx"] = 0,
				["vely"] = 0,
				["vela"] = 0,
				["mass"] = 1,
				["inertia"] = 1,
				["restitution"] = 0,
				["friction"] = 0,
				["shape"] = "rectangle",
				["c0"] = 0,
				["c1"] = 0,
				["c2"] = 0,
				["collisions"] = {},
				["collisionmode"] = 0,
				["priority"] = 1,
				["slopesnap"] = 0,
				["slopesnap.up"] = false,
				["slopesnap.down"] = false,
				["slopesnap.left"] = false,
				["slopesnap.right"] = false,
				["layer"] = args[3] or 1,
				["callbacks"] = true
			}
			
			_private[id] = {
				["shape"] = HC.rectangle(
					0 - _public[id]["size.x"] * 16, 
					0 - _public[id]["size.y"] * 16, 
					_public[id]["size.x"] * 32, 
					_public[id]["size.y"] * 32
				),
				["shape.scale.x"] = 32,
				["shape.scale.y"] = 32,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["radius"] = 1,
				["interactions"] = {},
				["collisions"] = {},
				["collisions.prev"] = {}
			}
			_private[id]["shape"]["parent"] = id
			local angle, offset_x, offset_y = 0 - math.rad(_public[id]["angle"]), _private[id]["offset.x"], _private[id]["offset.y"]
			_private[id]["shape"]:moveTo(
				_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
				_public[id]["y"] + math.sin(angle) * offset_x - math.cos(angle) * offset_y
			)
			local cx, cy, r = _private[id]["shape"]:outcircle()
			_private[id]["radius"] = r
		elseif _type == "collisionbox" then
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["size.y"] = 1,
				["angle"] = 0,
				["velx"] = 0,
				["vely"] = 0,
				["shape"] = "rectangle",
				["c0"] = 0,
				["c1"] = 0,
				["c2"] = 0,
				["collisions"] = {},
				["priority"] = 1,
				["layer"] = args[3] or 1,
				["callbacks"] = true
			}
			
			_private[id] = {
				["shape"] = HC.rectangle(
					0 - _public[id]["size.x"] * 16, 
					0 - _public[id]["size.y"] * 16, 
					_public[id]["size.x"] * 32, 
					_public[id]["size.y"] * 32
				),
				["shape.scale.x"] = 32,
				["shape.scale.y"] = 32,
				["offset.x"] = 0,
				["offset.y"] = 0,
				["collisions"] = {},
				["collisions.prev"] = {}
			}
			_private[id]["shape"]["parent"] = id
			local angle, offset_x, offset_y = 0 - math.rad(_public[id]["angle"]), _private[id]["offset.x"], _private[id]["offset.y"]
			_private[id]["shape"]:moveTo(
				_public[id]["x"] - math.cos(angle) * offset_x + math.sin(angle) * offset_y,
				_public[id]["y"] + math.sin(angle) * offset_x - math.cos(angle) * offset_y
			)
		elseif _type == "platform" then
			_public[id] = {
				["active"] = true,
				["x"] = args[1],
				["y"] = args[2],
				["size.x"] = 1,
				["angle"] = 0,
				["c0"] = 0,
				["c1"] = 0,
				["c2"] = 0,
				["collisions"] = {},
				["priority"] = 1,
				["layer"] = args[3] or 1,
				["callbacks"] = true
			}
			
			_private[id] = {
				["shape"] = HC.polygon(
					0 - _public[id]["size.x"] * 16, 0,
					_public[id]["size.x"] * 16, 0,
					0, 2
				),
				["shape.scale.x"] = 32,
				["collisions"] = {},
				["collisions.prev"] = {}
			}
			local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["shape"]:center()
			_private[id]["shape"]["parent"] = id
			_private[id]["offset.x"] = offset_x
			_private[id]["offset.y"] = offset_y
			_private[id]["shape"]:moveTo(
				_public[id]["x"] - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
				_public[id]["y"] + math.sin(angle) * offset_x + math.cos(angle) * offset_y
			)
		end
		if not _instance[_type] then _instance[_type] = {} end
		_instance[_type][_i] = id
		_instance[_i] = id
		setmetatable(id, instance_metatables[_type])
		if not _raw then
			_CE.OnCreate(id)
		end
		_raw = false
		return id
	end

	framedata.OnDestroy = function(id) end

	framedata.Destroy = function(id, deep)
		if type(id) ~= "table" or not id["_type"] or id["_type"] == "timer" then _raw = false return end
		if not _raw then
			_CE.OnDestroy(id)
		end
		_raw = false
		if _public[id] then
			if id["_type"] == "camera" then
				removeCameraFromSublayers(id)
			end
			local l = _public[id]["layer"]
			local list = l and getLayerTable(l)
			if list and _public[id]["order"] then
				table.remove(list, _public[id]["order"])
				updateorders(l)
			end
			_public[id] = nil
		end
		if _private[id] then
			if _private[id]["shape"] then
				HC.remove(_private[id]["shape"])
			end
			if _private[id]["quad"] then
				_private[id]["quad"]:release()
			end
			if _private[id]["video"] then
				_private[id]["video"]:pause()
				_private[id]["video"]:release()
			end
			if _private[id]["canvases"] then
				for c_key, entry in pairs(_private[id]["canvases"]) do
					if entry.canvas then
						entry.canvas:release()
					end
					_private[id]["canvases"][c_key] = nil
				end
			end
			if _private[id]["canvases.alt"] then
				for c_key, entry in pairs(_private[id]["canvases.alt"]) do
					if entry.canvas then
						entry.canvas:release()
					end
					_private[id]["canvases.alt"][c_key] = nil
				end
			end
			if _private[id]["instances"] then
				local inst_list = _private[id]["instances"]
				while #inst_list > 0 do
					framedata.Destroy(inst_list[#inst_list], deep)
				end
			end
			if _private[id]["source"] then
				_private[id]["source"]:stop()
				_private[id]["source"]:release()
			end
			_private[id] = nil
		end
		if id["_i"] and _instance[id["_i"]] == id then 
			_instance[id["_i"]] = nil
		end
		if id["_type"] and _instance[id["_type"]] and id["_i"] and _instance[id["_type"]][id["_i"]] == id then
			_instance[id["_type"]][id["_i"]] = nil
		end
		for i, v in pairs(id) do
			if type(id[i]) == "table" and deep then
				framedata.Destroy(id[i])
			end
			id[i] = nil
		end
	end

	framedata.OnVarSet = function(id, property, value) end

	framedata.SetVar = function(id, property, value)
		if type(id) == "string" and string.sub(id, 1, #"instance.") == "instance." then
			id = Instance(id)
		end
		if type(id) == "table" and property then
			id[property] = value
			return
		elseif type(id) == "string" then
			if string.sub(id, 1, #"layer.") == "layer." then
				local layer = _layer[tonumber(string.sub(id, #"layer."+1, #id))]
				if not layer then 
					Create("layer", tonumber(string.sub(id, #"layer."+1, #id)))
					layer = _layer[tonumber(string.sub(id, #"layer."+1, #id))]
				end
				property = tostring(property)
				if layer[property] ~= value then
					local prev = layer[property]
					if property == "active" then
						layer[property] = value
						for _, child in ipairs(layer) do
							syncAnimActiveState(child)
						end
					elseif property == "color" then
						prev = RgbToHex(layer["color.r"], layer["color.g"], layer["color.b"], layer["alpha"])
						local r, g, b, a = HexToRgb(value)
						layer["color.r"] = r or layer["color.r"]
						layer["color.g"] = g or layer["color.g"]
						layer["color.b"] = b or layer["color.b"]
						layer["alpha"] = a or layer["alpha"]
						value = RgbToHex(layer["color.r"], layer["color.g"], layer["color.b"], layer["alpha"])
					else
						layer[property] = value
					end
					if value ~= prev and not _raw then
						_CE.OnVarSet(id, property, value, prev)
					end
					_raw = false
				end
				return
			elseif string.sub(id, 1, #"channel.") == "channel." then
				local channel = ensureChannel(string.sub(id, #"channel."+1, #id))
				if not channel then _raw = false return end
				property = tostring(property)
				local prev = channel[property]
				local is_tbl_val = type(value) == "table"
				local is_tbl_prev = type(prev) == "table"

				if is_tbl_val and is_tbl_prev then
					if table.match(prev, value) then _raw = false return end
				elseif prev == value then
					_raw = false
					return
				end

				channel[property] = is_tbl_val and table.clone(value) or value
				if not _raw then
					local cb_val = is_tbl_val and table.clone(value) or value
					local cb_prev = is_tbl_prev and table.clone(prev) or prev
					_CE.OnVarSet(id, property, cb_val, cb_prev)
				end
				_raw = false
				return
			else
				value = property
				property = id
				if property == "volume" then
					volume = value
				elseif property == "fpscap" then
					fpscap = value
				elseif property == "gamespeed" then
					gamespeed = value
				elseif property == "updatespeed" then
					updatespeed = value
				elseif property == "datapaths" then
					local filtered = {}
					for _, p in ipairs(value) do
						if type(p) == "string" and not nameCheck(p) then
							table.insert(filtered, p)
						end
					end
					_datapaths = filtered
				elseif property == "mouse.x" then
					love.mouse.setX(value * math.min(love.graphics.getPixelWidth() / screen_scale_x, love.graphics.getPixelHeight() / screen_scale_y))
				elseif property == "mouse.y" then
					love.mouse.setY(value * math.min(love.graphics.getPixelWidth() / screen_scale_x, love.graphics.getPixelHeight() / screen_scale_y))
				elseif property == "mouse.visible" then
					return love.mouse.setVisible(value)
				elseif property == "fullscreen" then
					if _os == "android" then return end
					local fullscreen_prev = fullscreen
					fullscreen = value
					if fullscreen_prev ~= fullscreen then
						if fullscreen then
							pausedaudio = love.audio.pause()
							pauseinput = true
							w_w, w_h, w_f = love.window.getMode()
							love.window.maximize()
							love.window.setFullscreen(fullscreen)
							love.audio.play(pausedaudio)
							pausedaudio = nil
							pauseinput = false
						else
							pausedaudio = love.audio.pause()
							pauseinput = true
							love.window.setFullscreen(fullscreen)
							love.window.restore()
							love.window.updateMode(w_w, w_h, {x = w_f.x, y = w_f.y})
							love.audio.play(pausedaudio)
							pausedaudio = nil
							pauseinput = false
						end
					end
				elseif property == "vsync" then
					vsync = value
					love.window.setVSync(vsync)
				elseif property == "antialiasing" then
					_antialiasing_default = value
				elseif property == "clearbuffers" then
					_clearbuffers = value
				elseif property == "randomseed" then
					_rng_global_seed = seed or os.time()
					_rng_global_iter = 0
					_rng_seed_iters = {}
				else
					_framevalues[property] = value
				end
				return
			end
		end
	end

	framedata.Raw = function()
		_raw = true
	end

	framedata.GetVar = function(id, property)
		if type(id) == "string" and string.sub(id, 1, #"instance.") == "instance." then
			id = Instance(id)
		end
		if type(id) == "table" and property then
			return id[property]
		elseif type(id) == "string" then
			if string.sub(id, 1, #"layer.") == "layer." and property then
				local layer = _layer[tonumber(string.sub(id, #"layer."+1, #id))]
				if not layer then 
					Create("layer", tonumber(string.sub(id, #"layer."+1, #id)))
					layer = _layer[tonumber(string.sub(id, #"layer."+1, #id))]
				end
				if property == "color" then
					return RgbToHex(layer["color.r"], layer["color.g"], layer["color.b"], layer["alpha"])
				end
				return layer[property]
			elseif string.sub(id, 1, #"channel.") == "channel." and property then
				local ch_num = string.sub(id, #"channel."+1, #id)
				local channel = ensureChannel(ch_num)
				if not channel then return end
				local val = channel[property]
				return type(val) == "table" and table.clone(val) or val
			else
				property = id
				if property == "engineversion" then
					return version
				elseif property == "loveversion" then
					return love._version_major .. "." .. love._version_minor .. "." .. love._version_revision
				elseif property == "system" then
					return _os
				elseif property == "systemlanguage" then
					return getSystemLanguage()
				elseif property == "frame" then
					return frame
				elseif property == "timer" or property == "frametimer" then
					return frametimer
				elseif property == "apptimer" then
					return apptimer
				elseif property == "framerate" or property == "fps" then
					return love.timer.getFPS()
				elseif property == "dt" or property == "deltatime" then
					return _curdt
				elseif property == "volume" then
					return volume
				elseif property == "fpscap" then
					return fpscap
				elseif property == "gamespeed" then
					return gamespeed
				elseif property == "updatespeed" then
					return updatespeed
				elseif property == "datapaths" then
					return table.clone(_datapaths)
				elseif property == "mouse.x" then
					return love.mouse.getX() / Min(love.graphics.getPixelWidth() / screen_scale_x, love.graphics.getPixelHeight() / screen_scale_y)
				elseif property == "mouse.y" then
					return love.mouse.getY() / Min(love.graphics.getPixelWidth() / screen_scale_x, love.graphics.getPixelHeight() / screen_scale_y)
				elseif property == "mouse.visible" then
					return love.mouse.isVisible()
				elseif property == "screen.scale.x" then
					return screen_scale_x
				elseif property == "screen.scale.y" then
					return screen_scale_y
				elseif property == "fullscreen" then
					if _os == "android" then return true end
					return fullscreen
				elseif property == "vsync" then
					return vsync
				elseif property == "antialiasing" then
					return _antialiasing_default
				elseif property == "clearbuffers" then
					return _clearbuffers
				elseif property == "randomseed" then
					return _rng_global_seed, _rng_global_iter
				else
					return _framevalues[property]
				end
				return
			end
		end
	end

	framedata.ToBack = function(id)
		setOrder(id, 1)
	end

	framedata.ToFront = function(id)
		setOrder(id, nil)
	end

--Anims

	framedata.AnimExists = function(id, entity, name)
		if not id or id["_type"] ~= "anim" then return end
		local file = _private[id]["file"]
		if not file then return end
		local e = file:getEntityName()
		if not file:getEntityByName(entity or e) then return false end
		if name then
			file:setEntityName(entity or e)
			if file:getAnimationByName(name) then
				file:setEntityName(e)
				return true
			end
		else
			return true
		end
		file:setEntityName(e)
		return false
	end

	framedata.AnimSetOverrides = function(id, ...)
		if not id or id["_type"] ~= "anim" then return end
		local overrides = {...}
		_private[id]["overrides"] = (#overrides > 0) and overrides or nil

		local spriteranim = _private[id]["file"]
		if spriteranim then
			if spriteranim["antialiasing"] then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			spriteranim:loadFilesAndFolders()
			spriteranim:updateFileReferences()
		end
	end

	framedata.AnimGetOverrides = function(id)
		if not id or not _private[id] then return end
		return table.clone(_private[id]["overrides"])
	end

--Camera

	framedata.CameraProject = function(cam, x, y, angle, coeff_x, coeff_y, coeff_zoom, coeff_angle)
		angle = angle or 0
		coeff_x = coeff_x or 1
		coeff_y = coeff_y or 1
		coeff_zoom = coeff_zoom or 1
		coeff_angle = coeff_angle or 1

		local sx = cam["scale.x"]
		local sy = cam["scale.y"]
		local cx = cam["x"]
		local cy = cam["y"]
		local zoom = cam["zoom"]
		local cam_rad = -math.rad(cam["angle"])

		local dx = x - cx * coeff_x - (sx * 0.5) * (1 - coeff_x)
		local dy = y - cy * coeff_y - (sy * 0.5) * (1 - coeff_y)

		local rot = cam_rad * coeff_angle
		local cos_r = math.cos(rot)
		local sin_r = math.sin(rot)
		local rx = dx * cos_r - dy * sin_r
		local ry = dx * sin_r + dy * cos_r

		local z = zoom ^ coeff_zoom
		local screen_x = sx * 0.5 + rx * z
		local screen_y = sy * 0.5 + ry * z

		local screen_angle = angle + cam["angle"] * coeff_angle

		return screen_x, screen_y, screen_angle
	end

--Timers

	framedata.OnTimer = function(id, tag, p)
	end
	
	framedata.OnTimerStart = function(id)
	end

	framedata.TimerStart = function(time, tag, ...)
		local i = table.maxn(_timer)+1
		local id = {}
		id["_i"] = i
		id["_type"] = "timer"
		id["time"] = time or 1
		id["tag"] = tag
		if type(tag) == "function" then
			id["parameters"] = select(1, ...)
			id["layer"] = select(2, ...)
		else
			id["layer"] = select(1, ...)
		end
		_timer[i] = id
		if not _raw then
			_CE.OnTimerStart(id)
		end
		_raw = false
		return id
	end

	framedata.TimerStop = function(id)
		if not id then return end
		local i = table.find(_timer, id)
		if not i then return end
		_timer[i] = nil
	end

	framedata.TimerStopAll = function()
		for i, id in pairs(_timer) do
			_timer[i] = nil
		end
	end

--INI

	framedata.IniSet = function(id, group, item, value)
		if not id or not id["_type"] or id["_type"] ~= "ini" then _raw = false return end
		if group == nil or item == nil then _raw = false return end

		group = tostring(group)
		item = tostring(item)
		local val_str = tostring(value)

		local data = _private[id]["data"]
		if not data[group] then data[group] = {} end

		local prev = data[group][item]
		if prev == val_str then _raw = false return end

		data[group][item] = val_str

		if not _raw and _public[id]["callbacks"] then
			_CE.OnVarSet(id, {group, item}, val_str, prev)
		end
		_raw = false
	end

	framedata.IniGet = function(id, valuetype, group, item, r)
		if not id["_type"] then return end
		group = tostring(group)
		item = tostring(item)
		local data = _private[id]["data"]
		if not data[group] or not data[group][item] then return r end
		if valuetype == "boolean"
		or valuetype == "bool"
		or valuetype == "bin" then
			if string.lower(data[group][item]) == "false"
			or data[group][item] == "0"
			or data[group][item] == "" then
				return false
			elseif string.lower(data[group][item]) == "true"
			or data[group][item] == "1" then
				return true
			end
		elseif valuetype == "number" 
		or valuetype == "num" then
			return tonumber(data[group][item])
		elseif valuetype == "string" 
		or valuetype == "str" then
			return data[group][item]
		end
	end

	framedata.IniGetStr = function(id, group, item, r)
		return framedata.IniGet(id, "str", group, item, r)
	end

	framedata.IniGetNum = function(id, group, item, r)
		return framedata.IniGet(id, "num", group, item, r)
	end

	framedata.IniGetBool = function(id, group, item, r)
		return framedata.IniGet(id, "bool", group, item, r)
	end

	framedata.IniRemove = function(id, group, item)
		if not id or not id["_type"] or id["_type"] ~= "ini" then _raw = false return end
		if group == nil then _raw = false return end
		group = tostring(group)
		local data = _private[id]["data"]
		if not data or not data[group] then _raw = false return end

		if item ~= nil then
			item = tostring(item)
			local prev = data[group][item]
			if prev ~= nil then
				data[group][item] = nil
				if not _raw and _public[id]["callbacks"] then
					_CE.OnVarSet(id, {group, item}, nil, prev)
				end
			end
		else
			local prev = data[group]
			data[group] = nil
			if not _raw and _public[id]["callbacks"] then
				_CE.OnVarSet(id, group, nil, table.clone(prev))
			end
		end
		_raw = false
	end

	framedata.IniCount = function(id, group)
		if not id["_type"] then return end
		if group ~= nil then group = tostring(group) end
		local data = _private[id]["data"]
		if group and not data[group] then 
			return 0
		elseif not group then
			local result = 0
			for _ in pairs(data) do
				result = result + 1
			end
			return result
		elseif group and data[group] then
			local result = 0
			for _ in pairs(data[group]) do
				result = result + 1
			end
			return result
		end
	end

	framedata.IniList = function(id, valuetype, group)
		if not id["_type"] then return end
		if group ~= nil then group = tostring(group) end
		local data = _private[id]["data"]
		if group and not data[group] then 
			return {}
		elseif not group then
			local result = {}
			for group in pairs(data) do
				result[group] = {}
				for item, value in pairs(data[group]) do
					if valuetype == "boolean"
					or valuetype == "bool"
					or valuetype == "bin" then
						if string.lower(value) == "false"
						or value == "0"
						or value == "" then
							result[group][item] = false
						elseif string.lower(value) == "true"
						or value == "1" then
							result[group][item] = true
						end
					elseif valuetype == "number" 
					or valuetype == "num" then
						result[group][item] = tonumber(value)
					elseif valuetype == "string" 
					or valuetype == "str" then
						result[group][item] = value
					end
				end
			end
			return result
		elseif group and data[group] then
			local result = {}
			for item, value in pairs(data[group]) do
				if valuetype == "boolean"
				or valuetype == "bool"
				or valuetype == "bin" then
					if string.lower(value) == "false"
					or value == "0"
					or value == "" then
						result[item] = false
					elseif string.lower(value) == "true"
					or value == "1" then
						result[item] = true
					end
				elseif valuetype == "number" 
				or valuetype == "num" then
					result[item] = tonumber(value)
				elseif valuetype == "string" 
				or valuetype == "str" then
					result[item] = value
				end
			end
			return result
		end
	end

	framedata.IniExists = function(id, group, item)
		if not id["_type"] then return end
		group = tostring(group)
		if item ~= nil then item = tostring(item) end
		local data = _private[id]["data"]
		if not data[group] then return end
		if item then
			if data[group][item] then
				return true
			else
				return false
			end
		else
			if data[group] then
				return true
			else
				return false
			end
		end
	end

--JSON

	framedata.JsonSet = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then _raw = false return end
		
		local n = select("#", ...)
		if n < 2 then _raw = false return end

		local value = select(n, ...)
		if type(value) == "table" then
			value = table.clone(value)
		end

		local curr = _private[id]["data"]

		for i = 1, n - 2 do
			local k = select(i, ...)
			if k == nil then _raw = false return end
			if type(curr[k]) ~= "table" then
				if value == nil then _raw = false return end
				curr[k] = {}
			end
			curr = curr[k]
		end

		local last_key = select(n - 1, ...)
		if last_key == nil then _raw = false return end

		local prev = curr[last_key]
		if prev == value then _raw = false return end

		curr[last_key] = value

		if not _raw and _public[id]["callbacks"] then
			local path = {}
			for i = 1, n - 1 do
				path[i] = select(i, ...)
			end
			local v, p = value, prev
			if type(value) == "table" then
				v = table.clone(value)
			end
			if type(prev) == "table" then
				p = table.clone(prev)
			end
			_CE.OnVarSet(id, path, v, p)
		end
		_raw = false
	end

	framedata.JsonGet = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then return end
		local curr = _private[id]["data"]
		for i = 1, select("#", ...) do
			if type(curr) ~= "table" then return nil end
			local k = select(i, ...)
			curr = curr[k]
		end
		if type(curr) == "table" then
			return table.clone(curr)
		end
		return curr
	end

	framedata.JsonRemove = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then _raw = false return end
		
		local n = select("#", ...)
		if n < 1 then _raw = false return end

		local curr = _private[id]["data"]

		for i = 1, n - 1 do
			local k = select(i, ...)
			if type(curr) ~= "table" or k == nil then _raw = false return end
			curr = curr[k]
		end

		if type(curr) ~= "table" then _raw = false return end

		local last_key = select(n, ...)
		if last_key == nil then _raw = false return end

		local prev = curr[last_key]
		if prev == nil then _raw = false return end

		if type(last_key) == "number" and #curr > 0 and last_key >= 1 and last_key <= #curr then
			table.remove(curr, last_key)
		else
			curr[last_key] = nil
		end

		if not _raw and _public[id]["callbacks"] then
			local path = {}
			for i = 1, n do
				path[i] = select(i, ...)
			end
			local p = prev
			if type(prev) == "table" then
				p = table.clone(prev)
			end
			_CE.OnVarSet(id, path, nil, p)
		end
		_raw = false
	end

	framedata.JsonExists = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then return false end
		local curr = _private[id]["data"]
		for i = 1, select("#", ...) do
			if type(curr) ~= "table" then return false end
			local k = select(i, ...)
			curr = curr[k]
		end
		return curr ~= nil
	end

	framedata.JsonCount = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then return 0 end
		local curr = _private[id]["data"]
		for i = 1, select("#", ...) do
			if type(curr) ~= "table" then return 0 end
			local k = select(i, ...)
			curr = curr[k]
		end
		if type(curr) ~= "table" then return 0 end
		local count = 0
		for _ in pairs(curr) do
			count = count + 1
		end
		return count
	end

	framedata.JsonList = function(id, ...)
		if not id or not id["_type"] or id["_type"] ~= "json" then return {} end
		local curr = _private[id]["data"]
		for i = 1, select("#", ...) do
			if type(curr) ~= "table" then return {} end
			local k = select(i, ...)
			curr = curr[k]
		end
		if type(curr) ~= "table" then return {} end
		return table.clone(curr)
	end

--File System

	framedata.OnFileLoad = function(id, file, ...) end

	framedata.OnFileSave = function(id, file, ...) end

	framedata.FileExact = function(...)
		for i = 1, select('#', ...) do
			local oname = select(i, ...)
			local name
			if external then
				if string.sub(oname, 1, 1) == "/" then
					name = string.sub(oname, 2, #oname)
					local data = lfs.attributes(name)
					if data and data.mode == "file" then
						return name
					end
				else
					for _, datapath in ipairs(_datapaths) do
						if #oname > 0 then
							name = datapath .. oname
						else
							name = string.sub(datapath, 1, #datapath - 1)
						end
						local data = lfs.attributes(name)
						if data and data.mode == "file" then
							return "/" .. name
						end
					end
				end
			else
				if string.sub(oname, 1, 1) == "/" then
					name = string.sub(oname, 2, #oname)
					if love.filesystem.getInfo(name) then
						return name
					end
				else
					for _, datapath in ipairs(_datapaths) do
						if #oname > 0 then
							name = datapath..oname
						else
							name = string.sub(datapath, 1, #datapath - 1)
						end
						if love.filesystem.getInfo(name) then
							return "/" .. name
						end
					end
				end
			end
		end
	end

	framedata.FileRelative = function(oname)
		if string.sub(oname, 1, 1) == "/" then oname = string.sub(oname, 2) end
		for _, datapath in ipairs(_datapaths) do
			if string.sub(oname, 1, #datapath) == datapath then
				return string.sub(oname, #datapath+1)
			end
		end
		if string.sub(oname, 1, #_datapath_default) == _datapath_default then
			return string.sub(oname, #_datapath_default+1)
		end
	end

	framedata.FileExactAll = function(oname)
		local results = {}
		if type(oname) ~= "string" then return results end

		local paths = {}
		for _, datapath in ipairs(_datapaths) do
			table.insert(paths, datapath)
		end
		if not table.find(paths, _datapath_default) then
			table.insert(paths, _datapath_default)
		end

		local clean_oname = string.sub(oname, 1, 1) == "/" and string.sub(oname, 2) or oname

		for _, datapath in ipairs(paths) do
			local name = #clean_oname > 0 and (datapath .. clean_oname) or string.sub(datapath, 1, #datapath - 1)
			local full = "/" .. name
			if not table.find(results, full) then
				if external then
					local data = lfs.attributes(name)
					if data and data.mode == "file" then
						table.insert(results, full)
					end
				else
					if love.filesystem.getInfo(name) then
						table.insert(results, full)
					end
				end
			end
		end

		return results
	end

	framedata.FileList = function(path)
		local files = {}
		local list = {}

		for _, datapath in ipairs(_datapaths) do
			table.insert(list, datapath .. path)
		end
		table.insert(list, _datapath_default .. path)

		for _, dir in ipairs(list) do
			local full = string.sub(dir, 1, 1) == "/" and string.sub(dir, 2) or dir
			if external then
				for file in lfs.dir(full) do
					if file ~= "." and file ~= ".." and not table.find(files, file) then
						local attr = lfs.attributes(full .. "/" .. file)
						if attr and attr.mode == "file" then
							table.insert(files, file)
						end
					end
				end
			else
				for _, file in pairs(love.filesystem.getDirectoryItems(full)) do
					if file ~= "." and file ~= ".." and not table.find(files, file) then
						local attr = love.filesystem.getInfo(full .. "/" .. file)
						if attr and attr.type == "file" then
							table.insert(files, file)
						end
					end
				end
			end
		end

		return files
	end

	framedata.FileGetN = function(path) return #framedata.FileList(path) end
	framedata.FileGetName = function(path, num) return framedata.FileList(path)[num] end
	framedata.FileGetNum = function(path, name)
		for i, n in ipairs(framedata.FileList(path)) do
			if n == name then return i end
		end
	end

	framedata.FileDestroy = function(name)
		if nameCheck(name) then return true end
		local clean = string.sub(name, 1, 1) == "/" and string.sub(name, 2) or name
		local full = external and clean or (love.filesystem.getSaveDirectory() .. "/" .. clean)
		local ok, res = pcall(os.remove, full)
		return not (ok and res)
	end

	framedata.FileRename = function(name1, name2)
		if nameCheck(name1) or nameCheck(name2) then return true end
		local clean1 = string.sub(name1, 1, 1) == "/" and string.sub(name1, 2) or name1
		local clean2 = string.sub(name2, 1, 1) == "/" and string.sub(name2, 2) or name2
		local full1 = external and clean1 or (love.filesystem.getSaveDirectory() .. "/" .. clean1)
		local full2 = external and clean2 or (love.filesystem.getSaveDirectory() .. "/" .. clean2)
		local ok, res = pcall(os.rename, full1, full2)
		return not (ok and res)
	end

	framedata.FileClone = function(name1, name2)
		if nameCheck(name1) or nameCheck(name2) then return true end
		framedata.FileDestroy(name2)
		local src = getfilename(name1)
		if not src then return true end
		local dst = external and name2 or (love.filesystem.getSaveDirectory() .. "/" .. name2)
		local ok, f1 = pcall(io.open, src, "rb")
		if not ok or not f1 then return true end
		local ok2, f2 = pcall(io.open, dst, "wb")
		if not ok2 or not f2 then f1:close() return true end
		local ok3 = pcall(function()
			f2:write(f1:read("*all"))
		end)
		f1:close()
		f2:close()
		return not ok3
	end

	framedata.FileExists = function(oname)
		local name
		if external then
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				local data = lfs.attributes(name)
				if data and data.mode == "file" then
					return true
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath .. oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					local data = lfs.attributes(name)
					if data and data.mode == "file" then
						return true
					end
				end
			end
			return
		else
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				if love.filesystem.getInfo(name) then
					return true
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath..oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					if love.filesystem.getInfo(name) then
						return true
					end
				end
			end
			return false
		end
	end

	framedata.FileRead = function(oname)
		local name
		if external then
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				local data = lfs.attributes(name)
				if data and data.mode == "file" then
					local f = io.open(name, "rb")
					local filedata = f:read( "*all" )
					f:close()
					if filedata then
						return filedata
					end
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath .. oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					local data = lfs.attributes(name)
					if data and data.mode == "file" then
						local f = io.open(name, "rb")
						local filedata = f:read( "*all" )
						f:close()
						if filedata then
							return filedata
						end
					end
				end
			end
			return
		else
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				if love.filesystem.getInfo(name) then
					local filedata = love.filesystem.read(name)
					if filedata then
						return filedata
					end
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath..oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					if love.filesystem.getInfo(name) then
						local filedata = love.filesystem.read(name)
						if filedata then
							return filedata
						end
					end
				end
			end
			return nil
		end
	end

	framedata.FileWrite = function(oname, content)
		if not oname or content == nil then return true end
		local full
		if string.sub(oname, 1, 1) == "/" then
			full = string.sub(oname, 2)
		else
			full = getfilename(oname) or ((_datapaths[#_datapaths] or _datapath_default) .. oname)
		end
		if nameCheck(oname) or nameCheck(full) then return true end

		local data = tostring(content)

		if external then
			local f = io.open(full, "wb")
			if not f then return true end
			f:write(data)
			f:close()
			return false
		else
			local dir = full:match("^(.*)/[^/]+$")
			if dir then
				love.filesystem.createDirectory(dir)
			end
			local success = love.filesystem.write(full, data)
			return not success
		end
	end

	framedata.FileLoad = function(id, file, ...)
		if not id or not file then _raw = false return end
		local args = {...}
		local _type = id["_type"]

		local raw_path = getfilename(file)
		if not raw_path then _raw = false return end

		local full_path = tofullpath(raw_path)

		if _type == "image" then
			if args[1] or (args[1] == nil and _antialiasing_default) then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			if _public[id]["_file"] ~= full_path then
				if buffer_image[full_path] == nil then
					buffer_image[full_path] = loadFrameSequence(raw_path, loadImage)
				end
				_private[id]["file"] = buffer_image[full_path]
				_public[id]["_file"] = full_path
				if not _raw then
					_CE.OnFileLoad(id, full_path, unpack(args))
				end
			end

		elseif _type == "anim" then
			if _public[id]["_file"] ~= full_path then
				local aa = (args[1] or (args[1] == nil and _antialiasing_default)) and true or false
				if aa then
					love.graphics.setDefaultFilter("linear", "linear", 1)
				else
					love.graphics.setDefaultFilter("nearest", "nearest", 0)
				end
				local base = string.sub(raw_path, 1, #raw_path - 5)
				local sep = string.find(base, "/[^/]*$")
				local dir = sep and string.sub(base, 1, sep - 1) or ""
				local name = sep and string.sub(base, sep + 1) or base
				local spriteranim = Spriter:loadSpriter("", dir, name)
				spriteranim:setCurrentAnimationName(spriteranim:getAnimationNames()[1])
				spriteranim["antialiasing"] = aa
				_private[spriteranim] = {["parent"] = id}
				_private[id]["dir"] = dir
				_private[id]["file"] = spriteranim
				_public[id]["_file"] = full_path
				if _private[id]["overrides"] and #_private[id]["overrides"] > 0 then
					spriteranim:loadFilesAndFolders()
					spriteranim:updateFileReferences()
				end
				if not _raw then
					_CE.OnFileLoad(id, full_path, unpack(args))
				end
			end

		elseif _type == "text" then
			if args[2] or (args[2] == nil and _antialiasing_default) then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			local is_ttf = type(args[1]) == "number"
			if is_ttf then
				local size = args[1]
				if _public[id]["_file"] ~= full_path or _public[id]["file.fontsize"] ~= size then
					buffer_font[full_path] = buffer_font[full_path] or {}
					if buffer_font[full_path][size] == nil then
						buffer_font[full_path][size] = loadFont(raw_path, size)
					end
					_private[id]["font"] = buffer_font[full_path][size]
					_private[id]["file"] = nil
					_private[id]["text"]:setFont(_private[id]["font"])
					_public[id]["_file"] = full_path
					_public[id]["file.fontsize"] = size

					local w, h = getTextDimensions(id)
					_private[id]["renderzone"] = (w + h) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))

					if not _raw then
						_CE.OnFileLoad(id, full_path, unpack(args))
					end
				end
			else
				local charlist = args[1] or " abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,!?-+/():;%&`'*#=[]\""
				if _public[id]["_file"] ~= full_path then
					if buffer_imagefont[full_path] == nil then
						buffer_imagefont[full_path] = loadFrameSequence(raw_path, loadImageFont, charlist)
					end
					_private[id]["font"] = nil
					_private[id]["file"] = buffer_imagefont[full_path]
					_private[id]["text"]:setFont(buffer_imagefont[full_path][1])
					_public[id]["_file"] = full_path
					_public[id]["file.fontsize"] = nil

					local w, h = getTextDimensions(id)
					_private[id]["renderzone"] = (w + h) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))

					if not _raw then
						_CE.OnFileLoad(id, full_path, unpack(args))
					end
				end
			end

		elseif _type == "video" then
			if args[1] or (args[1] == nil and _antialiasing_default) then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			if _public[id]["_file"] ~= full_path then
				if _private[id]["video"] then
					_private[id]["video"]:release()
				end
				local vid = loadVideo(raw_path)
				if vid then
					_private[id]["video"] = vid
					_public[id]["_file"] = full_path
					_private[id]["renderzone"] = (vid:getWidth() + vid:getHeight()) * math.max(math.abs(_public[id]["size.x"]), math.abs(_public[id]["size.y"]))
					if id["active"] and _public[id]["playing"] then
						vid:play()
					end
					if not _raw then
						_CE.OnFileLoad(id, full_path, unpack(args))
					end
				end
			end

		elseif _type == "motif" then
			if args[1] or (args[1] == nil and _antialiasing_default) then
				love.graphics.setDefaultFilter("linear", "linear", 1)
			else
				love.graphics.setDefaultFilter("nearest", "nearest", 0)
			end
			local wx = _public[id]["wrap.x"] and "repeat" or "clampzero"
			local wy = _public[id]["wrap.y"] and "repeat" or "clampzero"
			local buf_key = full_path .. "|" .. wx .. "|" .. wy
			if _public[id]["_file"] ~= full_path or _private[id]["_buf_key"] ~= buf_key then
				if buffer_motif[buf_key] == nil then
					local frames = loadFrameSequence(raw_path, loadImage)
					for _, img in ipairs(frames) do
						img:setWrap(wx, wy)
					end
					buffer_motif[buf_key] = frames
				end
				_private[id]["file"] = buffer_motif[buf_key]
				_private[id]["_buf_key"] = buf_key
				_public[id]["_file"] = full_path
				_private[id]["renderzone"] = math.abs(_public[id]["scale.x"]) + math.abs(_public[id]["scale.y"])
				if not _raw then
					_CE.OnFileLoad(id, full_path, unpack(args))
				end
			end

		elseif _type == "shader" then
			if _public[id]["_file"] ~= full_path then
				if buffer_shader[full_path] == nil then
					buffer_shader[full_path] = love.graphics.newShader(FileRead(full_path))
				end
				_private[id]["file"] = buffer_shader[full_path]
				_private[id]["args"] = args[1]
				_public[id]["_file"] = full_path
				if not _raw then
					_CE.OnFileLoad(id, full_path, unpack(args))
				end
			end

		elseif _type == "ini" then
			if _public[id]["_file"] ~= full_path then
				_private[id]["data"] = LIP.load(raw_path)
				_public[id]["_file"] = full_path
				if not _raw and _public[id]["callbacks"] then
					_CE.OnFileLoad(id, full_path, unpack(args))
				end
			end
		
		elseif _type == "json" then
			if _public[id]["_file"] ~= full_path then
				local content = FileRead(full_path)
				if content then
					local decoded, _, err = json.decode(content, 1, nil, nil, nil)
					if decoded and type(decoded) == "table" then
						_private[id]["data"] = decoded
						_public[id]["_file"] = full_path
						if not _raw and _public[id]["callbacks"] then
							_CE.OnFileLoad(id, full_path, unpack(args))
						end
					else
						Print("JSON parse error in \"" .. full_path .. "\": " .. tostring(err))
					end
				end
			end
		
		end

		_raw = false
	end

	framedata.FileSave = function(id, file, ...)
		if not id or not file then _raw = false return true end
		local full
		if string.sub(file, 1, 1) == "/" then
			full = string.sub(file, 2)
		else
			full = getfilename(file) or ((_datapaths[#_datapaths] or _datapath_default) .. file)
		end
		if nameCheck(file) or nameCheck(full) then _raw = false return true end

		local err = false

		if id["_type"] == "ini" then
			local data = _private[id]["data"]
			if not data then _raw = false return true end
			local ok = pcall(LIP.save, full, data)
			err = not ok
		elseif id["_type"] == "json" then
			local data = _private[id]["data"]
			if not data then _raw = false return true end
			local ok, encoded = pcall(json.encode, data, { indent = _public[id]["indent"] })
			if not ok or not encoded then _raw = false return true end

			if external then
				local f = io.open(full, "wb")
				if not f then _raw = false return true end
				f:write(encoded)
				f:close()
				err = false
			else
				local dir = full:match("^(.*)/[^/]+$")
				if dir then
					love.filesystem.createDirectory(dir)
				end
				local success = love.filesystem.write(full, encoded)
				err = not success
			end
		end

		if not err and not _raw and (_public[id]["callbacks"] == nil or _public[id]["callbacks"]) then
			_CE.OnFileSave(id, tofullpath(full), ...)
		end
		_raw = false
		return err
	end

	framedata.DirList = function(path)
		local dirs = {}
		local list = {}

		for _, datapath in ipairs(_datapaths) do
			table.insert(list, datapath .. path)
		end
		table.insert(list, _datapath_default .. path)

		for _, dir in ipairs(list) do
			local full = string.sub(dir, 1, 1) == "/" and string.sub(dir, 2) or dir
			if external then
				for entry in lfs.dir(full) do
					if entry ~= "." and entry ~= ".." and not table.find(dirs, entry) then
						local attr = lfs.attributes(full .. "/" .. entry)
						if attr and attr.mode == "directory" then
							table.insert(dirs, entry)
						end
					end
				end
			else
				for _, entry in pairs(love.filesystem.getDirectoryItems(full)) do
					if entry ~= "." and entry ~= ".." and not table.find(dirs, entry) then
						local attr = love.filesystem.getInfo(full .. "/" .. entry)
						if attr and attr.type == "directory" then
							table.insert(dirs, entry)
						end
					end
				end
			end
		end

		return dirs
	end

	framedata.DirGetN = function(path) return #framedata.DirList(path) end
	framedata.DirGetName = function(path, num) return framedata.DirList(path)[num] end
	framedata.DirGetNum = function(path, name)
		for i, n in ipairs(framedata.DirList(path)) do
			if n == name then return i end
		end
	end

	framedata.DirCreate = function(name)
		local full = string.sub(name, 1, 1) == "/" and string.sub(name, 2) or (_datapaths[1] .. name)
		if nameCheck(name) or nameCheck(full) then return true end
		if external then
			lfs.mkdir(full)
		else
			love.filesystem.createDirectory(full)
		end
	end

	framedata.DirDestroy = function(name)
		if nameCheck(name) then return true end
		for _, f in ipairs(framedata.FileList(name)) do
			framedata.FileDestroy(name .. "/" .. f)
		end
		for _, d in ipairs(framedata.DirList(name)) do
			framedata.DirDestroy(name .. "/" .. d)
		end
		local clean = string.sub(name, 1, 1) == "/" and string.sub(name, 2) or name
		local full = external and clean or (love.filesystem.getSaveDirectory() .. "/" .. clean)
		local ok, res = pcall(lfs.rmdir, full)
		return not (ok and res)
	end

	framedata.DirRename = function(name1, name2)
		if nameCheck(name1) or nameCheck(name2) then return true end
		local clean1 = string.sub(name1, 1, 1) == "/" and string.sub(name1, 2) or name1
		local clean2 = string.sub(name2, 1, 1) == "/" and string.sub(name2, 2) or name2
		local full1 = external and clean1 or (love.filesystem.getSaveDirectory() .. "/" .. clean1)
		local full2 = external and clean2 or (love.filesystem.getSaveDirectory() .. "/" .. clean2)
		local ok, res = pcall(os.rename, full1, full2)
		return not (ok and res)
	end

	framedata.DirClone = function(name1, name2)
		if nameCheck(name1) or nameCheck(name2) then return true end
		if external then
			local full2 = string.sub(name2, 1, 1) == "/" and string.sub(name2, 2) or name2
			lfs.mkdir(full2)
		else
			local clean2 = string.sub(name2, 1, 1) == "/" and string.sub(name2, 2) or name2
			love.filesystem.createDirectory(clean2)
		end
		for _, f in ipairs(framedata.FileList(name1)) do
			framedata.FileClone(name1 .. "/" .. f, name2 .. "/" .. f)
		end
		for _, d in ipairs(framedata.DirList(name1)) do
			framedata.DirClone(name1 .. "/" .. d, name2 .. "/" .. d)
		end
	end

	framedata.DirExists = function(oname)
		local name
		if external then
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				local data = lfs.attributes(name)
				if data and data.mode == "directory" then
					return true
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath .. oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					local data = lfs.attributes(name)
					if data and data.mode == "directory" then
						return true
					end
				end
			end
			return
		else
			if string.sub(oname, 1, 1) == "/" then
				name = string.sub(oname, 2, #oname)
				if love.filesystem.getInfo(name) then
					return true
				end
			else
				for _, datapath in ipairs(_datapaths) do
					if #oname > 0 then
						name = datapath..oname
					else
						name = string.sub(datapath, 1, #datapath - 1)
					end
					if love.filesystem.getInfo(name) then
						return true
					end
				end
			end
			return false
		end
	end

--Discord

	function DiscordStart(app)
		if discord then
		app = app or discord_app_default
			discord.initialize(app, true, steam)
			nextPresenceUpdate = 0
			presence = nil
			presence = {}
			discord_running = true
		end
	end

	function DiscordStop()
		if discord then
			discord.shutdown()
			discord_running = false
		end
	end

	if discord then
		function discord.ready(userId, username, discriminator, avatar)
		end

		function discord.disconnected(errorCode, message)	
		end

		function discord.errored(errorCode, message)
		end

		function discord.joinGame(joinSecret)
		end

		function discord.spectateGame(spectateSecret)
		end

		function discord.joinRequest(userId, username, discriminator, avatar)
		end
	end

--Input

	framedata.OnInput = function(key, source, index, scancode, isrepeat) end

	framedata.OnInputR = function(key, source, index) end

	framedata.OnInputT = function(key) end

	framedata.OnGamepadAdd = function(index) end

	framedata.OnGamepadRemove = function(index) end

	framedata.InputPressed = function(key, source, index)
		if not pauseinput then 
			source = source or "keyboard"

			local result = false

			if source == "keyboard" then
				result = result or love.keyboard.isDown(key)
				if result then return true else return false end
			elseif source == "mouse" then
				if key == "mbleft" then
					return love.mouse.isDown(1)
				elseif key == "mbmiddle" then
					return love.mouse.isDown(3)
				elseif key == "mbright" then
					return love.mouse.isDown(2)
				end
			elseif source == "gamepad" and index and index == 0 and virtualgamepad then
				if key == "lsleft" then
					key = "left"
				elseif key == "lsright" then
					key = "right"
				elseif key == "lsup" then
					key = "up"
				elseif key == "lsdown" then
					key = "down"
				elseif key == "rsleft" then
					key = "left"
				elseif key == "rsright" then
					key = "right"
				elseif key == "rsup" then
					key = "up"
				elseif key == "rsdown" then
					key = "down"
				elseif key == "dpleft" then
					key = "left"
				elseif key == "dpright" then
					key = "right"
				elseif key == "dpup" then
					key = "up"
				elseif key == "dpdown" then
					key = "down"
				elseif key == "triggerleft" then
					key = "l"
				elseif key == "triggerright" then
					key = "r"
				end
				result = result or vpad_pressed[key]
				if result then return true else return false end
			elseif source == "gamepad" and index and index > 0 then
				_joystick[index] = _joystick[index] or {}
				if _joystick[index].g then
					if key == "left" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("leftx")) < 0 or Rnd(_joystick[index].g:getGamepadAxis("rightx")) < 0 or _joystick[index].g:isGamepadDown("dpleft")
					elseif key == "right" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("leftx")) > 0 or Rnd(_joystick[index].g:getGamepadAxis("rightx")) > 0 or _joystick[index].g:isGamepadDown("dpright")
					elseif key == "up" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("lefty")) < 0 or Rnd(_joystick[index].g:getGamepadAxis("righty")) < 0 or _joystick[index].g:isGamepadDown("dpup")
					elseif key == "down" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("lefty")) > 0 or Rnd(_joystick[index].g:getGamepadAxis("righty")) > 0 or _joystick[index].g:isGamepadDown("dpdown")
					elseif key == "lsleft" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("leftx")) < 0
					elseif key == "lsright" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("leftx")) > 0
					elseif key == "lsup" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("lefty")) < 0
					elseif key == "lsdown" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("lefty")) > 0
					elseif key == "rsleft" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("rightx")) < 0
					elseif key == "rsright" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("rightx")) > 0
					elseif key == "rsup" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("righty")) < 0
					elseif key == "rsdown" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("righty")) > 0
					elseif key == "triggerleft" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("triggerleft")) > 0
					elseif key == "triggerright" then
						result = result or Rnd(_joystick[index].g:getGamepadAxis("triggerright")) > 0
					else
						result = result or _joystick[index].g:isGamepadDown(key)
					end
					if result then return true else return false end
				end
			elseif source == "gamepad" and not index then
				if virtualgamepad then
					result = result or InputPressed(key, source, 0)
				end
				for i = 1, #_joystick do
					result = result or InputPressed(key, source, i)
				end
				if result then return true else return false end
			end

			if result then return true else return false end
		end
	end

	function love.keypressed(key, scancode, isrepeat)
		_CE.OnInput(key, "keyboard", 0, scancode, isrepeat)
	end

	function love.textinput(key)
		_CE.OnInputT(key)
	end

	function love.gamepadpressed(joystick, button)
		if not pauseinput then
			local index = 1
			for i = 1, #_joystick do
				if _joystick[i] and _joystick[i].g == joystick then
					index = i
					break
				end
			end
			_CE.OnInput(button, "gamepad", index)
		end
	end

	function love.joystickadded(joystick)
		if joystick:isGamepad() then
			local i = 1
			for n = 1, #_joystick + 1 do
				if not _joystick[n] or (_joystick[n] and (_joystick[n].g == joystick or _joystick[n].g == nil)) then
					i = n
					break
				end
			end
			_joystick[i] = nil
			_joystick[i] = {}
			_joystick[i].g = joystick
			_CE.OnGamepadAdd(i)
		end
	end

	function love.joystickremoved(joystick)
		for i = 1, #_joystick do
			if _joystick[i] and _joystick[i].g == joystick then
				_CE.OnGamepadRemove(i)
				_joystick[i].g = nil
				break
			end
		end
	end

	function love.touchpressed(id, x, y, dx, dy, pressure)
		touches[id] = {
			x = x,
			y = y,
			dx = dx,
			dy = dy,
			pressure = pressure
		}
	end

	function love.touchreleased(id, x, y, dx, dy, pressure)
		touches[id] = nil
	end

	function love.touchmoved(id, x, y, dx, dy, pressure)
		touches[id] = {
			x = x,
			y = y,
			dx = dx,
			dy = dy,
			pressure = pressure
		}
	end

--Collision

	framedata.OnCollide = function(id1, id2, nx, ny, len, nvelx, nvely) end

	framedata.OnCollideStart = function(id1, id2, nx, ny, len, nvelx, nvely) end

	framedata.OnCollideEnd = function(id1, id2) end

	framedata.Overlap = function(id, id2, x, y, usevel, sx, sy, a, velx, vely)
		if id["_type"] == "hitbox" or id["_type"] == "entity" or id["_type"] == "collisionbox" then
			x = x or 0
			y = y or 0
			velx = velx or _public[id]["velx"] or 0
			vely = vely or _public[id]["vely"] or 0
			if usevel and velx * x + vely * y < 0 then return false, 0, 0 end
			if not _private[id2]["shape"] then return false, 0, 0 end
			local id_x1, id_y1, id_x2, id_y2 = _private[id]["shape"]:bbox()
			local shape
			if sx or sy then
				shape = cget(sx, sy)
				local angle = 0 - math.rad(a or 0)
				shape:moveTo(
					_public[id]["x"] + x,
					_public[id]["y"] + y
				)
				shape:setRotation(angle, _public[id]["x"] + x, _public[id]["y"] + y)
			else
				shape = _private[id]["shape"]
				local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
				if a then
					angle = 0 - math.rad(a)
				end
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
				shape:moveTo(
					(_public[id]["x"] + x) - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
					(_public[id]["y"] + y) + math.sin(angle) * offset_x + math.cos(angle) * offset_y
				)
			end
			local result, nx, ny = true, 0, 0
			local v = math.sqrt(0.5)
			local collide, dx, dy = shape:collidesWith(_private[id2]["shape"])
			if not collide or (dx == 0 and dy == 0)
			or _public[id2]["layer"] ~= _public[id]["layer"]
			or (
				not _public[id]["collisions"][_public[id2]["c0"]]
				and not _public[id]["collisions"][_public[id2]["c1"]]
				and not _public[id]["collisions"][_public[id2]["c2"]]
			) then
				result = false
			elseif id2["_type"] == "platform" then
				local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = _private[id2]["shape"]:bbox()
				local sa, ca = math.sin(_public[id2]["angle"]), -math.cos(_public[id2]["angle"])
				local overlap = (ca <= -v and id_y2 <= candidate_y1) or (ca >= v and id_y1 >= candidate_y2) or (sa <= -v and id_x2 <= candidate_x1) or (sa >= v and id_x1 >= candidate_x2)
				if not overlap then
					if _public[id]["shape"] == "circle" then
						if ((_public[id]["x"] - _public[id2]["x"]) * sa + (_public[id]["y"] - _public[id2]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
							result = false
						end
					else
						local x, y = _public[id2]["x"], _public[id2]["y"]
						local points = getPoints(id)
						for _, point in ipairs(points) do
							if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
								result = false
								break
							end
						end
					end
				end
			end
			if result then
				local nl = math.sqrt(dx * dx + dy * dy)
				result, nx, ny = true, approx(dx / nl), approx(dy / nl)
			end
			if not (sx or sy) then
				shape:moveTo(_public[id]["x"], _public[id]["y"])
				shape:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
			end
			return result, nx, ny
		end
	end

	framedata.CollisionTest = function(id, x, y, usevel, sx, sy, a, velx, vely)
		if id["_type"] == "hitbox" or id["_type"] == "entity" then
			x = x or 0
			y = y or 0
			velx = velx or _public[id]["velx"] or 0
			vely = vely or _public[id]["vely"] or 0
			if usevel and velx * x + vely * y < 0 then return false, 0, 0 end
			local id_x1, id_y1, id_x2, id_y2 = _private[id]["shape"]:bbox()
			local shape
			if sx or sy then
				shape = cget(sx, sy)
				local angle = 0 - math.rad(a or 0)
				shape:moveTo(
					_public[id]["x"] + x,
					_public[id]["y"] + y
				)
				shape:setRotation(angle, _public[id]["x"] + x, _public[id]["y"] + y)
			else
				shape = _private[id]["shape"]
				local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
				if a then
					angle = 0 - math.rad(a)
				end
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
				shape:moveTo(
					(_public[id]["x"] + x) - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
					(_public[id]["y"] + y) + math.sin(angle) * offset_x + math.cos(angle) * offset_y
				)
			end
			local ids, nxs, nys, lens = {}, {}, {}, {}
			local v = math.sqrt(0.5)
			local candidates = HC.collisions(shape)
			local cands = {}
			for candidate, sv in pairs(candidates) do
				local parent = candidate["parent"]
				local dx, dy = sv.x, sv.y
				if (dx == 0 and dy == 0)
				or not parent
				or _public[parent]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[parent]["c0"]]
					and not _public[id]["collisions"][_public[parent]["c1"]]
					and not _public[id]["collisions"][_public[parent]["c2"]]
				) then
					candidates[candidate] = nil
				elseif parent["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[parent]["angle"]), -math.cos(_public[parent]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1) or (ca >= v and id_y1 >= candidate_y2) or (sa <= -v and id_x2 <= candidate_x1) or (sa >= v and id_x1 >= candidate_x2)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[parent]["x"]) * sa + (_public[id]["y"] - _public[parent]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								candidates[candidate] = nil
							end
						else
							local x, y = _public[parent]["x"], _public[parent]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									candidates[candidate] = nil
									break
								end
							end
						end
					end
				end
				local len = math.sqrt(dx * dx + dy * dy)
				if parent and len > 1e-6 then
					local velx, vely, nx, ny = _public[id]["velx"], _public[id]["vely"], dx / len, dy / len
					if _public[id]["callbacks"] then
						if not _private[id]["collisions"][parent] or not _private[parent]["collisions"][parent] then
							table.insert(cands, {parent, nx, ny, len})
						end
					end
				end
			end
			table.sort(cands, collision_sorter)
			for _, cand in ipairs(cands) do
				local parent, nx, ny, len = cand[1], cand[2], cand[3], cand[4]
				ids[#ids+1] = parent
				nxs[#nxs+1] = nx
				nys[#nys+1] = ny
				lens[#lens+1] = len
			end
			if not (sx or sy) then
				shape:moveTo(_public[id]["x"], _public[id]["y"])
				shape:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
			end
			return ids, nxs, nys, lens
		end
	end

	framedata.CollisionCheck = function(id, x, y, usevel, sx, sy, a, velx, vely)
		if id["_type"] == "hitbox" or id["_type"] == "entity" then
			x = x or 0
			y = y or 0
			velx = velx or _public[id]["velx"] or 0
			vely = vely or _public[id]["vely"] or 0
			if usevel and velx * x + vely * y < 0 then return false, 0, 0 end
			local id_x1, id_y1, id_x2, id_y2 = _private[id]["shape"]:bbox()
			local shape
			if sx or sy then
				shape = cget(sx, sy)
				local angle = 0 - math.rad(a or 0)
				shape:moveTo(
					_public[id]["x"] + x,
					_public[id]["y"] + y
				)
				shape:setRotation(angle, _public[id]["x"] + x, _public[id]["y"] + y)
			else
				shape = _private[id]["shape"]
				local angle, offset_x, offset_y = _public[id]["angle"], _private[id]["offset.x"], _private[id]["offset.y"]
				if a then
					angle = 0 - math.rad(a)
				end
				shape:setRotation(angle, _public[id]["x"], _public[id]["y"])
				shape:moveTo(
					(_public[id]["x"] + x) - math.cos(angle) * offset_x - math.sin(angle) * offset_y,
					(_public[id]["y"] + y) + math.sin(angle) * offset_x + math.cos(angle) * offset_y
				)
			end
			local result = false
			local v = math.sqrt(0.5)
			local candidates = HC.collisions(shape)
			for candidate, separating_vector in pairs(candidates) do
				local parent = candidate["parent"]
				if (separating_vector.x == 0 and separating_vector.y == 0)
				or not parent
				or parent["_type"] == "hitbox"
				or _public[parent]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[parent]["c0"]]
					and not _public[id]["collisions"][_public[parent]["c1"]]
					and not _public[id]["collisions"][_public[parent]["c2"]]
				) then
					candidates[candidate] = nil
				elseif parent["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[parent]["angle"]), -math.cos(_public[parent]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1) or (ca >= v and id_y1 >= candidate_y2) or (sa <= -v and id_x2 <= candidate_x1) or (sa >= v and id_x1 >= candidate_x2)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[parent]["x"]) * sa + (_public[id]["y"] - _public[parent]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								candidates[candidate] = nil
							end
						else
							local x, y = _public[parent]["x"], _public[parent]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									candidates[candidate] = nil
									break
								end
							end
						end
					end
				end
				if candidates[candidate] ~= nil then
					result = true
					break
				end
			end 
			if not (sx or sy) then
				shape:moveTo(_public[id]["x"], _public[id]["y"])
				shape:setRotation(_public[id]["angle"], _public[id]["x"], _public[id]["y"])
			end
			return result
		end
	end

--Frame

	framedata.OnStart = function() end

	framedata.OnEnd = function(newframe) end

	framedata.FrameLoad = function(newframe)
		if not newframe then
			love.event.quit()
		end

		if _CE.OnEnd then
			_CE.OnEnd(newframe)
		end

		_CE.pairs = pairs
		_CE.ipairs = ipairs
		_CE.next = next
		_CE.tostring = tostring
		_CE.tonumber = tonumber
		_CE.type = type
		_CE.pcall = pcall
		_CE.xpcall = xpcall
		_CE.assert = assert
		_CE.error = error
		_CE.select = select
		_CE.unpack = unpack

		_CE.string = table.clone(string)
		_CE.table = table.clone(table)
		_CE.math = table.clone(math)
		_CE.utf8 = require("utf8")
		_CE.enet = require("enet")

		_CE.load = function(chunk, chunkname)
			if type(chunk) ~= "string" then return nil, "Only string chunks allowed" end
			return load(chunk, chunkname or "sandbox", "t", _CE)
		end

		_CE.xpcall = function(f, msgh, ...)
			return xpcall(f, function(err)
				if type(msgh) == "function" then
					local ok, res = pcall(msgh, tostring(err))
					if ok then return res end
				end
				return tostring(err)
			end, ...)
		end

		_CE.getmetatable = function(t)
			if type(t) == "string" then return nil end
			return getmetatable(t)
		end

		_CE.setmetatable = function(t, mt)
			if type(t) ~= "table" then error("Can only set metatable on tables") end
			return setmetatable(t, mt)
		end

		_CE.getfenv = function() return _CE end

		_CE.setfenv = function(f, env)
			if type(f) == "number" then error("Cannot change environment by stack level") end
			return setfenv(f, env)
		end

		_CE._G = _CE

		for name, f in pairs(framedata) do
			if type(f) == "function" then
				local wrapped = wrapAPI(f)
				if setfenv then
					setfenv(wrapped, _CE)
				end
				_CE[name] = wrapped
			end
		end

		local survived = {}
		local survived_set = {}
		local survived_layers = {}

		local function markSurvived(id)
			if type(id) == "table" and id["_type"] and not survived_set[id] then
				survived_set[id] = true
				table.insert(survived, id)

				-- Спасаем привязанные шейдеры объекта
				local shaders = _public[id] and _public[id]["shaders"]
				if type(shaders) == "table" then
					for _, sh in ipairs(shaders) do
						markSurvived(sh)
					end
				end
			end
		end

		for l_num, l_data in pairs(_layer) do
			if type(l_num) == "number" and type(l_data) == "table" and l_data["_persistent"] then
				local props = {}
				for k, v in pairs(l_data) do
					if k == "shaders" and type(v) == "table" then
						local copy = {}
						for idx, sh in ipairs(v) do copy[idx] = sh end
						props[k] = copy
					else
						props[k] = type(v) == "table" and table.clone(v) or v
					end
				end
				survived_layers[l_num] = props

				if type(props["shaders"]) == "table" then
					for _, sh in ipairs(props["shaders"]) do
						markSurvived(sh)
					end
				end
			end
		end

		for i, id in pairs(_instance) do
			if type(i) == "number" and type(id) == "table" and id["_type"] then
				local pub = _public[id]
				local l = pub and pub["layer"]
				local is_pers = pub and pub["_persistent"]

				if type(l) == "number" and survived_layers[l] then
					is_pers = true
				elseif type(l) == "table" and l["_type"] == "sublayer" and _public[l] and _public[l]["_persistent"] then
					is_pers = true
				end

				if is_pers then
					markSurvived(id)
				end
			end
		end

		for i, id in pairs(_instance) do
			if type(i) == "number" then
				if not survived_set[id] then
					Destroy(id)
				end
				_instance[i] = nil
			elseif type(i) == "string" then
				_instance[i] = {}
			end
		end

		for i in pairs(_layer) do
			_layer[i] = nil
		end
		_layerindex = {}
		_maxlayer = 1

		for l_num, props in pairs(survived_layers) do
			_layer[l_num] = props
			_layerindex[props] = l_num
			if l_num > _maxlayer then
				_maxlayer = l_num
			end
		end

		local survived_timers = {}
		for _, t in pairs(_timer) do
			if type(t) == "table" and t["_persistent"] then
				table.insert(survived_timers, t)
			end
		end
		for i in pairs(_timer) do
			_timer[i] = nil
		end
		for i, t in ipairs(survived_timers) do
			t["_i"] = i
			_timer[i] = t
			if t["layer"] and not _layer[t["layer"]] then
				Create("layer", t["layer"])
			end
		end

		_luareqd = {}
		_luahooks = {}

		for sx in pairs(_cbuffer) do
			for sy in pairs(_cbuffer[sx]) do
				HC.remove(_cbuffer[sx][sy])
				_cbuffer[sx][sy] = nil
			end
			_cbuffer[sx] = nil
		end

		if solver then
			solver.clear()
		end

		local keep_channels = {}
		for _, id in ipairs(survived) do
			local ch = _public[id] and _public[id]["channel"]
			if ch ~= nil then
				keep_channels[tostring(ch)] = true
			end
		end
		for ch_id, ch_data in pairs(_channel) do
			if not (ch_data["_persistent"] or keep_channels[ch_id]) then
				_channel[ch_id] = nil
			end
		end

		if _clearbuffers then
			local keep_image, keep_imagefont, keep_font, keep_motif, keep_shader, keep_sound, keep_stream, keep_vidcache = {}, {}, {}, {}, {}, {}, {}, {}

			for _, id in ipairs(survived) do
				local pub = _public[id]
				local priv = _private[id]
				local _type = rawget(id, "_type")
				local fpath = pub and pub["_file"]

				if fpath then
					if _type == "image" then
						keep_image[fpath] = true
					elseif _type == "text" then
						if pub["file.fontsize"] then
							keep_font[fpath] = keep_font[fpath] or {}
							keep_font[fpath][pub["file.fontsize"]] = true
						else
							keep_imagefont[fpath] = true
						end
					elseif _type == "motif" then
						if priv and priv["_buf_key"] then
							keep_motif[priv["_buf_key"]] = true
						end
					elseif _type == "shader" then
						keep_shader[fpath] = true
					elseif _type == "sound" then
						keep_sound[fpath] = true
					elseif _type == "stream" then
						keep_stream[fpath] = true
					elseif _type == "video" then
						local raw_p = string.sub(fpath, 2)
						keep_vidcache["_vidcache/" .. raw_p:gsub("[^%w%.%-_]", "_")] = true
					end
				end
			end

			for i in pairs(buffer_image) do
				if not keep_image[i] then
					if type(buffer_image[i]) == "table" then
						for j in pairs(buffer_image[i]) do buffer_image[i][j] = nil end
					end
					buffer_image[i] = nil
				end
			end
			for i in pairs(buffer_imagefont) do
				if not keep_imagefont[i] then
					if type(buffer_imagefont[i]) == "table" then
						for j in pairs(buffer_imagefont[i]) do buffer_imagefont[i][j] = nil end
					end
					buffer_imagefont[i] = nil
				end
			end
			for i in pairs(buffer_font) do
				if type(buffer_font[i]) == "table" then
					local has_kept = false
					for size in pairs(buffer_font[i]) do
						if keep_font[i] and keep_font[i][size] then
							has_kept = true
						else
							buffer_font[i][size] = nil
						end
					end
					if not has_kept then buffer_font[i] = nil end
				else
					buffer_font[i] = nil
				end
			end
			for i in pairs(buffer_motif) do
				if not keep_motif[i] then
					if type(buffer_motif[i]) == "table" then
						for j in pairs(buffer_motif[i]) do buffer_motif[i][j] = nil end
					end
					buffer_motif[i] = nil
				end
			end
			if _audio_effects_supported then
				if not (next(keep_sound) or next(keep_stream) or next(keep_vidcache)) then
					for _, eff_name in pairs(_audio_effect_cache) do
						pcall(love.audio.removeEffect, eff_name)
					end
					_audio_effect_cache = {}
					_audio_effect_count = 0
				end
			end
			for i in pairs(buffer_shader) do
				if not keep_shader[i] then buffer_shader[i] = nil end
			end
			for i in pairs(buffer_sound) do
				if not keep_sound[i] then buffer_sound[i] = nil end
			end
			for i in pairs(buffer_stream) do
				if not keep_stream[i] then buffer_stream[i] = nil end
			end
			if love.filesystem.getInfo("_vidcache") then
				for _, file in ipairs(love.filesystem.getDirectoryItems("_vidcache")) do
					local full_cache = "_vidcache/" .. file
					if not keep_vidcache[full_cache] then
						love.filesystem.remove(full_cache)
					end
				end
				if #love.filesystem.getDirectoryItems("_vidcache") == 0 then
					love.filesystem.remove("_vidcache")
				end
			end
		end

		pauseinput = false
		pausedaudio = {}

		_framevalues = {}

		_suspend = nil

		tick = 0

		starttime = love.timer.getTime()

		local max_survived_i = 0

		table.sort(survived, function(a, b)
			local oa = (_public[a] and _public[a]["order"]) or 0
			local ob = (_public[b] and _public[b]["order"]) or 0
			if oa ~= ob then return oa < ob end
			return (rawget(a, "_i") or 0) < (rawget(b, "_i") or 0)
		end)

		for _, id in ipairs(survived) do
			local idx = rawget(id, "_i")
			local _type = rawget(id, "_type")

			if idx > max_survived_i then
				max_survived_i = idx
			end

			_instance[idx] = id
			if not _instance[_type] then _instance[_type] = {} end
			_instance[_type][idx] = id

			if _type == "sublayer" then
				_layerindex[id] = id
				if _instance["camera"] then
					for _, c in pairs(_instance["camera"]) do
						syncSublayerCanvas(id, c)
					end
				end
			end

			local l = _public[id] and _public[id]["layer"]
			if l ~= nil then
				if type(l) == "table" and l["_type"] == "sublayer" then
					local list = _private[l] and _private[l]["instances"]
					if list and not table.find(list, id) then
						table.insert(list, id)
						_public[id]["order"] = #list
					end
				elseif type(l) == "number" then
					if not _layer[l] then
						Create("layer", l)
					end
					if _type == "image" or _type == "anim" or _type == "text" or _type == "video" or _type == "motif" or _type == "primitive" then
						table.insert(_layer[l], id)
						_public[id]["order"] = #_layer[l]
					end
				end
			end
		end

		_instance_maxi = max_survived_i + 1

		frame = newframe

		Suspend()
		
		LuaExecute("scripts/main")

		_CE.OnLuaReload()

		_CE.OnStart()
	end

	function love.load()
		for name, f in pairs(framedata) do
			_G[name] = f
		end
		math.randomseed(os.time())
		love.keyboard.setKeyRepeat(true)
		love.graphics.setDefaultFilter("nearest", "nearest", 0)
		love.audio.setDistanceModel("linearclamped")
		FrameLoad(frame)
	end

	function love.quit()
		if _instance["video"] then
			for _, id in pairs(_instance["video"]) do
				Destroy(id)
			end
		end
		clearVideoCache()
		_CE.OnEnd()
		if discord then
			discord.shutdown()
		end
	end

	function love.resize(w, h)
		if virtualgamepad then
			updateVirtualGamepad(w, h)
		end
	end

--Physics

	local function impulseSolve(id, shape, brod, candidate, dx, dy, len, nx, ny, radius)
		local contact_x, contact_y
		local cx, cy = shape:center()
		cx, cy = cx + dx, cy + dy
		if _public[id]["shape"] == "circle" then
			contact_x, contact_y = cx - nx * radius, cy - ny * radius
		else
			local points = getPoints(id)
			for _, point in ipairs(points) do
				local px, py = point[1], point[2]
				if candidate:contains(px, py) then
					contact_x = ((contact_x or px + dx) + px + dx) / 2
					contact_y = ((contact_y or py + dy) + py + dy) / 2
				end
			end
		end
		if _public[brod]["shape"] == "circle" then
			local cx, cy = candidate:center()
			contact_x, contact_y = cx + nx * _private[brod]["radius"], cy + ny * _private[brod]["radius"]
		else
			local points = getPoints(brod)
			for _, point in ipairs(points) do
				local px, py = point[1], point[2]
				if shape:contains(px, py) then
					contact_x = ((contact_x or px - dx) + px - dx) / 2
					contact_y = ((contact_y or py - dy) + py - dy) / 2
				end
			end
		end
		if not contact_x or not contact_y then
			contact_x, contact_y = shape:support(-nx, -ny)
		end
		local rx, ry = contact_x - cx, contact_y - cy
		local velx, vely, vela = _public[id]["velx"], _public[id]["vely"], _public[id]["vela"]
		local w_n = rx * ny - ry * nx
		local inv_m = 1 / _public[id]["mass"]
		local inv_I = 1 / _public[id]["inertia"]
		local k_eff = inv_m + (w_n * w_n) * inv_I

		local vpx = velx + (-vela * ry)
		local vpy = vely + ( vela * rx)
		local vn = vpx * nx + vpy * ny

		if vn < 0 then
			local e = (math.abs(vn) > 1.0) and _public[id]["restitution"] or 0
			local j = -(1 + e) * vn / k_eff
			local nvx = velx + j * nx * inv_m
			local nvy = vely + j * ny * inv_m
			local nva = vela + j * w_n * inv_I

			local tx, ty = -ny, nx
			local vpx2 = nvx + (-nva * ry)
			local vpy2 = nvy + ( nva * rx)
			local vt = vpx2 * tx + vpy2 * ty
			local w_t = rx * ty - ry * tx
			local k_eff_t = inv_m + (w_t * w_t) * inv_I
			local mu = _public[id]["friction"]
			local jt = -vt / k_eff_t
			local jt_max = mu * math.abs(j)
			if math.abs(jt) > jt_max then
				jt = (jt > 0) and jt_max or -jt_max
			end

			velx = nvx + jt * tx * inv_m
			vely = nvy + jt * ty * inv_m
			vela = nva + jt * w_t * inv_I
		end
		return velx, vely, vela
	end

	local function react(id, shape, brod, candidate, dx, dy, len, nx, ny, radius, k)
		if len <= 1e-6 then return end
		local velx, vely = _public[id]["velx"], _public[id]["vely"]
		local vn = velx * nx + vely * ny
		if vn >= 0 then return end

		local m1, m2 = _public[id]["mass"], _public[brod]["mass"]
		local vn2 = _public[brod]["velx"] * nx + _public[brod]["vely"] * ny

		local vn_common = (m1 * vn + m2 * vn2) / (m1 + m2)

		_public[id]["velx"] = velx + (vn_common - vn) * nx
		_public[id]["vely"] = vely + (vn_common - vn) * ny

		id["x"] = id["x"] + dx * k
		id["y"] = id["y"] + dy * k
	end

	local function collide_linear(id, shape, step_x, step_y, candidates, candidates_solid, radius, slopesnap, collisionmode)
		local snap, snap_up, snap_down, snap_left, snap_right = slopesnap > 0, _public[id]["slopesnap.up"], _public[id]["slopesnap.down"], _public[id]["slopesnap.left"], _public[id]["slopesnap.right"]
		for _, candidate in ipairs(candidates) do
			local brod = candidate["parent"]
			if brod and brod["_type"] then
				local collide, dx, dy = shape:collidesWith(candidate)
				if collide then
					local len = math.sqrt(dx*dx+dy*dy)
					if len > 1e-6 then
						local dot = dx * step_x + dy * step_y
						if approx(dot) < 0 then
							_private[brod]["sortlen"] = dot/len
						else
							_private[brod]["sortlen"] = -1e12 + dot/len
						end
					else
						_private[brod]["sortlen"] = -math.huge
					end
				else
					_private[brod]["sortlen"] = -math.huge
				end
			end
		end
		table.sort(candidates, len_sorter)
		for _, candidate in ipairs(candidates) do
			local collide, dx, dy = shape:collidesWith(candidate)
			local brod = candidate["parent"]
			if collide then
				local len = math.sqrt(dx * dx + dy * dy)
				if len > 1e-6 then
					local velx, vely, vela, nx, ny = _public[id]["velx"], _public[id]["vely"], _public[id]["vela"], dx / len, dy / len
					local vn = velx * nx + vely * ny
					local valid_contact = true
					if brod["_type"] == "platform" then
						local p_ang = _public[brod]["angle"] or 0
						local plat_nx, plat_ny = math.sin(p_ang), -math.cos(p_ang)
						if (nx * plat_nx + ny * plat_ny) <= 0.7 then
							valid_contact = false
						end
					end
					if valid_contact then
						if brod["_type"] ~= "hitbox" and brod["_type"] ~= "entity" then
							if vn < 0 then
								local e  = (math.abs(vn) > 1.0) and (_public[id]["restitution"] or 0) or 0
								local mu = math.min(_public[id]["friction"] or 0, 1)
								if collisionmode == 2 then
									velx, vely, vela = impulseSolve(id, shape, brod, candidate, dx, dy, len, nx, ny, radius)
								elseif collisionmode == 1 then
									velx = velx - vn * nx * (1 + e)
									vely = vely - vn * ny * (1 + e)

									local tx, ty = -ny, nx
									local vt = velx * tx + vely * ty
									velx = velx - vt * tx * mu
									vely = vely - vt * ty * mu
								else
									local dn = approx(Abs(nx) - Abs(ny))
									local dv = approx(Abs(velx) - Abs(vely))
									if dn > 0
									or (dn == 0 and dv < 0) then
										if nx > 0 then
											if velx < 0 then velx = -velx * e end
										else
											if velx > 0 then velx = -velx * e end
										end
									elseif dn < 0
									or (dn == 0 and dv > 0) then
										if ny > 0 then
											if vely < 0 then vely = -vely * e end
										else
											if vely > 0 then vely = -vely * e end
										end
									else
										if dv < 0 then
											if velx < 0 then velx = -velx * e end
										else
											if velx > 0 then velx = -velx * e end
										end
										if dv > 0 then
											if vely < 0 then vely = -vely * e end
										else
											if vely > 0 then vely = -vely * e end
										end
									end
									if mu > 0 then
										local tx, ty = -ny, nx
										local vt = velx * tx + vely * ty
										velx = velx - vt * tx * mu
										vely = vely - vt * ty * mu
									end
								end
							end
							if collisionmode > 0 or approx(Abs(dx) - Abs(dy)) == 0 then
								id["x"] = id["x"] + dx
								id["y"] = id["y"] + dy
							else
								if Abs(dx) > Abs(dy) then
									id["x"] = id["x"] + dx + (dy * dy) / dx
								end
								if Abs(dx) < Abs(dy) then
									id["y"] = id["y"] + dy + (dx * dx) / dy
								end

								for _, candidate in ipairs(candidates) do
									local collide, dx2, dy2 = shape:collidesWith(candidate)
									local brod = candidate["parent"]
									if collide then
										local len2 = math.sqrt(dx2 * dx2 + dy2 * dy2)
										if len2 > 1e-6 then
											local velx, vely, nx2, ny2 = velx, vely, dx2 / len2, dy2 / len2
											if brod["_type"] ~= "hitbox" and dx * dx2 + dy * dy2 < 0 then
												id["x"] = id["x"] - step_x + dx2
												id["y"] = id["y"] - step_y + dy2
												if Abs(dx) >= Abs(dy) then
													if dy ~= 0 and Sign(dy) ~= Sign(vely) then
														vely = 0
													end
												end
												if Abs(dx) <= Abs(dy) then
													if dx ~= 0 and Sign(dx) ~= Sign(velx) then
														velx = 0
													end
												end
											end
										end
									end
								end
							end
						end
						if (vn <= 0 or brod["_type"] == "hitbox") and _public[id]["callbacks"] then
							if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
								local velx_og, vely_og, vela_og = _public[id]["velx"], _public[id]["vely"], _public[id]["vela"]
								if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
									_CE.OnCollideStart(id, brod, nx, ny, len, velx, vely, vela)
									_CE.OnCollideStart(brod, id, -nx, -ny, len, velx, vely, vela)
									if not id["_type"] then return end
									shape = _private[id]["shape"]
								end
								_CE.OnCollide(id, brod, nx, ny, len, velx, vely, vela)
								_CE.OnCollide(brod, id, -nx, -ny, len, velx, vely, vela)
								if not id["_type"] then return end
								shape = _private[id]["shape"]
								if brod["_type"] then
									_private[id]["collisions"][brod] = true
									_private[brod]["collisions"][id] = true
								end
								if _public[id]["velx"] ~= velx_og then
									velx = _public[id]["velx"]
								end
								if _public[id]["vely"] ~= vely_og then
									vely = _public[id]["vely"]
								end
								if _public[id]["vela"] ~= vela_og then
									vela = _public[id]["vela"]
								end
							end
						end
						_public[id]["velx"] = velx
						_public[id]["vely"] = vely
						_public[id]["vela"] = vela
						snap = nil
						snap_up = snap_up and approx(dy) <= 0
						snap_down = snap_down and approx(dy) >= 0
						snap_left = snap_left and approx(dx) <= 0
						snap_right = snap_right and approx(dx) >= 0
					end
				end
			end
		end
		if snap then
			for _, candidate in ipairs(candidates_solid) do
				local collide, dx, dy = shape:collidesWith(candidate)
				if collide and not (approx(dx) == 0 and approx(dy) == 0) then
					snap = nil
					break
				end
			end
		end
		if snap then
			local o_x, o_y = id["x"], id["y"]
			for j = 1, slopesnap + 1 do
				if not snap then break end
				if j <= slopesnap then
					if snap_up
					and approx(step_y) <= 0
					then
						id["x"] = o_x
						id["y"] = math.ceil(o_y) - j
						for _, candidate in ipairs(candidates_solid) do
							local collide, dx, dy = shape:collidesWith(candidate)
							if collide and dy > 1e-6 then
								id["y"] = id["y"] + dy + (dx * dx) / dy
								snap = nil
								if _public[id]["callbacks"] then
									local brod = candidate["parent"]
									local len = math.sqrt(dx * dx + dy * dy)
									local nx, ny = dx / len, dy / len
									if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
										if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
											_CE.OnCollideStart(id, brod, nx, ny, len)
											_CE.OnCollideStart(brod, id, -nx, -ny, len)
											if not id["_type"] then return end
											shape = _private[id]["shape"]
										end
										_CE.OnCollide(id, brod, nx, ny, len)
										_CE.OnCollide(brod, id, -nx, -ny, len)
										if not id["_type"] then return end
										shape = _private[id]["shape"]
										if brod["_type"] then
											_private[id]["collisions"][brod] = true
											_private[brod]["collisions"][id] = true
										end
									end
								end
								break
							end
						end
					end
					if not snap then break end
					if snap_down
					and approx(step_y) >= 0
					then
						id["x"] = o_x
						id["y"] = math.floor(o_y) + j
						for _, candidate in ipairs(candidates_solid) do
							local collide, dx, dy = shape:collidesWith(candidate)
							if collide and dy < -1e-6 then
								id["y"] = id["y"] + dy + (dx * dx) / dy
								snap = nil
								if _public[id]["callbacks"] then
									local brod = candidate["parent"]
									local len = math.sqrt(dx * dx + dy * dy)
									local nx, ny = dx / len, dy / len
									if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
										if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
											_CE.OnCollideStart(id, brod, nx, ny, len)
											_CE.OnCollideStart(brod, id, -nx, -ny, len)
											if not id["_type"] then return end
											shape = _private[id]["shape"]
										end
										_CE.OnCollide(id, brod, nx, ny, len)
										_CE.OnCollide(brod, id, -nx, -ny, len)
										if not id["_type"] then return end
										shape = _private[id]["shape"]
										if brod["_type"] then
											_private[id]["collisions"][brod] = true
											_private[brod]["collisions"][id] = true
										end
									end
								end
								break
							end
						end
					end
					if not snap then break end
					if snap_left
					and approx(step_x) <= 0
					then
						id["x"] = math.ceil(o_x) - j
						id["y"] = o_y
						for _, candidate in ipairs(candidates_solid) do
							local collide, dx, dy = shape:collidesWith(candidate)
							if collide and dx > 1e-6 then
								id["x"] = id["x"] + dx + (dy * dy) / dx
								snap = nil
								if _public[id]["callbacks"] then
									local brod = candidate["parent"]
									local len = math.sqrt(dx * dx + dy * dy)
									local nx, ny = dx / len, dy / len
									if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
										if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
											_CE.OnCollideStart(id, brod, nx, ny, len)
											_CE.OnCollideStart(brod, id, -nx, -ny, len)
											if not id["_type"] then return end
											shape = _private[id]["shape"]
										end
										_CE.OnCollide(id, brod, nx, ny, len)
										_CE.OnCollide(brod, id, -nx, -ny, len)
										if not id["_type"] then return end
										shape = _private[id]["shape"]
										if brod["_type"] then
											_private[id]["collisions"][brod] = true
											_private[brod]["collisions"][id] = true
										end
									end
								end
								break
							end
						end
					end
					if not snap then break end
					if snap_right
					and approx(step_x) >= 0
					then
						id["x"] = math.floor(o_x) + j
						id["y"] = o_y
						for _, candidate in ipairs(candidates_solid) do
							local collide, dx, dy = shape:collidesWith(candidate)
							if collide and dx < -1e-6 then
								id["x"] = id["x"] + dx + (dy * dy) / dx
								snap = nil
								if _public[id]["callbacks"] then
									local brod = candidate["parent"]
									local len = math.sqrt(dx * dx + dy * dy)
									local nx, ny = dx / len, dy / len
									if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
										if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
											_CE.OnCollideStart(id, brod, nx, ny, len)
											_CE.OnCollideStart(brod, id, -nx, -ny, len)
											if not id["_type"] then return end
											shape = _private[id]["shape"]
										end
										_CE.OnCollide(id, brod, nx, ny, len)
										_CE.OnCollide(brod, id, -nx, -ny, len)
										if not id["_type"] then return end
										shape = _private[id]["shape"]
										if brod["_type"] then
											_private[id]["collisions"][brod] = true
											_private[brod]["collisions"][id] = true
										end
									end
								end
								break
							end
						end
					end
				else
					id["x"] = o_x
					id["y"] = o_y
					break
				end
			end
		end
	end

	local function collide_angular(id, shape, step_a, candidates, radius, collisionmode)
		for _, candidate in ipairs(candidates) do
			local collide, dx, dy = shape:collidesWith(candidate)
			local brod = candidate["parent"]
			if collide then
				local len = math.sqrt(dx * dx + dy * dy)
				if len > 1e-6 then
					if brod["_type"] ~= "hitbox" and brod["_type"] ~= "entity" then
						if collisionmode == 2 then
							local nx, ny = dx / len, dy / len
							local velx, vely, vela = impulseSolve(id, shape, brod, candidate, dx, dy, len, nx, ny, radius)
							_public[id]["velx"] = velx
							_public[id]["vely"] = vely
							_public[id]["vela"] = vela
							return
						else
							_public[id]["vela"] = 0
							shape:rotate(0 - step_a)
							_public[id]["angle"] = shape:rotation()
							return
						end
					end
				end
			end
		end
	end

	solver = SolverFactory.new({
		HC = HC,
		_public = _public,
		_private = _private,
		_instance = _instance,
		_layer = _layer,
		_CE = _CE,
		getPoints = getPoints,
		approx = approx,
		Min = framedata.Min,
		Max = framedata.Max,
		candidate_sorter = candidate_sorter,
		collision_sorter = collision_sorter,
		collide_linear = collide_linear,
		collide_angular = collide_angular,
		Print = framedata.Print
	})

	local function hitbox_update(id, dt)
		local velx, vely, vela, radius = _public[id]["velx"], _public[id]["vely"], _public[id]["vela"], _private[id]["radius"]
		local step_x = velx * dt
		local step_y = vely * dt
		local step_a = vela * dt
		local stepcount = math.ceil(math.max(math.sqrt(step_x * step_x + step_y * step_y), math.abs(step_a) * radius * 2))
		local shape = _private[id]["shape"]
		if _public[id]["callbacks"] then
			local candidates = HC.collisions(shape)
			local cands = {}
			local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
			local v = math.sqrt(0.5)
			for candidate, sv in pairs(candidates) do
				local dx, dy = sv.x, sv.y
				local brod = candidate["parent"]
				if not brod
				or _public[brod]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[brod]["c0"]]
					and not _public[id]["collisions"][_public[brod]["c1"]]
					and not _public[id]["collisions"][_public[brod]["c2"]]
				) then
					brod = nil
				elseif brod["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[brod]["angle"]), -math.cos(_public[brod]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1 + 0.5) or (ca >= v and id_y1 >= candidate_y2 - 0.5) or (sa <= -v and id_x2 <= candidate_x1 + 0.5) or (sa >= v and id_x1 >= candidate_x2 - 0.5)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[brod]["x"]) * sa + (_public[id]["y"] - _public[brod]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								brod = nil
							end
						else
							local x, y = _public[brod]["x"], _public[brod]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									brod = nil
									break
								end
							end
						end
					end
				end
				local len = math.sqrt(dx * dx + dy * dy)
				if brod and len > 1e-6 then
					local velx, vely, nx, ny = _public[id]["velx"], _public[id]["vely"], dx / len, dy / len
					if _public[id]["callbacks"] then
						if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][brod] then
							table.insert(cands, {brod, nx, ny, len})
						end
					end
				end
			end
			table.sort(cands, collision_sorter)
			for _, cand in ipairs(cands) do
				local brod, nx, ny, len = cand[1], cand[2], cand[3], cand[4]
				if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
					_CE.OnCollideStart(id, brod, nx, ny, len)
					_CE.OnCollideStart(brod, id, -nx, -ny, len)
					if not id["_type"] then return end
					shape = _private[id]["shape"]
				end
				_CE.OnCollide(id, brod, nx, ny, len)
				_CE.OnCollide(brod, id, -nx, -ny, len)
				if not id["_type"] then return end
				shape = _private[id]["shape"]
				if brod["_type"] then
					_private[id]["collisions"][brod] = true
					_private[brod]["collisions"][id] = true
				end
			end
		end
		if stepcount > 0 then
			local x1, y1, x2, y2 = shape:bbox()
			local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
			local v = math.sqrt(0.5)
			x1 = Min(x1, x1 + step_x)
			y1 = Min(y1, y1 + step_y)
			x2 = Max(x2, x2 + step_x)
			y2 = Max(y2, y2 + step_y)
			step_x = step_x / stepcount
			step_y = step_y / stepcount
			step_a = step_a / stepcount
			local candidates = HC.shapesInCells(x1, y1, x2, y2)
			local cands = {}
			candidates[shape] = nil
			for candidate, _ in pairs(candidates) do
				local parent = candidate["parent"]
				if not parent
				or _public[parent]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[parent]["c0"]]
					and not _public[id]["collisions"][_public[parent]["c1"]]
					and not _public[id]["collisions"][_public[parent]["c2"]]
				) then
					candidates[candidate] = nil
				elseif parent["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[parent]["angle"]), -math.cos(_public[parent]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1) or (ca >= v and id_y1 >= candidate_y2) or (sa <= -v and id_x2 <= candidate_x1) or (sa >= v and id_x1 >= candidate_x2)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[parent]["x"]) * sa + (_public[id]["y"] - _public[parent]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								candidates[candidate] = nil
							end
						else
							local x, y = _public[parent]["x"], _public[parent]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									candidates[candidate] = nil
									break
								end
							end
						end
					end
				end
				if candidates[candidate] then
					table.insert(cands, candidate)
				end
			end
			table.sort(cands, candidate_sorter)
			for i = 1, math.ceil(stepcount) do
				shape:rotate(step_a)
				_public[id]["angle"] = shape:rotation()
				id["x"] = id["x"] + step_x
				id["y"] = id["y"] + step_y
				for _, candidate in ipairs(cands) do
					local collide, dx, dy = shape:collidesWith(candidate)
					local brod = candidate["parent"]
					if collide then
						local len = math.sqrt(dx * dx + dy * dy)
						if len > 1e-6 then
							local velx, vely, nx, ny = _public[id]["velx"], _public[id]["vely"], dx / len, dy / len
							local vn = velx * nx + vely * ny
							if _public[id]["callbacks"] then
								if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
									if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
										_CE.OnCollideStart(id, brod, nx, ny, len)
										_CE.OnCollideStart(brod, id, -nx, -ny, len)
										if not id["_type"] then return end
										shape = _private[id]["shape"]
									end
									_CE.OnCollide(id, brod, nx, ny, len)
									_CE.OnCollide(brod, id, -nx, -ny, len)
									if not id["_type"] then return end
									shape = _private[id]["shape"]
									if brod["_type"] then
										_private[id]["collisions"][brod] = true
										_private[brod]["collisions"][id] = true
									end
								end
							end
						end
					end
				end
				stepcount = stepcount - 1
			end
		end
	end

	local function entity_update(id, dt)
		local velx, vely, vela, slopesnap, radius, collisionmode = _public[id]["velx"], _public[id]["vely"], _public[id]["vela"], _public[id]["slopesnap"], _private[id]["radius"], _public[id]["collisionmode"]
		local step_x = velx * dt
		local step_y = vely * dt
		local step_a = vela * dt
		local stepcount = math.ceil(math.max(math.sqrt(step_x * step_x + step_y * step_y), math.abs(step_a) * radius * 2))
		local shape = _private[id]["shape"]
		if _public[id]["callbacks"] then
			for brod in pairs(_private[id]["collisions.prev"]) do
				if not brod["_type"] or (not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id]) then
					_CE.OnCollideEnd(id, brod)
					_CE.OnCollideEnd(brod, id)
					if brod["_type"] then
						_private[id]["collisions.prev"][brod] = nil
						_private[brod]["collisions.prev"][id] = nil
					end
					if not id["_type"] then return end
					shape = _private[id]["shape"]
				end
			end
			_private[id]["collisions.prev"] = _private[id]["collisions"]
			_private[id]["collisions"] = {}
			local candidates = HC.collisions(shape)
			local cands = {}
			local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
			local v = math.sqrt(0.5)
			for candidate, sv in pairs(candidates) do
				local dx, dy = sv.x, sv.y
				local brod = candidate["parent"]
				if not brod
				or _public[brod]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[brod]["c0"]]
					and not _public[id]["collisions"][_public[brod]["c1"]]
					and not _public[id]["collisions"][_public[brod]["c2"]]
				) then
					brod = nil
				elseif brod["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[brod]["angle"]), -math.cos(_public[brod]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1 + 0.5) or (ca >= v and id_y1 >= candidate_y2 - 0.5) or (sa <= -v and id_x2 <= candidate_x1 + 0.5) or (sa >= v and id_x1 >= candidate_x2 - 0.5)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[brod]["x"]) * sa + (_public[id]["y"] - _public[brod]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								brod = nil
							end
						else
							local x, y = _public[brod]["x"], _public[brod]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									brod = nil
									break
								end
							end
						end
					end
				end
				local len = math.sqrt(dx * dx + dy * dy)
				if brod and len > 1e-6 then
					local velx, vely, nx, ny = _public[id]["velx"], _public[id]["vely"], dx / len, dy / len
					if velx * nx + vely * ny < 0 then
						if not _private[id]["collisions"][brod] or not _private[brod]["collisions"][brod] then
							table.insert(cands, {brod, nx, ny, len})
						end
					end
				end
			end
			table.sort(cands, collision_sorter)
			for _, cand in ipairs(cands) do
				local brod, nx, ny, len = cand[1], cand[2], cand[3], cand[4]
				if not _private[id]["collisions.prev"][brod] or not _private[brod]["collisions.prev"][id] then
					_CE.OnCollideStart(id, brod, nx, ny, len)
					_CE.OnCollideStart(brod, id, -nx, -ny, len)
					if not id["_type"] then return end
					shape = _private[id]["shape"]
				end
				_CE.OnCollide(id, brod, nx, ny, len)
				_CE.OnCollide(brod, id, -nx, -ny, len)
				if not id["_type"] then return end
				shape = _private[id]["shape"]
				if brod["_type"] then
					_private[id]["collisions"][brod] = true
					_private[brod]["collisions"][id] = true
				end
			end
		end
		if stepcount > 0 then
			local x1, y1, x2, y2 = shape:bbox()
			local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
			local v = math.sqrt(0.5)
			x1 = Min(x1, x1 + step_x - slopesnap)
			y1 = Min(y1, y1 + step_y - slopesnap)
			x2 = Max(x2, x2 + step_x + slopesnap)
			y2 = Max(y2, y2 + step_y + slopesnap)
			step_x = step_x / stepcount
			step_y = step_y / stepcount
			step_a = step_a / stepcount
			local candidates = HC.shapesInCells(x1, y1, x2, y2)
			local cands = {}
			local cands_solid = {}
			candidates[shape] = nil
			for candidate, _ in pairs(candidates) do
				local parent = candidate["parent"]
				if not parent
				or _public[parent]["layer"] ~= _public[id]["layer"]
				or (
					not _public[id]["collisions"][_public[parent]["c0"]]
					and not _public[id]["collisions"][_public[parent]["c1"]]
					and not _public[id]["collisions"][_public[parent]["c2"]]
				) then
					candidates[candidate] = nil
				elseif parent["_type"] == "platform" then
					local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate:bbox()
					local sa, ca = math.sin(_public[parent]["angle"]), -math.cos(_public[parent]["angle"])
					local overlap = (ca <= -v and id_y2 <= candidate_y1) or (ca >= v and id_y1 >= candidate_y2) or (sa <= -v and id_x2 <= candidate_x1) or (sa >= v and id_x1 >= candidate_x2)
					if not overlap then
						if _public[id]["shape"] == "circle" then
							if ((_public[id]["x"] - _public[parent]["x"]) * sa + (_public[id]["y"] - _public[parent]["y"]) * ca) < _public[id]["size.x"] * 16 - 1 then
								candidates[candidate] = nil
							end
						else
							local x, y = _public[parent]["x"], _public[parent]["y"]
							local points = getPoints(id)
							for _, point in ipairs(points) do
								if (point[1] - x) * sa + (point[2] - y) * ca < -1 then
									candidates[candidate] = nil
									break
								end
							end
						end
					end
				end
				if candidates[candidate] then
					table.insert(cands, candidate)
				end
			end
			table.sort(cands, candidate_sorter)
			for _, candidate in ipairs(cands) do
				if candidate["parent"]["_type"] ~= "hitbox" then
					table.insert(cands_solid, candidate)
				end
			end
			for i = 1, math.ceil(stepcount) do
				if not id["_type"] then return end
				shape = _private[id]["shape"]
				shape:rotate(step_a)
				_public[id]["angle"] = shape:rotation()
				collide_angular(id, shape, step_a, cands, radius, collisionmode)
				id["x"] = id["x"] + step_x
				id["y"] = id["y"] + step_y
				collide_linear(id, shape, step_x, step_y, cands, cands_solid, radius, slopesnap, collisionmode)
				stepcount = stepcount - 1
			end
		end
	end

	framedata.Move = function(id, x, y, angle)
		solver.move(id, x, y, angle)
	end

	framedata.GetMoveShift = function(id)
		return solver.getShift(id)
	end

--Update

	framedata.OnUpdate = function(dt) end

	framedata.OnUpdatePost = function(dt) end

	local function update(dt)
		apptimer = apptimer + dt
		frametimer = frametimer + dt
		_curdt = dt

		for i, id in pairs(_timer) do
			if not id["layer"] or (id["layer"] and _layer[id["layer"]]["active"]) then
				if id["time"] <= 0 and not id["finished"] then
					_CE.OnTimer(id, id["tag"], id["parameters"])
					id["finished"] = true
				end
				if id and id["time"] then
					id["time"] = id["time"] - dt
				end
			end
		end

		local phys_types = { "hitbox", "entity", "collisionbox", "platform" }
		for _, ptype in ipairs(phys_types) do
			if _instance[ptype] then
				for _, id in pairs(_instance[ptype]) do
					local layer = _layer[_public[id]["layer"] or 1]
					if _public[id]["active"] and (not layer or layer["active"]) then
						if _private[id]["collisions.prev"] and _private[id]["collisions"] then
							for brod in pairs(_private[id]["collisions.prev"]) do
								if not brod["_type"] or not _private[id]["collisions"][brod] or not _private[brod]["collisions"][id] then
									if _public[id]["callbacks"] then
										_CE.OnCollideEnd(id, brod)
									end
									if brod["_type"] and _public[brod]["callbacks"] then
										_CE.OnCollideEnd(brod, id)
									end
									if brod["_type"] and _private[brod] and _private[brod]["collisions.prev"] then
										_private[brod]["collisions.prev"][id] = nil
									end
									if id["_type"] and _private[id] and _private[id]["collisions.prev"] then
										_private[id]["collisions.prev"][brod] = nil
									end
									if not id["_type"] then break end
								end
							end
						end
					end
				end
			end
		end
		for _, ptype in ipairs(phys_types) do
			if _instance[ptype] then
				for _, id in pairs(_instance[ptype]) do
					local layer = _layer[_public[id]["layer"] or 1]
					if _public[id]["active"] and (not layer or layer["active"]) then
						if _private[id]["collisions"] then
							_private[id]["collisions.prev"] = _private[id]["collisions"]
							_private[id]["collisions"] = {}
						end
					end
				end
			end
		end

		solver.update(dt)

		_CE.OnUpdate(dt)

		_CE.OnUpdatePost(dt)

		if discord then
			if discord_running then
				if not nextPresenceUpdate or nextPresenceUpdate < love.timer.getTime() then
					discord.updatePresence(presence)
					nextPresenceUpdate = love.timer.getTime() + 2.0
				end
				discord.runCallbacks()
			end
		end
	end

	function love.update(dt)
		if not (pauseinput or _suspend) then
			dt = math.min(dt, 0.05)
			for id, _ in pairs(_joystick) do
				local data = _joystick[id] or {}
				if data and data.g then
					data.lx = data.lx or 0
					data.ly = data.ly or 0
					if Rnd(data.g:getGamepadAxis("leftx")) < 0 and data.lx >= 0 then
						_CE.OnInput("lsleft", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("leftx")) > 0 and data.lx <= 0 then
						_CE.OnInput("lsright", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("lefty")) < 0 and data.ly >= 0 then
						_CE.OnInput("lsup", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("lefty")) > 0 and data.ly <= 0 then
						_CE.OnInput("lsdown", "gamepad", id)
					end
					data.rx = data.rx or 0
					data.ry = data.ry or 0
					if Rnd(data.g:getGamepadAxis("rightx")) < 0 and data.rx >= 0 then
						_CE.OnInput("rsleft", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("rightx")) > 0 and data.rx <= 0 then
						_CE.OnInput("rsright", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("righty")) < 0 and data.ry >= 0 then
						_CE.OnInput("rsup", "gamepad", id)
					end
					if Rnd(data.g:getGamepadAxis("righty")) > 0 and data.ry <= 0 then
						_CE.OnInput("rsdown", "gamepad", id)
					end
					data.tl = data.tl or 0
					if Rnd(data.g:getGamepadAxis("triggerleft")) > 0 and data.tl <= 0 then
						_CE.OnInput("triggerleft", "gamepad", id)
					end
					data.tr = data.tr or 0
					if Rnd(data.g:getGamepadAxis("triggerright")) > 0 and data.tr <= 0 then
						_CE.OnInput("triggerright", "gamepad", id)
					end

					data.lx = Rnd(data.g:getGamepadAxis("leftx"))
					data.ly = Rnd(data.g:getGamepadAxis("lefty"))
					data.rx = Rnd(data.g:getGamepadAxis("rightx"))
					data.ry = Rnd(data.g:getGamepadAxis("righty"))
					data.tl = Rnd(data.g:getGamepadAxis("triggerleft"))
					data.tr = Rnd(data.g:getGamepadAxis("triggerright"))
				else
					if _joystick[id+1] == nil or _joystick[id+1].g == nil then
						_joystick[id] = nil
					end
				end
			end

			if virtualgamepad then
				for key, kdata in pairs(virtualgamepad) do
					kdata.active = false
					if touches then
						for i, idata in pairs(touches) do
							if idata.x >= (kdata.x - kdata.sx/2)
							and idata.x <= (kdata.x + kdata.sx/2)
							and idata.y >= (kdata.y - kdata.sy/2)
							and idata.y <= (kdata.y + kdata.sy/2) then
								kdata.active = true
							end
						end
					end
					if kdata.active then
						if not vpad_pressed[key] then
							vpad_pressed[key] = true
							_CE.OnInput(key, "gamepad", 0)
						end
						vpad_pressed[key] = true
					else
						vpad_pressed[key] = nil
					end
					if vpad_pressed[key] then
						vpad_pressed[key] = nil
						_CE.OnInputR(key, "gamepad", 0)
					end
				end
			end
		end

		if not _suspend then
			if fpscap then
				tick = tick + dt * updatespeed
				while tick >= 1/fpscap do
					update(1/fpscap * gamespeed)
					tick = tick - 1/fpscap
				end
			else
				update(dt * gamespeed * updatespeed)
			end
		end
		
		if _instance["sound"] then
			for _, id in pairs(_instance["sound"]) do
				sndUpdate(id, dt)
			end
		end
		if _instance["stream"] then
			for _, id in pairs(_instance["stream"]) do
				sndUpdate(id, dt)
			end
		end
		if _instance["video"] then
			for _, id in pairs(_instance["video"]) do
				local vid = _private[id]["video"]
				local public = _public[id]
				if vid then
					local ch_key = public["channel"] ~= nil and tostring(public["channel"]) or nil
					local ch_active = not ch_key or not _channel[ch_key] or _channel[ch_key]["active"]
					local source = vid:getSource()
					if source then
						applyAudioProperties(source, public)
					end
					if id["active"] and public["playing"] and ch_active then
						if not vid:isPlaying() then
							if public["loop"] then
								vid:rewind()
								vid:play()
							else
								id["playing"] = false
							end
						end
					else
						if vid:isPlaying() then
							vid:pause()
						end
					end
				end
			end
		end
	end

--Render Engine

	framedata.OnRender = function(c, first) end

	framedata.OnRenderEnd = function(c, last) end

	local draw_instance

	local function blendSet(name, cr, cg, cb, a, alphamode)
		if name == "alpha" or name == "none" or name == nil then
			love.graphics.setColor(
				cr, 
				cg, 
				cb, 
				a)
			love.graphics.setBlendMode("alpha", alphamode or "alphamultiply")
			return false, 0
		elseif name == "replace" then
			love.graphics.setColor(
				cr, 
				cg, 
				cb, 
				a)
			love.graphics.setBlendMode("replace", alphamode or "alphamultiply")
			return false, 0
		elseif name == "add" then
			love.graphics.setColor(
				cr, 
				cg, 
				cb, 
				a)
			love.graphics.setBlendMode("add", alphamode or "alphamultiply")
			return true, 0
		elseif name == "subtract" then
			love.graphics.setColor(
				cr, 
				cg, 
				cb, 
				a)
			love.graphics.setBlendMode("subtract", alphamode or "alphamultiply")
			return true, 0
		elseif name == "multiply" then
			love.graphics.setColor(
				cr * a + (1 - a),
				cg * a + (1 - a),
				cb * a + (1 - a),
				a)
			love.graphics.setBlendMode("multiply", alphamode or "premultiplied")
			return true, 1
		elseif name == "screen" then
			love.graphics.setColor(
				cr * a,
				cg * a,
				cb * a,
				a)
			love.graphics.setBlendMode("screen", alphamode or "premultiplied")
			return true, 0
		elseif name == "lighten" then
			love.graphics.setColor(
				cr * a,
				cg * a,
				cb * a,
				a)
			love.graphics.setBlendMode("lighten", alphamode or "premultiplied")
			return true, 0
		elseif name == "darken" then
			love.graphics.setColor(
				cr * a + (1 - a),
				cg * a + (1 - a),
				cb * a + (1 - a),
				a)
			love.graphics.setBlendMode("darken", alphamode or "premultiplied")
			return true, 1
		end
	end

	local function blendReset()
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setBlendMode("alpha", "alphamultiply")
	end

	local sendShaderParams

	local function render_sublayer(c, sub)
		local priv = _private[sub]
		local pub = _public[sub]
		if not priv or not pub then return end

		local target_canvas, alt_canvas = syncSublayerCanvas(sub, c)
		if not target_canvas or not alt_canvas then return end
		if priv["rendered"] then
			return priv["final_canvas"] or target_canvas
		end

		priv["rendered"] = true

		local prev_canvas = love.graphics.getCanvas()
		local prev_shader = love.graphics.getShader()
		local r, g, b, a = love.graphics.getColor()
		local bm, bam = love.graphics.getBlendMode()

		love.graphics.push()
		love.graphics.origin()
		love.graphics.setShader()
		love.graphics.setCanvas(target_canvas)
		love.graphics.clear(pub["bg.color.r"], pub["bg.color.g"], pub["bg.color.b"], pub["bg.alpha"])

		if pub["visible"] then
			love.graphics.translate(_public[c]["padding"], _public[c]["padding"])
			local rc = (_public[c]["scale.x"] + _public[c]["scale.y"]) / math.min(_public[c]["zoom"], 1)
			local cx = _public[c]["x"] * pub["coeff.x"]
			local cy = _public[c]["y"] * pub["coeff.y"]

			for _, child in ipairs(priv["instances"]) do
				if _public[child]["visible"] then
					draw_instance(c, pub, child, rc, cx, cy)
				end
			end
		end

		local shaders = pub["shaders"]
		if shaders and #shaders <= 0 then shaders = nil end

		local final_canvas = target_canvas
		local has_tint = pub["color.r"] ~= 1 or pub["color.g"] ~= 1 or pub["color.b"] ~= 1 or pub["alpha"] ~= 1

		if shaders then
			local alt = false
			love.graphics.origin()
			love.graphics.setBlendMode("alpha", "premultiplied")

			for i = 1, #shaders do
				local shader = _private[shaders[i]]["file"]
				sendShaderParams(c, shaders[i], prev_canvas, sub)
				love.graphics.setShader(shader)
				love.graphics.setColor(1, 1, 1, 1)
				if alt then
					love.graphics.setCanvas(target_canvas)
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(alt_canvas)
				else
					love.graphics.setCanvas(alt_canvas)
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(target_canvas)
				end
				alt = not alt
			end

			love.graphics.setShader()

			if alt then
				final_canvas = alt_canvas
			else
				final_canvas = target_canvas
			end
		end

		if has_tint then
			love.graphics.origin()
			love.graphics.setShader()
			local tint_target = (final_canvas == target_canvas) and alt_canvas or target_canvas
			love.graphics.setCanvas(tint_target)
			love.graphics.clear(0, 0, 0, 0)
			love.graphics.setBlendMode("alpha", "premultiplied")
			love.graphics.setColor(
				pub["color.r"] * pub["alpha"],
				pub["color.g"] * pub["alpha"],
				pub["color.b"] * pub["alpha"],
				pub["alpha"]
			)
			love.graphics.draw(final_canvas)
			final_canvas = tint_target
		end

		priv["final_canvas"] = final_canvas

		love.graphics.pop()
		love.graphics.setCanvas(prev_canvas)
		love.graphics.setShader(prev_shader)
		love.graphics.setColor(r, g, b, a)
		love.graphics.setBlendMode(bm, bam)

		return final_canvas
	end

	function sendShaderParams(c, sh_id, base_canvas, ...)
		local shader = _private[sh_id]["file"]
		local args = _private[sh_id]["args"]
		if not shader or not args then return end

		local function send(name, value)
			if value == nil then return end
			local ok, result = pcall(shader.send, shader, name, value)
			if not ok then
				Print("SHADER ERROR:", result)
			end
		end

		for a = 1, #args do
			local param_name = args[a]
			local val = _public[sh_id][param_name]
			if type(val) == "function" then
				val = val(sh_id, param_name, c, ...)
			end
			if type(val) == "table" and val["_type"] == "sublayer" then
				val = render_sublayer(c, val)
			end
			send(param_name, val)
		end

		if args["bg"] then
			send(args["bg"], (base_canvas == _private[c]["canvas.layer"]) and _private[c]["canvas.temp"] or base_canvas)
		end
		if args["cam.x"] then send(args["cam.x"], _public[c]["x"]) end
		if args["cam.y"] then send(args["cam.y"], _public[c]["y"]) end
		if args["cam.zoom"] then send(args["cam.zoom"], _public[c]["zoom"]) end
		if args["cam.scale.x"] then send(args["cam.scale.x"], _public[c]["scale.x"]) end
		if args["cam.scale.y"] then send(args["cam.scale.y"], _public[c]["scale.y"]) end
	end

	function draw_instance(c, l, id, rc, cx, cy)
		if _private[id] and (_private[id]["file"] or _private[id]["video"] or _private[id]["font"] or id["_type"] == "primitive") then
			local rz = (_private[id]["renderzone"] or 64) + rc
			local dx = (_public[id]["x"] - cx) * _public[id]["coeff.x"] * l["coeff.x"]
			local dy = (_public[id]["y"] - cy) * _public[id]["coeff.y"] * l["coeff.y"]
			if dx * dx + dy * dy > rz * rz then return end
			local shaders = _public[id]["shaders"]
			if shaders and #_public[id]["shaders"] <= 0 then shaders = nil end
			local canvas
			love.graphics.push()
			if shaders then
				canvas = love.graphics.getCanvas()
				love.graphics.setCanvas(_private[c]["canvas.shader.alt"])
				love.graphics.clear(0, 0, 0, 0)
				love.graphics.setCanvas(_private[c]["canvas.shader"])
				love.graphics.clear(0, 0, 0, 0)
			end
			local _type = id["_type"]
			if _type == "image" then
				local file
				if #_private[id]["file"] > 1 then
					file = _private[id]["file"][id["anim.frame"] + 1]
				else
					file = _private[id]["file"][1]
				end
				if file then
					if shaders then
						blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					else
						blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					end
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					love.graphics.scale(_public[c]["zoom"] ^ coeff_z)
					love.graphics.rotate(_public[c]["angle"] * coeff_a)
					love.graphics.translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]
					local sx = _public[id]["size.x"]
					local sy = _public[id]["size.y"]

					love.graphics.draw(
						file,
						_public[id]["x"],
						_public[id]["y"],
						_public[id]["angle"],
						sx * fx,
						sy * fy,
						file:getPixelWidth() * 0.5 + _public[id]["offset.x"],
						file:getPixelHeight() * 0.5 + _public[id]["offset.y"],
						_public[id]["shear.x"],
						_public[id]["shear.y"]
					)
					blendReset()
				end
			elseif _type == "anim" then
				local file = _private[id]["file"]
				if file then
					local _, bgc = blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					_transform:reset()
					_transform:translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					_transform:scale(_public[c]["zoom"] ^ coeff_z)
					_transform:rotate(_public[c]["angle"] * coeff_a)
					_transform:translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]
					local sx = _public[id]["size.x"]
					local sy = _public[id]["size.y"]

					_transform:translate(_public[id]["x"], _public[id]["y"])
					_transform:rotate(_public[id]["angle"])
					_transform:scale(sx * fx, sy * fy)
					_transform:shear(_public[id]["shear.x"], _public[id]["shear.y"])
					_transform:translate(_public[id]["offset.x"] / sx, _public[id]["offset.y"] / sy)
					file:setTime(math.min(id["anim.time"], id["anim.length"] - 0.001))
					file:draw(0, 0, bgc, _private[c]["canvas.shader.alt"], _transform)
					blendReset()
				end
			elseif _type == "text" then
				local file = _private[id]["font"]
				if not file and _private[id]["file"] then
					if #_private[id]["file"] > 1 then
						file = _private[id]["file"][id["anim.frame"] + 1]
					else
						file = _private[id]["file"][1]
					end
				end
				if file then
					if shaders then
						blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					else
						blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					end
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					love.graphics.scale(_public[c]["zoom"] ^ coeff_z)
					love.graphics.rotate(_public[c]["angle"] * coeff_a)
					love.graphics.translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]
					local sx = _public[id]["size.x"]
					local sy = _public[id]["size.y"]

					_private[id]["text"]:setFont(file)
					if _public[id]["text.align"] == "center" then
						love.graphics.draw(
							_private[id]["text"],
							_public[id]["x"],
							_public[id]["y"],
							_public[id]["angle"],
							sx * fx,
							sy * fy,
							_public[id]["offset.x"] + _private[id]["text"]:getWidth() / 2,
							_public[id]["offset.y"],
							_public[id]["shear.x"],
							_public[id]["shear.y"]
						)
					elseif _public[id]["text.align"] == "right" then
						love.graphics.draw(
							_private[id]["text"],
							_public[id]["x"],
							_public[id]["y"],
							_public[id]["angle"],
							sx * fx,
							sy * fy,
							_public[id]["offset.x"] + _private[id]["text"]:getWidth(),
							_public[id]["offset.y"],
							_public[id]["shear.x"],
							_public[id]["shear.y"]
						)
					else
						love.graphics.draw(
							_private[id]["text"],
							_public[id]["x"],
							_public[id]["y"],
							_public[id]["angle"],
							sx * fx,
							sy * fy,
							_public[id]["offset.x"],
							_public[id]["offset.y"],
							_public[id]["shear.x"],
							_public[id]["shear.y"]
						)
					end
					blendReset()
				end
			elseif _type == "motif" then
				local file
				if #_private[id]["file"] > 1 then
					file = _private[id]["file"][id["anim.frame"] + 1]
				else
					file = _private[id]["file"][1]
				end
				if file then
					blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					love.graphics.scale(_public[c]["zoom"] ^ coeff_z)
					love.graphics.rotate(_public[c]["angle"] * coeff_a)
					love.graphics.translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local w = _public[id]["scale.x"]
					local h = _public[id]["scale.y"]
					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]

					local vsx = _public[id]["view.size.x"] * _public[id]["view.flip.x"]
					local vsy = _public[id]["view.size.y"] * _public[id]["view.flip.y"]
					if vsx == 0 then vsx = 1e-6 end
					if vsy == 0 then vsy = 1e-6 end

					local tw = file:getPixelWidth()
					local th = file:getPixelHeight()
					local quad = _private[id]["quad"]

					local vox = _public[id]["view.offset.x"]
					local voy = _public[id]["view.offset.y"]
					if _public[id]["wrap.x"] then vox = vox % tw end
					if _public[id]["wrap.y"] then voy = voy % th end

					if _public[id]["view.angle"] == 0 then
						local vx = _public[id]["view.x"]
						local vy = _public[id]["view.y"]
						if _public[id]["wrap.x"] then
							local step_x = tw * math.abs(vsx)
							vx = vx % step_x
						end
						if _public[id]["wrap.y"] then
							local step_y = th * math.abs(vsy)
							vy = vy % step_y
						end

						local qw = w / vsx
						local qh = h / vsy
						local qx = tw * 0.5 + vox - (vx / vsx) - qw * 0.5
						local qy = th * 0.5 + voy - (vy / vsy) - qh * 0.5

						quad:setViewport(qx, qy, qw, qh, tw, th)

						love.graphics.draw(
							file,
							quad,
							_public[id]["x"],
							_public[id]["y"],
							_public[id]["angle"],
							vsx * fx,
							vsy * fy,
							(w * 0.5 + _public[id]["offset.x"]) / vsx,
							(h * 0.5 + _public[id]["offset.y"]) / vsy,
							_public[id]["shear.x"],
							_public[id]["shear.y"]
						)
					else
						local cur_canvas = love.graphics.getCanvas()
						if cur_canvas then
							love.graphics.setCanvas({ cur_canvas, stencil = true })
						end

						love.graphics.translate(_public[id]["x"], _public[id]["y"])
						love.graphics.rotate(_public[id]["angle"])
						love.graphics.scale(fx, fy)
						love.graphics.shear(_public[id]["shear.x"], _public[id]["shear.y"])

						love.graphics.stencil(function()
							love.graphics.rectangle("fill", -w * 0.5 - _public[id]["offset.x"], -h * 0.5 - _public[id]["offset.y"], w, h)
						end, "replace", 1)
						love.graphics.setStencilTest("greater", 0)

						local va = _public[id]["view.angle"]
						local vx = _public[id]["view.x"]
						local vy = _public[id]["view.y"]
						local ca, sa = math.cos(va), math.sin(va)

						local proj_x = vx * ca + vy * sa
						local proj_y = -vx * sa + vy * ca
						if _public[id]["wrap.x"] then
							local step_x = tw * math.abs(vsx)
							proj_x = proj_x % step_x
						end
						if _public[id]["wrap.y"] then
							local step_y = th * math.abs(vsy)
							proj_y = proj_y % step_y
						end

						local wrapped_vx = proj_x * ca - proj_y * sa
						local wrapped_vy = proj_x * sa + proj_y * ca

						local step_x = tw * math.abs(vsx)
						local step_y = th * math.abs(vsy)
						local max_ox = math.abs(_public[id]["offset.x"]) + step_x
						local max_oy = math.abs(_public[id]["offset.y"]) + step_y
						local diag = math.sqrt((w + max_ox * 2) ^ 2 + (h + max_oy * 2) ^ 2)

						local qw = diag / vsx
						local qh = diag / vsy
						local qx = tw * 0.5 + vox - qw * 0.5
						local qy = th * 0.5 + voy - qh * 0.5

						quad:setViewport(qx, qy, qw, qh, tw, th)

						love.graphics.draw(
							file,
							quad,
							wrapped_vx,
							wrapped_vy,
							va,
							vsx,
							vsy,
							qw * 0.5,
							qh * 0.5
						)

						love.graphics.setStencilTest()
					end
					blendReset()
				end
			elseif _type == "primitive" then
				local s = _public[id]["shape"]
				if s then
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					love.graphics.scale(_public[c]["zoom"] ^ coeff_z)
					love.graphics.rotate(_public[c]["angle"] * coeff_a)
					love.graphics.translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]
					local sx = _public[id]["size.x"]
					local sy = _public[id]["size.y"]

					love.graphics.translate(_public[id]["x"], _public[id]["y"])
					love.graphics.rotate(_public[id]["angle"])
					love.graphics.scale(sx * fx, sy * fy)
					love.graphics.shear(_public[id]["shear.x"], _public[id]["shear.y"])
					love.graphics.translate(-_public[id]["offset.x"], -_public[id]["offset.y"])

					local is_line = (type(s) == "table" and s[1] == "line")

					local function drawShape(mode)
						if s == "rectangle" then
							local rx = _public[id]["round.x"] or 0
							local ry = _public[id]["round.y"] or rx
							if rx > 0 or ry > 0 then
								love.graphics.rectangle(mode, -16, -16, 32, 32, rx, ry, _public[id]["segments"])
							else
								love.graphics.rectangle(mode, -16, -16, 32, 32)
							end
						elseif s == "circle" then
							if _public[id]["segments"] then
								love.graphics.circle(mode, 0, 0, 16, _public[id]["segments"])
							else
								love.graphics.circle(mode, 0, 0, 16)
							end
						elseif is_line then
							if mode == "line" and _private[id]["line_points"] then
								love.graphics.line(_private[id]["line_points"])
							end
						elseif type(s) == "table" and #s >= 6 then
							love.graphics.polygon(mode, s)
						end
					end

					local aa = _public[id]["antialiasing"]
					if aa == nil then aa = _antialiasing_default end

					local prev_ls = love.graphics.getLineStyle()
					local prev_lw = love.graphics.getLineWidth()
					local prev_lj = love.graphics.getLineJoin()
					local avg_scale = math.max(1e-6, (math.abs(sx) + math.abs(sy)) * 0.5)

					local lstyle = _public[id]["line.style"] or (aa and "smooth" or "rough")
					love.graphics.setLineStyle(lstyle)
					love.graphics.setLineJoin(_public[id]["line.join"] or "miter")

					if not is_line and _public[id]["alpha"] > 0 then
						blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
						drawShape("fill")
						if aa and ((_public[id]["line.width"] or 0) <= 0 or (_public[id]["line.alpha"] or 0) <= 0) then
							love.graphics.setLineWidth(1 / avg_scale)
							drawShape("line")
						end
					end

					local lw = _public[id]["line.width"] or 0
					if lw > 0 and (_public[id]["line.alpha"] or 0) > 0 then
						love.graphics.setLineWidth(lw / avg_scale)
						blendSet(_public[id]["blend"], _public[id]["line.color.r"], _public[id]["line.color.g"], _public[id]["line.color.b"], _public[id]["line.alpha"])
						drawShape("line")
					end

					love.graphics.setLineStyle(prev_ls)
					love.graphics.setLineWidth(prev_lw)
					love.graphics.setLineJoin(prev_lj)
					blendReset()
				end
			elseif _type == "video" then
				local file = _private[id]["video"]
				if file then
					blendSet(_public[id]["blend"], _public[id]["color.r"], _public[id]["color.g"], _public[id]["color.b"], _public[id]["alpha"])
					local coeff_x = l["coeff.x"] * _public[id]["coeff.x"]
					local coeff_y = l["coeff.y"] * _public[id]["coeff.y"]
					local coeff_z = l["coeff.zoom"] * _public[id]["coeff.zoom"]
					local coeff_a = (l["coeff.angle"] or 1) * (_public[id]["coeff.angle"] or 1)

					love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
					love.graphics.scale(_public[c]["zoom"] ^ coeff_z)
					love.graphics.rotate(_public[c]["angle"] * coeff_a)
					love.graphics.rotate(_public[c]["angle"])
					love.graphics.translate(
						-_public[c]["x"] * coeff_x - _public[c]["scale.x"]/2 * (1 - coeff_x), 
						-_public[c]["y"] * coeff_y - _public[c]["scale.y"]/2 * (1 - coeff_y)
					)

					local fx = _public[id]["flip.x"]
					local fy = _public[id]["flip.y"]
					local sx = _public[id]["size.x"]
					local sy = _public[id]["size.y"]

					love.graphics.draw(
						file,
						_public[id]["x"],
						_public[id]["y"],
						_public[id]["angle"],
						sx * fx,
						sy * fy,
						file:getWidth() * 0.5 + _public[id]["offset.x"],
						file:getHeight() * 0.5 + _public[id]["offset.y"],
						_public[id]["shear.x"],
						_public[id]["shear.y"]
					)
					blendReset()
				end
			end
			if shaders then
				local alt = false
				love.graphics.origin()
				love.graphics.setBlendMode("alpha", "premultiplied")
				if canvas == _private[c]["canvas.layer"] then
					for i = 1, #shaders do
						if _private[shaders[i]]["args"] and _private[shaders[i]]["args"]["bg"] then
							local resetcanvas = love.graphics.getCanvas()
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.setBlendMode("alpha", "premultiplied")
							love.graphics.setCanvas(_private[c]["canvas.temp"])
							love.graphics.clear(0, 0, 0, 0)
							love.graphics.draw(_private[c]["canvas.main"])
							blendSet(l["blend"], l["color.r"], l["color.g"], l["color.b"], l["alpha"], "premultiplied")
							love.graphics.draw(_private[c]["canvas.layer"])
							blendReset()
							love.graphics.setCanvas(resetcanvas)
							break
						end
					end
				end
				for i = 1, #shaders do
					local shader = _private[shaders[i]]["file"]
					sendShaderParams(c, shaders[i], canvas, _layerindex[l], id)
					love.graphics.setShader(shader)
					love.graphics.setColor(1, 1, 1, 1)
					if alt then
						love.graphics.setCanvas(_private[c]["canvas.shader"])
						love.graphics.clear(0, 0, 0, 0)
						love.graphics.draw(_private[c]["canvas.shader.alt"])
					else
						love.graphics.setCanvas(_private[c]["canvas.shader.alt"])
						love.graphics.clear(0, 0, 0, 0)
						love.graphics.draw(_private[c]["canvas.shader"])
					end
					alt = not alt
				end
				love.graphics.setShader()
				love.graphics.setCanvas(canvas)
				blendSet(_public[id]["blend"], 1, 1, 1, 1, "premultiplied")

				if alt then
					love.graphics.draw(_private[c]["canvas.shader.alt"])
				else
					love.graphics.draw(_private[c]["canvas.shader"])
				end

				blendReset()
			end
			love.graphics.pop()
		end
	end

	local function draw_layer(c, l, rc, cx, cy)
		local canvas = love.graphics.getCanvas()
		love.graphics.push()
		local needbg, bgc = blendSet(l["blend"], 1, 1, 1, 1)
		blendReset()

		local shaders = l["shaders"]
		if shaders and #l["shaders"] <= 0 then shaders = nil end

		if needbg or shaders then
			if shaders then
				love.graphics.setCanvas(_private[c]["canvas.layer.alt"])
				love.graphics.clear(0, 0, 0, 0)
			end
			love.graphics.setCanvas(_private[c]["canvas.layer"])
			love.graphics.clear(0, 0, 0, 0)
		end

		cx = _public[c]["x"] * l["coeff.x"]
		cy = _public[c]["y"] * l["coeff.y"]
		for _, id in ipairs(l) do
			if _public[id]["visible"] then
				draw_instance(c, l, id, rc, cx, cy)
			end
		end

		if shaders then
			local alt = false
			love.graphics.origin()
			love.graphics.setBlendMode("alpha", "premultiplied")

			for i = 1, #shaders do
				local shader = _private[shaders[i]]["file"]
				sendShaderParams(c, shaders[i], canvas, _layerindex[l])
				love.graphics.setShader(shader)
				love.graphics.setColor(1, 1, 1, 1)
				if alt then
					love.graphics.setCanvas(_private[c]["canvas.layer"])
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(_private[c]["canvas.layer.alt"])
				else
					love.graphics.setCanvas(_private[c]["canvas.layer.alt"])
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(_private[c]["canvas.layer"])
				end
				alt = not alt
			end

			love.graphics.setShader()
			love.graphics.setCanvas(canvas)

			blendSet(l["blend"], l["color.r"], l["color.g"], l["color.b"], l["alpha"], "premultiplied")
			if alt then
				love.graphics.draw(_private[c]["canvas.layer.alt"])
			else
				love.graphics.draw(_private[c]["canvas.layer"])
			end
			blendReset()
		else
			love.graphics.setCanvas(canvas)
			if needbg then
				blendSet(l["blend"], l["color.r"], l["color.g"], l["color.b"], l["alpha"], "premultiplied")
				love.graphics.draw(_private[c]["canvas.layer"])
				blendReset()
			end
		end
		love.graphics.pop()
	end

	local function draw_debug(c)
		love.graphics.push()
		love.graphics.translate(_public[c]["scale.x"]/2, _public[c]["scale.y"]/2)
		love.graphics.scale(_public[c]["zoom"])
		love.graphics.rotate(_public[c]["angle"])
		love.graphics.translate(
			-_public[c]["x"], 
			-_public[c]["y"]
		)
		if _public[c]["view.platform"] and _instance["platform"] then
			for _, id in pairs(_instance["platform"]) do
				blendSet("alpha", 1, 1, 0, 0.25)
				local angle, ox, oy = _public[id]["angle"], _private[id]["shape"]:center()
				_private[id]["shape"]:draw("fill")
			end
		end
		if _public[c]["view.hitbox"] and _instance["hitbox"] then
			blendSet("alpha", 0, 1, 0, 0.25)
			for _, id in pairs(_instance["hitbox"]) do
				_private[id]["shape"]:draw("fill")
			end
		end
		if _public[c]["view.entity"] and _instance["entity"] then
			blendSet("alpha", 0, 1, 1, 0.25)
			for _, id in pairs(_instance["entity"]) do
				_private[id]["shape"]:draw("fill")
			end
		end
		if _public[c]["view.collisionbox"] and _instance["collisionbox"] then
			blendSet("alpha", 1, 0, 1, 0.25)
			for _, id in pairs(_instance["collisionbox"]) do
				_private[id]["shape"]:draw("fill")
			end
		end
		if _public[c]["view.sound"] and _instance["sound"] then
			blendSet("alpha", 1, 0.4, 0, 0.25)
			for _, id in pairs(_instance["sound"]) do
				if _private[id]["source"] and _private[id]["source"]:getChannelCount() == 1 and (_public[id]["x"] or _public[id]["y"]) then
					love.graphics.circle("fill", _public[id]["x"] or 0, _public[id]["y"] or 0, 10 - (id["time"] / id["length"]) * 10)
				end
			end
		end
		if _instance["stream"] then
			blendSet("alpha", 1, 0.6, 0, 0.25)
			for _, id in pairs(_instance["stream"]) do
				if _private[id]["source"] and _private[id]["source"]:getChannelCount() == 1 and (_public[id]["x"] or _public[id]["y"]) then
					love.graphics.circle("fill", _public[id]["x"] or 0, _public[id]["y"] or 0, 10 - (id["time"] / id["length"]) * 10)
				end
			end
		end
		blendReset()
		love.graphics.pop()
	end

	local function draw_camera(c)
		if not _public[c] or not _public[c]["visible"] then return end
		love.graphics.push()
		local canvas = love.graphics.getCanvas()
		love.graphics.push()
		love.graphics.setCanvas(_private[c]["canvas.main"])
		love.graphics.clear(_public[c]["bg.color.r"], _public[c]["bg.color.g"], _public[c]["bg.color.b"], _public[c]["bg.alpha"])
		local rc = (c["scale.x"] + c["scale.y"]) / math.min(c["zoom"], 1)
		local cx = c["x"]
		local cy = c["y"]
		love.graphics.translate(_public[c]["padding"], _public[c]["padding"])
		if _instance["sublayer"] then
			for _, sub in pairs(_instance["sublayer"]) do
				if _private[sub] then
					_private[sub]["rendered"] = false
				end
			end
		end
		for i = 1, _maxlayer do
			local l = _layer[i]
			if l and #l > 0 and l["visible"] then
				draw_layer(c, l, rc, cx, cy)
			end
		end
		draw_debug(c)

		local shaders = _public[c]["shaders"]
		if shaders and #_public[c]["shaders"] <= 0 then shaders = nil end

		local final_canvas = _private[c]["canvas.main"]

		if shaders then
			local alt = false
			love.graphics.origin()
			love.graphics.setBlendMode("alpha", "premultiplied")

			for i = 1, #shaders do
				local shader = _private[shaders[i]]["file"]
				sendShaderParams(c, shaders[i], _private[c]["canvas.temp"])
				love.graphics.setShader(shader)
				love.graphics.setColor(1, 1, 1, 1)
				if alt then
					love.graphics.setCanvas(_private[c]["canvas.main"])
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(_private[c]["canvas.main.alt"])
				else
					love.graphics.setCanvas(_private[c]["canvas.main.alt"])
					love.graphics.clear(0, 0, 0, 0)
					love.graphics.draw(_private[c]["canvas.main"])
				end
				alt = not alt
			end

			love.graphics.setShader()
			blendReset()

			if alt then
				final_canvas = _private[c]["canvas.main.alt"]
			else
				final_canvas = _private[c]["canvas.main"]
			end
		end

		love.graphics.pop()
		love.graphics.setCanvas(canvas)

		local sx, sy, rsx, rsy = _public[c]["scale.x"], _public[c]["scale.y"], _public[c]["scale.x"] * _public[c]["meta.size.x"], _public[c]["scale.y"] * _public[c]["meta.size.y"]
		local w, h = love.graphics.getDimensions()
		local r = math.min(w / sx, h / sy)
		love.graphics.translate(w / 2, h / 2)
		love.graphics.scale(r, r)
		love.graphics.translate(-w / 2, -h / 2)
		love.graphics.translate((w - rsx) / 2 + _public[c]["meta.x"] * screen_scale_x/2, (h - rsy) / 2 + _public[c]["meta.y"] * screen_scale_y/2)
		love.graphics.translate((rsx)/2, (rsy)/2)
		love.graphics.rotate(_public[c]["meta.angle"])
		love.graphics.translate(-(rsx)/2, -(rsy)/2)
		love.graphics.scale(_public[c]["meta.size.x"], _public[c]["meta.size.y"])
		love.graphics.setColor(_public[c]["color.r"], _public[c]["color.g"], _public[c]["color.b"], _public[c]["alpha"])
		love.graphics.draw(final_canvas, _private[c]["quad"])
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.pop()
	end

	function love.draw()
		if _suspend then
			if _suspend <= 0 then
				_suspend = nil
			else
				_suspend = _suspend - 1
			end
		end

		love.graphics.clear(0, 0, 0, 1)

		--Main Render

		if _instance["camera"] then
			love.graphics.push()

			local visible_cameras = {}
			for _, c in pairs(_instance["camera"]) do
				if _public[c]["visible"] then
					visible_cameras[#visible_cameras + 1] = c
				end
			end

			local count = #visible_cameras
			for i = 1, count do
				local c = visible_cameras[i]

				if _CE.OnRender then
					_CE.OnRender(c, i == 1)
				end
				draw_camera(c)
				if _CE.OnRenderEnd then
					_CE.OnRenderEnd(c, i == count)
				end
			end

			love.graphics.pop()
		end

		--Virtual Gamepad
		
		if virtualgamepad then
			love.graphics.push()
			love.graphics.setFont(_vpadfont or print_font)
			for key, data in pairs(virtualgamepad) do
				if data.active then
					blendSet("alpha", 0.75, 0.75, 0.75, 0.25)
				else
					blendSet("alpha", 0.5, 0.5, 0.5, 0.25)
				end
				love.graphics.rectangle("fill",
					data.x - data.sx / 2,
					data.y - data.sy / 2,
					data.sx,
					data.sy
				)
				blendSet("alpha", 1, 1, 1, 1)
				love.graphics.setLineWidth(3)
				love.graphics.rectangle("line",
					data.x - data.sx / 2,
					data.y - data.sy / 2,
					data.sx,
					data.sy
				)
				if #key == 1 then
					love.graphics.print(string.upper(key), data.x, data.y, 0, 2, 2, 8, 8)
				end
			end
			blendReset()
			love.graphics.pop()
		end

		if touches then
			blendSet("alpha", 0, 0.1, 0.5, 0.25)
			for id, data in pairs(touches) do
				love.graphics.circle("fill", data.x, data.y, (data.pressure or 1) * 8)
			end
			blendReset()
		end

		--Print

			if #_print > 0 then
				love.graphics.push()
				love.graphics.setCanvas()
				love.graphics.setFont(print_font)
				love.graphics.rotate(0)
				love.graphics.translate(0, 0)
				love.graphics.setColor(0, 0, 0, 1)
				for p = 1, #_print do
					love.graphics.print(_print[p], 10, 9 + (p - 1) * 10)
					love.graphics.print(_print[p], 10, 11 + (p - 1) * 10)
					love.graphics.print(_print[p], 9, 10 + (p - 1) * 10)
					love.graphics.print(_print[p], 11, 10 + (p - 1) * 10)

					love.graphics.print(_print[p], 9, 9 + (p - 1) * 10)
					love.graphics.print(_print[p], 11, 11 + (p - 1) * 10)
					love.graphics.print(_print[p], 9, 11 + (p - 1) * 10)
					love.graphics.print(_print[p], 11, 9 + (p - 1) * 10)
				end
				love.graphics.setColor(1, 1, 1, 1)
				for p = 1, #_print do
					love.graphics.print(_print[p], 10, 10 + (p - 1) * 10)
				end
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.pop()
			end
	end
