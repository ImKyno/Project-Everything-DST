require("behaviours/wander")
require("behaviours/follow")
require("behaviours/faceentity")
require("behaviours/chaseandattack")
require("behaviours/runaway")
require("behaviours/doaction")
require("behaviours/panic")
require("behaviours/leash")

local BrainCommon = require("brains/braincommon")

local MIN_FOLLOW_DIST = 2
local TARGET_FOLLOW_DIST = 5
local MAX_FOLLOW_DIST = 9

local BOAT_FOLLOW_MIN_DIST = 2
local BOAT_FOLLOW_TARGET_DIST = 3
local BOAT_FOLLOW_MAX_DIST = 4

local MAX_WANDER_DIST = 20

local TRADE_DIST = 20
local TRADE_DIST_SQ = TRADE_DIST * TRADE_DIST

local RETURN_DIST = 4
local BASE_DIST = 2

local MAX_CHASE_TIME = 10
local MAX_CHASE_DIST = 30

local ROW_REQUEST_TIMEOUT = 8
local ROWBLOCKER_MUST_NOT = { "FX", "NOCLICK", "DECOR", "INLIMBO", "_inventoryitem" }
local ROW_ANGLE_OFFSETS = { 0, PI / 8, -PI / 8, PI / 4, -PI / 4, 3 * PI / 8, -3 * PI / 8, PI / 2, -PI / 2 }

local function GetLeader(inst)
    return inst.components.follower ~= nil and inst.components.follower:GetLeader() or nil
end

local function GetFollowMinDist(inst)
    local leader = GetLeader(inst)
    return leader ~= nil and leader:GetCurrentPlatform() ~= nil and BOAT_FOLLOW_MIN_DIST or MIN_FOLLOW_DIST
end

local function GetFollowTargetDist(inst)
    local leader = GetLeader(inst)
    return leader ~= nil and leader:GetCurrentPlatform() ~= nil and BOAT_FOLLOW_TARGET_DIST or TARGET_FOLLOW_DIST
end

local function GetFollowMaxDist(inst)
    local leader = GetLeader(inst)
    return leader ~= nil and leader:GetCurrentPlatform() ~= nil and BOAT_FOLLOW_MAX_DIST or MAX_FOLLOW_DIST
end

local function GetTraderFn(inst)
    if inst.components.trader ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        local players = FindPlayersInRangeSq(x, y, z, TRADE_DIST_SQ, true)

        for _, player in ipairs(players) do
            if inst.components.trader:IsTryingToTradeWithMe(player) then
                return player
            end
        end
    end
end

local function KeepTraderFn(inst, target)
    return inst.components.trader:IsTryingToTradeWithMe(target)
end

local function FindMaxWanderDist(inst)
    local dist = MAX_WANDER_DIST
    local boat = inst:GetCurrentPlatform()

    if boat ~= nil then
        dist = boat.components.walkableplatform ~= nil and boat.components.walkableplatform.platform_radius - 0.3 or dist
    end

    return dist
end

local function FindWanderPoint(inst)
    local boat = inst:GetCurrentPlatform()

    return (boat ~= nil and boat:GetPosition()) or inst.components.knownlocations:GetLocation("home")
end

local function ShouldAttack(inst)
    if inst.components.combat:InCooldown() or inst.sg:HasStateTag("busy") then
        return nil
    end

    local retreat = false
    local crewboat = inst.components.crewmember ~= nil and inst.components.crewmember.boat or nil
    local bc = crewboat ~= nil and crewboat.components.boatcrew or nil

    if bc ~= nil and bc.status == "retreat" then
        retreat = true
    end

    return inst.components.combat.target ~= nil and
    (not retreat or inst.components.combat.target:GetCurrentPlatform() == crewboat)
end

local function ShouldRun(inst)
    local boat = inst.components.crewmember ~= nil and inst.components.crewmember.boat or nil
    local bc = boat ~= nil and boat.components.boatcrew or nil

    return bc ~= nil and bc.status == "retreat"
end

local function GetRunAwayTarget(inst)
    return inst.components.combat.target
end

local function ReturnToBoat(inst)
    if inst.sg:HasStateTag("busy") then
        return nil
    end

    local boat = inst.components.crewmember ~= nil and inst.components.crewmember.boat or nil

    if boat ~= nil and boat.components.boatcrew ~= nil and boat.components.boatcrew.status == "retreat" then
        return boat
    end
end

local CANNON_MUST = { "boatcannon" }

local function GetLeaderCombatTarget(inst)
    local leader = GetLeader(inst)
    local target = leader ~= nil and leader:IsValid()
    and leader.components.combat ~= nil and leader.components.combat.target or nil

    return target ~= nil and target:IsValid()
    and target.components.health ~= nil and not target.components.health:IsDead() and target or nil
end

local function GetCannonData(inst)
    local target = GetLeaderCombatTarget(inst)
    local boat = inst:GetCurrentPlatform()

    if target == nil or boat == nil or GetLeader(inst):GetCurrentPlatform() ~= boat then
        return nil
    end

    local cannons = boat.cannons or {}

    if #cannons == 0 then
        local x, y, z = inst.Transform:GetWorldPosition()
        cannons = TheSim:FindEntities(x, y, z, 25, CANNON_MUST)
    end

    local max_range_sq = TUNING.BOAT.BOATCANNON.RANGE * TUNING.BOAT.BOATCANNON.RANGE

    for _, cannon in ipairs(cannons) do
        if cannon:IsValid() and cannon.components.boatcannon ~= nil
        and cannon:GetCurrentPlatform() == boat and cannon:GetDistanceSqToInst(target) <= max_range_sq
        and (cannon.components.timer == nil or not cannon.components.timer:TimerExists("monkey_biz")) then
            return { cannon = cannon, target = target, boat = boat }
        end
    end
end

local function IsLeaderAlly(leader, inst, entity)
    if entity == inst or entity == leader then
        return true
    end

    local follower = entity.components.follower

    return (follower ~= nil and follower:GetLeader() == leader)
    or (leader.components.combat ~= nil and leader.components.combat:IsAlly(entity))
end

-- This is good but the monkeys are dumb as hell anyways.
-- And why the hell cannonballs hurt players outside PVP ??
local function HasAllyInCannonPath(inst, cannon, target)
    local leader = GetLeader(inst)

    local cannon_x, _, cannon_z = cannon.Transform:GetWorldPosition()
    local target_x, _, target_z = target.Transform:GetWorldPosition()

    local dx, dz = target_x - cannon_x, target_z - cannon_z
    local length_sq = dx * dx + dz * dz

    if length_sq <= 0 then
        return true
    end

    local length = math.sqrt(length_sq)
    local projectile_radius = TUNING.CANNONBALL_RADIUS
    local splash_radius = TUNING.CANNONBALL_SPLASH_RADIUS
    local search_radius = length * 0.5 + math.max(projectile_radius, splash_radius)

    local entities = TheSim:FindEntities((cannon_x + target_x) * 0.5, 0,
    (cannon_z + target_z) * 0.5, search_radius, nil, { "INLIMBO" })

    for _, entity in ipairs(entities) do
        if entity:IsValid() and IsLeaderAlly(leader, inst, entity) then
            local ex, _, ez = entity.Transform:GetWorldPosition()
            local target_dx, target_dz = ex - target_x, ez - target_z

            if target_dx * target_dx + target_dz * target_dz <= splash_radius * splash_radius then
                return true
            end

            local projection = ((ex - cannon_x) * dx + (ez - cannon_z) * dz) / length_sq

            if projection >= 0 and projection <= 1 then
                local closest_x = cannon_x + projection * dx
                local closest_z = cannon_z + projection * dz
                local offset_x, offset_z = ex - closest_x, ez - closest_z

                if offset_x * offset_x + offset_z * offset_z <= projectile_radius * projectile_radius then
                    return true
                end
            end
        end
    end

    -- The original monkeyinarc from powdermonkeybrain.
    local tx, ty, tz = target.Transform:GetWorldPosition()
    local mx, my, mz = inst.Transform:GetWorldPosition()

    local angle_to_target = cannon:GetAngleToPoint(tx, ty, tz)
    local angle_to_monkey = cannon:GetAngleToPoint(mx, my, mz)

    local function FindDiff(a1, a2)
        local diff = math.abs(a1 - a2)

        if diff > 180 then
            diff = math.abs(diff - 360)
        end

        return diff
    end

    local anglediff = FindDiff(angle_to_target, angle_to_monkey)

    if anglediff < 90 then
        return true
    end

    return false
end

local function FindCannonSpot(inst, cannon, boat)
    local cannonpos = cannon:GetPosition()
    local radius = 2

    local theta = boat:GetAngleToPoint(cannonpos.x, cannonpos.y, cannonpos.z) * DEGREES
    local offset = Vector3(radius * math.cos(theta), 0, -radius * math.sin(theta))

    if offset and inst:GetDistanceSqToPoint(cannonpos + offset) > (0.25 * 0.25) then
        return cannonpos + offset
    end
end

local function GoToCannon(inst)
    local data = GetCannonData(inst)

    if data ~= nil and not HasAllyInCannonPath(inst, data.cannon, data.target) then
        local pos = FindCannonSpot(inst, data.cannon, data.boat)

        if pos then
            return BufferedAction(inst, nil, ACTIONS.WALKTO, nil, pos)
        end
    end
end

local function FireCannon(inst)
    local data = GetCannonData(inst)

    if data ~= nil and data.cannon:GetDistanceSqToInst(inst) <= 2 * 2
    and not HasAllyInCannonPath(inst, data.cannon, data.target) then
        local tx, ty, tz = data.target.Transform:GetWorldPosition()
        data.cannon.Transform:SetRotation(data.cannon:GetAngleToPoint(tx, ty, tz))

        return BufferedAction(inst, data.cannon, ACTIONS.BOAT_CANNON_SHOOT)
    end
end

local CREWMEMBER_ROW_FORCE = 1
local CREWMEMBER_ROW_MAX_VELOCITY = 4

local function HasPendingRow(inst, boat)
    return inst.rowpending and inst.rowtime ~= nil and GetTime() - inst.rowtime <= ROW_REQUEST_TIMEOUT
    and inst.rowboat == boat and boat ~= nil and boat:IsValid() and inst:GetCurrentPlatform() == boat
end

local function AllyCrewmemberShouldRow(crewmember)
    local inst = crewmember.inst

    return HasPendingRow(inst, crewmember.boat)
end

local function AllyCrewmemberRow(crewmember)
    local inst = crewmember.inst
    local boat = crewmember.boat

    if not AllyCrewmemberShouldRow(crewmember) or boat.components.boatphysics == nil then
        return
    end

    boat.components.boatphysics:ApplyRowForce(inst.rowdirx, inst.rowdirz,
    crewmember.force or CREWMEMBER_ROW_FORCE, crewmember.max_velocity or CREWMEMBER_ROW_MAX_VELOCITY)

    boat:PushEvent("rowed", inst)

    inst.rowpending = nil
    inst.rowpos = nil
    inst.rowattempts = nil
end

local function FindRowPosition(inst, boat)
    local walkableplatform = boat.components.walkableplatform
    local radius = walkableplatform ~= nil and walkableplatform.platform_radius - 0.35 or 2

    if radius <= 0 then
        return nil
    end

    local center = boat:GetPosition()
    local angle = inst.rowangle

    local attempt_offset = inst.rowattempts or 0

    for index = 1, #ROW_ANGLE_OFFSETS do
        local offset_index = (index + attempt_offset - 1) % #ROW_ANGLE_OFFSETS + 1
        local offset_angle = ROW_ANGLE_OFFSETS[offset_index]
        local offset = FindWalkableOffset(center, angle + offset_angle, radius, 12, false, false, nil, false, true)

        if offset ~= nil then
            local pos = center + offset
            local ents = TheSim:FindEntities(pos.x, pos.y, pos.z, 1.3, nil, ROWBLOCKER_MUST_NOT)

            if #ents == 0 or (#ents == 1 and ents[1] == inst) then
                return pos
            end
        end
    end
end

local function RowBoat(inst)
    local boat = inst.rowboat

    if not HasPendingRow(inst, boat) or inst.sg:HasStateTag("busy") then
        return nil
    end

    local crewmember = inst.components.crewmember

    if crewmember == nil then
        return nil
    end

    if crewmember.boat ~= boat then
        if crewmember.boat ~= nil and not inst.rowboatassigned then
            return nil
        end

        crewmember:SetBoat(boat)

        inst.rowboatassigned = true
    end

    if inst.rowpos == nil then
        inst.rowpos = FindRowPosition(inst, boat)
    end

    if inst.rowpos ~= nil then
        local pos = inst.rowpos
        local action = BufferedAction(inst, nil, ACTIONS.ROW, nil, pos)

        action:AddFailAction(function()
            if inst.rowpending and inst.rowboat == boat and inst.rowpos == pos then
                inst.rowpos = nil
                inst.rowattempts = (inst.rowattempts or 0) + 1
            end
        end)

        return action
    end
end

local function RemoveLeaderRowListener(inst, leader)
    if leader ~= nil and inst.leaderrowing ~= nil then
        leader:RemoveEventCallback("rowing", inst.leaderrowing)
    end
end

local function OnLeaderRowing(inst, leader)
    if GetLeader(inst) ~= leader then
        return
    end

    local boat = leader:GetCurrentPlatform()

    if boat == nil or inst:GetCurrentPlatform() ~= boat then
        return
    end

    local direction_x, direction_z
    local playercontroller = leader.components.playercontroller

    if playercontroller ~= nil and playercontroller.isclientcontrollerattached then
        local leader_x, _, leader_z = leader.Transform:GetWorldPosition()
        local boat_x, _, boat_z = boat.Transform:GetWorldPosition()

        direction_x, direction_z = leader_x - boat_x, leader_z - boat_z
    else
        local action = leader:GetBufferedAction()
        local pos = action ~= nil and action:GetActionPoint() or nil

        if pos == nil and action ~= nil and action.target ~= nil then
            pos = action.target:GetPosition()
        end

        if pos ~= nil then
            local leader_x, _, leader_z = leader.Transform:GetWorldPosition()
            direction_x, direction_z = pos.x - leader_x, pos.z - leader_z
        end
    end

    if direction_x == nil then
        local boatphysics = boat.components.boatphysics

        if boatphysics == nil then
            return
        end

        direction_x, direction_z = boatphysics.velocity_x, boatphysics.velocity_z
    end

    local length = math.sqrt(direction_x * direction_x + direction_z * direction_z)

    if length <= 0 then
        return
    end

    direction_x, direction_z = direction_x / length, direction_z / length

    local boat_x, boat_y, boat_z = boat.Transform:GetWorldPosition()

    inst.rowangle = boat:GetAngleToPoint(boat_x + direction_x, boat_y, boat_z + direction_z) * DEGREES
    inst.rowdirx = direction_x
    inst.rowdirz = direction_z

    inst.rowboat = boat
    inst.rowtime = GetTime()

    inst.rowpending = true
    inst.rowpos = nil
    inst.rowattempts = 0
end

local function SetLeaderRowListener(inst, leader)
    if leader ~= nil and leader:HasTag("player") then
        inst.leaderrowing = inst.leaderrowing or function(leader)
            OnLeaderRowing(inst, leader)
        end

        leader:ListenForEvent("rowing", inst.leaderrowing)
    end
end

local function OnLeaderChanged(inst, data)
    RemoveLeaderRowListener(inst, data.old)
    SetLeaderRowListener(inst, data.new)
end

local PowderMonkeyAllyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function PowderMonkeyAllyBrain:OnStart()
    local inst = self.inst

    PowderMonkeyAllyBrain.EnableRowing(inst)

    self.leaderchanged = function(inst, data)
        OnLeaderChanged(inst, data)
    end

    inst:ListenForEvent("leaderchanged", self.leaderchanged)

    SetLeaderRowListener(inst, GetLeader(inst))

    local root = PriorityNode(
    {
        BrainCommon.PanicTrigger(inst),
        BrainCommon.ElectricFencePanicTrigger(inst),

        WhileNode(function() return ShouldRun(inst) end, "Should Retreat",
            Leash(inst, function()
                local boat = inst.components.crewmember ~= nil and inst.components.crewmember.boat or nil
                return boat ~= nil and boat:GetPosition() or nil end, RETURN_DIST, BASE_DIST)),

        ChattyNode(self.inst, "MONKEY_TALK_RETREAT",
            DoAction(inst, function()
                local boat = ReturnToBoat(inst)

                if boat ~= nil then
                    return BufferedAction(inst, boat, ACTIONS.WALKTO)
                end
            end, "Return To Boat", true)),

        DoAction(inst, RowBoat, "Rowing", true, ROW_REQUEST_TIMEOUT),

        ChattyNode(self.inst, "MONKEY_TALK_FIRECANNON",
            DoAction(self.inst, FireCannon, "Fire Cannon", true)),
        DoAction(self.inst, GoToCannon, "Go To Cannon", true),

        WhileNode(function() return ShouldAttack(inst) end, "Should Attack",
            ChaseAndAttack(inst, MAX_CHASE_TIME, MAX_CHASE_DIST)),

        FaceEntity(self.inst, GetTraderFn, KeepTraderFn),
        Follow(inst, GetLeader, GetFollowMinDist, GetFollowTargetDist, GetFollowMaxDist),

        Wander(inst, FindWanderPoint, FindMaxWanderDist,
            {
                minwalktime  = 0.2,
                randwalktime = 0.8,
                minwaittime  = 1,
                randwaittime = 5,
            }
        ),
    }, 0.25)

    self.bt = BT(inst, root)
end

function PowderMonkeyAllyBrain:OnStop()
    local inst = self.inst

    RemoveLeaderRowListener(inst, GetLeader(inst))

    if self.leaderchanged ~= nil then
        inst:RemoveEventCallback("leaderchanged", self.leaderchanged)

        self.leaderchanged = nil
    end
end

function PowderMonkeyAllyBrain.EnableRowing(inst)
    if inst.components.crewmember == nil then
        inst:AddComponent("crewmember")
        inst.crewmemberally = true
    end

    local crewmember = inst.components.crewmember

    if crewmember ~= nil and not inst.rowmethods then
        inst.rowoldshouldrow = crewmember.Shouldrow
        inst.rowoldrow = crewmember.Row

        crewmember.Shouldrow = AllyCrewmemberShouldRow
        crewmember.Row = AllyCrewmemberRow

        inst.rowmethods = true
    end
end

function PowderMonkeyAllyBrain.DisableRowing(inst)
    local crewmember = inst.components.crewmember

    if crewmember ~= nil and inst.rowmethods then
        crewmember.Shouldrow = inst.rowoldshouldrow
        crewmember.Row = inst.rowoldrow
    end

    if crewmember ~= nil and inst.rowboatassigned then
        crewmember:SetBoat(nil)
    end

    if crewmember ~= nil and inst.crewmemberally then
        inst:RemoveComponent("crewmember")
    end

    inst.crewmemberally = nil

    inst.rowmethods = nil
    inst.rowoldshouldrow = nil
    inst.rowoldrow = nil

    inst.rowboatassigned = nil
    inst.rowboat = nil
    inst.rowtime = nil

    inst.rowpending = nil
    inst.rowpos = nil
    inst.rowattempts = nil
end

return PowderMonkeyAllyBrain