require("stategraphs/commonstates")

local actionhandlers =
{
    ActionHandler(ACTIONS.GOHOME, "action"),
}

local function OnExit(inst, data)
    if (data ~= nil and data.force) or not inst.sg:HasStateTag("hidden") then
        if not (inst.sg:HasStateTag("busy") or inst.components.health:IsDead()) then
            inst.sg:GoToState(data ~= nil and data.idleanim and "exit_pre" or "exit")
        elseif not inst.sg:HasStateTag("exit") then
            inst.sg.mem.exit = data ~= nil and data.idleanim and "exit_pre" or "exit"
        end
    end
end

local events =
{
    CommonHandlers.OnFreeze(),
    CommonHandlers.OnElectrocute(),
    CommonHandlers.OnAttacked(),
    CommonHandlers.OnDeath(),
    CommonHandlers.OnLocomote(false, true),

    EventHandler("exit", OnExit),

    EventHandler("gotosleep", function(inst)
        if not inst.sg:HasStateTag("busy")
            and not inst.components.health:IsDead()
        then
            inst.sg:GoToState("idle")
        end
    end),

    EventHandler("doattack", function(inst, data)
        if not (inst.sg:HasStateTag("busy") or inst.components.health:IsDead()) then
            local target = data ~= nil and data.target or inst.components.combat.target

            if target ~= nil and target:IsValid() then
                inst.sg:GoToState(not inst:IsNear(target, 2) and "attack_leap" or "attack", target)
            end
        end
    end),
}


local states =
{
    State{
        name = "idle",
        tags = { "idle" },

        onenter = function(inst)
            inst.Physics:Stop()

            inst.target = nil
            inst.AnimState:PlayAnimation("idle_loop", true)
        end,
    },

    State{
        name = "spawn",
        tags = { "busy", "hidden", "invisible", "noattack", "noelectrocute" },

        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("ground_enter")
        end,

        timeline =
        {
            TimeEvent(FRAMES, function(inst) inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_pop_small") end),
        },

        events =
        {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("enter")
            end),
        },
    },

    State{
        name = "ground_idle",
        tags = { "idle", "hidden", "invisible", "noattack", "noelectrocute" },

        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("ground_loop")
        end,

        events =
        {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("ground_idle")
            end),
        },
    },

    State{
        name = "enter",
        tags = { "busy", "hidden", "invisible", "noattack", "noelectrocute" },

        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("enter")
        end,

        timeline =
        {
            FrameEvent(2,  function(inst) inst.sg:RemoveStateTag("invisible") end),
            FrameEvent(12, function(inst) inst.sg:RemoveStateTag("noattack") end),

            TimeEvent(FRAMES, function(inst) inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_pop_large") end),

            FrameEvent(27, function(inst) inst.sg:RemoveStateTag("noelectrocute") end),
        },

        events =
        {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    State{
        name = "exit_pre",
        tags = { "busy", "hidden", "noattack", "exit", "noelectrocute" },

        onenter = function(inst)
            inst.sg.mem.exit = nil

            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("idle_loop")
        end,

        events =
        {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("exit")
            end),
        },
    },

    State{
        name = "exit",
        tags = { "busy", "hidden", "noattack", "exit", "noelectrocute" },

        onenter = function(inst)
            inst.sg.mem.exit = nil

            inst.Physics:Stop()
            inst.Physics:SetMass(99999)

            inst.AnimState:PlayAnimation("exit")

            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_jump")
            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_run_voice")

            if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
                inst.components.burnable:Extinguish()
            end
        end,

        timeline =
        {
            TimeEvent(15 * FRAMES, function(inst) inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_intoground") end),
            TimeEvent(20 * FRAMES, RemovePhysicsColliders),

            FrameEvent(43, function(inst)
                inst.sg:AddStateTag("invisible")
            end),
        },

        events =
        {
            EventHandler("animover", function(inst)
                inst:Remove()
            end),
        },
    },

    State{
        name = "attack_leap",
        tags = { "attack", "canrotate", "busy", "jumping" },

        onenter = function(inst, target)
            if inst.components.locomotor ~= nil then
                inst.components.locomotor:Stop()
                inst.components.locomotor:EnableGroundSpeedMultiplier(false)
            end

            if inst.components.combat ~= nil then
                inst.components.combat:StartAttack()
            end

            inst.AnimState:PlayAnimation("atk")

            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_jump")

            inst.sg.statemem.target = target
        end,

        timeline =
        {
            TimeEvent(3 * FRAMES, function(inst) inst.Physics:SetMotorVelOverride(5, 0, 0) end),

            TimeEvent(12 * FRAMES, function(inst)
                local target = inst.sg.statemem.target

                if target ~= nil and target:IsValid() then
                    if inst.components.combat ~= nil then
                        inst.components.combat:DoAttack(target)
                    end
                end

                inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_attack")
            end),

            TimeEvent(25 * FRAMES, function(inst)
                inst.Physics:ClearMotorVelOverride()

                if inst.components.locomotor ~= nil then
                    inst.components.locomotor:Stop()
                end
            end),
        },

        events =
        {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },

        onexit = function(inst)
            inst.Physics:ClearMotorVelOverride()

            if inst.components.locomotor ~= nil then
                inst.components.locomotor:Stop()
                inst.components.locomotor:EnableGroundSpeedMultiplier(true)
            end
        end,
    },
}

CommonStates.AddCombatStates(states,
{
    attacktimeline =
    {
        TimeEvent(0, function(inst) inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_jump") end),

        TimeEvent(12 * FRAMES, function(inst)
            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_attack")

            local target = inst.sg.statemem.target

            if target ~= nil and target:IsValid() then
                if inst.components.combat ~= nil then
                    inst.components.combat:DoAttack(target)
                end
            end
        end),
    },

    deathtimeline =
    {
        TimeEvent(FRAMES, function(inst)
            RemovePhysicsColliders(inst)

            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_die")
        end),
    },
})

CommonStates.AddWalkStates(states,
{
    walktimeline =
    {
        TimeEvent(FRAMES, function(inst)
            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_run_voice")
            inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/deciduous/drake_run_rustle")
        end),
    },
})

CommonStates.AddSleepStates(states)
CommonStates.AddFrozenStates(states)
CommonStates.AddElectrocuteStates(states)

return StateGraph("birchnutdrakeally", states, events, "spawn", actionhandlers)