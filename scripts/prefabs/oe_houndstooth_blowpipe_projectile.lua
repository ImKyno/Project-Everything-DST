local assets =
{
    Asset("ANIM", "anim/explode.zip"),
    Asset("ANIM", "anim/lavaarena_blowdart_attacks.zip"),
}

local prefabs =
{
    "oe_houndstooth_proj_ult_fx",
}

local SUPER_TAIL_ANIMS = { ["tail_5_8"] = 1, ["tail_5_9"] = 0.5 }
local SUPER_TAIL_FADE_FRAMES = 5

local function CreateTrail()
    local fx = CreateEntity()

    fx.entity:AddTransform()
    fx.entity:AddAnimState()

    fx.entity:SetCanSleep(false)
    fx.persists = false

    fx.AnimState:SetBank("lavaarena_blowdart_attacks")
    fx.AnimState:SetBuild("lavaarena_blowdart_attacks")
    fx.AnimState:PlayAnimation(weighted_random_choice(SUPER_TAIL_ANIMS) .. "_large")

    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    fx.AnimState:SetMultColour(1, 1, 1, 1)
    fx.AnimState:SetAddColour(0.8, 0.8, 0.8, 0)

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
        fade = (SUPER_TAIL_FADE_FRAMES - inst._fade:value() + 1) / SUPER_TAIL_FADE_FRAMES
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

    if inst._tailcount > 0 then
        inst._tailcount = inst._tailcount - 1
    end
end

local function OnHit(projectile, owner, attacker, target, hit_targets)
    if projectile.ammo_def ~= nil and projectile.ammo_def.onhit ~= nil and attacker ~= nil and attacker:IsValid() then
        local has_hit_target = false

        if target ~= nil and target:IsValid() then
            has_hit_target = true
            projectile.ammo_def.onhit(projectile, attacker, target)
        elseif hit_targets ~= nil then
            for hit_target in pairs(hit_targets) do
                if hit_target ~= nil and hit_target:IsValid() and hit_target.components.health ~= nil
                and not hit_target.components.health:IsDead() then
                    has_hit_target = true
                    projectile.ammo_def.onhit(projectile, attacker, hit_target)
                end
            end
        end

        if not has_hit_target then
            projectile.ammo_def.onhit(projectile, attacker, nil)
        end
    end

    local x, y, z = projectile.Transform:GetWorldPosition()

    local fx = SpawnPrefab("oe_houndstooth_proj_ult_fx")

    if fx ~= nil then
        fx.Transform:SetPosition(x, y, z)
    end

    projectile:Remove()
end

local function OnUpdateLight(inst, length)
    local time = inst.AnimState:GetCurrentAnimationTime()
    local progress = math.clamp(time / length, 0, 1)

    inst.Light:SetIntensity(Lerp(.7, 0, progress))

    if progress < 1 then
        inst._lighttask = inst:DoTaskInTime(FRAMES, OnUpdateLight, length)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetFalloff(0.7)
    inst.Light:SetIntensity(.7)
    inst.Light:SetRadius(1.3)
    inst.Light:SetColour(237/255, 237/255, 209/255)
    inst.Light:Enable(true)

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("lavaarena_blowdart_attacks")
    inst.AnimState:SetBuild("lavaarena_blowdart_attacks")
    inst.AnimState:PlayAnimation("attack_4_large", true)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetMultColour(1, 1, 1, 1)
    inst.AnimState:SetAddColour(0.8, 0.8, 0.8, 0)

    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("projectile")

    if not TheNet:IsDedicated() then
        inst._tailcount = math.random(3, 5)

        inst:AddComponent("updatelooper")
        inst.components.updatelooper:AddOnUpdateFn(OnUpdateTrail)
    end

    inst._fade = net_tinybyte(inst.GUID, "oe_houndstooth_proj_ult._fade")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:AddComponent("blowpipeprojectile")
    inst.components.blowpipeprojectile:SetExplodes(true)
    inst.components.blowpipeprojectile:SetHitDist(1.7) -- 2
    inst.components.blowpipeprojectile:SetLaunchOffset(Vector3(3, 0, 0))
    inst.components.blowpipeprojectile:SetSpeed(TUNING.OE_HOWLITZER.ULT.SPEED)
    inst.components.blowpipeprojectile:SetRange(TUNING.OE_HOWLITZER.ULT.RANGE)
    inst.components.blowpipeprojectile:SetExplosionRadius(TUNING.OE_HOWLITZER.ULT.EXPLOSION_RADIUS)
    inst.components.blowpipeprojectile:SetOnHitFn(OnHit)
    inst.components.blowpipeprojectile:SetStimuli("explosive")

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
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetFalloff(0.8)
    inst.Light:SetIntensity(.8)
    inst.Light:SetRadius(1.3)
    inst.Light:SetColour(237/255, 237/255, 209/255)
    inst.Light:Enable(true)

    inst.AnimState:SetBank("explode")
    inst.AnimState:SetBuild("explode")
    inst.AnimState:PlayAnimation("small_firecrackers")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetLightOverride(1)
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.SoundEmitter:PlaySound("dontstarve/common/blackpowder_explo")

    local length = inst.AnimState:GetCurrentAnimationLength()
    inst._lighttask = inst:DoTaskInTime(0, OnUpdateLight, length)

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

return Prefab("oe_houndstooth_proj_ult", fn, assets, prefabs),
Prefab("oe_houndstooth_proj_ult_fx", fxfn, assets, prefabs)