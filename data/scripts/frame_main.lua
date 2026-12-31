local SampleImage
local SampleText

-- ON FRAME START HOOK FUNCTION

local function OnStart()
	PrintClear()
	Print("Frame \"Main\" has loaded!")

	-- CREATING OBJECTS

	SampleImage = Create("image", 1280/2 + Cos(GetVar("frametimer") * 200) * 128, 704/2, 7)
	SampleImage:FileLoad("images/sample.png")

	SampleText = Create("text", GetVar("mouse.x") + 2, GetVar("mouse.y") + 2, 7)
	SampleText:FileLoad("fonts/arial.ttf", 16)
	SampleText.text = "(" .. tostring(Floor(GetVar("mouse.x"))) .. ", " .. tostring(Floor(GetVar("mouse.y"))) .. ")"
end
LuaHook(OnStart, "OnStart", "")

-- ON FRAME UPDATE HOOK FUNCTION

local function OnUpdate(dt)
	if SampleImage then
		SampleImage.x = 1280/2 + Cos(GetVar("frametimer") * 200) * 128
	end
	if SampleText then
		SampleText.x = GetVar("mouse.x") + 2
		SampleText.y = GetVar("mouse.y") + 2
		SampleText.text = "(" .. tostring(Floor(GetVar("mouse.x"))) .. ", " .. tostring(Floor(GetVar("mouse.y"))) .. ")"
	end
end
LuaHook(OnUpdate, "OnUpdate", "dt")