local _G            = GLOBAL
local require       = require
local OEDebuffsDefs = _G.require("prefabs/oe_debuffs_defs")

local function WolfgangPostInit(inst)
    local CRIT_CHANCE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WOLFGANG.CHANCE
    local CRIT_DAMAGE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WOLFGANG.MODIFIER

    local function OnGetMightyBonusChance(inst)
        return inst.components.mightiness ~= nil
        and inst.components.mightiness:GetState() == "mighty" and CRIT_CHANCE or 0
    end

    local function OnGetMightyBonusDamage(inst)
        return inst.components.mightiness ~= nil
        and inst.components.mightiness:GetState() == "mighty" and CRIT_DAMAGE or 0
    end

    if not _G.TheWorld.ismastersim then
        return inst
    end

    OEDebuffsDefs.CritDamage_AddBonus(inst, "character", OnGetMightyBonusChance, OnGetMightyBonusDamage)
end

local function WX78PostInit(inst)
    local function OnGetShadowBotDoubleClickActions(inst, pos, dir, target)
        if not _G.OEWX78CanShadowbotDash(inst) then
            return {}
        end

        local rider = inst.replica.rider
        local mount = rider ~= nil and rider:GetMount() or nil

        if mount ~= nil then
            return {}
        end

        local dashpos

        if dir ~= nil then
            dashpos = inst:GetPosition()
            dashpos.x = dashpos.x + dir.x * 10
            dashpos.y = 0
            dashpos.z = dashpos.z + dir.z * 10

        elseif target ~= nil then
            dashpos = target:GetPosition()
            dashpos.y = 0

        elseif pos ~= nil then
            dashpos = pos
            dashpos.y = 0
        end

        if dashpos ~= nil then
            return { _G.ACTIONS.SHADOWBOTDASH }, dashpos
        end

        return {}
    end

    local function OnSetOwner(inst)
        if inst.components.playeractionpicker ~= nil then
            inst.components.playeractionpicker.doubleclickactionsfn = OnGetShadowBotDoubleClickActions
        end
    end

    inst.shadowbot_dash = _G.net_bool(inst.GUID, "wx78.shadowbot_dash_cooldown", "shadowbot_dash_cooldowndirty")

    inst:ListenForEvent("setowner", OnSetOwner)

    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst.bleedimmune = true
end

local function WormwoodPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst.bleedimmune = true
end

local function WesPostInit(inst)
    local CRIT_CHANCE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WES.CHANCE
    local CRIT_DAMAGE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WES.MODIFIER

    if not _G.TheWorld.ismastersim then
        return inst
    end

    OEDebuffsDefs.CritDamage_AddBonus(inst, "character", CRIT_CHANCE, CRIT_DAMAGE)
end

local function WathgrithrPostInit(inst)
    local CRIT_CHANCE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WATHGRITHR.CHANCE
    local CRIT_DAMAGE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WATHGRITHR.MODIFIER

    if not _G.TheWorld.ismastersim then
        return inst
    end

    OEDebuffsDefs.CritDamage_AddBonus(inst, "character", CRIT_CHANCE, CRIT_DAMAGE)
end

local function WandaPostInit(inst)
    local CRIT_CHANCE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WANDA.CHANCE
    local CRIT_DAMAGE = TUNING.OE_DEBUFFS.CRITDAMAGE.CHARACTERS.WANDA.MODIFIER

    local function OnGetOldBonusChance(inst)
        return inst.age_state ~= nil
        and inst.age_state == "old" and CRIT_CHANCE or 0
    end

    local function OnGetOldBonusDamage(inst)
        return inst.age_state ~= nil
        and inst.age_state == "old" and CRIT_DAMAGE or 0
    end

    if not _G.TheWorld.ismastersim then
        return inst
    end

    OEDebuffsDefs.CritDamage_AddBonus(inst, "character", OnGetOldBonusChance, OnGetOldBonusDamage)
end

AddPrefabPostInit("wolfgang",   WolfgangPostInit)
AddPrefabPostInit("wx78",       WX78PostInit)
AddPrefabPostInit("wormwood",   WormwoodPostInit)
AddPrefabPostInit("wes",        WesPostInit)
AddPrefabPostInit("wathgrithr", WathgrithrPostInit)
AddPrefabPostInit("wanda",      WandaPostInit)