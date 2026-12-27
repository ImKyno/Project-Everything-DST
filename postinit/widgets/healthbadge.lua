local _G = GLOBAL

AddClassPostConstruct("widgets/healthbadge", function(self)
    local _OnUpdate = self.OnUpdate

    function self:OnUpdate(dt, ...)
        local healthinvincible = self.owner ~= nil and self.owner.healthinvincible ~= nil
        and self.owner.healthinvincible:value()

        local hashealthdrain = self.owner ~= nil and self.owner.replica.inventory ~= nil
        and self.owner.replica.inventory:EquipHasTag("healthdrain")

        local isbleeding = self.owner ~= nil and self.owner.isbleeding ~= nil
        and self.owner.isbleeding:value()

        if (hashealthdrain or isbleeding) and not healthinvincible then
            local anim = isbleeding and "arrow_loop_decrease_most" or "arrow_loop_decrease"

            if self.arrowdir ~= anim then
                self.arrowdir = anim
                self.sanityarrow:GetAnimState():PlayAnimation(anim, true)
            end

            return
        end

        if _OnUpdate ~= nil then
            _OnUpdate(self, dt, ...)
        end
    end
end)