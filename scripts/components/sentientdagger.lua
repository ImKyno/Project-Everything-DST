local SentientDagger = Class(function(self, inst)
    self.inst = inst

    self.owner = nil
    self.unequip_task = nil

    self.chance = TUNING.OE_VAULT_DAGGER.TALK_CHANCE
end)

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

    self:SetOwner(owner)
    self:Say("EQUIPPED", nil, 1)
end

function SentientDagger:OnUnequipped(owner)
    self:SetOwner(owner)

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
    self:Say("MULTITHRUST", nil, 0.50)
end

function SentientDagger:OnThrown(owner)
    self:SetOwner(owner)
    self:Say("THROWN")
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

    self:SetOwner(nil)
    self:Say("DROPPED", nil, 1)
end

return SentientDagger