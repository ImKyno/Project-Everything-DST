local Image           = require("widgets/image")
local Widget          = require("widgets/widget")
local BalatroDeckDefs = require("prefabs/oe_balatro_deck_defs")

local CARD_W, CARD_H  = 90, 118
local TIME            = 0.18

-- First one is the card about to be thrown, the others peek from behind.
local LAYOUT          =
{
    { x = 0,  y = 0,  scale = 1.00, rot = 0,  tint = 1.00 },
    { x = 60, y = 2,  scale = 0.86, rot = 6,  tint = 0.85 },
    { x = 108, y = 0, scale = 0.74, rot = 12, tint = 0.70 },
}

local BalatroDeckHand = Class(Widget, function(self, owner)
    Widget._ctor(self, "BalatroDeckHand")

    self.owner = owner

    self.deck = nil
    self.value = nil

    self.cards = {}

    self:Hide()
    self:StartUpdating()
end)

function BalatroDeckHand:SetBasePosition(x, y)
    self:SetPosition(x, y + CARD_H * 0.5, 0)
end

function BalatroDeckHand:MakeCard(id, slot)
    local atlas, tex = BalatroDeckDefs.GetCardImage(id, self.owner)
    local layout = LAYOUT[slot]

    local card = self:AddChild(Image(atlas, tex))

    card:SetSize(CARD_W, CARD_H)
    card:SetTooltip(BalatroDeckDefs.GetCardName(id, self.owner))
    card:SetPosition(layout.x, layout.y, 0)
    card:SetScale(layout.scale)
    card:SetRotation(layout.rot)
    card:SetTint(layout.tint, layout.tint, layout.tint, 1)

    card.cardid = id

    return card
end

function BalatroDeckHand:SortCards()
    for slot = #LAYOUT, 1, -1 do
        if self.cards[slot] ~= nil then
            self.cards[slot]:MoveToFront()
        end
    end
end

function BalatroDeckHand:Clear()
    self:KillAllChildren()

    self.cards = {}
end

function BalatroDeckHand:Deal(ids)
    self:Clear()

    for slot, id in ipairs(ids) do
        if id > 0 then
            self.cards[slot] = self:MakeCard(id, slot)
        end
    end

    self:SortCards()
end

-- Throws the first card away and moves the others forward.
function BalatroDeckHand:Advance(ids)
    local thrown = self.cards[1]

    if thrown ~= nil then
        local pos = thrown:GetPosition()

        thrown:SetClickable(false)
        thrown:SetTooltip(nil)
        thrown:MoveTo(pos, Vector3(pos.x - 30, pos.y + 110, 0), TIME, function() thrown:Kill() end)
        thrown:TintTo({ r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 }, TIME)
    end

    for slot = 1, #LAYOUT - 1 do
        local card = self.cards[slot + 1]
        local from, to = LAYOUT[slot + 1], LAYOUT[slot]

        self.cards[slot] = card

        if card ~= nil then
            card:MoveTo(card:GetPosition(), Vector3(to.x, to.y, 0), TIME)
            card:ScaleTo(from.scale, to.scale, TIME)
            card:SetRotation(to.rot)
            card:SetTint(to.tint, to.tint, to.tint, 1)
        end
    end

    local slot = #LAYOUT
    local card = self:MakeCard(ids[slot], slot)
    local to = LAYOUT[slot]

    card:MoveTo(Vector3(to.x + 24, to.y - 10, 0), Vector3(to.x, to.y, 0), TIME)

    self.cards[slot] = card

    self:SortCards()

    TheFocalPoint.SoundEmitter:PlaySound("balatro/balatro_cabinet/cards_deal_HUD")
end

function BalatroDeckHand:CanAdvance(ids, throws)
    return self.throws ~= nil and throws == (self.throws + 1) % 1024
    and self.cards[2] ~= nil and self.cards[2].cardid == ids[1]
    and self.cards[3] ~= nil and self.cards[3].cardid == ids[2]
end

function BalatroDeckHand:OnUpdate(dt)
    local inventory = self.owner ~= nil and self.owner:IsValid() and self.owner.replica.inventory or nil
    local deck = inventory ~= nil and inventory:GetEquippedItem(EQUIPSLOTS.HANDS) or nil

    if deck == nil or not deck:IsValid() or not deck:HasTag("balatro_deck") or deck.OnGetHand == nil then
        if self.deck ~= nil then
            self.deck = nil
            self.value = nil

            self:Clear()
            self:Hide()
        end

        return
    end

    local value = deck._hand:value()

    if deck == self.deck and value == self.value then
        return
    end

    local first, second, third, throws = deck:OnGetHand()
    local ids = { first, second, third }

    if deck == self.deck and self:CanAdvance(ids, throws) then
        self:Advance(ids)
    else
        self:Deal(ids)
        self:Show()
    end

    self.deck = deck
    self.value = value
    self.throws = throws
end

return BalatroDeckHand