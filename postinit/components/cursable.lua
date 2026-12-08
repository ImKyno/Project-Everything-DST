local _G = GLOBAL

AddComponentPostInit("cursable", function(self)
    local _IsCursable = self.IsCursable

    function self:IsCursable(item, ...)
        if _G.OEIsMonkeyRoyalty(self.inst) then
            return false
        end

        return _IsCursable(self, item, ...)
    end
end)