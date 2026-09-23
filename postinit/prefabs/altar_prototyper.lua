-- GEMS DROP SOURCE - For finding this file easily.
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function AncientAltarPostInit(inst)
    local spawns = UpvalueHacker.GetUpvalue(_G.Prefabs.ancient_altar.fn, "complete_onhammered", "DoRandomThing", "spawns")

    if spawns ~= nil then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            if spawns[gem] == nil then
                spawns[gem] = 5
            end
        end

        if spawns["blackamulet"] == nil then
            spawns["blackamulet"] = 1
        end
    end
end

AddPrefabPostInit("ancient_altar", AncientAltarPostInit)