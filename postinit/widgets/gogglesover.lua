local _G = GLOBAL

AddClassPostConstruct("widgets/gogglesover", function(self)
    local _ToggleGoggles = self.ToggleGoggles

    self.ToggleGoggles = function(self, show, ...)
        local owner = self.owner

        if show and owner ~= nil and owner:HasTag("lunarbot")
        and _G.OEIsSkillActivated(owner, "wx78_circuitry_betabuffs_2") then
            show = false
        end

        return _ToggleGoggles(self, show, ...)
    end

    self:ToggleGoggles(self.shown)
end)