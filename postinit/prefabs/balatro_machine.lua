local _G            = GLOBAL
local require       = _G.require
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

local function BalatroMachinePostInit(Inst)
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

AddPrefabPostInit("balatro_machine", BalatroMachinePostInit)