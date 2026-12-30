local SPEED_KEY = "balatro_deck_fleetfootwork"

local function OnAttached(inst, target)
    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    inst:ListenForEvent("death", function()
        inst.components.debuff:Stop()
    end, target)

    if target.components.playerspeedmult ~= nil then
        target.components.playerspeedmult:SetSpeedMult(SPEED_KEY, TUNING.OE_BALATRO_DECK.RANKS.SPEED_MULT)
    end
end

local function OnExtended(inst, target)
    if inst.components.timer ~= nil then
        inst.components.timer:StopTimer("buffover")
        inst.components.timer:StartTimer("buffover", TUNING.OE_BALATRO_DECK.RANKS.SPEED_DURATION)
    end
end

local function OnDetached(inst, target)
    if target ~= nil and target:IsValid() and target.components.playerspeedmult ~= nil then
        target.components.playerspeedmult:RemoveSpeedMult(SPEED_KEY)
    end

    inst:Remove()
end

local function OnTimerDone(inst, data)
    if data ~= nil and data.name == "buffover" then
        inst.components.debuff:Stop()
    end
end

local function fn()
    local inst = CreateEntity()

    if not TheWorld.ismastersim then
        inst:DoTaskInTime(0, inst.Remove)

        return inst
    end

    inst.entity:AddTransform()
    inst.entity:Hide()

    inst:AddTag("CLASSIFIED")

    inst.persists = false

    inst:AddComponent("debuff")
    inst.components.debuff:SetAttachedFn(OnAttached)
    inst.components.debuff:SetExtendedFn(OnExtended)
    inst.components.debuff:SetDetachedFn(OnDetached)
    inst.components.debuff.keepondespawn = true

    inst:AddComponent("timer")
    inst.components.timer:StartTimer("buffover", TUNING.OE_BALATRO_DECK.RANKS.SPEED_DURATION)

    inst:ListenForEvent("timerdone", OnTimerDone)

    return inst
end

return Prefab("balatro_deck_fleetfootwork_buff", fn)