local _G = GLOBAL

AddComponentPostInit("freezable", function(self)
    local _AddColdness = self.AddColdness

    function self:AddColdness(coldness, freezetime, nofreeze, ...)
        if self.inst:HasAnyTag("freezeimmune", "lunarbot") then
            return
        end

        return _AddColdness(self, coldness, freezetime, nofreeze, ...)
    end
end)