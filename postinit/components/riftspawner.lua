local _G = GLOBAL

AddComponentPostInit("riftspawner", function(self)
    local _EnableLunarRifts = self.EnableLunarRifts

    function self:EnableLunarRifts(src, ...)
        _EnableLunarRifts(self, src, ...)

        self.inst:PushEvent("wagstaff_radio_rift_enabled", { rift = "lunar" })
    end

    local _EnableShadowRifts = self.EnableShadowRifts

    function self:EnableShadowRifts(src, ...)
        _EnableShadowRifts(self, src, ...)

        self.inst:PushEvent("wagstaff_radio_rift_enabled", { rift = "shadow" })
    end
end)