local SentientDagger = Class(function(self, inst)
    self.inst = inst

    self.owner = nil
    self.unequip_task = nil
    self.ground_talk_task = nil

    self.chance = TUNING.OE_VAULT_DAGGER.TALK_CHANCE
end)

function SentientDagger:CancelGroundTalkTask()
    if self.ground_talk_task ~= nil then
        self.ground_talk_task:Cancel()
        self.ground_talk_task = nil
    end
end

function SentientDagger:ScheduleGroundTalk()
    if self.ground_talk_task ~= nil then
        return
    end

    self.ground_talk_task = self.inst:DoTaskInTime(20 + math.random() * 20, function(inst)
        self.ground_talk_task = nil

        if inst:IsValid() and not inst:IsInLimbo()
        and inst.components.inventoryitem.owner == nil
        and not inst.components.equippable:IsEquipped() and not inst._ult_thrown then
            self:Say("GROUND")
            self:ScheduleGroundTalk()
        end
    end)
end

function SentientDagger:OnGrounded()
    self:ScheduleGroundTalk()
end

function SentientDagger:OnStoredInContainer()
    self:CancelGroundTalkTask()
    self:Say("IN_CONTAINER", nil, 1)
end

function SentientDagger:CancelUnequipTask()
    if self.unequip_task ~= nil then
        self.unequip_task:Cancel()
        self.unequip_task = nil
    end
end

function SentientDagger:SetOwner(owner)
    self.owner = owner

    if self.inst.vault_dagger_classified ~= nil then
        self.inst.vault_dagger_classified:OnSetTarget(owner)
    end
end

function SentientDagger:Say(line, sound_override, chance)
    local strings = STRINGS.VAULT_DAGGER[line]

    if strings ~= nil and self.inst.vault_dagger_classified ~= nil then
        if math.random() < (chance or self.chance) then
            self.inst.vault_dagger_classified:OnSay(strings, math.random(#strings), sound_override)
        end
    end
end

function SentientDagger:OnEquipped(owner)
    self:CancelUnequipTask()
    self:CancelGroundTalkTask()

    self:SetOwner(owner)

    local inventory = owner ~= nil and owner.components.inventory or nil
    local daggers = inventory ~= nil and inventory:FindItems(function(item)
        return item ~= self.inst and item.prefab == self.inst.prefab
    end) or nil

    local has_other_dagger = daggers ~= nil and daggers[1] ~= nil

    self:Say(has_other_dagger and "OTHER_DAGGER" or "EQUIPPED", nil, 1)
end

function SentientDagger:OnUnequipped(owner)
    self:SetOwner(owner)

    self:CancelGroundTalkTask()
    self:CancelUnequipTask()

    self.unequip_task = self.inst:DoTaskInTime(FRAMES, function(inst)
        self.unequip_task = nil

        if inst:IsValid() then
            self:Say("UNEQUIPPED", nil, 1)
        end
    end)
end

function SentientDagger:OnMultiThrust(owner)
    self:SetOwner(owner)
    self:Say("MULTITHRUST") -- 35%.
end

function SentientDagger:OnThrown(owner)
    self:CancelGroundTalkTask()

    self:SetOwner(owner)
    self:Say("THROWN") -- 35%.
end

function SentientDagger:OnReturned(owner)
    self:SetOwner(owner)

    self:CancelUnequipTask()
    self:Say("RETURNED", nil, 1)
end

function SentientDagger:OnReturning()
    if self.inst.vault_dagger_classified ~= nil then
        self.inst.vault_dagger_classified:OnStopTalking()
    end
end

function SentientDagger:OnDropped()
    self:CancelUnequipTask()
    self:CancelGroundTalkTask()

    self:SetOwner(nil)
    self:Say("DROPPED", nil, 1)
end

return SentientDagger