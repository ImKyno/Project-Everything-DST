local _G = GLOBAL

AddClassPostConstruct("widgets/healthbadge", function(self)
    local _OnUpdate = self.OnUpdate

    function self:OnUpdate(dt, ...)
        local healthinvincible = self.owner ~= nil and self.owner.healthinvincible ~= nil
        and self.owner.healthinvincible:value()

        local hashealthdrain = self.owner ~= nil and self.owner.replica.inventory ~= nil
        and self.owner.replica.inventory:EquipHasTag("healthdrain")

        if hashealthdrain and not healthinvincible then
            local anim = "arrow_loop_decrease"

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