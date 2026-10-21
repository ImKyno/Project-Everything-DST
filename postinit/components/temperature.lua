local _G = GLOBAL

AddComponentPostInit("temperature", function(self)
    local _OnUpdate = self.OnUpdate

    self.OnUpdate = function(self, dt, applyhealthdelta, ...)
        local should_apply_damage = applyhealthdelta ~= false and self.settemp == nil and not self.inst.is_teleporting
        and self.inst.components.health ~= nil and not self.inst.components.health:IsInvincible()

        if _OnUpdate ~= nil then
            _OnUpdate(self, dt, false, ...)
        end

        if not should_apply_damage then
            return
        end

        if self.current < 0 then
            local damage = self.hurtrate * dt

            damage = _G.OEAbsorbTemperatureDamage(self.inst, damage, 1, "absorbsfreezing")

            if damage > 0 then
                self.inst.components.health:DoDelta(-damage, true, "cold")
            end

            return
        end

        if self.current > self.overheattemp then
            local damage = (self.overheathurtrate or self.hurtrate) * dt

            damage = _G.OEAbsorbTemperatureDamage(self.inst, damage, 1, "absorbsoverheat")

            if damage > 0 then
                self.inst.components.health:DoDelta(-damage, true, "hot")
            end
        end
    end
end)