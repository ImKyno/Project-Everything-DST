-- Edited from Forge Items Pack: https://steamcommunity.com/sharedfiles/filedetails/?id=3721006565
local _G = GLOBAL

AddComponentPostInit("weapon", function(self)
    if self._ultattack_hooked then
        return
    end

    self._ultattack_hooked = true

    self.hasultattack = false
    self.isultattacking = false

    self.ultattackrange = nil
    self.ulthitrange = nil

    self.ultdamage = nil
    self.ultdamagemult = 1
    self.ultdamagecalc = nil
    self.ultcondition = nil
    self.ultprojectile = nil
    self.ultcritchance = nil
    self.ultcritdamage = nil
    self.ignoreplanardefense = false

    self._projectile = nil

    local _SetProjectile = self.SetProjectile

    function self:SetProjectile(projectile, ...)
        self.projectile = projectile
        self._projectile = projectile

        if _SetProjectile ~= nil then
            _SetProjectile(self, projectile, ...)
        end
    end

    function self:SetUltAttack(damage, damagemult, range, projectile, damagecalc, condition, critchance, critdamage)
        self.hasultattack = true
        self.ultdamage = damage ~= nil and damage or self.damage
        self.ultdamagemult = damagemult ~= nil and damagemult or 1

        if range ~= nil then
            if type(range) == "table" then
                self.ultattackrange = range[1]
                self.ulthitrange = range[2] ~= nil and range[2] or self.ultattackrange
            else
                self.ultattackrange = range
                self.ulthitrange = range
            end
        else
            self.ultattackrange = self.attackrange ~= nil and self.attackrange or 20
            self.ulthitrange = self.ultattackrange
        end

        self.ultprojectile = projectile
        self.ultdamagecalc = damagecalc
        self.ultcondition = condition
        self.ultcritchance = critchance
        self.ultcritdamage = critdamage

        if self.ultdamagecalc ~= nil then
            local originalcalc = self.ultdamagecalc

            self.ultdamagecalc = function(weapon, attacker, target)
                local damage = originalcalc(weapon, attacker, target)

                return damage ~= nil and damage or self.ultdamage
            end
        end

        if self.inst.replica ~= nil and self.inst.replica.inventoryitem ~= nil then
            self.inst.replica.inventoryitem:SetUltAttackRange(self.ultattackrange)
        end
    end

    function self:SetIsUltAttacking(enabled)
        self.isultattacking = enabled == true

        if self.inst.replica ~= nil and self.inst.replica.inventoryitem ~= nil then
            self.inst.replica.inventoryitem:SetIsUltAttacking(self.isultattacking)
        end

        if self.isultattacking then
            self.projectile = self.ultprojectile
        else
            self.projectile = self._projectile
        end
    end

    function self:HasUltAttack()
        return self.hasultattack
    end

    function self:SetIgnorePlanarDefense(enabled)
        self.ignoreplanardefense = enabled == true
    end

    function self:ShouldIgnorePlanarDefense()
        return self.ignoreplanardefense
    end

    function self:CanUltAttack()
        if self:HasUltAttack() and self.isultattacking then
            if self.ultcondition ~= nil then
                return self.ultcondition(self.inst)
            end

            return true
        end

        return false
    end

    local _CanRangedAttack = self.CanRangedAttack

    function self:CanRangedAttack(...)
        if self:CanUltAttack() and self.ultprojectile ~= nil then
            return self.ultprojectile
        end

        if _CanRangedAttack ~= nil then
            return _CanRangedAttack(self, ...)
        end

        return false
    end

    function self:DoUltAttack(attacker, target, weapon_override, stimuli, bonus)
        if self.inst.components.finiteuses ~= nil and self.inst.components.finiteuses:GetPercent() <= 0 then
            self:SetIsUltAttacking(false)
            return
        end

        self:SetIsUltAttacking(true)

        if attacker ~= nil and attacker.components.combat ~= nil and self:HasUltAttack() and self.isultattacking then
            if target ~= nil and target.components.combat ~= nil and attacker.components.combat:IsValidTarget(target) then
                local ammo_def = self._ult_ammo_def

                if ammo_def == nil and self.ultdamage == nil then
                    self:SetIsUltAttacking(false)
                    return
                end

                attacker.components.combat:DoAttack(target, weapon_override ~= nil and weapon_override or self.inst, nil, stimuli, bonus)
            end
        end

        if attacker ~= nil then
            attacker:PushEvent("ultattackcomplete", { weapon = self.inst })
        end

        self:SetIsUltAttacking(false)
    end
end)