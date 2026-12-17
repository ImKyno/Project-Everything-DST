local _G           = GLOBAL
local require      = _G.require
local TECH         = _G.TECH
local Ingredient   = _G.Ingredient
local TechTree     = require("techtree")
local RecipeFilter = require("recipes_filter")

local BOOMERANG_RECIPE  = _G.AllRecipes["boomerang"]
local FIRESTAFF_RECIPE  = _G.AllRecipes["firestaff"]
local OPALGEM_RECIPE    = _G.AllRecipes["transmute_opalpreciousgem"]

local function SlingshotAmmoSGState(recipe, doer)
    return doer.components.skilltreeupdater and doer.components.skilltreeupdater:IsActivated("walter_ammo_efficiency")
    and "domediumaction" or nil
end

local function SlingshotAmmoNumToGive(recipe, doer)
    return doer.components.skilltreeupdater and doer.components.skilltreeupdater:IsActivated("walter_ammo_efficiency")
    and recipe.numtogive * 1.5 or nil
end

table.insert(OPALGEM_RECIPE.ingredients, Ingredient("blackgem", 1))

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

    AddRecipe2("blowpipe",
        {
            Ingredient("log", 3),
            Ingredient("papyrus", 2),
            Ingredient("rope", 2),
        },

        TECH.SCIENCE_TWO, {}, { "WEAPONS" }
    )

    AddRecipe2("blowpipe_ruins",
        {
            Ingredient("blowpipe", 1),
            Ingredient("minotaurhorn", 1),
            Ingredient("thulecite", 4),
        },

        TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
    )

    AddRecipe2("blowpipeammo_common",
        {
            Ingredient("cutreeds", 2),
            Ingredient("houndstooth", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.COMMON.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_heavy",
        {
            Ingredient("cutreeds", 2),
            Ingredient("houndstooth", 1),
            Ingredient("feather_robin_winter", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.HEAVY.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_fire",
        {
            Ingredient("cutreeds", 2),
            Ingredient("charcoal", 1),
            Ingredient("feather_robin", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.FIRE.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_sleep",
        {
            Ingredient("cutreeds", 2),
            Ingredient("stinger", 1),
            Ingredient("feather_crow", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.SLEEP.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_electric",
        {
            Ingredient("cutreeds", 2),
            Ingredient("goldnugget", 1),
            Ingredient("feather_canary", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_moose",
        {
            Ingredient("cutreeds", 2),
            Ingredient("stinger", 1),
            Ingredient("goose_feather", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.MOOSE.AMOUNT }, { "WEAPONS" }
    )

    AddRecipe2("blowpipeammo_malbatross",
        {
            Ingredient("cutreeds", 2),
            Ingredient("cookiecuttershell", 1),
            Ingredient("malbatross_feather", 1),
        },

        TECH.SCIENCE_TWO, { numtogive = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.AMOUNT }, { "WEAPONS" }
    )
end

AddRecipe2("compass_klaus",
    {
        Ingredient("compass", 1),
        Ingredient("charcoal", 3),
        Ingredient("klaussackkey", 0),
    },

    TECH.LOST, {}, { "TOOLS" }
)

AddRecipe2("abacus",
    {
        Ingredient("boards", 1),
        Ingredient("twigs", 3),
        Ingredient("goldnugget", 4),
    },

    TECH.SCIENCE_TWO, {}, { "WEAPONS" }
)

AddRecipe2("rockygauntlet",
    {
        Ingredient("rockyclaw", 2),
        Ingredient("rope", 2),
    },

    TECH.SCIENCE_TWO, {}, { "WEAPONS" }
)

AddRecipe2("wagstaff_radio",
    {
        Ingredient("wagpunk_bits", 4),
        Ingredient("trinket_6", 3),
        Ingredient("gears", 2),
        Ingredient("transistor", 2),
    },

    TECH.LOST, {}, { "TOOLS", "DECOR" }
)

AddRecipe2("wagstaff_tracker",
    {
        Ingredient("wagstaff_radio", 1),
        Ingredient("nightmarefuel", 4),
        Ingredient("twigs", 2),
    },

    TECH.SCIENCE_TWO, {}, { "TOOLS" }
)

AddRecipe2("blackamulet",
    {
        Ingredient("thulecite", 2),
        Ingredient("nightmarefuel", 3),
        Ingredient("blackgem", 1),
    },
    
    TECH.ANCIENT_TWO, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("vault_dagger",
    {
        Ingredient("vault_orb_refined", 1),
        Ingredient("nightmarefuel", 2),
        Ingredient("thulecite", 2),
        Ingredient("blackgem", 2),
    },

    TECH.VAULT_REFINE_ONE, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("vault_spear",
    {
        Ingredient("vault_orb_refined", 1),
        Ingredient("nightmarefuel", 4),
        Ingredient("thulecite", 4),
        Ingredient("blackgem", 3),
    },

    TECH.VAULT_REFINE_ONE, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("accessory_magic_candle",
    {
        Ingredient("livinglog", 2),
        Ingredient("nightmarefuel", 5),
        Ingredient("purplegem", 1),
        Ingredient("beeswax", 1),
    },

    TECH.MAGIC_THREE, {}, { "LIGHT", "MAGIC" }
)

AddRecipe2("accessory_bishophead",
    {
        Ingredient("bishophead_broken", 1),
        Ingredient("purplegem", 1),
        Ingredient("gears", 5),
        Ingredient("wagpunk_bits", 5),
    },

    TECH.SCIENCE_TWO, {}, { "WEAPONS" }
)

AddRecipe2("accessory_redring",
    {
        Ingredient("goldnugget", 3),
        Ingredient("nightmarefuel", 2),
        Ingredient("redgem", 1),
    },

    TECH.MAGIC_THREE, {}, { "MAGIC", "WINTER" }
)

AddRecipe2("accessory_bluering",
    {
        Ingredient("goldnugget", 3),
        Ingredient("nightmarefuel", 2),
        Ingredient("bluegem", 1),
    },

    TECH.MAGIC_THREE, {}, { "MAGIC", "SUMMER" }
)

AddRecipe2("accessory_purplering",
    {
        Ingredient("goldnugget", 3),
        Ingredient("nightmarefuel", 2),
        Ingredient("purplegem", 1),
    },

    TECH.MAGIC_THREE, {}, { "MAGIC" }
)

AddRecipe2("accessory_orangering",
    {
        Ingredient("thulecite", 1),
        Ingredient("nightmarefuel", 2),
        Ingredient("orangegem", 1),
    },

    TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("accessory_yellowring",
    {
        Ingredient("thulecite", 1),
        Ingredient("nightmarefuel", 2),
        Ingredient("yellowgem", 1),
    },

    TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("accessory_greenring",
    {
        Ingredient("thulecite", 1),
        Ingredient("nightmarefuel", 2),
        Ingredient("greengem", 1),
    },

    TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("accessory_blackring",
    {
        Ingredient("thulecite", 1),
        Ingredient("nightmarefuel", 2),
        Ingredient("blackgem", 1),
    },

    TECH.ANCIENT_FOUR, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("accessory_wagdroneally",
    {
        Ingredient("wagpunk_bits", 8),
        Ingredient("gears", 6),
        Ingredient("transistor", 4),
        Ingredient("wagdrone_parts", 1),
    },

    TECH.WAGPUNK_WORKSTATION_TWO, { nounlock = true }, { "CRAFTING_STATION" }
)

AddRecipe2("wanderingtradershop_accessory_crit_stone",
    {
        Ingredient("boneshard", 3),
    },

    TECH.LOST,

    {
        nounlock      = true,
        limitedamount = true,
        description   = "accessory_crit_stone_wt",
        hint_msg      = "NEEDSWANDERINGTRADERSHOP",
        actionstr     = "WANDERINGTRADERSHOP",
        sg_state      = "give",
        product       = "accessory_crit_stone",
    },

    { "CRAFTING_STATION" }
)

-- Character Recipes.
AddCharacterRecipe("transmute_blackgem",
    {
        Ingredient("greengem", 3),
    }, 
    
    TECH.NONE, { product = "blackgem", description = "transmute_blackgem", builder_skill = "wilson_alchemy_6" }
)

AddCharacterRecipe("book_birchnut",
    {
        Ingredient("papyrus", 2),
        Ingredient("acorn", 4),
        Ingredient("livinglog", 2),
    },

    TECH.BOOKCRAFT_ONE, { builder_tag = "bookbuilder" }
)

AddCharacterRecipe("book_looting",
    {
        Ingredient("papyrus", 2),
        Ingredient("nightmarefuel", 4),
        Ingredient("blackgem", 1),
    },

    TECH.BOOKCRAFT_ONE, { builder_tag = "bookbuilder" }
)

AddCharacterRecipe("book_lunarstrike",
    {
        Ingredient("papyrus", 2),
        Ingredient("purebrilliance", 8),
        Ingredient("lunar_seed", 1),
    },

    TECH.BOOKCRAFT_ONE, { builder_tag = "bookbuilder" }
)

AddCharacterRecipe("slingshotammo_execute",
    {
        Ingredient("horrorfuel", 1),
        Ingredient("blackgem", 1),
    },

    TECH.ANCIENT_TWO,
    
    {
        no_deconstruction     = true,
        allowautopick         = true,
        force_hint            = true,
        station_tag           = "ancient_station",
        builder_skill         = "walter_ammo_shadow",
        sg_state              = SlingshotAmmoSGState,
        numtogive             = 20,
        override_numtogive_fn = SlingshotAmmoNumToGive,
    },
    
    { "CHARACTER", "CRAFTING_STATION" }
)

AddCharacterRecipe("slingshotammo_opalprecious",
    {
        Ingredient("moonstorm_spark", 1),
        Ingredient("opalpreciousgem", 1),
    },

    TECH.CELESTIAL_THREE,
    
    {
        no_deconstruction     = true,
        allowautopick         = true,
        force_hint            = true,
        station_tag           = "celestial_station",
        builder_skill         = "walter_ammo_lunar",
        sg_state              = SlingshotAmmoSGState,
        numtogive             = 20,
        override_numtogive_fn = SlingshotAmmoNumToGive,
    },
    
    { "CHARACTER", "CRAFTING_STATION" }
)

AddCharacterRecipe("slingshot_band_bearger",
    {
        Ingredient("bearger_fur", 1),
    },

    TECH.NONE, { builder_skill = "walter_slingshot_bands", nounlock = true }, { "CHARACTER" }
)

AddCharacterRecipe("slingshot_handle_dragonfly",
    {
        Ingredient("dragon_scales", 1),
    },

    TECH.NONE, { builder_skill = "walter_slingshot_handles", nounlock = true }, { "CHARACTER" }
)

AddCharacterRecipe("wx78module_maxstats",
    {
        Ingredient("scandata", 20),
        Ingredient("wx78module_maxhealth2", 1),
        Ingredient("wx78module_maxhunger", 1),
        Ingredient("wx78module_maxsanity", 1),
    },

    TECH.ROBOTMODULECRAFT_ONE, { builder_tag = "upgrademoduleowner" }, { "CHARACTER", "RESTORATION" }
)

AddCharacterRecipe("wx78module_waterproof",
    {
        Ingredient("scandata", 6),
        Ingredient("tentaclespots", 1),
    },

    TECH.ROBOTMODULECRAFT_ONE, { builder_tag = "upgrademoduleowner" }, { "CHARACTER", "RAIN" }
)

AddCharacterRecipe("wx78module_lunarbot",
    {
        Ingredient("scandata", 40),
        Ingredient("lunar_seed", 1),
        Ingredient("wx78module_nightvision", 1),
    },

    TECH.ROBOTMODULECRAFT_ONE, { builder_skill = "wx78_allegiance_lunar" }, { "CHARACTER", "WEAPONS" }
)

AddCharacterRecipe("wx78module_shadowbot",
    {
        Ingredient("scandata", 40),
        Ingredient("mask_charlie_bosshat", 1),
        Ingredient("blackgem", 1),
    },

    TECH.ROBOTMODULECRAFT_ONE, { builder_skill = "wx78_allegiance_shadow" }, { "CHARACTER", "WEAPONS" }
)

AddCharacterRecipe("wx78module_thief",
    {
        Ingredient("scandata", 6),
        Ingredient("goldnugget", 1),
        Ingredient("blackflag", 1),
    },

    TECH.ROBOTMODULECRAFT_ONE, { builder_tag = "upgrademoduleowner" }, { "CHARACTER" }
)

-- Deconstruction Recipes.
AddDeconstructRecipe("blackmooneye",
{
    Ingredient("moonrockcrater", 1),
    Ingredient("blackgem", 1),
})

AddDeconstructRecipe("firestaff_upgraded",
{
    Ingredient("livinglog", 4),
    Ingredient("nightmarefuel", 6),
})

AddDeconstructRecipe("icestaff_upgraded",
{
    Ingredient("livinglog", 4),
    Ingredient("nightmarefuel", 6),
})

AddDeconstructRecipe("accessory_boots_moose",
{
    Ingredient("goose_feather", 5),
    Ingredient("drumstick", 2),
})

AddDeconstructRecipe("accessory_opalpreciousring",
{
    Ingredient("purebrilliance", 3),
    Ingredient("moonstorm_spark", 2),
    Ingredient("opalpreciousgem", 1),
})

AddDeconstructRecipe("accessory_minotaurbook",
{
    Ingredient("thulecite_pieces", 4),
    Ingredient("nightmarefuel", 3),
    Ingredient("papyrus", 2),
})

AddDeconstructRecipe("accessory_minotaurblood",
{
    Ingredient("thulecite", 5),
})

AddDeconstructRecipe("accessory_minotaurfruit", {})