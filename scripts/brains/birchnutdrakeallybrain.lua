require("behaviours/standstill")
require("behaviours/follow")
require("behaviours/chaseandattack")
require("behaviours/wander")
require("behaviours/leash")
require("behaviours/avoidelectricfence")

local BrainCommon = require("brains/braincommon")

local BirchNutDrakeAllyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

local MAX_CHASE_TIME = 10
local MAX_CHASE_DIST = 20

local FOLLOW_MIN_DIST = 5
local FOLLOW_TARGET_DIST = 7
local FOLLOW_MAX_DIST = 12

local DRAKE_FOLLOW_MIN_DIST = 3
local DRAKE_FOLLOW_TARGET_DIST = 4
local DRAKE_FOLLOW_MAX_DIST = 6
local DRAKE_FORMATION_RANGE = 3

local ATTACK_DIST = 12
local WANDER_SWITCH_PERIOD = 8

local PRIORITY_NODE_RATE = 0.25

local function GetCommander(inst)
    return inst:GetCommander()
end

local function GetFaceLeaderFn(inst)
    return GetCommander(inst)
end

local function KeepFaceLeaderFn(inst, target)
    return GetCommander(inst) == target
end

local function GetFormationSoldiers(inst)
    local commander = GetCommander(inst)

    if commander == nil or commander.components.commander == nil then
        return nil
    end

    local soldiers = commander.components.commander:GetAllSoldiers("birchnutdrakeally")

    if soldiers == nil then
        return nil
    end

    local valid_soldiers = {}

    for _, soldier in ipairs(soldiers) do
        if soldier ~= nil and soldier:IsValid() and soldier.components.health ~= nil and not soldier.components.health:IsDead() then
            table.insert(valid_soldiers, soldier)
        end
    end

    table.sort(valid_soldiers, function(a, b)
        return a.GUID < b.GUID
    end)

    return valid_soldiers
end

local function GetFormationIndexAndCount(inst)
    local soldiers = GetFormationSoldiers(inst)

    if soldiers == nil or #soldiers == 0 then
        return 1, 1
    end

    local count = #soldiers

    for index, soldier in ipairs(soldiers) do
        if soldier == inst then
            return index, count
        end
    end

    return 1, count
end

local function GetDrakeAtFormationIndex(inst, index)
    local soldiers = GetFormationSoldiers(inst)

    if soldiers ~= nil then
        return soldiers[index] or inst
    end

    return inst
end

local function NoPlayersOrHoles(pt)
    return not (IsAnyPlayerInRange(pt.x, 0, pt.z, 1) or TheWorld.Map:IsPointNearHole(pt))
end

local function CalcFormationPos(leaderpt, formation_index, count)
    local theta = PI * ((2 * formation_index - 1) / count)
    local leash_pos = Vector3(leaderpt.x + math.cos(theta) * DRAKE_FORMATION_RANGE, 0, leaderpt.z - math.sin(theta) * DRAKE_FORMATION_RANGE)

    if not TheWorld.Map:IsPassableAtPoint(leash_pos.x, leash_pos.y, leash_pos.z) then
        local land_offset = FindWalkableOffset(leash_pos, 0, 3, 6, nil, nil, NoPlayersOrHoles, nil, true)
        or FindWalkableOffset(leash_pos, 0, 6, 8, nil, nil, NoPlayersOrHoles, nil, true)
        or FindWalkableOffset(leash_pos, 0, 8, 8, nil, nil, NoPlayersOrHoles, nil, true)

        if land_offset then
            return leash_pos + land_offset
        end
    end

    return leash_pos
end

local function GetLocationInFormation(inst)
    local leader = GetCommander(inst)

    if leader == nil then
        return nil
    end

    local formation_index, count = GetFormationIndexAndCount(inst)

    return CalcFormationPos(leader:GetPosition(), formation_index, count)
end

local function GetWanderFormationLeaderIndex(inst, count)
    local first_drake = GetDrakeAtFormationIndex(inst, 1)

    if first_drake == nil then
        return 1
    end

    local seed = first_drake.GUID + math.floor(GetTime() / WANDER_SWITCH_PERIOD)

    return PRNG_Uniform(seed):RandInt(count)
end

local function IsWanderFormationLeader(inst)
    local formation_index, count = GetFormationIndexAndCount(inst)
    return GetWanderFormationLeaderIndex(inst, count) == formation_index
end

local function GetWanderFormationPos(inst)
    local formation_index, count = GetFormationIndexAndCount(inst)
    local leader_index = GetWanderFormationLeaderIndex(inst, count)
    local leader = GetDrakeAtFormationIndex(inst, leader_index)

    if leader ~= nil then
        if inst == leader then
            return inst:GetPosition()
        end

        local theta = PI * ((2 * leader_index - 1) / count)
        local leaderpt = leader:GetPosition()

        leaderpt.x = leaderpt.x - math.cos(theta) * DRAKE_FORMATION_RANGE
        leaderpt.z = leaderpt.z + math.sin(theta) * DRAKE_FORMATION_RANGE

        return CalcFormationPos(leaderpt, formation_index, count)
    end
end

local function MatchWanderLeaderFacing(inst)
    if inst.sg:HasStateTag("idle") then
        local formation_index, count = GetFormationIndexAndCount(inst)
        local leader_index = GetWanderFormationLeaderIndex(inst, count)
        local leader = GetDrakeAtFormationIndex(inst, leader_index)

        if leader ~= nil and leader ~= inst and leader.sg:HasStateTag("idle") then
            inst.Transform:SetRotation(leader.Transform:GetRotation())
        end
    end
end

local function ShouldAttack(inst)
    local commander = GetCommander(inst)

    if commander == nil then
        return false
    end

    local target = inst.components.combat.target

    if target == nil or not target:IsValid() or target.components.health == nil or target.components.health:IsDead() then
        return false
    end

    return target:IsNear(commander, ATTACK_DIST)
end

local function ShouldFollowCommander(inst)
    return GetCommander(inst) ~= nil and not ShouldAttack(inst)
end

function BirchNutDrakeAllyBrain:OnStart()
    local drake_formation_nodes = WhileNode(function() return GetCommander(self.inst) ~= nil end, "DrakeFormation",
    PriorityNode({
        Leash(self.inst, GetLocationInFormation, 0.5, 0.5, true),
        FaceEntity(self.inst, GetFaceLeaderFn, KeepFaceLeaderFn),
        StandStill(self.inst),
    }, PRIORITY_NODE_RATE))

    local drake_wander_nodes = IfNode(function() return GetCommander(self.inst) ~= nil end, "DrakeWander",
    PriorityNode({
        WhileNode(function() return not IsWanderFormationLeader(self.inst) end, "WanderFormation",
        ParallelNode({
            PriorityNode({
                Leash(self.inst, GetWanderFormationPos, 0, 0, true),
                StandStill(self.inst),
            }, PRIORITY_NODE_RATE),
            ConditionWaitNode(function() MatchWanderLeaderFacing(self.inst) return false end, "MatchLeaderFacing"),
        })),
        FaceEntity(self.inst, function(inst) return FindClosestPlayerToInst(inst, 14, true) end,
            function(inst, target) return target ~= nil and not target:HasTag("notarget") and inst:IsNear(target, 16) end),
        Wander(self.inst, nil, nil,
        {
            minwalktime  = 4,
            randwalktime = 0,
            minwaittime  = WANDER_SWITCH_PERIOD - 4 - 1.5,
            randwaittime = 0,
        }),
    }, PRIORITY_NODE_RATE))

    local commander_nodes = WhileNode(function() return GetCommander(self.inst) ~= nil end, "CommanderBehaviour",
    PriorityNode({
        WhileNode(function() return ShouldAttack(self.inst) end, "AttackMomentarily",
            ChaseAndAttack(self.inst, MAX_CHASE_TIME, MAX_CHASE_DIST)),
        drake_formation_nodes,
            Follow(self.inst, GetCommander, DRAKE_FOLLOW_MIN_DIST, DRAKE_FOLLOW_TARGET_DIST, DRAKE_FOLLOW_MAX_DIST),
        drake_wander_nodes,
            IfNode(function() return GetCommander(self.inst) ~= nil end, "HasLeader",
                FaceEntity(self.inst, GetFaceLeaderFn, KeepFaceLeaderFn)),
        }, PRIORITY_NODE_RATE)
    )

    local root = PriorityNode({
        BrainCommon.PanicTrigger(self.inst),
        BrainCommon.ElectricFencePanicTrigger(self.inst),
        commander_nodes,
            Leash(self.inst, function(inst) return inst.components.knownlocations:GetLocation("spawnpoint") end, 20, 5),
            ChaseAndAttack(self.inst, MAX_CHASE_TIME, MAX_CHASE_DIST),
            FaceEntity(self.inst, function(inst) return FindClosestPlayerToInst(inst, 14, true)
        end, function(inst, target) return target ~= nil and not target:HasTag("notarget") and inst:IsNear(target, 16) end),
        StandStill(self.inst),
    }, PRIORITY_NODE_RATE)

    self.bt = BT(self.inst, root)
end

function BirchNutDrakeAllyBrain:OnInitializationComplete()
    self.inst.components.knownlocations:RememberLocation("spawnpoint", self.inst:GetPosition())
end

return BirchNutDrakeAllyBrain