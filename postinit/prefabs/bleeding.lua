local _G            = GLOBAL
local require       = _G.require
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local BLEEDING      = TUNING.OE_DEBUFFS.BLEEDING
local HEMORRHAGE    = TUNING.OE_DEBUFFS.HEMORRHAGE

-- Armors that prevent Bleeding and Hemorrhage.
local BLEEDPROTECTION =
{
    "armor_lunarplant",
    "armor_lunarplant_husk",
    "armor_rocky",
    "armor_voidcloth",
    "armordragonfly",
    "armordreadstone",
    "armormarble",
    "armorruins",
    "armorwagpunk",
}

local function IsRangedAttack(weapon)
    return weapon ~= nil and (weapon.components.projectile ~= nil
    or (weapon.components.weapon ~= nil and weapon.components.weapon.projectile ~= nil))
end

local function IsBleedingAttack(inst, data, def)
    if def.devoured then
        return data.target.sg ~= nil and data.target.sg:HasStateTag("devoured")
    end

    if def.onland and inst:HasTag("swimming") then
        return false
    end

    if def.aporkalypse and not _G.TheWorld.state.isaporkalypse then
        return false
    end

    -- Ignores damage that isn't from their attacks, like the Possessed Varg's flames.
    if not data.from_doattack or IsRangedAttack(data.weapon) ~= (def.ranged == true) then
        return false
    end

    return def.states == nil or (inst.sg ~= nil and table.contains(def.states, inst.sg.currentstate.name))
end

local function IsHemorrhageAttack(def, weapon)
    return def.hemorrhage or (def.hemorrhagelevel ~= nil and weapon ~= nil and (weapon.level or 1) >= def.hemorrhagelevel)
end

local function OnApplyBleeding(target, attacker, chance, def, weapon)
    if target ~= nil and target:IsValid() and math.random() < chance then
        if IsHemorrhageAttack(def, weapon) then
            if OEDebuffsDefs.Hemorrhage_CanHemorrhage(target) then
                OEDebuffsDefs.Hemorrhage_Apply(target, attacker, nil, nil, def.data)
            else
                -- Whoever is immune only to Hemorrhage has the default Bleeding instead.
                OEDebuffsDefs.Bleeding_Apply(target, attacker)
            end
        else
            OEDebuffsDefs.Bleeding_Apply(target, attacker, nil, nil, nil, def.data)
        end
    end
end

local function MobPostInit(inst, def)
    inst:ListenForEvent("onhitother", function(inst, data)
        if data ~= nil and data.target ~= nil and (data.damageresolved or 0) > 0 and IsBleedingAttack(inst, data, def) then
            OnApplyBleeding(data.target, inst, BLEEDING.CHANCE.MOBS, def)
        end
    end)
end

local function ProjectilePostInit(inst, def)
    if inst.components.complexprojectile == nil then
        return
    end

    local _onlaunchfn = inst.components.complexprojectile.onlaunchfn

    inst.components.complexprojectile.onlaunchfn = function(inst, attacker, ...)
        if attacker ~= nil then
            inst:ListenForEvent("onhitother", function(attacker, data)
                if data ~= nil and data.weapon == inst then
                    OnApplyBleeding(data.target, attacker, BLEEDING.CHANCE.WEAPONS, def)
                end
            end, attacker)
        end

        if _onlaunchfn ~= nil then
            _onlaunchfn(inst, attacker, ...)
        end
    end
end

local function WeaponPostInit(inst, def)
    if def.projectile then
        ProjectilePostInit(inst, def)

        return
    end

    inst:ListenForEvent("weapononattack", function(inst, data)
        if data ~= nil then
            OnApplyBleeding(data.target, data.attacker, BLEEDING.CHANCE.WEAPONS, def, inst)
        end
    end)
end

local function MinePostInit(inst, def)
    if inst.components.mine == nil then
        return
    end

    local _onexplode = inst.components.mine.onexplode

    inst.components.mine.onexplode = function(inst, target, ...)
        if _onexplode ~= nil then
            _onexplode(inst, target, ...)
        end

        OnApplyBleeding(target, inst, BLEEDING.CHANCE.TRAPS, def)
    end
end

local function TrapPostInit(inst, def)
    if def.mine then
        MinePostInit(inst, def)

        return
    end

    inst:ListenForEvent("onhitother", function(inst, data)
        if data ~= nil then
            OnApplyBleeding(data.target, inst, BLEEDING.CHANCE.TRAPS, def)
        end
    end)
end

local function CurePostInit(inst, skill)
    if inst.components.healer ~= nil then
        local _Heal = inst.components.healer.Heal

        inst.components.healer.Heal = function(self, target, doer, ...)
            local success, reason = _Heal(self, target, doer, ...)

            -- Skill is optional, without it the item only stops Bleeding.
            if success then
                if skill == nil or (doer ~= nil and _G.OEIsSkillActivated(doer, skill)) then
                    OEDebuffsDefs.Bleeding_Cure(target)
                else
                    OEDebuffsDefs.Bleeding_Remove(target)
                end
            end

            return success, reason
        end
    end

    if inst.components.ghostlyelixir ~= nil then
        local _doapplyelixerfn = inst.components.ghostlyelixir.doapplyelixerfn

        inst.components.ghostlyelixir.doapplyelixerfn = function(inst, doer, target, ...)
            local success, reason = _doapplyelixerfn(inst, doer, target, ...)

            if success then
                OEDebuffsDefs.Bleeding_Cure(target)
            end

            return success, reason
        end
    end

    -- Wanda can't use healing items, so she uses her watch instead.
    if inst.components.pocketwatch ~= nil then
        local _DoCastSpell = inst.components.pocketwatch.DoCastSpell

        inst.components.pocketwatch.DoCastSpell = function(inst, doer, ...)
            local success, reason = _DoCastSpell(inst, doer, ...)

            if success then
                OEDebuffsDefs.Bleeding_Cure(doer)
            end

            return success, reason
        end
    end
end

local function BleedingPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    local prefab = inst.prefab

    if BLEEDING.MOBS[prefab] ~= nil then
        MobPostInit(inst, BLEEDING.MOBS[prefab])
    end

    if BLEEDING.WEAPONS[prefab] ~= nil then
        WeaponPostInit(inst, BLEEDING.WEAPONS[prefab])
    end

    if BLEEDING.TRAPS[prefab] ~= nil then
        TrapPostInit(inst, BLEEDING.TRAPS[prefab])
    end

    if table.contains(HEMORRHAGE.CURES, prefab) then
        CurePostInit(inst)
    elseif HEMORRHAGE.SKILL_CURES[prefab] ~= nil then
        CurePostInit(inst, HEMORRHAGE.SKILL_CURES[prefab])
    end
end

local function BleedProtectionPostInit(inst)
    inst:AddTag("bleedprotection")
end

AddPrefabPostInitAny(BleedingPostInit)

for _, prefab in ipairs(BLEEDPROTECTION) do
    AddPrefabPostInit(prefab, BleedProtectionPostInit)
end