require("stategraphs/commonstates")

local SPEED_BONUS = 1.10

local function UpdateLeaderSpeed(inst)
    local leader = inst.components.follower ~= nil and inst.components.follower:GetLeader() or nil

    if leader and leader:IsValid() then
        local leader_loco = leader.components.locomotor
        local candle_loco = inst.components.locomotor

        candle_loco:RemoveExternalSpeedMultiplier(inst, "leader_speed")

        local running = leader_loco.isrunning

        local leader_speed = running and leader_loco:GetRunSpeed() or leader_loco:GetWalkSpeed()
        local candle_base_speed = running and candle_loco:RunSpeed() or candle_loco.walkspeed
        local candle_mult = candle_loco:GetSpeedMultiplier()

        if candle_base_speed > 0 and candle_mult > 0 then
            local target_speed = leader_speed * SPEED_BONUS
            local sync_mult = target_speed / (candle_base_speed * candle_mult)

            candle_loco:SetExternalSpeedMultiplier(inst, "leader_speed", sync_mult)
        end
    end
end

local actionhandlers = {}

local events =
{
    EventHandler("locomote", function(inst)
        if not inst.sg:HasStateTag("busy") then
            local is_moving = inst.sg:HasStateTag("moving")
            local is_running = inst.sg:HasStateTag("running")
            local is_idling = inst.sg:HasStateTag("idle")

            if inst.components.locomotor ~= nil then
                local should_move = inst.components.locomotor:WantsToMoveForward()
                local should_run = inst.components.locomotor:WantsToRun()

                if is_moving and not should_move then
                    inst.sg:GoToState("walk_stop", inst.sg:HasStateTag("ground"))
                elseif not is_moving and should_move then
                    inst.sg:GoToState("walk_start", inst.sg:HasStateTag("ground"))
                end
            end
        end
    end),

    EventHandler("despawn", function(inst, data)
        inst.sg:GoToState("despawn")
    end),
}

local states =
{
    State{
        name = "idle",
        tags = {"idle", "canrotate"},

        onenter = function(inst)

        end,
    },

    State{
        name = "walk_start",
        tags = { "moving", "canrotate" },

        onenter = function(inst, fromground)
            inst.sg:GoToState("walk")
        end,
    },

    State{
        name = "walk",
        tags = { "moving", "canrotate" },

        onenter = function(inst)
            UpdateLeaderSpeed(inst)

            if inst.components.locomotor:WantsToRun() then
                inst.components.locomotor:RunForward()
            else
                inst.components.locomotor:WalkForward()
            end
        end,

        onupdate = function(inst)
            UpdateLeaderSpeed(inst)
        end,

        ontimeout = function(inst)
            UpdateLeaderSpeed(inst)

            if inst.components.locomotor ~= nil then
                if inst.components.locomotor:WantsToRun() then
                    inst.components.locomotor:RunForward()
                else
                    inst.components.locomotor:WalkForward()
                end
            end
        end,
    },

    State{
        name = "walk_stop",
        tags = { "canrotate" },

        onenter = function(inst)
            if inst.components.locomotor ~= nil then
                inst.components.locomotor:StopMoving()
            end
        end,
    },

    State{
        name = "despawn",
        tags = {"busy", "nointerrupt"},

        onenter = function(inst)
            inst.persists = false
            inst.OnEntitySleep = inst.Remove

            if inst.components.locomotor ~= nil then
                inst.components.locomotor:StopMoving()
            end

            inst.sg:SetTimeout(0.8)
        end,

        ontimeout = function(inst)
            inst:Remove()
        end,

        onexit = function(inst)
            inst:DoTaskInTime(0, inst.Remove)
        end,
    },
}

CommonStates.AddInitState(states, "idle")

return StateGraph("magic_candle", states, events, "init", actionhandlers)