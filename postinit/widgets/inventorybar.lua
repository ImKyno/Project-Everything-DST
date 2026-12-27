local _G              = GLOBAL
local require         = _G.require
local EQUIPSLOTS      = _G.EQUIPSLOTS
local CompassUtil     = require("prefabs/oe_compass_defs")
local InventoryBar    = require("widgets/inventorybar")
local BalatroDeckHand = require("widgets/balatrodeckhand")

AddClassPostConstruct("widgets/inventorybar", function(self, owner)
    self:AddEquipSlot(_G.EQUIPSLOTS.PLAYERACCESSORY, "images/hudimages/oe_hudimages.xml", "equipslot_playeraccessory.tex")

    CompassUtil.AddInventoryCompass(self, "hudcompass_klaus", CompassUtil.COMPASS_KLAUS_DEFS)

    self.balatrodeckhand = self.root:AddChild(BalatroDeckHand(owner))

    local _Rebuild = self.Rebuild

    function self:Rebuild(...)
        local ret = _Rebuild(self, ...)

        local bg_w, bg_h = self.bg:GetLooseScale()

        if bg_w and self.equipslotinfo then
            local scale = TUNING.OE_EQUIPSLOTS_RESCALE + (0.02 * (#self.equipslotinfo - 4))

            self.bg:SetScale(bg_w + scale, bg_h)
            self.bgcover:SetScale(bg_w + scale, bg_h)
        end

        if self.hudcompass then
            CompassUtil.UpdateInventoryCompassPosition(self, "hudcompass_klaus")
        end

        local hand_slot = self.equip[EQUIPSLOTS.HANDS]

        if hand_slot ~= nil and self.toprow ~= nil then
            local pos = hand_slot:GetPosition()
            local rowpos = self.toprow:GetPosition()

            self.balatrodeckhand:SetBasePosition(rowpos.x + pos.x, rowpos.y + pos.y + 60)
            self.balatrodeckhand:MoveToFront()
        end

        return ret
    end
end)