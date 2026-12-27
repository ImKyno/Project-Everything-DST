if not TUNING.OE_IS_ABC_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Above the Clouds is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local BLEEDING = TUNING.OE_DEBUFFS.BLEEDING

AddComponentPostInit("plateauweather", function(self, inst)
    local OnUpdate = self.OnUpdate

    if OnUpdate == nil then
        return
    end

    local _preciptype   = UpvalueHacker.GetUpvalue(OnUpdate, "_preciptype")
    local _moisture     = UpvalueHacker.GetUpvalue(OnUpdate, "_moisture")
    local _moistureceil = UpvalueHacker.GetUpvalue(OnUpdate, "_moistureceil")
    local _moisturerate = UpvalueHacker.GetUpvalue(OnUpdate, "_moisturerate")
    local PRECIP_TYPES  = UpvalueHacker.GetUpvalue(OnUpdate, "PRECIP_TYPES")

    if _preciptype == nil or _moisture == nil or _moistureceil == nil or _moisturerate == nil or PRECIP_TYPES == nil then
        return
    end

    function self:IsRaining()
        return _preciptype:value() == PRECIP_TYPES.rain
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

AddComponentPostInit("batted", function(self)
    function self:GetTimeToAttack()
        return UpvalueHacker.GetUpvalue(self.LongUpdate, "_bat_attack_time")
    end
end)

AddComponentPostInit("aporkalypse", function(self)
    function self:GetTimeToAporkalypse()
        local timeuntilaporkalypse = UpvalueHacker.GetUpvalue(self.OnUpdate, "_timeuntilaporkalypse")

        return timeuntilaporkalypse ~= nil and timeuntilaporkalypse:value() or nil
    end

    function self:GetAporkalypseActive()
        local activeaporkalypse = UpvalueHacker.GetUpvalue(self.OnUpdate, "_activeaporkalypse")

        return activeaporkalypse == true
    end
end)

local PIG_SHOP_DEFS = require("prefabs/pig_shop_defs").SHOPTYPES

if PIG_SHOP_DEFS then
    table.insert(PIG_SHOP_DEFS.pig_shop_antiquities, { "trinket_6",                "oinc", 5  })
    table.insert(PIG_SHOP_DEFS.pig_shop_antiquities, { "wagpunk_bits",             "oinc", 10 })
    table.insert(PIG_SHOP_DEFS.pig_shop_tinker,      { "wagstaff_radio_blueprint", "oinc", 50 })
end

local BLEEDPROTECTION =
{
    "armor_metalplate",
}

local function BleedProtectionPostInit(inst)
    inst:AddTag("bleedprotection")
end

for _, prefab in ipairs(BLEEDPROTECTION) do
    AddPrefabPostInit(prefab, BleedProtectionPostInit)
end

BLEEDING.MOBS["pog"]              = { aporkalypse = true }
BLEEDING.MOBS["snake_amphibious"] = { states = { "attack" } }
BLEEDING.MOBS["vampirebat"]       = {}

BLEEDING.WEAPONS["halberd"]       = {}