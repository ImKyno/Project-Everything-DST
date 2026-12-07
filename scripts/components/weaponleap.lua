-- aoeweapon_leap exists but lacks the stuff I want, so this one will do for now. :)
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local function IsUnderTarget(target, targetpos, radius)
    local x, y, z = target.Transform:GetWorldPosition()
    local dx = x - targetpos.x
    local dz = z - targetpos.z

    return dx * dx + dz * dz <= radius * radius
end

local function IsFriendlyUnit(target, attacker)
    if OEIsEntityAlly ~= nil then
        return OEIsEntityAlly(target, attacker)
    end

    return attacker.components.combat.IsAlly ~= nil and attacker.components.combat:IsAlly(target) or false
end

local function DoUltAttackTarget(self, weaponcomponent, attacker, target, targetpos, inner_targets)
    local inner_targets = IsUnderTarget(target, targetpos, self.critradius)

    if inner_targets then
        OEDebuffsDefs.CritDamage_AddBonus(attacker, self.crit_source, 1)
        weaponcomponent:DoUltAttack(attacker, target, nil, self.stimuli)
        OEDebuffsDefs.CritDamage_RemoveBonus(attacker, self.crit_source)
    else
        weaponcomponent:DoUltAttack(attacker, target, nil, self.stimuli)
    end

    if self.onleaphit ~= nil then
        self.onleaphit(attacker, target, inner_targets)
    end

    -- Ok, this is stupid, could have use the thing above, but just in case
    -- if someone else wants to mess with usage and not onhit effect.
    if self.onleapuse ~= nil then
        local uses = self.onleapuse(attacker, target)

        if uses ~= nil and uses > 0 and self.inst.components.finiteuses ~= nil then
            self.inst.components.finiteuses:Use(uses)
        end
    end
end

local function DoUltAttackTargets(self, weaponcomponent, attacker, targets, targetpos, damage, inner_targets)
    local original_damage = weaponcomponent.ultdamage

    if damage ~= nil then
        weaponcomponent.ultdamage = damage
    end

    for _, target in ipairs(targets) do
        DoUltAttackTarget(self, weaponcomponent, attacker, target, targetpos, inner_targets)
    end

    if damage ~= nil then
        weaponcomponent.ultdamage = original_damage
    end
end

local WeaponLeap = Class(function(self, inst)
    self.inst = inst

    self.radius = 4

    self.critradius = 1.5
    self.secondhit = nil
    self.stimuli = nil

    self.onleap = nil
    self.onleaphit = nil
    self.onleapuse = nil

    self.crit_source = {}
end)

function WeaponLeap:SetRadius(radius)
    self.radius = radius
end

function WeaponLeap:SetCritRadius(radius)
    self.critradius = radius
end

function WeaponLeap:SetSecondHit(damage, radius)
    self.secondhit =
    {
        damage = damage,
        radius = radius,
    }
end

function WeaponLeap:SetStimuli(stimuli)
    self.stimuli = stimuli
end

function WeaponLeap:SetOnLeapFn(fn)
    self.onleap = fn
end

function WeaponLeap:SetOnLeapHitFn(fn)
    self.onleaphit = fn
end

function WeaponLeap:SetOnLeapUseFn(fn)
    self.onleapuse = fn
end

function WeaponLeap:DoLeap(attacker, startingpos, targetpos)
    if attacker == nil or not attacker:IsValid() or attacker.components.combat == nil
    or startingpos == nil or targetpos == nil then
        return
    end

    local x, y, z = targetpos:Get()
    local targets = TheSim:FindEntities(x, y, z, self.radius, nil, { "player", "companion" })

    local inner_targets = {}
    local outer_targets = {}

    for _, target in ipairs(targets) do
        if target ~= attacker and target:IsValid() and not IsFriendlyUnit(target, attacker)
        and attacker.components.combat:IsValidTarget(target) and target.components.health ~= nil then
            if IsUnderTarget(target, targetpos, self.critradius) then
                table.insert(inner_targets, target)
            else
                table.insert(outer_targets, target)
            end
        end
    end

    local weaponcomponent = self.inst.components.weapon

    if weaponcomponent ~= nil and weaponcomponent:HasUltAttack() then
        DoUltAttackTargets(self, weaponcomponent, attacker, inner_targets, targetpos, nil, true)
        DoUltAttackTargets(self, weaponcomponent, attacker, outer_targets, targetpos, nil, false)

        if self.secondhit ~= nil then
            local secondhit_targets = TheSim:FindEntities(x, y, z, self.secondhit.radius, nil,
            { "player", "companion", "FX", "NOCLICK", "DECOR", "INLIMBO" })

            local second_inner_targets = {}
            local second_outer_targets = {}

            for _, target in ipairs(secondhit_targets) do
                if target ~= attacker and target:IsValid() and target.components.health ~= nil
                and not target.components.health:IsDead() and target.components.combat ~= nil
                and not IsFriendlyUnit(target, attacker) then
                    if IsUnderTarget(target, targetpos, self.critradius) then
                        table.insert(second_inner_targets, target)
                    else
                        table.insert(second_outer_targets, target)
                    end
                end
            end

            DoUltAttackTargets(self, weaponcomponent, attacker, second_inner_targets, targetpos, self.secondhit.damage, true)
            DoUltAttackTargets(self, weaponcomponent, attacker, second_outer_targets, targetpos, self.secondhit.damage, false)
        end

        if self.onleap ~= nil then
            self.onleap(self.inst, attacker, self.inst, targetpos)
        end
    elseif self.onleap ~= nil then
        self.onleap(self.inst, attacker, self.inst, targetpos)
    end
end

return WeaponLeap