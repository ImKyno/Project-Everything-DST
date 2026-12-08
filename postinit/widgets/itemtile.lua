local _G      = GLOBAL
local next    = _G.next
local require = _G.require

local inventory_fx =
{
    firestaff_upgraded =
    {
        tag   = "firestaff_upgraded",
        bank  = "inventory_fx_firestaff_upgraded",
        build = "inventory_fx_firestaff_upgraded",
    },

    icestaff_upgraded =
    {
        tag   = "icestaff_upgraded",
        bank  = "inventory_fx_icestaff_upgraded",
        build = "inventory_fx_icestaff_upgraded",
    },
}

AddClassPostConstruct("widgets/itemtile", function(self)
    local UIAnim = require("widgets/uianim")

    local function StartUpdating(self, id)
        if self.updatingflags == nil then
            self.updatingflags = {}
        end

        if next(self.updatingflags) == nil then
            self:StartUpdating()
        end

        self.updatingflags[id] = true
    end

    local function StopUpdating(self, id)
        if self.updatingflags == nil then
            return
        end

        self.updatingflags[id] = nil

        if next(self.updatingflags) == nil then
            self:StopUpdating()
        end
    end

    local function CheckFX(self, id, data)
        local fx = self.inventoryfx[id]

        if fx == nil then
            return
        end

        if self.item ~= nil and self.item:HasTag(data.tag) then
            fx:Show()
        else
            fx:Hide()
        end
    end

    local function ToggleFX(self, id, data)
        local should_exist = self["showequip"..id] or (self.item ~= nil and self.item:HasTag(data.tag))
        local fx = self.inventoryfx[id]

        if should_exist then
            if fx == nil then
                fx = self.image:AddChild(UIAnim())

                fx:GetAnimState():SetBank(data.bank)
                fx:GetAnimState():SetBuild(data.build)
                fx:GetAnimState():PlayAnimation("idle", true)
                fx:GetAnimState():SetTime(math.random() * fx:GetAnimState():GetCurrentAnimationTime())
                fx:GetAnimState():SetMultColour(0.6, 0.6, 0.6, 1)
                fx:GetAnimState():AnimateWhilePaused(false)

                fx:SetClickable(false)
                fx:SetScale(.25)

                self.inventoryfx[id] = fx
            end

            if self.item ~= nil and self.item:HasTag(data.tag) then
                CheckFX(self, id, data)
                StartUpdating(self, id)
            else
                StopUpdating(self, id)
            end
        elseif fx ~= nil then
            fx:Kill()
            self.inventoryfx[id] = nil

            StopUpdating(self, id)
        end
    end

    self.inventoryfx = {}
    self.updatingflags = {}

    local _OnUpdate = self.OnUpdate

    function self:OnUpdate(dt, ...)
        if _OnUpdate ~= nil then
            _OnUpdate(self, dt, ...)
        end

        if self.updatingflags == nil then
            return
        end

        for id in pairs(self.updatingflags) do
            local data = inventory_fx[id]

            if data ~= nil then
                self["update"..id.."delay"] = (self["update"..id.."delay"] or 0) + dt

                if self["update"..id.."delay"] > 0.2 then
                    self["update"..id.."delay"] = 0

                    CheckFX(self, id, data)
                end
            end
        end
    end

    local _SetIsEquip = self.SetIsEquip

    function self:SetIsEquip(isequip, ...)
        if self.item ~= nil then
            for id, data in pairs(inventory_fx) do
                local equipped = isequip and self.item:HasTag(data.tag)

                local field = "showequip"..id

                if self[field] ~= equipped and not self.showequipshadowfx then
                    self[field] = equipped or nil

                    ToggleFX(self, id, data)
                end
            end
        end

        return _SetIsEquip(self, isequip, ...)
    end

    for id, data in pairs(inventory_fx) do
        ToggleFX(self, id, data)
    end

    local _SetPercent = self.SetPercent

    function self:SetPercent(percent, ...)
        _SetPercent(self, percent, ...)

        if self.item ~= nil and self.item:HasTag("hide_percentage") then
            if self.percent ~= nil then
                self.percent:Hide()
            end
        elseif self.percent ~= nil then
            self.percent:Show()
        end
    end
end)