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