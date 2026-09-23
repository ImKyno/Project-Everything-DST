local _G                         = GLOBAL
local require                    = _G.require
local UpvalueHacker              = require("tools/oe_upvaluehacker")
local messagebottletreasures     = require("messagebottletreasures")
local weighted_treasure_contents = UpvalueHacker.GetUpvalue(messagebottletreasures.GetPrefabs, "weighted_treasure_contents")

local random_small_fish  = "oceanfish_small_"..math.random(1, 9)
local random_medium_fish = "oceanfish_medium_"..math.random(1, 9)

local OE_PRESETS =
{
    OE_PRESETS_DIVING =
    {
        guaranteed_loot =
        {
            divinghat           = 1,
            gnarwail_horn       = 1,
            messagebottle       = { 1, 3 },
            slurtle_shellpieces = { 2, 4 },
        },

        randomly_selected_loot =
        {
            { [random_small_fish]  = 0.75 },
            { [random_medium_fish] = 0.75 },
            { stash_map            = 0.50 },
        },

        preset_weight = 1,
    },
}

for k, preset in pairs(OE_PRESETS) do
    weighted_treasure_contents.sunkenchest[preset] = preset.preset_weight
end

-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local function MessageBottleTreasuresSimPostInit()
    if messagebottletreasures and messagebottletreasures.treasure_templates then
        local templates = messagebottletreasures.treasure_templates
        local sunken = templates.sunkenchest and templates.sunkenchest.presets

        if sunken then
            local miner = sunken.miner and sunken.miner.randomly_selected_loot
            local splunker = sunken.splunker and sunken.splunker.randomly_selected_loot

            if miner then
                for _, loot in ipairs(miner) do
                    if loot["greengem"] and loot["blackgem"] == nil then
                        loot["blackgem"] = 0.2
                    end
                end
            end

            if splunker then
                for _, loot in ipairs(splunker) do
                    if loot["greengem"] and loot["blackgem"] == nil then
                        loot["blackgem"] = 0.8
                    end
                end
            end
        end

        local GenerateTreasure = messagebottletreasures.GenerateTreasure

        if GenerateTreasure then
            local weighted_treasure_prefabs = UpvalueHacker.GetUpvalue(GenerateTreasure, "weighted_treasure_prefabs")
            local weighted_treasure_contents = UpvalueHacker.GetUpvalue(GenerateTreasure, "weighted_treasure_contents")

            if weighted_treasure_prefabs and weighted_treasure_contents then
                _G.OEClearTable(weighted_treasure_prefabs)
                _G.OEClearTable(weighted_treasure_contents)

                for prefabname, data in pairs(templates) do
                    weighted_treasure_prefabs[prefabname] = data.treasure_type_weight

                    if data.presets ~= nil then
                        weighted_treasure_contents[prefabname] = {}

                        for _, loottable in pairs(data.presets) do
                            weighted_treasure_contents[prefabname][loottable] = loottable.preset_weight
                        end
                    end
                end
            end
        end
    end
end

AddSimPostInit(MessageBottleTreasuresSimPostInit)