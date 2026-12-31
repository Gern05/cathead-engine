-- Lua

local function OnLuaReload(id, name)
end
LuaHook(OnLuaReload, "OnLuaReload", "id, name")

local function OnLuaExecute(file, chunk, ...)
end
LuaHook(OnLuaExecute, "OnLuaExecute", "file, chunk, ...")


-- Instances

local function OnCreate(id)
end
LuaHook(OnCreate, "OnCreate", "id")

local function OnDestroy(id)
end
LuaHook(OnDestroy, "OnDestroy", "id")

local function OnVarSet(id, property, value, prev)
end
LuaHook(OnVarSet, "OnVarSet", "id, property, value, prev")


-- Timers

local function OnTimer(id, tag, parameters)
end
LuaHook(OnTimer, "OnTimer", "id, tag, parameters")

local function OnTimerStart(id)
end
LuaHook(OnTimerStart, "OnTimerStart", "id")

-- File System

local function OnFileLoad(id, file, ...)
end
LuaHook(OnFileLoad, "OnFileLoad", "id, file, ...")

local function OnFileSave(id, file, ...)
end
LuaHook(OnFileSave, "OnFileSave", "id, file, ...")


-- Input

local function OnInput(key, source, index, scancode, isrepeat)
end
LuaHook(OnInput, "OnInput", "key, source, index, scancode, isrepeat")

local function OnInputR(key, source, index)
end
LuaHook(OnInputR, "OnInputR", "key, source, index")

local function OnInputT(key)
end
LuaHook(OnInputT, "OnInputT", "key")

local function OnGamepadAdd(index)
end
LuaHook(OnGamepadAdd, "OnGamepadAdd", "index")

local function OnGamepadRemove(index)
end
LuaHook(OnGamepadRemove, "OnGamepadRemove", "index")


-- Collision

local function OnCollide(id1, id2, nx, ny, len, nvelx, nvely, nvela)
end
LuaHook(OnCollide, "OnCollide", "id1, id2, nx, ny, len, nvelx, nvely, nvela")

local function OnCollideStart(id1, id2, nx, ny, len, nvelx, nvely, nvela)
end
LuaHook(OnCollideStart, "OnCollideStart", "id1, id2, nx, ny, len, nvelx, nvely, nvela")

local function OnCollideEnd(id1, id2)
end
LuaHook(OnCollideEnd, "OnCollideEnd", "id1, id2")


-- Frame

local function OnStart()
end
LuaHook(OnStart, "OnStart", "")

local function OnEnd(nextframe)
end
LuaHook(OnEnd, "OnEnd", "nextframe")


-- Update

local function OnUpdate(dt)
end
LuaHook(OnUpdate, "OnUpdate", "dt")

local function OnUpdatePost(dt)
end
LuaHook(OnUpdatePost, "OnUpdatePost", "dt")


-- Render

local function OnRender(camera, first)
end
LuaHook(OnRender, "OnRender", "camera, first")

local function OnRenderEnd(camera, last)
end
LuaHook(OnRenderEnd, "OnRenderEnd", "camera, last")