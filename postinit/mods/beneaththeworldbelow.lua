if not TUNING.OE_IS_BWB_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Beneath the World Below is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G           = GLOBAL
local require      = _G.require
local TECH         = _G.TECH
local Ingredient   = _G.Ingredient
local TechTree     = require("techtree")
local RecipeFilter = require("recipes_filter")

local MOONEYE_RECIPES =
{
    { name = "blackmooneye", gem = "blackgem" },
}

for _, data in ipairs(MOONEYE_RECIPES) do
    local recipename = "bwb_"..data.name

    AddCharacterRecipe(recipename,
    {
        Ingredient("moonrockcrater", 1), Ingredient(data.gem, 1)
    },
    
    TECH.NONE,
    {
        no_deconstruction = true,
        description       = "bwb_mooneye",
        builder_tag       = "bwb_mooneyemaker",
        product           = data.name,
    })

    AddRecipeToFilter(recipename, _G.CRAFTING_FILTERS.MODS.name)
end