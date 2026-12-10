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

    if self.inst ~= _G.ThePlayer then
        return
    end

    -- Remove the ugly lunacy filter! Ewww.
    local PostProcessor = _G.PostProcessor
    local PostProcessor_index = _G.getmetatable(PostProcessor).__index
    local _SetColourCubeLerp = PostProcessor_index.SetColourCubeLerp

    PostProcessor_index.SetColourCubeLerp = function(pp, channel, blend_amount, ...)
        local owner = _G.ThePlayer

        if channel == 2 then
            if owner ~= nil then
                local classified = owner.wx78_classified
                local charge = classified ~= nil and classified:GetEnergyLevel() or 0
                local chips = classified ~= nil and classified:GetModuleTypeCount("lunarbot") or 0

                local condition = owner:HasTag("lunarbot")
                and _G.OEIsSkillActivated(owner, "wx78_circuitry_betabuffs_2") and chips > 0 and charge > 0

                if condition then
                    blend_amount = 0
                end
            end
        end

        return _SetColourCubeLerp(pp, channel, blend_amount, ...)
    end
end)