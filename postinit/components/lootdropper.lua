local _G = GLOBAL

AddComponentPostInit("lootdropper", function(self)
    if self._looting_hooked then
        return
    end

    self._looting_hooked = true

    local _GetChance = self.GetChance

    function self:GetChance(chance, ...)
        local result = _GetChance(self, chance, ...)

        local data = self.inst._looting_data
        local stacks = data ~= nil and #data.tasks or 0

        if stacks > 0 then
            local modifier = TUNING.OE_BOOKS.LOOTING.DEBUFF.MODIFIER

            return math.min(result * (modifier ^ stacks), 1)
        end

        return result
    end
end)