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
AddPrefabPostInit("wes",        WesPostInit)
AddPrefabPostInit("wathgrithr", WathgrithrPostInit)
AddPrefabPostInit("wanda",      WandaPostInit)