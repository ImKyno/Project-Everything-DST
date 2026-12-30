local assets =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
}

local assets_cauterize =
{
    Asset("ANIM", "anim/halloween_embers.zip"),
}

local function GetScaleFromSize(target)
    if target:HasTag("smallcreature") then
        return 1.4
    elseif target:HasTag("largecreature") then
        return 3
    end

    return 2
end

local function StartFX(inst, target, parent)
    local scale = GetScaleFromSize(target)

    inst.entity:SetParent((parent or target).entity)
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

local function MakeBleedingFX(name, colour)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        inst.AnimState:SetBank("balatro_deck_fx")
        inst.AnimState:SetBuild("balatro_deck_fx")
        inst.AnimState:PlayAnimation("bleed_1", true)

        inst.AnimState:SetMultColour(colour, colour, colour, 1)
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

    return Prefab(name, fn, assets)
end

local function cauterizefn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("halloween_embers")
    inst.AnimState:SetBuild("halloween_embers")
    inst.AnimState:PlayAnimation("puff_1")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetScale(0.7, 0.7, 0.7)
    inst.AnimState:SetFinalOffset(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

return MakeBleedingFX("debuff_bleeding_fx", 1),
MakeBleedingFX("debuff_hemorrhage_fx", 0.45),
Prefab("cauterize_fx", cauterizefn, assets_cauterize)