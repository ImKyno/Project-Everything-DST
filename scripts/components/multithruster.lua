-- This component is available in the game already, modified for our needs.
local Multithruster = Class(function(self, inst)
    self.inst = inst

    self.enabled = false
    self.ready = false

    self.activation_mode = "rechargeable"
    self.thrust_target = nil

    self.damage = 0
    self.cooldown = 5

    self.onrechargechange = function()
        self:UpdateReady()
    end

    self.inst:ListenForEvent("rechargechange", self.onrechargechange)
end)

function Multithruster:UpdateReady()
    if self.activation_mode == "rechargeable" then
        self.ready = self.enabled and self.inst.components.rechargeable ~= nil and self.inst.components.rechargeable:IsCharged()
    elseif not self.enabled then
        self.ready = false
        self.thrust_target = nil
    end

    if self.ready then
        self.inst:AddTag("multithruster")
    else
        self.inst:RemoveTag("multithruster")
    end
end

function Multithruster:SetActivationMode(mode)
    assert(mode == "rechargeable" or mode == "alternative", "Invalid Multithruster ActivationMode.")

    self.activation_mode = mode

    self.ready = false
    self.thrust_target = nil

    self:UpdateReady()
end

function Multithruster:SetEnabled(enabled)
    self.enabled = enabled

    self:UpdateReady()
end

function Multithruster:SetReady(ready)
    self.ready = self.enabled and ready

    if not self.ready then
        self.thrust_target = nil
    end

    if self.ready then
        self.inst:AddTag("multithruster")
    else
        self.inst:RemoveTag("multithruster")
    end
end

function Multithruster:StartThrusting(player, target)
    if not self.enabled or not self.ready then
        return false
    end

    if player.sg == nil then
        return false
    end

    if self.activation_mode == "alternative" then
        target = target or self.thrust_target

        if target == nil or not target:IsValid() then
            return false
        end

        if self.thrust_target ~= nil and self.thrust_target ~= target then
            return false
        end

        self.thrust_target = target

        if not player.sg:HasStateTag("thrusting") then
            player.sg:GoToState("multithrust", target)
        end
    end

    return true
end

-- Creates a thrust that hits the given target.
function Multithruster:DoThrust(player, target)
    if self.activation_mode == "alternative" and (not self.ready or target ~= self.thrust_target) then
        return
    end

    if player.components.combat ~= nil and target ~= nil and target:IsValid() then
        local damage = player.components.combat:CalcDamage(target, self.inst)

        player.components.combat:DoAttack(target, self.inst, nil, nil, nil, damage)
    end
end

-- Stop thrusting and reset it.
function Multithruster:StopThrusting(player)
    self.ready = false
    self.thrust_target = nil

    self.inst:RemoveTag("multithruster")

    self.damage = 0

    if self.activation_mode == "rechargeable" and self.inst.components.rechargeable ~= nil then
        self.inst.components.rechargeable:Discharge(self.cooldown)
    elseif self.activation_mode == "rechargeable" then
        self.inst:DoTaskInTime(self.cooldown, function()
            if self.inst:IsValid() then
                self:SetReady(true)
            end
        end)
    end
end

function Multithruster:SetCooldown(cooldown)
    self.cooldown = cooldown
end

function Multithruster:OnRemoveFromEntity()
    self.inst:RemoveEventCallback("rechargechange", self.onrechargechange)
    self.inst:RemoveTag("multithruster")

    self.thrust_target = nil
end

return Multithruster