local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function FusedShadelingPostInit(inst)
    local RETARGET_CANT_TAGS = UpvalueHacker.GetUpvalue(_G.Prefabs.fused_shadeling.fn, "try_retarget", "RETARGET_CANT_TAGS")

    if RETARGET_CANT_TAGS ~= nil then
        table.insert(RETARGET_CANT_TAGS, "shadowbot")
    end
end

local function FusedShadelingBombPostInit(inst)
    local RETARGET_CANT_TAGS = UpvalueHacker.GetUpvalue(_G.Prefabs.fused_shadeling_bomb.fn, 
    "on_timer_done", "do_chase_tick", "RETARGET_CANT_TAGS")

    if RETARGET_CANT_TAGS ~= nil then
        table.insert(RETARGET_CANT_TAGS, "shadowbot")
    end
end

AddPrefabPostInit("fused_shadeling",      FusedShadelingPostInit)
AddPrefabPostInit("fused_shadeling_bomb", FusedShadelingBombPostInit)