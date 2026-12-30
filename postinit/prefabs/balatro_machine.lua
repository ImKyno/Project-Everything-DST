local _G            = GLOBAL
local require       = _G.require
local BALATRO_UTIL  = require("prefabs/balatro_util")
local UpvalueHacker = require("tools/oe_upvaluehacker")

local _EndInteraction
local _SpawnRewards

local balatro_machine_hooked = false

local function EndInteraction(inst, ...)
    local total_score = 0
    local currentgame = inst._currentgame
    local joker = currentgame ~= nil and currentgame.joker or nil

    if joker ~= nil then
        local chips = joker._chips or 0
        local mult  = joker._mult or 1

        total_score = chips * mult
    end

    inst._luck_dice = total_score >= TUNING.OE_ACCESSORIES.LUCK_DICE.SCORE

    return _EndInteraction(inst, ...)
end

local function SpawnRewards(inst, doer, score, loot, ...)
    if inst._luck_dice then
        inst._luck_dice = nil

        _SpawnRewards(inst, doer, score, { "accessory_luck_dice", 1 }, ...)
    end

    return _SpawnRewards(inst, doer, score, loot, ...)
end

local function HookBalatroMachineRewards()
    if balatro_machine_hooked then
        return
    end

    local endinteraction = UpvalueHacker.GetUpvalue(_G.Prefabs.balatro_machine.fn, "EndInteraction")

    if endinteraction == nil then
        return
    end

    local StartRewardsSequence = UpvalueHacker.GetUpvalue(endinteraction, "StartRewardsSequence")

    if StartRewardsSequence == nil then
        return
    end

    local DoDelayedRewards = UpvalueHacker.GetUpvalue(StartRewardsSequence, "DoDelayedRewards")

    if DoDelayedRewards == nil then
        return
    end

    local spawnrewards = UpvalueHacker.GetUpvalue(DoDelayedRewards, "SpawnRewards")

    if spawnrewards == nil then
        return
    end

    _EndInteraction = endinteraction
    _SpawnRewards = spawnrewards

    UpvalueHacker.SetUpvalue(DoDelayedRewards, SpawnRewards, "SpawnRewards")
    UpvalueHacker.SetUpvalue(_G.Prefabs.balatro_machine.fn, EndInteraction, "EndInteraction")

    balatro_machine_hooked = true
end

local function OnCameraFocusActive(params, parent, best_dist_sq)
    _G.TheCamera:SetDistance(TUNING.OE_BALATRO_DECK.TRADE.CAMERA_DISTANCE)
end

local function OnCameraFocusDirty(inst)
    if inst._camerafocus:value() then
        _G.TheFocalPoint.components.focalpoint:StartFocusSource(inst, "balatro_deck_trade", nil,
        TUNING.OE_BALATRO_DECK.TRADE.CAMERA_RANGE_MIN, TUNING.OE_BALATRO_DECK.TRADE.CAMERA_RANGE_MAX, 5, { ActiveFn = OnCameraFocusActive })
    else
        _G.TheFocalPoint.components.focalpoint:StopFocusSource(inst, "balatro_deck_trade")
    end
end

local function EnableCameraFocus(inst, enable)
    if enable ~= inst._camerafocus:value() then
        inst._camerafocus:set(enable)

        if not _G.TheNet:IsDedicated() then
            OnCameraFocusDirty(inst)
        end
    end
end

-- The deck always falls towards who traded it.
local function SetDropTarget(inst, giver)
    if giver ~= nil and giver:IsValid() then
        if inst.components.lootdropper ~= nil then
            inst.components.lootdropper:SetFlingTarget(giver:GetPosition(), 10)
        end
    end
end

local function DropBalatroDeck(inst)
    local item = _G.SpawnPrefab("balatro_deck")

    if item == nil then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:FlingItem(item)
    end

    _G.SpawnPrefab("die_fx").Transform:SetPosition(x, y, z)
end

local function EndDeckTrade(inst, giver)
    inst._deck_trade = nil

    EnableCameraFocus(inst, false)
    BALATRO_UTIL.SetLightMode_Idle(inst)

    if giver ~= nil and giver:IsValid() then
        giver:PushEventImmediate("ms_endbalatrotrade")
    end

    SetDropTarget(inst, giver)
    DropBalatroDeck(inst)

    inst.rewarding = false

    if inst.components.activatable ~= nil then
        inst.components.activatable.inactive = true
    end

    if inst.components.trader ~= nil then
        inst.components.trader:Enable()
    end
end

local function StartDeckTrade(inst, giver)
    inst._deck_trade = true
    inst.rewarding = true

    SetDropTarget(inst, giver)

    if inst.components.activatable ~= nil then
        inst.components.activatable.inactive = false
    end

    if inst.components.trader ~= nil then
        inst.components.trader:Disable()
    end

    if inst.components.talker ~= nil then
        inst.components.talker:ShutUp()
    end

    EnableCameraFocus(inst, true)
    BALATRO_UTIL.SetLightMode_Blink(inst)

    inst.SoundEmitter:PlaySound("balatro/cards/shuffle")

    if giver ~= nil and giver.sg ~= nil and giver:HasTag("player") then
        giver.sg:GoToState("balatrotrade", { target = inst })
    end

    local lines = {}

    for i = 1, #_G.STRINGS.BALATRO.JIMBO_DECK_TRADE do
        table.insert(lines, { strtbl = "JIMBO_DECK_TRADE", strid = i, time = TUNING.OE_BALATRO_DECK.TRADE.LINE_DURATION })
    end

    inst:DoTaskInTime(1, function()
        inst.components.talker:ChatterSequence(lines, function()
            EndDeckTrade(inst, giver)
        end, function()
            inst.sg:GoToState("talk")
        end)
    end)
end

local function AbleToAcceptTest(inst, item, giver)
    if inst.rewarding then
        return false, "BUSY"
    end

    return true
end

local function AcceptTest(inst, item, giver)
    return item.components.deckcontainer ~= nil and item.components.deckcontainer:Count() == TUNING.OE_BALATRO_DECK.TRADE.CARDS
end

local function OnAccept(inst, giver, item)
    StartDeckTrade(inst, giver)
end

local function OnRefuse(inst, giver, item)
    local deckcontainer = item.components.deckcontainer
    local missing = deckcontainer ~= nil and TUNING.OE_BALATRO_DECK.TRADE.CARDS - deckcontainer:Count() or 0

    inst.sg:GoToState("talk")

    if inst.components.talker ~= nil then
        if deckcontainer == nil then
            inst.components.talker:Chatter("JIMBO_DECK_NOT_CARDS")
        elseif missing > 0 then
            inst.components.talker:Chatter("JIMBO_DECK_MISSING", missing)
        else
            inst.components.talker:Chatter("JIMBO_DECK_TOO_MANY")
        end
    end
end

local function BalatroMachinePostInit(inst)
    inst._camerafocus = _G.net_bool(inst.GUID, "balatro_machine._camerafocus", "camerafocusdirty")

    if not _G.TheWorld.ismastersim then
        inst:ListenForEvent("camerafocusdirty", OnCameraFocusDirty)
        inst:DoTaskInTime(0, OnCameraFocusDirty)

        return inst
    end

    HookBalatroMachineRewards()

    if inst.components.trader == nil then
        inst:AddComponent("trader")
    end

    if inst.components.trader ~= nil then
        inst.components.trader:SetAbleToAcceptTest(AbleToAcceptTest)
        inst.components.trader:SetAcceptTest(AcceptTest)
        inst.components.trader:SetOnAccept(OnAccept)
        inst.components.trader:SetOnRefuse(OnRefuse)
    end

    local _OnSave = inst.OnSave

    inst.OnSave = function(inst, data, ...)
        data.deck_trade = inst._deck_trade

        if _OnSave ~= nil then
            return _OnSave(inst, data, ...)
        end
    end

    local _OnLoad = inst.OnLoad

    inst.OnLoad = function(inst, data, ...)
        if _OnLoad ~= nil then
            _OnLoad(inst, data, ...)
        end

        -- The world was closed during the cutscene, the deck is already gone so just drop the reward.
        if data ~= nil and data.deck_trade then
            inst:DoTaskInTime(0, DropBalatroDeck)
        end
    end
end

AddPrefabPostInit("balatro_machine", BalatroMachinePostInit)