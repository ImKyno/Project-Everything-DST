local _G = GLOBAL

AddComponentPostInit("planardefense", function(self)
    if self._ignoreplanardefense_hooked then
        return
    end

    self._ignoreplanardefense_hooked = true

    local _GetDefense = self.GetDefense

    function self:GetDefense(...)
        local combat = self.inst.components.combat

        if combat ~= nil and combat._ignore_planar_defense == true then
            return 0
        end

        return _GetDefense(self, ...)
    end
end)