local assets =
{
    Asset("ANIM", "anim/lavaarena_hit_sparks_fx.zip"),
    Asset("ANIM", "anim/lavaarena_blowdart_attacks.zip"),
}

local prefabs =
{
    "oe_blowpipe_ruins_proj_ult_fx",
}

local function PlayImpactAnim(proxy)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.Transform:SetFromProxy(proxy.GUID)

    inst.entity:SetCanSleep(false)
    inst.persists = false

    inst.AnimState:SetBank("hits_sparks")
    inst.AnimState:SetBuild("lavaarena_hit_sparks_fx")
    inst.AnimState:PlayAnimation("hit_3")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function CreateTrail()
    local fx = CreateEntity()

    fx.entity:AddTransform()
    fx.entity:AddAnimState()

    fx.entity:SetCanSleep(false)
    fx.persists = false

    fx.AnimState:SetBank("lavaarena_blowdart_attacks")
    fx.AnimState:SetBuild("lavaarena_blowdart_attacks")
    fx.AnimState:PlayAnimation("tail_1")

    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)

    fx:AddTag("FX")
    fx:AddTag("NOBLOCK")
    fx:AddTag("NOCLICK")

    fx:ListenForEvent("animover", fx.Remove)

    fx.OnLoad = fx.Remove

    return fx
end

local function OnUpdateTrail(inst)
    local fade = 1

    if not inst.entity:IsVisible() then
        fade = 0
    elseif inst._fade ~= nil then
        fade = (5 - inst._fade:value() + 1) / 5
    end

    if fade <= 0 then
        return
    end

    local fx = CreateTrail()

    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx.Transform:SetRotation(inst.Transform:GetRotation())

    if fade < 1 then
        fx.AnimState:SetTime(fade * fx.AnimState:GetCurrentAnimationLength())
    end
end

local function OnHit(projectile, owner, attacker, target, hit_targets)
    local x, y, z = projectile.Transform:GetWorldPosition()

    local fx = SpawnPrefab("oe_blowpipe_ruins_proj_ult_fx")

    if fx ~= nil then
        fx.Transform:SetPosition(x, y, z)
    end

    projectile:Remove()
end

local function OnMiss(projectile, owner, attacker)
    projectile.Physics:Stop()
    projectile:DoTaskInTime(0, projectile.Remove)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("lavaarena_blowdart_attacks")
    inst.AnimState:SetBuild("lavaarena_blowdart_attacks")
    inst.AnimState:PlayAnimation("attack_3", true)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetAddColour(1, .75, 0, 1)

    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("projectile")

    if not TheNet:IsDedicated() then
        inst:AddComponent("updatelooper")
        inst.components.updatelooper:AddOnUpdateFn(OnUpdateTrail)
    end

    inst.projectiledelay = TUNING.OE_BLOWPIPE_RUINS.ULT.DELAY

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:AddComponent("blowpipeprojectile")
    inst.components.blowpipeprojectile:SetHitDist(1.3) -- 2
    inst.components.blowpipeprojectile:SetLaunchOffset(Vector3(2, 0, 0))
    inst.components.blowpipeprojectile:SetSpeed(TUNING.OE_BLOWPIPE_RUINS.ULT.SPEED)
    inst.components.blowpipeprojectile:SetRange(TUNING.OE_BLOWPIPE_RUINS.ULT.RANGE)
    inst.components.blowpipeprojectile:SetOnHitFn(OnHit)
    inst.components.blowpipeprojectile:SetOnMissFn(OnMiss)
    inst.components.blowpipeprojectile:SetStimuli("strong")

    inst:DoTaskInTime(0, function(inst)
        if inst.SoundEmitter ~= nil then
            inst.SoundEmitter:PlaySound("dontstarve/common/lava_arena/blow_dart")
        end
    end)

    inst.OnLoad = inst.Remove

    return inst
end

local function fxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    if not TheNet:IsDedicated() then
        inst:DoTaskInTime(0, PlayImpactAnim)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:DoTaskInTime(0.5, inst.Remove)

    return inst
end

return Prefab("oe_blowpipe_ruins_proj_ult", fn, assets, prefabs),
Prefab("oe_blowpipe_ruins_proj_ult_fx", fxfn, assets, prefabs)