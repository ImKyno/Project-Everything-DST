-- GEMS DROP SOURCE - For finding this file easily.
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function AncientTreeFruitGemPostInit(inst)
    local GEMS_WEIGHTED_LIST = UpvalueHacker.GetUpvalue(_G.Prefabs.ancientfruit_gem.fn, "GEMS_WEIGHTED_LIST")

    if GEMS_WEIGHTED_LIST ~= nil then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            if GEMS_WEIGHTED_LIST[gem] == nil then
                GEMS_WEIGHTED_LIST[gem] = 1
            end
        end
    end

    local GEMS = UpvalueHacker.GetUpvalue(_G.Prefabs.ancientfruit_gem.fn, "GemFruit_SpawnAndLaunchGems", "GEMS")

    for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
        if GEMS[gem] == nil then
            GEMS[gem] = 0
        end
    end
end

AddPrefabPostInit("ancientfruit_gem", AncientTreeFruitGemPostInit)