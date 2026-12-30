local _G            = GLOBAL
local require       = _G.require
local ACTIONS       = _G.ACTIONS
local ActionHandler = _G.ActionHandler
local EQUIPSLOTS    = _G.EQUIPSLOTS
local EventHandler  = _G.EventHandler
local FRAMES        = _G.FRAMES
local State         = _G.State
local TimeEvent     = _G.TimeEvent
local FrameEvent    = _G.FrameEvent
local PlayFootstep  = _G.PlayFootstep
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function IsReturnEquip(item)
    return item ~= nil and item.catchfx ~= nil and item.catchfx:value()
end

local function SpawnCatchFX(inst)
    if not _G.TheWorld.ismastersim then
        return
    end

    local weapon = inst.components.inventory ~= nil and inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) or nil

    if not IsReturnEquip(weapon) then
        return
    end

    weapon.catchfx:set(false)

    local return_fx = weapon.ult_return_fx

    if return_fx ~= nil then
        local fx = _G.SpawnPrefab(return_fx)

        if fx ~= nil then
            if fx.Follower == nil then
                fx.entity:AddFollower()
            end

            fx.Follower:FollowSymbol(inst.GUID, "swap_object", 50, -25, 0)
        end
    end
end

AddStategraphState("wilson",
    State{
        name = "catch_weapon",
        tags = { "idle", "catching" },

        onenter = function(inst)
            if inst.components.locomotor ~= nil then
                inst.components.locomotor:StopMoving()
            end

            inst.AnimState:PlayAnimation("catch_pre")
            inst.AnimState:PushAnimation("catch", false)
        end,

        timeline =
        {
            TimeEvent(9 * FRAMES, function(inst)
                if inst.sg.statemem.playedfx then
                    return
                end

                inst.sg.statemem.playedfx = true

                SpawnCatchFX(inst)
            end),

            TimeEvent(13 * FRAMES, function(inst)
                inst.SoundEmitter:PlaySound("dontstarve/wilson/boomerang_catch")
            end),
        },

        events =
        {
            EventHandler("animqueueover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle")
                end
            end),
        },

        onexit = function(inst)
            if not inst.sg.statemem.playedfx then
                SpawnCatchFX(inst)
            end
        end,
    }
)

AddStategraphState("wilson",
    State{
        name = "shadowbot_dash_pre",
        tags = { "busy" },

        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("run_pre")
        end,

        timeline =
        {
            FrameEvent(3, function(inst)
                if not inst:PerformBufferedAction() then
                    inst.sg.statemem.action_failed = true
                    inst.sg:GoToState(inst.sg.laststate and inst.sg.laststate.name or "run")

                    return
                end
            end),

            FrameEvent(4, function(inst)
                if inst.sg.statemem.action_failed then
                    return
                end

                inst.sg.statemem.dashing = true
                inst.sg:GoToState("shadowbot_dash")
            end),
        },

        onexit = function(inst)
            if not inst.sg.statemem.dashing then
                inst.Physics:Stop()
            end
        end,
    }
)

AddStategraphState("wilson",
    State{
        name = "shadowbot_dash",
        tags = { "busy", "nopredict" },

        onenter = function(inst)
            if inst.shadowbot_dash_cooldown ~= nil then
                inst.sg:GoToState("idle")

                return
            end

            if inst.components.locomotor ~= nil then
                inst.components.locomotor:Stop()
            end

            inst.Physics:Stop()

            local action = inst:GetBufferedAction()
            local targetpos = action ~= nil and action:GetActionPoint() or nil

            if targetpos ~= nil then
                inst:FacePoint(targetpos)
            end

            inst.AnimState:SetMultColour(0, 0, 0, 0)
            inst.DynamicShadow:Enable(false)

            inst.sg.statemem.silhouette = _G.SpawnPrefab("woby_dash_silhouette_fx")
            inst.sg.statemem.silhouette.entity:SetParent(inst.entity)

            inst.AnimState:PlayAnimation("run_pre")

            local fx = _G.SpawnPrefab("woby_dash_shadow_fx")

            fx.AnimState:SetFrame(3)
            fx.Transform:SetPosition(inst.Transform:GetWorldPosition())

            fx.SoundEmitter:PlaySound("meta5/woby/shadow_dash_out")
        end,

        timeline =
        {
            FrameEvent(2, function(inst)
                local x, y, z = inst.Transform:GetWorldPosition()

                local fx = _G.SpawnPrefab("woby_dash_shadow_fx")

                fx.AnimState:PlayAnimation("woby_teleport_fx_small"..tostring(math.random(2)))
                fx.Transform:SetPosition(x, y, z)

                fx:SetFxOwner(inst)

                local theta = inst.Transform:GetRotation() * _G.DEGREES
                local cos_theta = math.cos(theta)
                local sin_theta = math.sin(theta)

                local map = _G.TheWorld.Map
                local pt = _G.Vector3(0, 0, 0)

                local success = false
                local ispassableatpoint = _G.GetActionPassableTestFnAt(x, y, z)

                for i = 7, 12.5, 0.5 do
                    pt.x = x + cos_theta * (i - 0.5)
                    pt.z = z - sin_theta * (i - 0.5)

                    if ispassableatpoint(pt:Get()) then
                        pt.x = x + cos_theta * (i + 0.5)
                        pt.z = z - sin_theta * (i + 0.5)

                        if ispassableatpoint(pt:Get()) then
                            pt.x = x + cos_theta * i
                            pt.z = z - sin_theta * i

                            if not map:IsPointNearHole(pt) then
                                success = true
                                break
                            end
                        end
                    end
                end

                if not success then
                    for i = 6.5, 0.5, -0.5 do
                        pt.x = x + cos_theta * (i - 0.5)
                        pt.z = z - sin_theta * (i - 0.5)

                        if ispassableatpoint(pt:Get()) then
                            pt.x = x + cos_theta * (i + 0.5)
                            pt.z = z - sin_theta * (i + 0.5)

                            if ispassableatpoint(pt:Get()) then
                                pt.x = x + cos_theta * i
                                pt.z = z - sin_theta * i

                                if not map:IsPointNearHole(pt) then
                                    success = true
                                    break
                                end
                            end
                        end
                    end
                end

                inst.Physics:Stop()

                if success then
                    x, y, z = pt:Get()

                    inst.Physics:Teleport(x, y, z)

                    fx = _G.SpawnPrefab("woby_dash_shadow_fx")

                    fx.Transform:SetPosition(x, y, z)
                    fx.SoundEmitter:PlaySound("meta5/woby/shadow_dash_in")

                    if _G.TheWorld.ismastersim then
                        local cooldown = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWDASH.COOLDOWN.NORMAL

                        if inst.components.skilltreeupdater ~= nil then
                            if inst.components.skilltreeupdater:IsActivated("wx78_circuitry_betabuffs_2") then
                                cooldown = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWDASH.COOLDOWN.BETA_CIRCUITS_2
                            end

                            --[[
                            elseif inst.components.skilltreeupdater:IsActivated("wx78_circuitry_betabuffs_1") then
                                cooldown = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWDASH.COOLDOWN.BETA_CIRCUITS_1
                            end
                            ]]--
                        end

                        inst.shadowbot_dash:set(true)

                        inst.shadowbot_dash_cooldown = inst:DoTaskInTime(cooldown, function(inst)
                            inst.shadowbot_dash_cooldown = nil
                            inst.shadowbot_dash:set(false)
                        end)

                        if inst.components.hunger ~= nil then
                            inst.components.hunger:DoDelta(-TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWDASH.HUNGER)
                        end
                    end
                end
            end),

            FrameEvent(6, function(inst)
                inst.sg.statemem.dashing = true
                inst.sg:GoToState("shadowbot_dash_pst", true)
            end),
        },

        onexit = function(inst)
            inst.Physics:Stop()

            inst.AnimState:SetMultColour(1, 1, 1, 1)
            inst.DynamicShadow:Enable(true)

            if inst.sg.statemem.silhouette ~= nil then
                inst.sg.statemem.silhouette:Remove()
            end
        end,
    }
)

AddStategraphState("wilson",
    State{
        name = "shadowbot_dash_pst",
        tags = { "busy", "nopredict" },

        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("run_pst")
        end,

        timeline =
        {
            FrameEvent(6, function(inst)
                inst.sg:RemoveStateTag("busy")
                inst.sg:RemoveStateTag("nopredict")

                inst.sg:AddStateTag("idle")
                inst.sg:AddStateTag("canrotate")

                inst.Physics:Stop()
            end),
        },

        events =
        {
            EventHandler("animover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle")
                end
            end),
        },

        onexit = function(inst)
            inst.Physics:Stop()
            inst.AnimState:SetMultColour(1, 1, 1, 1)
        end,
    }
)

AddStategraphEvent("wilson", EventHandler("equip", function(inst, data)
    local item = data ~= nil and data.item or nil

    if item == nil and inst.components.inventory ~= nil then
        item = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    end

    if IsReturnEquip(item) and not inst.sg:HasStateTag("catching") then
        inst.sg:GoToState("catch_weapon")
    end
end))

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SHADOWBOTDASH, function(inst, action)
    if inst:HasTag("shadowbot") then
        return "shadowbot_dash_pre"
    end
end))

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.CAUTERIZE, function(inst, action)
    if action.target ~= nil and action.target ~= inst and inst.components.talker ~= nil then
        inst.components.talker:Say(_G.GetString(inst, "ANNOUNCE_CAUTERIZE", "OTHER"))
    end

    return "dolongaction"
end))