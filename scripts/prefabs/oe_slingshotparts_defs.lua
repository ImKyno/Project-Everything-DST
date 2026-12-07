local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local SLINGSHOTPARTS_DEFS = {}

-- Bands.
SLINGSHOTPARTS_DEFS["slingshot_band_bearger"] =
{
    slot                 = "band",

    bank                 = "slingshot_bands_upgraded",
    build                = "slingshot_bands_upgraded",
    swap_symbol          = { "swap_band_top_bearger", "swap_band_btm_bearger" },
    anim                 = "idle_bearger",

    skill                = "walter_slingshot_bands",
}

local BEARGER_RANGE_MULT  = TUNING.OE_SLINGSHOTPARTS.BANDS.BEARGER.RANGE_MULT
local BEARGER_SPEED_MULT  = TUNING.OE_SLINGSHOTPARTS.BANDS.BEARGER.SPEED_MULT
local BEARGER_CRIT_DAMAGE = TUNING.OE_SLINGSHOTPARTS.BANDS.BEARGER.CRITDAMAGE.MODIFIER

local function OnSetRange(slingshot, bonus)
    if slingshot.components.weapon ~= nil then
        slingshot.components.weapon:SetRange(TUNING.SLINGSHOT_DISTANCE + bonus, TUNING.SLINGSHOT_DISTANCE_MAX + bonus)
    end
end

local function OnSetProjectileSpeedMult(slingshot, mult)
    slingshot.projectilespeedmult = mult
end

local function Band_Bearger_OnEquipped(slingshot, data)
    local owner = data ~= nil and data.owner or slingshot.components.inventoryitem.owner

    if owner ~= nil then
        slingshot._beargerowner = owner
        OEDebuffsDefs.CritDamage_AddBonus(owner, slingshot, nil, BEARGER_CRIT_DAMAGE)
    end
end

local function Band_Bearger_OnUnequipped(slingshot, data)
    local owner = slingshot._beargerowner

    if owner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(owner, slingshot)
        slingshot._beargerowner = nil
    end
end

SLINGSHOTPARTS_DEFS.slingshot_band_bearger.oninstalledfn = function(inst, slingshot)
    if not slingshot._hasbeargerband then
        slingshot._hasbeargerband = true

        OnSetRange(slingshot, BEARGER_RANGE_MULT)
        OnSetProjectileSpeedMult(slingshot, BEARGER_SPEED_MULT)

        slingshot:ListenForEvent("equipped", Band_Bearger_OnEquipped)
        slingshot:ListenForEvent("unequipped", Band_Bearger_OnUnequipped)

        if slingshot.components.equippable ~= nil and slingshot.components.equippable:IsEquipped() then
            Band_Bearger_OnEquipped(slingshot, { owner = slingshot.components.inventoryitem.owner })
        end
    end
end

SLINGSHOTPARTS_DEFS.slingshot_band_bearger.onuninstalledfn = function(inst, slingshot)
    if slingshot._hasbeargerband and slingshot.components.slingshotmods ~= nil
    and not (slingshot.components.slingshotmods:HasPartName("slingshot_band_bearger")) then
        slingshot._hasbeargerband = nil

        OnSetRange(slingshot, 0)
        OnSetProjectileSpeedMult(slingshot, nil)

        slingshot:RemoveEventCallback("equipped", Band_Bearger_OnEquipped)
        slingshot:RemoveEventCallback("unequipped", Band_Bearger_OnUnequipped)

        if slingshot.components.equippable ~= nil and slingshot.components.equippable:IsEquipped() then
            Band_Bearger_OnUnequipped(slingshot)
        end
    end
end

-- Handles.
SLINGSHOTPARTS_DEFS["slingshot_handle_dragonfly"] =
{
    slot                 = "handle",

    bank                 = "slingshot_handles_upgraded",
    build                = "slingshot_handles_upgraded",
    swap_symbol          = "swap_handle_dragonfly",
    anim                 = "idle_dragonfly",

    skill                = "walter_slingshot_handles",
    usedeferreduninstall = true,
}

local DRAGONFLY_CRIT_CHANCE = TUNING.OE_SLINGSHOTPARTS.HANDLES.DRAGONFLY.CRITDAMAGE.CHANCE

local function Handle_Dragonfly_OnInstalled(slingshot)
    if slingshot.components.burnable then
        slingshot:RemoveComponent("burnable")
    end
end

local function Handle_Dragonfly_OnUninstalled(slingshot)
    if not slingshot.components.burnable then
        MakeSmallBurnable(slingshot, TUNING.SMALL_BURNTIME)
        MakeSmallPropagator(slingshot)
    end
end

local function Handle_Dragonfly_OnEquipped(slingshot, data)
    local owner = data ~= nil and data.owner or slingshot.components.inventoryitem.owner

    if owner ~= nil then
        slingshot._dragonflyowner = owner
        OEDebuffsDefs.CritDamage_AddBonus(owner, slingshot, DRAGONFLY_CRIT_CHANCE)
    end
end

local function Handle_Dragonfly_OnUnequipped(slingshot, data)
    local owner = slingshot._dragonflyowner

    if owner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(owner, slingshot)
        slingshot._dragonflyowner = nil
    end
end

SLINGSHOTPARTS_DEFS.slingshot_handle_dragonfly.oninstalledfn = function(inst, slingshot)
    if not slingshot._hasdragonflyhandle then
        slingshot._hasdragonflyhandle = true

        Handle_Dragonfly_OnInstalled(slingshot)

        slingshot:ListenForEvent("equipped", Handle_Dragonfly_OnEquipped)
        slingshot:ListenForEvent("unequipped", Handle_Dragonfly_OnUnequipped)

        if slingshot.components.equippable ~= nil and slingshot.components.equippable:IsEquipped() then
            Handle_Dragonfly_OnEquipped(slingshot, { owner = slingshot.components.inventoryitem.owner })
        end
    end
end

SLINGSHOTPARTS_DEFS.slingshot_handle_dragonfly.onuninstalledfn = function(inst, slingshot)
    if slingshot._hasdragonflyhandle and slingshot.components.slingshotmods ~= nil
    and not (slingshot.components.slingshotmods:HasPartName("slingshot_handle_dragonfly")) then
        slingshot._hasdragonflyhandle = nil

        Handle_Dragonfly_OnUninstalled(slingshot)

        slingshot:RemoveEventCallback("equipped", Handle_Dragonfly_OnEquipped)
        slingshot:RemoveEventCallback("unequipped", Handle_Dragonfly_OnUnequipped)

        if slingshot.components.equippable ~= nil and slingshot.components.equippable:IsEquipped() then
            Handle_Dragonfly_OnUnequipped(slingshot)
        end
    end
end

return SLINGSHOTPARTS_DEFS