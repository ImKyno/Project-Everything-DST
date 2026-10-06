local _G = GLOBAL

AddClassPostConstruct("screens/playerhud", function(self)
    local _CloseSpellWheel = self.CloseSpellWheel

    self.CloseSpellWheel = function(self, is_execute, ...)
        if self._radio_preserve_spellwheel then

            local spellbook = nil

            if self.controls ~= nil and self.controls.spellwheel ~= nil then
                spellbook = self.controls.spellwheel.invobject
            end

            if spellbook ~= nil and spellbook:HasTag("wagstaff_radio") and spellbook:IsValid()
            and spellbook.components.spellbook ~= nil and spellbook.components.spellbook:CanBeUsedBy(self.owner) then
                return
            end
        end

        return _CloseSpellWheel(self, is_execute, ...)
    end

    local _OnUpdate = self.OnUpdate

    self.OnUpdate = function(self, dt, ...)
        local spellbook = nil

        if self.controls ~= nil and self.controls.spellwheel ~= nil then
            spellbook = self.controls.spellwheel.invobject
        end

        if spellbook ~= nil and spellbook:HasTag("wagstaff_radio") then
            self._radio_preserve_spellwheel = true

            local result = _OnUpdate(self, dt, ...)

            self._radio_preserve_spellwheel = nil

            return result
        end

        return _OnUpdate(self, dt, ...)
    end
end)