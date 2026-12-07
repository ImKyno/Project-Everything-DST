-- Edited from Forge Items Pack: https://steamcommunity.com/sharedfiles/filedetails/?id=3721006565
local _G            = GLOBAL
local require       = _G.require
local SpDamageUtil  = require("components/spdamageutil")
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local function PackTypeShii(...)
    return { n = _G.select("#", ...), ... }
end

local function ShouldIgnorePlanarDefense(attacker, weapon)
    local attackercombat = attacker ~= nil and attacker.components ~= nil and attacker.components.combat or nil
    local weaponcomponent = weapon ~= nil and weapon.components ~= nil and weapon.components.weapon or nil

    return (attackercombat ~= nil and attackercombat.ignoreplanardefense == true)
    or (weaponcomponent ~= nil and weaponcomponent.ignoreplanardefense == true)
    or (attacker ~= nil and attacker.ignoreplanardefense == true)
    or (weapon ~= nil and weapon.ignoreplanardefense == true)
end

AddComponentPostInit("combat", function(self)
    if self._ultattack_combat then
        return
    end

    self._ultattack_combat = true
    self.ignoreplanardefense = false

    function self:SetIgnorePlanarDefense(enabled)
        self.ignoreplanardefense = enabled == true
    end

    function self:ShouldIgnorePlanarDefense()
        return self.ignoreplanardefense
    end

    local _GetAttacked_Internal = self.GetAttacked_Internal

    function self:GetAttacked_Internal(attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
        if not ShouldIgnorePlanarDefense(attacker, weapon) then
            return _GetAttacked_Internal(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
        end

        local previous = self._ignore_planar_defense
        self._ignore_planar_defense = true

        local result = PackTypeShii(_G.pcall(_GetAttacked_Internal, self, attacker, damage, weapon, stimuli,
        spdamage, from_doattack, ...))

        self._ignore_planar_defense = previous

        if not result[1] then
            _G.error(result[2], 0)
        end

        return _G.unpack(result, 2, result.n)
    end

    local _GetAttackRange = self.GetAttackRange

    function self:GetAttackRange(...)
        if self.inst:HasTag("player") then
            local weapon = self:GetWeapon()

            if weapon ~= nil and weapon.components.weapon ~= nil
            and weapon.components.weapon.CanUltAttack ~= nil and weapon.components.weapon:CanUltAttack() then
                return weapon.components.weapon.ultattackrange
            end
        end

        return _GetAttackRange(self, ...)
    end

    local _GetHitRange = self.GetHitRange

    function self:GetHitRange(...)
        if self.inst:HasTag("player") then
            local weapon = self:GetWeapon()

            if weapon ~= nil and weapon.components.weapon ~= nil
            and weapon.components.weapon.CanUltAttack ~= nil and weapon.components.weapon:CanUltAttack() then
                return self.attackrange + weapon.components.weapon.ulthitrange
            end
        end

        return _GetHitRange(self, ...)
    end

    local _CalcDamage = self.CalcDamage

    function self:CalcDamage(target, weapon, multiplier, ...)
        if weapon ~= nil and weapon.components.weapon ~= nil then
            local weaponcomponent = weapon.components.weapon

            if weaponcomponent.HasUltAttack ~= nil and weaponcomponent:HasUltAttack() and weaponcomponent.isultattacking then
                local ammo_def = weaponcomponent._ult_ammo_def

                if ammo_def ~= nil then
                    local basedamage = ammo_def.damage or 0
                    local spdamage = nil

                    if ammo_def.spdamage ~= nil then
                        spdamage = {}

                        for sptype, value in pairs(ammo_def.spdamage) do
                            spdamage[sptype] = value
                        end
                    end

                    local basemultiplier = self.damagemultiplier or 1
                    local externaldamagemultipliers = self.externaldamagemultipliers
                    local damagetypemult = 1
                    local bonus = self.damagebonus or 0

                    local playermultiplier = _G.CanApplyPlayerDamageMod(target)
                    local pvpmultiplier = playermultiplier and self.inst.isplayer and self.pvp_damagemod or 1

                    if self.inst.components.damagetypebonus ~= nil then
                        damagetypemult = damagetypemult * self.inst.components.damagetypebonus:GetBonus(target)
                    end

                    if ammo_def.damagetypebonus ~= nil and target ~= nil then
                        for tag, value in pairs(ammo_def.damagetypebonus) do
                            if target:HasTag(tag) then
                                damagetypemult = damagetypemult * value
                            end
                        end
                    end

                    spdamage = SpDamageUtil.CollectSpDamage(self.inst, spdamage)

                    local attackmultiplier = multiplier or 1

                    local damage = (basedamage or 0) * (basemultiplier or 1)
                    * (externaldamagemultipliers ~= nil and externaldamagemultipliers:Get() or 1) * damagetypemult
                    * attackmultiplier * (playermultiplier or 1) * (pvpmultiplier or 1) * (self.customdamagemultfn ~= nil
                    and (self.customdamagemultfn(self.inst, target, weapon, multiplier, nil) or 1) or 1) + (bonus or 0)

                    if spdamage ~= nil then
                        local spmult = damagetypemult * (pvpmultiplier or 1)

                        if self.customspdamagemultfn ~= nil then
                            spmult = spmult * (self.customspdamagemultfn(self.inst, target, weapon, multiplier, nil) or 1)
                        end

                        if spmult ~= 1 then
                            spdamage = SpDamageUtil.ApplyMult(spdamage, spmult)
                        end
                    end

                    local ultmult = weaponcomponent.ultdamagemult or 1

                    if ultmult ~= 1 then
                        damage = damage * ultmult

                        if spdamage ~= nil then
                            spdamage = SpDamageUtil.ApplyMult(spdamage, ultmult)
                        end
                    end

                    return damage, spdamage
                end

                if weaponcomponent.ultdamage ~= nil then
                    local critmult = OEDebuffsDefs.CritDamage_ApplyUltDamageMult(self.inst, target,
                    weapon, multiplier, weaponcomponent.ultcritchance, weaponcomponent.ultcritdamage)

                    local damage = weaponcomponent.ultdamage * (multiplier or 1)
                    * (weaponcomponent.ultdamagemult or 1) * critmult

                    return damage, nil
                end
            end
        end

        return _CalcDamage(self, target, weapon, multiplier, ...)
    end
end)