-- DEPRECATED. Sundered Debuff is now handled in "oe_debuffs_util.lua".
-- Kept in case someone wants to use this for something else.
local assets =
{
    Asset("ANIM", "anim/oe_armor_sunder_fx.zip"),
}

local prefabs =
{
    "oe_debuff_sunder_fx",
    "oe_debuff_sunder_fx_marker",
}

local BIG_TAGS = { "epic", "largecreature" }
local MODIFIER = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DEBUFF_MODIFIER
local DURATION = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DEBUFF_DURATION

local function GetTargetBBSize(inst)
    local x1, y1, x2, y2 = inst.AnimState:GetVisualBB()
    local width, height = x2 - x1, y2 - y1
    local scale = inst.Transform:GetScale()

    return width * scale, height * scale
end

local function OnAttached(inst, target)
    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    if target.components.health ~= nil then
        target.components.health.externalabsorbmodifiers:SetModifier(target, MODIFIER, "oe_debuff_sunder")
    end

    inst._sunder_marker = SpawnPrefab("oe_debuff_sunder_fx_marker")

    if inst._sunder_marker ~= nil then
        inst._sunder_marker.entity:SetParent(target.entity)
        inst._sunder_marker.Transform:SetPosition(0, 0, 0)

        inst._sunder_fx = SpawnPrefab("oe_debuff_sunder_fx")

        if inst._sunder_fx ~= nil then
            local _, height = GetTargetBBSize(target)
            local Y = height
            local offset = target:HasTags(BIG_TAGS) and -5000 or -3000

            if target:HasTags(BIG_TAGS) then
                inst._sunder_fx.Transform:SetScale(1.2, 1.2, 1.2)
            end

            inst._sunder_fx.Follower:FollowSymbol(inst._sunder_marker.GUID, "marker", 0, Y + offset, 0)
            inst._sunder_fx:StartFX()

            inst._sunder_marker:ListenForEvent("onremove", function()
                if inst._sunder_fx ~= nil and inst._sunder_fx:IsValid() then
                    inst._sunder_fx:KillFX()
                end
            end)
        end
    end

    inst:ListenForEvent("death", function()
        inst.components.debuff:Stop()
    end, target)
end

local function OnDetached(inst, target)
    if target.components.health ~= nil then
        target.components.health.externalabsorbmodifiers:RemoveModifier(target, "oe_debuff_sunder")
    end

    if inst._sunder_fx ~= nil and inst._sunder_fx:IsValid() then
        inst._sunder_fx:KillFX(inst._sunder_marker)
    elseif inst._sunder_marker ~= nil and inst._sunder_marker:IsValid() then
        inst._sunder_marker:Remove()
    end
end

local function OnTimerDone(inst, data)
    if data.name == "oe_debuff_sunder" then
        inst.components.debuff:Stop()
    end
end

local function fn()
    local inst = CreateEntity()

    if not TheWorld.ismastersim then 
        return
    end
    
    inst.entity:AddTransform()
    inst.entity:Hide()
  
    inst.persists = false

    inst:AddTag("CLASSIFIED")

    inst:AddComponent("debuff")
    inst.components.debuff:SetAttachedFn(OnAttached)
    inst.components.debuff:SetDetachedFn(OnDetached)
    inst.components.debuff.keepondespawn = true

    inst:AddComponent("timer")
    inst.components.timer:StartTimer("oe_debuff_sunder", DURATION)
    
    inst:ListenForEvent("timerdone", OnTimerDone)
    
    return inst
end

local function StartFX(inst)
    if inst.killed then
        return
    end

    inst.killed = false

    inst.AnimState:PlayAnimation("pre")
    inst.AnimState:PushAnimation("loop", true)
end

local function KillFX(inst, marker)
    if inst.killed then
        return
    end

    inst.killed = true

    inst.AnimState:PlayAnimation("pst")

    local duration = inst.AnimState:GetCurrentAnimationLength()
    inst:DoTaskInTime(duration, function()
        if marker ~= nil then
            marker:Remove()
        end

        inst:Remove()
    end)
end

local function fxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("oe_armor_sunder_fx")
    inst.AnimState:SetBuild("oe_armor_sunder_fx")

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.StartFX = StartFX
    inst.KillFX = KillFX

    return inst
end

local function markerfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("oe_armor_sunder_fx")
    inst.AnimState:SetBuild("oe_armor_sunder_fx")
    inst.AnimState:PlayAnimation("marker", false)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    return inst
end

return Prefab("oe_debuff_sunder", fn, nil, prefabs),
Prefab("oe_debuff_sunder_fx", fxfn, assets, prefabs),
Prefab("oe_debuff_sunder_fx_marker", markerfn, assets, prefabs)