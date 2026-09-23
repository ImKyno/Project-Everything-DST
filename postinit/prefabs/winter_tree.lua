-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function WinterTreeSimPostInit()
    local random_gift1 = UpvalueHacker.GetUpvalue(_G.GetNiceWinterTreeGiftLoot, "random_gift1")

    if type(random_gift1) == "table" then
        _G.OEAddGemsToWeightedTable(random_gift1, 0.1)
    end

    local random_gift2 = UpvalueHacker.GetUpvalue(_G.GetNiceWinterTreeGiftLoot, "random_gift2")

    if type(random_gift2) == "table" then
        _G.OEAddGemsToWeightedTable(random_gift2, 0.1)
    end
end

AddSimPostInit(WinterTreeSimPostInit)