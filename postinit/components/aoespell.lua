local _G = GLOBAL

AddComponentPostInit("aoespell", function(self)
    self.cancastfn = nil

    function self:SetCanCastFn(fn)
        self.cancastfn = fn
    end

    local _CanCast = self.CanCast

    function self:CanCast(doer, pos)
        if self.cancastfn ~= nil then
            local cancast, reason = self.cancastfn(self.inst, doer, pos)

            if not cancast then
                return false, reason
            end
        end

        return _CanCast(self, doer, pos)
    end
end)