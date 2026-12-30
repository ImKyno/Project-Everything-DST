local _G      = GLOBAL
local require = _G.require
local Image   = require("widgets/image")

local BLEEDICON_SIZE      = 36
local HEMORRHAGEICON_SIZE = 42
local BLEEDICON_TIME      = 0.25

AddClassPostConstruct("widgets/healthbadge", function(self)
    self.bleedicon = self:AddChild(Image("images/hudimages/oe_bleedicon.xml", "oe_bleedicon.tex"))

    self.bleedicon:SetSize(BLEEDICON_SIZE, BLEEDICON_SIZE)
    self.bleedicon:SetPosition(-26, -24, 0)
    self.bleedicon:SetClickable(false)
    self.bleedicon:Hide()

    self.bleediconscale = 0
    self.bleediconhemorrhage = false

    function self:SetBleedIconHemorrhage(ishemorrhaging)
        if self.bleediconhemorrhage == ishemorrhaging then
            return
        end

        self.bleediconhemorrhage = ishemorrhaging

        local name = ishemorrhaging and "oe_hemorrhageicon" or "oe_bleedicon"
        local size = ishemorrhaging and HEMORRHAGEICON_SIZE or BLEEDICON_SIZE

        self.bleedicon:SetTexture("images/hudimages/"..name..".xml", name..".tex")
        self.bleedicon:SetSize(size, size)
    end

    function self:UpdateBleedIcon(dt, isbleeding, ishemorrhaging)
        if isbleeding then
            self:SetBleedIconHemorrhage(ishemorrhaging)
        end

        local scale = self.bleediconscale + (isbleeding and dt or -dt) / BLEEDICON_TIME

        self.bleediconscale = math.clamp(scale, 0, 1)

        if self.bleediconscale <= 0 then
            self.bleedicon:Hide()

            return
        end

        self.bleedicon:Show()
        self.bleedicon:SetScale(self.bleediconscale * (1 + 0.12 * math.sin(_G.GetTime() * 5)))
    end

    local _OnUpdate = self.OnUpdate

    function self:OnUpdate(dt, ...)
        local healthinvincible = self.owner ~= nil and self.owner.healthinvincible ~= nil
        and self.owner.healthinvincible:value()

        local hashealthdrain = self.owner ~= nil and self.owner.replica.inventory ~= nil
        and self.owner.replica.inventory:EquipHasTag("healthdrain")

        local isbleeding = self.owner ~= nil and self.owner.isbleeding ~= nil
        and self.owner.isbleeding:value()

        local ishemorrhaging = self.owner ~= nil and self.owner.ishemorrhaging ~= nil
        and self.owner.ishemorrhaging:value()

        self:UpdateBleedIcon(dt, isbleeding, ishemorrhaging)

        if (hashealthdrain or isbleeding) and not healthinvincible then
            local anim = isbleeding and "arrow_loop_decrease_most" or "arrow_loop_decrease"

            if self.arrowdir ~= anim then
                self.arrowdir = anim
                self.sanityarrow:GetAnimState():PlayAnimation(anim, true)
            end

            return
        end

        if _OnUpdate ~= nil then
            _OnUpdate(self, dt, ...)
        end
    end
end)