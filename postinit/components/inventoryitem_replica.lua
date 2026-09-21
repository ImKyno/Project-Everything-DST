-- Edited from Forge Items Pack: https://steamcommunity.com/sharedfiles/filedetails/?id=3721006565
local _G = GLOBAL

AddClassPostConstruct("components/inventoryitem_replica", function(self)
    self.can_ultattack_fn = function()
        return true
    end

    function self:SetIsUltAttacking(enabled)
        if self.classified ~= nil then
            self.classified.isultattacking:set(enabled == true)
        end
    end

    function self:SetUltAttackRange(range)
        if self.classified ~= nil then
            self.classified.ultattackrange:set(range ~= nil and range or self:AttackRange())
        end
    end

    function self:UltAttackRange()
        if self.inst.components.weapon ~= nil then
            return self.inst.components.weapon.ultattackrange
        elseif self.classified ~= nil then
            return math.max(0, self.classified.ultattackrange:value())
        else
            return self:AttackRange()
        end
    end

    function self:SetUltAttackCheck(fn)
        if fn ~= nil and type(fn) == "function" then
            self.can_ultattack_fn = fn
        end
    end

    self._last_ultattack_check = 0
    self._cached_can_ultattack = nil

    function self:CanUltAttack()
        local time = _G.GetTime()

        if time == self._last_ultattack_check then
            return self._cached_can_ultattack
        end

        self._last_ultattack_check = time

        if self.classified ~= nil and self.classified.isultattacking:value() then
            if self.inst.components.weapon ~= nil then
                self._cached_can_ultattack = self.inst.components.weapon:CanUltAttack()
            else
                self._cached_can_ultattack = self.can_ultattack_fn(self.inst)
            end
        else
            self._cached_can_ultattack = nil
        end

        return self._cached_can_ultattack
    end

    local _AttackRange = self.AttackRange

    function self:AttackRange(...)
        if self:CanUltAttack() then
            return self:UltAttackRange()
        end

        return _AttackRange(self, ...)
    end
end)