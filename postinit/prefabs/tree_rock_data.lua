-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G             = GLOBAL
local require        = _G.require
local UpvalueHacker  = require("tools/oe_upvaluehacker")
local tree_rock_data = require("prefabs/tree_rock_data")

if tree_rock_data then
    local WEIGHTED_VINE_LOOT = tree_rock_data.WEIGHTED_VINE_LOOT

    if type(WEIGHTED_VINE_LOOT) == "table" then
        local default_loot = WEIGHTED_VINE_LOOT.DEFAULT

        if type(default_loot) == "table" then
            _G.OEAddGemsToWeightedTable(default_loot, 0.02)
        end

        for biome_name, biome_loot in pairs(WEIGHTED_VINE_LOOT) do
            if biome_name ~= "DEFAULT" and type(biome_loot) == "table" then
                local gem_weight = biome_loot["greengem"] or biome_loot["orangegem"] or biome_loot["yellowgem"]

                if gem_weight then
                    _G.OEAddGemsToWeightedTable(biome_loot, gem_weight)
                end
            end
        end
    end

    local VINE_LOOT_DATA = tree_rock_data.VINE_LOOT_DATA

    if type(VINE_LOOT_DATA) == "table" then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            if VINE_LOOT_DATA[gem] == nil then
                VINE_LOOT_DATA[gem] = { build = "gems_upgraded", symbols = { "swap_"..gem } }
            end
        end
    end
end