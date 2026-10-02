local Widget = require("widgets/widget")
local UIAnim = require("widgets/uianim")

local HudCompass_EntityTracker = Class(Widget, function(self, owner, isattached, config)
    Widget._ctor(self, "HudCompass_EntityTracker")

    self.owner = owner
    self.isattached = isattached or false
    self.config = config or {}

    self.tag = self.config.tag or "compass"
    self.masterid = self.config.masterid or self.tag

    self.needle_bank = self.config.needle_bank or "compass_needle"
    self.needle_build = self.config.needle_build or "compass_needle"
    self.needle_idle = self.config.needle_idle or "idle"

    self.bg_bank = self.config.bg_bank or "compass_bg"
    self.bg_build = self.config.bg_build or "compass_bg"

    self.hud_bank = self.config.hud_bank or "compass_hud"
    self.hud_build = self.config.hud_build or "compass_hud"

    self.idle = self.config.idle or "idle"
    self.trans_out = self.config.trans_out or "trans_out"
    self.trans_in = self.config.trans_in or "trans_in"
    self.hidden = self.config.hidden or "hidden"

    self.needle_offset = self.config.needle_offset or { 0, 70, 0 }
    self.container_offset = self.config.container_offset or 120

    self.forceperdegree = self.config.forceperdegree or 0.08
    self.damping = self.config.damping or 0.92

    self.sanity_wobble = self.config.sanity_wobble

    if self.sanity_wobble == nil then
        self.sanity_wobble = true
    end

    self.fullmoon_wobble = self.config.fullmoon_wobble

    if self.fullmoon_wobble == nil then
        self.fullmoon_wobble = true
    end

    self.displayheading = 0
    self.currentheading = 0
    self.offsetheading = 0

    self.headingvel = 0
    self.easein = 0

    self.compass_item = nil
    self.basepos = Vector3(0, 0, 0)

    self.isopen = false
    self.istransitioning = false
    self.wantstoclose = false
    self.needle_update = false

    self.bg = self:AddChild(UIAnim())
    self.needle = self:AddChild(UIAnim())

    self.needle:GetAnimState():SetBank(self.needle_bank)
    self.needle:GetAnimState():SetBuild(self.needle_build)
    self.needle:GetAnimState():PlayAnimation(self.needle_idle, true)

    if self.isattached then
        self.bg:GetAnimState():SetBank(self.hud_bank)
        self.bg:GetAnimState():SetBuild(self.hud_build)
        self.bg:GetAnimState():PlayAnimation(self.hidden)

        self.needle:SetPosition(self.needle_offset[1], self.needle_offset[2], self.needle_offset[3])

        self.needle:Hide()
    else
        self.bg:GetAnimState():SetBank(self.bg_bank)
        self.bg:GetAnimState():SetBuild(self.bg_build)
        self.bg:GetAnimState():PlayAnimation(self.idle)

        self:StartUpdateNeedle()
    end

    self:SetClickable(false)
    self:Hide()

    self.inst:ListenForEvent("refreshinventory", function()
        self:TryCompass()
    end, owner)

    self.inst:ListenForEvent("equip", function(_, data)
        if data ~= nil and data.item ~= nil and data.item:HasTag(self.tag) then
            self.compass_item = data.item
            self:OpenCompass(data.item)
        end
    end, owner)

    self.inst:ListenForEvent("unequip", function(_, data)
        if data ~= nil and data.eslot == EQUIPSLOTS.HANDS then
            if data.item == self.compass_item then
                self.compass_item = nil
                self:CloseCompass()
            end
        end
    end, owner)

    self.inst:ListenForEvent("inventoryclosed", function()
        self:CloseCompass()
    end, owner)

    self.inst:ListenForEvent("onremove", function()
        self:OnRemove()
    end)

    self.ontransout = function(bginst)
        self.inst:RemoveEventCallback("animover", self.ontransout, bginst)

        self.istransitioning = false

        self.bg:GetAnimState():PlayAnimation(self.idle)
        self.needle:Show()

        self:StartUpdateNeedle()
    end

    self.ontransin = function(bginst)
        self.inst:RemoveEventCallback("animover", self.ontransin, bginst)

        self.istransitioning = false

        self.bg:GetAnimState():PlayAnimation(self.hidden)

        self:Hide()
        self:StopUpdating()
    end

    self:TryCompass()
end)

local mastercompasses = {}

function HudCompass_EntityTracker:SetMaster()
    if mastercompasses[self.masterid] ~= nil and mastercompasses[self.masterid] ~= self then
        mastercompasses[self.masterid].inst:RemoveEventCallback("onremove", mastercompasses[self.masterid]._onremovemaster)
    end

    mastercompasses[self.masterid] = self

    self._onremovemaster = function()
        if mastercompasses[self.masterid] == self then
            mastercompasses[self.masterid] = nil
        end
    end

    self.inst:ListenForEvent("onremove", self._onremovemaster)
end

function HudCompass_EntityTracker:ClearMaster()
    if mastercompasses[self.masterid] == self then
        mastercompasses[self.masterid] = nil
    end
end

function HudCompass_EntityTracker:GetMaster()
    return mastercompasses[self.masterid]
end

function HudCompass_EntityTracker:CopyMasterNeedle()
    local master = self:GetMaster()

    if master ~= nil and master ~= self then
        self.displayheading = master.displayheading
        self.currentheading = master.currentheading
        self.offsetheading = master.offsetheading
        self.headingvel = master.headingvel
        self.easein = master.easein

        self.needle:SetRotation(self.displayheading)
    end
end

function HudCompass_EntityTracker:TryCompass()
    if self.owner == nil or self.owner.replica == nil or self.owner.replica.inventory == nil then
        return false
    end

    local equipment = self.owner.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)

    if equipment ~= nil and equipment:HasTag(self.tag) then
        self.compass_item = equipment
        self:OpenCompass(equipment)

        return true
    end

    self.compass_item = nil
    self:CloseCompass()

    return false
end

function HudCompass_EntityTracker:OpenCompass(item)
    if item ~= nil then
        self.compass_item = item
    end

    if not self.isattached then
        if not self.isopen then
            self.isopen = true

            local master = self:GetMaster()

            if master ~= nil and master ~= self then
                self:CopyMasterNeedle()
            else
                self.displayheading = self:GetCompassHeading()
                self.currentheading = self.displayheading
                self.offsetheading = 0
                self.headingvel = 0
                self.easein = 1
            end

            self.needle:SetRotation(self.displayheading)

            self:StartUpdating()
            self:Show()
        end

        return
    elseif self.wantstoclose then
        self.wantstoclose = false
        self.easein = 0

        return
    elseif self.isopen then
        return
    end

    self.isopen = true

    self.displayheading = 0
    self.currentheading = 0
    self.offsetheading = 0
    self.headingvel = 0
    self.easein = 0

    self.needle:SetRotation(0)

    if self.istransitioning then
        self.inst:RemoveEventCallback("animover", self.ontransin, self.bg.inst)
    else
        self.istransitioning = true
    end

    self.bg:GetAnimState():PlayAnimation(self.trans_out)

    self.inst:ListenForEvent("animover", self.ontransout, self.bg.inst)

    self:Show()
    self:StartUpdating()
end

function HudCompass_EntityTracker:CloseCompass()
    if not self.isattached then
        if self.isopen then
            self.isopen = false

            self:StopUpdating()
            self:Hide()
        end

        return
    elseif not self.isopen then
        return
    elseif math.abs(self.displayheading) > 1 then
        self.wantstoclose = true

        return
    end

    self.isopen = false
    self.wantstoclose = false

    if self.istransitioning then
        self.inst:RemoveEventCallback("animover", self.ontransout, self.bg.inst)
    else
        self.istransitioning = true
    end

    self:StopUpdateNeedle()
    self.needle:Hide()

    self.bg:GetAnimState():PlayAnimation(self.trans_in)

    self.inst:ListenForEvent("animover", self.ontransin, self.bg.inst)
end

local function NormalizeHeading(heading)
    while heading < -180 do
        heading = heading + 360
    end

    while heading > 180 do
        heading = heading - 360
    end

    return heading
end

local function EaseHeading(heading0, heading1, k)
    local delta = NormalizeHeading(heading1 - heading0)
    return NormalizeHeading(heading0 + math.clamp(delta * k, -20, 20))
end

function HudCompass_EntityTracker:GetCompassHeading()
    local compass = self.compass_item

    if compass ~= nil and compass:IsValid() then
        if compass._hastarget:value() then
            local tx = compass._targetpos.x:value()
            local tz = compass._targetpos.z:value()

            local x, _, z = self.owner.Transform:GetWorldPosition()

            if x == tx and z == tz then
                return 0
            end

            return math.atan2(z - tz, tx - x) * RADIANS + TheCamera:GetHeading() + 180
        end

        return GetTime() * 360
    end

    return TheCamera ~= nil and (TheCamera:GetHeading() - 45) or 0
end

function HudCompass_EntityTracker:UpdatePosition(dt)
    if self.basepos == nil then
        return
    end

    if not self.isattached then
        self:SetPosition(self.basepos.x, self.basepos.y, self.basepos.z)

        return
    end

    local target_y = self.basepos.y

    if self.compass_item ~= nil and self.compass_item.replica ~= nil
    and self.compass_item.replica.container ~= nil and self.compass_item.replica.container:IsOpenedBy(self.owner) then
        target_y = target_y + self.container_offset
    end

    local current_y = self:GetPosition().y

    if target_y > current_y then
        current_y = math.min(current_y + 600 * dt, target_y)
    elseif target_y < current_y then
        current_y = math.max(current_y - 600 * dt, target_y)
    end

    self:SetPosition(self.basepos.x, current_y, self.basepos.z)
end

function HudCompass_EntityTracker:SetBasePosition(x, y, z)
    self.basepos = Vector3(x or 0, y or 0, z or 0)
    self:UpdatePosition(10000)
end

function HudCompass_EntityTracker:StartUpdateNeedle()
    self.needle_update = true
end

function HudCompass_EntityTracker:StopUpdateNeedle()
    self.needle_update = false
end

function HudCompass_EntityTracker:OnUpdate(dt)
    self:UpdatePosition(dt)

    if self.needle_update ~= true then
        return
    end

    local master = self:GetMaster()

    if master ~= nil and master ~= self then
        self:CopyMasterNeedle()

        return
    end

    if self.wantstoclose then
        self.displayheading = EaseHeading(self.displayheading, 0, 0.5)

        self.needle:SetRotation(self.displayheading)

        self:CloseCompass()

        return
    end

    local delta = NormalizeHeading(self:GetCompassHeading() - self.currentheading)

    self.headingvel = self.headingvel + delta * self.forceperdegree
    self.headingvel = self.headingvel * self.damping
    self.currentheading = NormalizeHeading(self.currentheading + self.headingvel)

    local t = GetTime()

    local sanity_offset = 0

    if self.sanity_wobble and self.owner ~= nil and self.owner.replica ~= nil and self.owner.replica.sanity ~= nil then
        local sanity = self.owner.replica.sanity
        local sanity_t = math.clamp((sanity:IsInsanityMode() and sanity:GetPercent() or (1.0 - sanity:GetPercent())) * 3, 0, 1)
        sanity_offset = math.sin(t * 0.2) * Lerp(720, 0, sanity_t)
    end

    local fullmoon_offset = 0

    if self.fullmoon_wobble and TheWorld ~= nil and TheWorld.state ~= nil and TheWorld.state.isfullmoon then
        local fullmoon_t = math.sin(TheWorld.state.timeinphase * math.pi)
        fullmoon_offset = math.sin(t * 0.8) * Lerp(0, 720, fullmoon_t)
    end

    local wobble_offset = math.sin(t * 2) * 5

    self.offsetheading = EaseHeading(self.offsetheading, wobble_offset + fullmoon_offset + sanity_offset, 0.5)
    self.easein = math.min(1, self.easein + dt)
    self.displayheading = EaseHeading(self.displayheading, self.currentheading + self.offsetheading, self.easein)

    self.needle:SetRotation(self.displayheading)
end

function HudCompass_EntityTracker:OnRemove()
    self:ClearMaster()
    self:StopUpdateNeedle()
end

return HudCompass_EntityTracker