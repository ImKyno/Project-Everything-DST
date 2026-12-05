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

AddStategraphEvent("wilson", EventHandler("equip", function(inst, data)
    local item = data ~= nil and data.item or nil

    if item == nil and inst.components.inventory ~= nil then
        item = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    end

    if IsReturnEquip(item) and not inst.sg:HasStateTag("catching") then
        inst.sg:GoToState("catch_weapon")
    end
end))