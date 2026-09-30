local _G              = GLOBAL
local OVERHEAT_DAMAGE = TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.OVERHEAT_DAMAGE

AddComponentPostInit("temperature", function(self)
    local _OnUpdate = self.OnUpdate

    self.OnUpdate = function(self, dt, applyhealthdelta, ...)
        local should_apply_damage = applyhealthdelta ~= false and self.settemp == nil
        and not self.inst.is_teleporting and self.inst.components.health ~= nil and not self.inst.components.health:IsInvincible()

        if _OnUpdate ~= nil then
            _OnUpdate(self, dt, false, ...)
        end

        if not should_apply_damage then
            return
        end

        if self.current < 0 then
            self.inst.components.health:DoDelta(-self.hurtrate * dt, true, "cold")
            return
        end

        if self.current > self.overheattemp then
            local damage = (self.overheathurtrate or self.hurtrate) * dt
            local accessory = nil

            if self.inst.components.inventory ~= nil then
                accessory = self.inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.PLAYERACCESSORY)
            end

            if accessory ~= nil and accessory:HasTag("temperatureholder") and accessory.components.finiteuses ~= nil then
                local finiteuses = accessory.components.finiteuses

                local uses_needed = damage / OVERHEAT_DAMAGE
                local uses_available = finiteuses.current

                if uses_available > 0 then
                    local uses = math.min(uses_needed, uses_available)
                    local absorbed_damage = uses * OVERHEAT_DAMAGE

                    finiteuses:Use(uses)

                    damage = damage - absorbed_damage
                end
            end

            if damage > 0 then
                self.inst.components.health:DoDelta(-damage, true, "hot")
            end
        end
    end
end)