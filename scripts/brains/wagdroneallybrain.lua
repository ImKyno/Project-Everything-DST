require("behaviours/follow")
require("behaviours/standstill")

local MIN_FOLLOW_DIST = 0.5
local MAX_FOLLOW_DIST = 2.7

local TARGET_FOLLOW_DIST_IDLE = 2.6
local TARGET_FOLLOW_DIST_MOVING = 2.2

local ATTACK_RANGE = 8
local ATTACK_RANGE_SQ = ATTACK_RANGE * ATTACK_RANGE

local function GetLeader(inst)
    return inst.components.follower ~= nil and inst.components.follower:GetLeader() or nil
end

local function GetTarget(inst)
    local leader = GetLeader(inst)

    if leader ~= nil and leader.components.combat ~= nil then
        local target = leader.components.combat.target

        if target == nil or (target.components.health ~= nil and target.components.health:IsDead()) then
            return nil
        end

        return target
    end

    return nil
end

local function KeepTarget(inst, target)
    if target == nil or (target.components.health ~= nil and target.components.health:IsDead()) then
        return false
    end

    local leader = GetLeader(inst)

    if leader == nil then
        return false
    end

    if leader ~= nil and leader.components.combat ~= nil then
        if leader.components.combat.target ~= target then
            return false
        end
    end

    return true
end

local function GetTargetFollowDist(inst)
    local leader = GetLeader(inst)

    if leader ~= nil and leader.sg ~= nil and leader.sg:HasStateTag("moving") then
        return TARGET_FOLLOW_DIST_MOVING
    end

    return TARGET_FOLLOW_DIST_IDLE
end

local WagDroneAllyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function WagDroneAllyBrain:OnStart()
    local root =
    PriorityNode({
        WhileNode(function()
            local target = GetTarget(self.inst)
                if target == nil then
                    return false
                end

                self.inst.components.combat:SetTarget(target)

                return self.inst:IsNear(target, ATTACK_RANGE)
            end, "Attack Target",
        SequenceNode({
            ActionNode(function()
                local target = GetTarget(self.inst)

                if target ~= nil and KeepTarget(self.inst, target) then
                    self.inst.components.combat:SetTarget(target)
                    self.inst:PushEvent("doattack")
                end
            end),
        })),
        Follow(self.inst, function() return GetLeader(self.inst) end, MIN_FOLLOW_DIST, GetTargetFollowDist, MAX_FOLLOW_DIST),
        StandStill(self.inst),
    }, 0.05)

    self.bt = BT(self.inst, root)
end

return WagDroneAllyBrain