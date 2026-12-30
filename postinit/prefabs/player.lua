local _G            = GLOBAL
local require       = require
local OEDebuffsDefs = _G.require("prefabs/oe_debuffs_defs")

-- Critical Strike for players.
-- Everyone starts with 5% crit chance and 50% crit damage bonus.
-- This can be modified by effects, items, weapons etc.
local function AddCharacterCritDamageBonuses(inst)
    OEDebuffsDefs.CritDamage_Apply(inst, nil,
    {
        chance_min    = TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MIN,
        chance_max    = TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MAX,
        damage_mult   = TUNING.OE_DEBUFFS.CRITDAMAGE.MODIFIER,
        removeondeath = false,
    })
end

local function OnRespawned(inst)
    AddCharacterCritDamageBonuses(inst)
end

local function OnInvincibleToggle(inst, data)
    if data ~= nil and data.invincible ~= nil then
        inst.healthinvincible:set(data.invincible == true)
    end
end

local function PlayerPostInit(inst)
    inst.healthinvincible = _G.net_bool(inst.GUID, "healthinvincible")
    inst.healthinvincible:set(false)

    inst.isbleeding = _G.net_bool(inst.GUID, "isbleeding")
    inst.isbleeding:set(false)

    inst.ishemorrhaging = _G.net_bool(inst.GUID, "ishemorrhaging")
    inst.ishemorrhaging:set(false)

    inst.stormblindness = _G.net_bool(inst.GUID, "stormblindness", "stormblindnessdirty")

    if not _G.TheWorld.ismastersim then
        return inst
    end

    AddCharacterCritDamageBonuses(inst)

    inst:ListenForEvent("ms_respawnedfromghost", OnRespawned)
    inst:ListenForEvent("invincibletoggle", OnInvincibleToggle)
end

AddPlayerPostInit(PlayerPostInit)