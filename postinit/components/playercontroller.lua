local _G = GLOBAL

AddComponentPostInit("playercontroller", function(self)
    local _OnRightClick = self.OnRightClick

    self.OnRightClick = function(self, down)
        if not down or not self:UsingMouse() or self.inst.HUD == nil then
            return _OnRightClick(self, down)
        end

        local act = self:GetRightMouseAction()

        if act ~= nil and act.target ~= nil and act.target:HasTag("wagstaff_radio") then
            local act = self:GetRightMouseAction()

            if act ~= nil and act.action == _G.ACTIONS.CLOSESPELLBOOK then
                if self.inst.HUD ~= nil then
                    self.inst.HUD:CloseSpellWheel()
                end

                return
            end
        end

        return _OnRightClick(self, down)
    end
end)