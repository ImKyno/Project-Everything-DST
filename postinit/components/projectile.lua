local _G = GLOBAL

-- MONKEY PATCH UGA UGA
AddComponentPostInit("projectile", function(self)
    local _Hit = self.Hit

    function self:Hit(target, ...)
        local attacker = self.owner

        if target ~= nil and target:IsValid() and target == attacker and self.inst._returning and self.inst._auto_catch
        and attacker ~= nil and attacker.components.combat ~= nil and attacker.components.combat.DoAttack ~= nil then
            local _DoAttack = attacker.components.combat.DoAttack
            attacker.components.combat.DoAttack = function() end

            local ret = { _Hit(self, target, ...) }
            attacker.components.combat.DoAttack = _DoAttack

            return _G.unpack(ret, 1, table.maxn(ret))
        end

        return _Hit(self, target, ...)
    end
end)