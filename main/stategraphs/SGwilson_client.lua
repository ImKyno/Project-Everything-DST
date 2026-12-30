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

AddStategraphState("wilson_client",
    State{
        name = "shadowbot_dash_pre",
        tags = { "busy" },

        server_states =
        {
            "shadowbot_dash_pre",
            "shadowbot_dash",
            "shadowbot_dash_pst",
        },

        onenter = function(inst)
            if inst.components.locomotor ~= nil then
                inst.components.locomotor:Stop()
            end

            inst.AnimState:PlayAnimation("run_pre")

            inst:PerformPreviewBufferedAction()
            inst.sg:SetTimeout(2)
        end,

        onupdate = function(inst)
            if inst.sg:ServerStateMatches() then
                if inst.entity:FlattenMovementPrediction() then
                    inst.sg:GoToState("idle", "noanim")
                end

            elseif inst.bufferedaction == nil then
                inst.AnimState:PlayAnimation("run_pst")
                inst.sg:GoToState("idle", true)
            end
        end,

        ontimeout = function(inst)
            inst:ClearBufferedAction()

            inst.AnimState:PlayAnimation("run_pst")
            inst.sg:GoToState("idle", true)
        end,
    }
)

AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SHADOWBOTDASH, function(inst, action)
    if inst:HasTag("shadowbot") then
        return "shadowbot_dash_pre"
    end
end))

AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.CAUTERIZE, "dolongaction"))