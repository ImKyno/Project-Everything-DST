local _G = GLOBAL

AddComponentPostInit("finiteuses", function(self)
    local _Use = self.Use

    function self:Use(num, ...)
        if self.inst._ricocheting then
            return
        end

        return _Use(self, num, ...)
    end
end)