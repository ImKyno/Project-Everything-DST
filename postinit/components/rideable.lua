local _G = GLOBAL

AddComponentPostInit("rideable", function(self)
    local _Buck = self.Buck

    -- Walter's joker from the Killing Deck. Gentle is used when Woby shrinks.
    function self:Buck(gentle, ...)
        if not gentle and self.inst:HasTag("woby") and self.rider ~= nil and self.rider._balatro_deck_goodgirl ~= nil then
            return
        end

        return _Buck(self, gentle, ...)
    end
end)