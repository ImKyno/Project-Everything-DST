local _G           = GLOBAL
local TECH         = _G.TECH
local Ingredient   = _G.Ingredient
local TechTree     = require("techtree")
local RecipeFilter = require("recipes_filter")

local BOOMERANG_RECIPE  = _G.AllRecipes["boomerang"]
local FIRESTAFF_RECIPE  = _G.AllRecipes["firestaff"]

if TUNING.OE_BOOMERANG.ENABLED and BOOMERANG_RECIPE then
    AddRecipePostInit("boomerang", function(recipe)
        if recipe.ingredients ~= nil then
            recipe.ingredients[2] = Ingredient("rope", 1)
        end

        if recipe.tech ~= nil then
            recipe.tech = TECH.SCIENCE_ONE
        end
    end)
end

if TUNING.OE_FIRESTAFF.ENABLED and FIRESTAFF_RECIPE then
    AddRecipePostInit("firestaff", function(recipe)
        if recipe.ingredients ~= nil then
            recipe.ingredients[1] = Ingredient("nightmarefuel", 5)
        end
    end)
end

if TUNING.OE_BLOWPIPE.ENABLED then
    for recipe in pairs(TUNING.OE_RECIPES_TO_REMOVE) do
        _G.AllRecipes[recipe] = nil
        _G.AllBuilderTaggedRecipes[recipe] = nil
    end

    AddRecipe2("oe_blowpipe",
        {
            Ingredient("log", 3),
            Ingredient("papyrus", 2),
            Ingredient("rope", 2)
        },

        TECH.SCIENCE_TWO, {}, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipe_ruins",
        {
            Ingredient("oe_blowpipe", 1),
            Ingredient("minotaurhorn", 1),
            Ingredient("thulecite", 4),
        },

        TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
    )

    AddRecipe2("oe_blowpipeammo_common",
        {
            Ingredient("cutreeds", 2),
            Ingredient("houndstooth", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.COMMON.AMOUNT, description = "blowdart_pipe" }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_heavy",
        {
            Ingredient("cutreeds", 2),
            Ingredient("houndstooth", 1),
            Ingredient("feather_robin_winter", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.HEAVY.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_fire",
        {
            Ingredient("cutreeds", 2),
            Ingredient("charcoal", 1),
            Ingredient("feather_robin", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.FIRE.AMOUNT, description = "blowdart_fire" }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_sleep",
        {
            Ingredient("cutreeds", 2),
            Ingredient("stinger", 1),
            Ingredient("feather_crow", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.SLEEP.AMOUNT, description = "blowdart_sleep" }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_electric",
        {
            Ingredient("cutreeds", 2),
            Ingredient("goldnugget", 1),
            Ingredient("feather_canary", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.AMOUNT, description = "blowdart_yellow" }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_moose",
        {
            Ingredient("cutreeds", 2),
            Ingredient("goatmilk", 1),
            Ingredient("goose_feather", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.MOOSE.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("oe_blowpipeammo_malbatross",
        {
            Ingredient("cutreeds", 2),
            Ingredient("cookiecuttershell", 1),
            Ingredient("malbatross_feather", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.AMOUNT }, { "WEAPONS" }
    )
end

AddDeconstructRecipe("oe_firestaff_upgraded",
{
    Ingredient("livinglog", 4),
    Ingredient("nightmarefuel", 6),
})

AddDeconstructRecipe("oe_icestaff_upgraded",
{
    Ingredient("livinglog", 4),
    Ingredient("nightmarefuel", 6),
})