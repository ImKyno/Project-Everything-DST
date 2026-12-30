if not TUNING.OE_IS_BWB_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Beneath the World Below is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G              = GLOBAL
local require         = _G.require
local TECH            = _G.TECH
local Ingredient      = _G.Ingredient
local TechTree        = require("techtree")
local RecipeFilter    = require("recipes_filter")
local UpvalueHacker   = require("tools/oe_upvaluehacker")
local OEDebuffsDefs   = require("prefabs/oe_debuffs_defs")

-- GEMS DROP SOURCE - For finding this file easily.
local BLACKGEM        = TUNING.OE_MISC.BLACKGEM.WORM_MEGABOSS
local gemloot_hooked  = false
local cleanse_hooked  = false
local CYANAMULET_COST = 0.10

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

local function HookGemLoot(fn, name, chance)
    local _GenerateGemLoot = fn ~= nil and UpvalueHacker.GetUpvalue(fn, name) or nil

    if _GenerateGemLoot == nil then
        return
    end

    UpvalueHacker.SetUpvalue(fn, function(inst, pos, loot, ...)
        if loot == nil and math.random() < chance then
            loot = "blackgem"
        end

        return _GenerateGemLoot(inst, pos, loot, ...)
    end, name)
end

local function WormMegaBossPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if gemloot_hooked then
        return
    end

    gemloot_hooked = true

    HookGemLoot(inst.OnLoadPostPass, "GenerateGemLoot",  BLACKGEM.CHANCE_SEGMENT)
    HookGemLoot(inst._ondeathended,  "GenerateGemLoot2", BLACKGEM.CHANCE_DEATH)
end

AddPrefabPostInit("worm_megaboss", WormMegaBossPostInit)

-- The amulet cleanses its owner every 3 seconds, now it also cures Bleeding and Hemorrhage.
local function OnCleanseBleeding(inst, owner, repeatcostfn)
    if not inst:IsValid() or inst._cleansetask == nil or inst.components.fueled ~= nil and inst.components.fueled:IsEmpty() then
        return
    end

    if not OEDebuffsDefs.Bleeding_IsBleeding(owner) and not OEDebuffsDefs.Hemorrhage_IsHemorrhaging(owner) then
        return
    end

    OEDebuffsDefs.Bleeding_Cure(owner)

    local fx = _G.SpawnPrefab("cyanshining_resurrect")

    if fx ~= nil then
        fx.entity:AddFollower():FollowSymbol(owner.GUID, "swap_body", 0, 0, 0)
    end

    if inst.components.fueled ~= nil then
        local cost = inst.components.fueled.maxfuel * CYANAMULET_COST

        if repeatcostfn ~= nil then
            cost = repeatcostfn(owner, "bleeding", cost)
        end

        inst.components.fueled:DoDelta(-cost)
    end
end

local function CyanAmuletPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if cleanse_hooked then
        return
    end

    cleanse_hooked = true

    if inst.components.equippable ~= nil then
        local onequipfn = inst.components.equippable.onequipfn
        local _DoCleanse = onequipfn ~= nil and UpvalueHacker.GetUpvalue(onequipfn, "DoCleanse") or nil

        if _DoCleanse == nil then
            return
        end

        local repeatcostfn = UpvalueHacker.GetUpvalue(_DoCleanse, "CyanAmuletRepeatCost")

        UpvalueHacker.SetUpvalue(onequipfn, function(inst, owner, ...)
            _DoCleanse(inst, owner, ...)

            OnCleanseBleeding(inst, owner, repeatcostfn)
        end, "DoCleanse")
    end
end

AddPrefabPostInit("cyanamulet", CyanAmuletPostInit)

local function ArmorWormBossPostInit(inst)
    inst:AddTag("bleedprotection")
end

AddPrefabPostInit("armor_wormboss", ArmorWormBossPostInit)

TUNING.OE_DEBUFFS.BLEEDING = TUNING.OE_DEBUFFS.BLEEDING or {}

TUNING.OE_DEBUFFS.BLEEDING.MOBS["starworm"]          = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["stealworm"]         = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["tideworm"]          = { states = { "attack" } }
TUNING.OE_DEBUFFS.BLEEDING.MOBS["vineworm"]          = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["worm_ancient"]      = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["worm_megaboss"]     = { hemorrhage = true, devoured = true }

TUNING.OE_DEBUFFS.BLEEDING.WEAPONS["caveater"]       = {}

TUNING.OE_DEBUFFS.BLEEDING.TRAPS["trap_worm"]        = {}
TUNING.OE_DEBUFFS.BLEEDING.TRAPS["trap_worm_moon"]   = {}
TUNING.OE_DEBUFFS.BLEEDING.TRAPS["trap_worm_shadow"] = {}

table.insert(TUNING.OE_DEBUFFS.BLEEDING.PREFABS_BLACKLIST, "worm_megaboss")
table.insert(TUNING.OE_DEBUFFS.BLEEDING.PREFABS_BLACKLIST, "worm_megaboss_dirt")