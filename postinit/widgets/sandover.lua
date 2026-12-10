local _G       = GLOBAL
local require  = _G.require
local SandOver = require("widgets/sandover")

local function OnShouldReduceBlindness(owner)
    if owner ~= nil then
        local vision = owner.components.playervision

        if vision ~= nil and vision.gogglevision then
            return true
        end

        return owner.stormblindness ~= nil and owner.stormblindness:value()
    end
end

local _BlindTo = SandOver.BlindTo
local function BlindTo(self, blindto, instant, ...)
    blindto = OnShouldReduceBlindness(self.owner) and 0 or 1

    return _BlindTo(self, blindto, instant, ...)
end

AddClassPostConstruct("widgets/sandover", function(self)
    self.BlindTo = BlindTo

    local owner = self.owner

    if owner ~= nil then
        self.inst:ListenForEvent("stormblindnessdirty", function()
            self:BlindTo(1, false)
        end, owner)

        self:BlindTo(1, true)
    end
end)