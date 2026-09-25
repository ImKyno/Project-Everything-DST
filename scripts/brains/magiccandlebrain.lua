require("behaviours/follow")
require("behaviours/standstill")

local MIN_FOLLOW_DIST = 0.5
local MAX_FOLLOW_DIST = 2.6

local TARGET_FOLLOW_DIST_IDLE = 2.5
local TARGET_FOLLOW_DIST_MOVING = 2.1

local function GetTargetFollowDist(inst)
    local leader = inst.components.follower ~= nil and inst.components.follower:GetLeader() or nil

    if leader ~= nil and leader.sg ~= nil and leader.sg:HasStateTag("moving") then
        return TARGET_FOLLOW_DIST_MOVING
    end

    return TARGET_FOLLOW_DIST_IDLE
end

local MagicCandleBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function MagicCandleBrain:OnStart()
    local root =
        PriorityNode({
        Follow(self.inst, function()
            return self.inst.components.follower ~= nil and self.inst.components.follower:GetLeader() or nil
        end, MIN_FOLLOW_DIST, GetTargetFollowDist, MAX_FOLLOW_DIST),

        StandStill(self.inst),
    }, 0.05)

    self.bt = BT(self.inst, root)
end

return MagicCandleBrain