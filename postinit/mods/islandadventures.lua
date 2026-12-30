if not TUNING.OE_IS_IAS_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Island Adventures is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

AddComponentPostInit("shipwreckedweather", function(self, inst)
    local OnUpdate = self.OnUpdate

    if OnUpdate == nil then
        return
    end

    local _preciptype   = UpvalueHacker.GetUpvalue(OnUpdate, "_preciptype")
    local _moisture     = UpvalueHacker.GetUpvalue(OnUpdate, "_moisture")
    local _moistureceil = UpvalueHacker.GetUpvalue(OnUpdate, "_moistureceil")
    local _moisturerate = UpvalueHacker.GetUpvalue(OnUpdate, "_moisturerate")
    local _hurricane    = UpvalueHacker.GetUpvalue(OnUpdate, "_hurricane")
    local PRECIP_TYPES  = UpvalueHacker.GetUpvalue(OnUpdate, "PRECIP_TYPES")

    if _preciptype == nil or _moisture == nil or _moistureceil == nil or _moisturerate == nil or _hurricane == nil
    or PRECIP_TYPES == nil then
        return
    end

    function self:IsRaining()
        return _preciptype:value() == PRECIP_TYPES.rain and not _hurricane:value()
    end

    function self:GetTimeToNextPrecipitation()
        if _preciptype:value() ~= PRECIP_TYPES.none then
            return 0
        end

        local moisture     = _moisture:value()
        local moistureceil = _moistureceil:value()
        local moisturerate = _moisturerate:value()

        if moistureceil <= moisture or moisturerate <= 0 then
            return nil
        end

        local time = (moistureceil - moisture) / moisturerate

        if time > TUNING.OE_WAGSTAFF_RADIO.MAX_FORECAST_TIME then
            return nil
        end

        return time
    end
end)

AddComponentPostInit("volcanomanager", function(self, inst)
    local GetNumSegmentsUntilEruption = self.GetNumSegmentsUntilEruption
    local GetNumSegmentsOfEruption = self.GetNumSegmentsOfEruption

    if GetNumSegmentsUntilEruption == nil or GetNumSegmentsOfEruption == nil then
        return
    end

    function self:IsErupting()
        local segments = self:GetNumSegmentsUntilEruption(true)

        return segments ~= nil and segments <= 0
    end

    function self:GetTimeToNextEruption()
        local segments = self:GetNumSegmentsUntilEruption(true)

        if segments == nil then
            return nil
        end

        return segments * TUNING.TOTAL_DAY_TIME / 16
    end

    function self:GetTimeUntilEruptionWarning()
        local segments = self:GetNumSegmentsUntilQuake(true)

        if segments == nil then
            return nil
        end

        return segments * TUNING.TOTAL_DAY_TIME / 16
    end
end)

AddSimPostInit(function()
    local treasurelootlist = _G.GetTreasureLootDefinitionTable()

    if treasurelootlist ~= nil then
        treasurelootlist["WagstaffRadio"] =
        {
            chest = "treasurechest",
            loot =
            {
                dubloon = 3,
                gears = 2,
                wagpunk_bits = 3,
                wagstaff_radio = 1,
            },

            random_loot =
            {
                tunacan = 1,
                blueprint = 1,
                purplegem = 1,
                redgem = 1,
                bluegem = 1,
                cookingrecipecard = 1,
                scrapbook_page = 1,
            },
        }
    end
end)

local function octopuskingshop_canbuild(recipe, builder, pt, rotation, station, skin)
    if station ~= nil then
        if station.AnimState:IsCurrentAnimation("grabchest") then
            return false, "BUSY_STATION"
        end

        station._last_recipe_skin = skin
    end

    return true
end

AddRecipe2("octopuskingshop_wagstaff_radio_blueprint",
    {
        _G.Ingredient("dubloon", 15),
        _G.Ingredient("swordfish_dead", 1),
    },

    _G.TECH.OCTOPUSKINGSHOP_TWO,

    {
        nounlock     = true,
        manufactured = true,
        nameoverride = "WAGSTAFF_RADIO",
        description  = "WAGSTAFF_RADIO",
        actionstr    = "WANDERINGTRADERSHOP",
        sg_state     = "give",
        product      = "wagstaff_radio_blueprint",
        canbuild     = octopuskingshop_canbuild,
        image        = "blueprint_rare.tex",
    }, { "CRAFTING_STATION" }
)

_G.OCTOPUSKING_LOOT = _G.OCTOPUSKING_LOOT or {}
_G.OCTOPUSKING_LOOT.chestloot["musselbouillabaise"] = "wagstaff_radio_blueprint"

TUNING.OE_WAGSTAFF_TRACKER = TUNING.OE_WAGSTAFF_TRACKER or {}

TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_bambotree"]      = { bambotree      = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_bush_vine"]      = { bush_vine      = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_coffeebush"]     = { coffeebush     = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_elephantcactus"] = { elephantcactus = true }

TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_nettle"]         = { nettle         = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["waterdrop"]          = { lifeplant      = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["boat_cork_item"]     = { boat_cork      = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["iron"]               =
{
    ancient_robot_ribs      = true,
    ancient_robot_claw      = true,
    ancient_robot_leg       = true,
    ancient_robot_head      = true,
    ancient_robots_assembly = true,
}

local BLEEDPROTECTION =
{
    "armor_metalplate",
    "armorlimestone",
    "armorobsidian",
}

local function BleedProtectionPostInit(inst)
    inst:AddTag("bleedprotection")
end

for _, prefab in ipairs(BLEEDPROTECTION) do
    AddPrefabPostInit(prefab, BleedProtectionPostInit)
end

TUNING.OE_DEBUFFS.BLEEDING = TUNING.OE_DEBUFFS.BLEEDING or {}

TUNING.OE_DEBUFFS.BLEEDING.MOBS["tigershark"]     = { states = { "attack" }, onland = true }

TUNING.OE_DEBUFFS.BLEEDING.WEAPONS["ia_trident"]  = {}
TUNING.OE_DEBUFFS.BLEEDING.WEAPONS["needlespear"] = {}