-- GEMS DROP SOURCE - For finding this file easily.
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function CaveHolePostInit(inst)
    local loot = UpvalueHacker.GetUpvalue(_G.Prefabs.cave_hole.fn, "tryspawn", "loot")

    if loot ~= nil then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            if loot[gem] == nil then
                loot[gem] = 0.1
            end
        end
    end
end

AddPrefabPostInit("cave_hole", CaveHolePostInit)