local _G = GLOBAL

AddComponentPostInit("planarentity", function(self)
    if self._ignoreplanardefense_hooked then
        return
    end

    self._ignoreplanardefense_hooked = true

    local _AbsorbDamage = self.AbsorbDamage

    function self:AbsorbDamage(damage, attacker, weapon, spdamage, ...)
        local combat = self.inst.components.combat

        if combat ~= nil and combat._ignore_planar_defense == true then
            return damage, spdamage
        end

        return _AbsorbDamage(self, damage, attacker, weapon, spdamage, ...)
    end
end)
