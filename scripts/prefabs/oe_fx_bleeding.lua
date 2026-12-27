local assets =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
}

local function GetScaleFromSize(target)
    if target:HasTag("smallcreature") then
        return 0.7
    elseif target:HasTag("largecreature") then
        return 1.5
    end

    return 1
end

local function StartFX(inst, target)
    local scale = GetScaleFromSize(target)

    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    inst.AnimState:SetScale(scale, scale, scale)
end

local function SetFXLevel(inst, level)
    if inst._level ~= level then
        inst._level = level

        inst.AnimState:PlayAnimation("bleed_"..math.clamp(level, 1, 3), true)
        inst.AnimState:SetFrame(math.random(inst.AnimState:GetCurrentAnimationNumFrames()) - 1)
    end
end

local function KillFX(inst)
    inst:Remove()
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("balatro_deck_fx")
    inst.AnimState:SetBuild("balatro_deck_fx")
    inst.AnimState:PlayAnimation("bleed_1", true)

    inst.AnimState:SetFinalOffset(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._level = 1

    inst.StartFX = StartFX
    inst.SetFXLevel = SetFXLevel
    inst.KillFX = KillFX

    inst.persists = false

    return inst
end

return Prefab("debuff_bleeding_fx", fn, assets)