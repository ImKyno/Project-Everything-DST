local _G = GLOBAL

local function IsBleeding(owner)
    return owner ~= nil and owner:IsValid() and owner.isbleeding ~= nil and owner.isbleeding:value()
    and not (owner.healthinvincible ~= nil and owner.healthinvincible:value())
end

AddClassPostConstruct("widgets/bloodover", function(self)
    local nextflash = nil

    self.inst:DoPeriodicTask(0.1, function()
        if not IsBleeding(self.owner) then
            nextflash = nil

            return
        end

        local time = _G.GetTime()

        if nextflash == nil then
            nextflash = time + TUNING.OE_DEBUFFS.BLEEDING.HUD_INTERVAL
        elseif time >= nextflash then
            nextflash = nextflash + TUNING.OE_DEBUFFS.BLEEDING.HUD_INTERVAL

            self:Flash()

            _G.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/health_down")
        end
    end)
end)