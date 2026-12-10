local _G = GLOBAL

AddComponentPostInit("slipperyfeet", function(self)
    local _DoDelta = self.DoDelta

    self.DoDelta = function(self, delta, ...)
        if delta > 0 and self.inst:HasTag("lunarbot") then
            return
        end

        return _DoDelta(self, delta, ...)
    end
end)