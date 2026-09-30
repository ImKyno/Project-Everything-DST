
local easing = require("easing")

local assets =
{
    Asset("ANIM", "anim/wx78_taser_blast_fx.zip"),
    Asset("SOUND", "sound/chess.fsb"),
}

local FX_SCALE = 1.25
local RADIUS = 2.5 - 0.5
local PADDING = 3
local HIT_DURATION = 18 * FRAMES

local AOE_MUST_TAGS = { "_combat" }
local AOE_NO_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "wall", "companion", "player" }
local AOE_NO_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }

local function ShowBase(inst)
    local fx = CreateEntity()

    fx.entity:AddTransform()
    fx.entity:AddAnimState()

    fx.AnimState:SetBank("wx78_taser_blast_fx")
    fx.AnimState:SetBuild("wx78_taser_blast_fx")
    fx.AnimState:PlayAnimation("crackle_projection")

    fx.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    fx.AnimState:SetLightOverride(1)
    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    fx.AnimState:SetLayer(LAYER_BACKGROUND)
    fx.AnimState:SetSortOrder(3)
    fx.AnimState:SetScale(FX_SCALE, FX_SCALE)

    fx:AddTag("FX")
    fx:AddTag("NOCLICK")

    fx.persists = false

    fx.entity:SetParent(inst.entity)

    fx:ListenForEvent("animover", fx.Remove)

    return fx
end

local function Base_PostUpdate_Client(fx)
    local parent = fx.entity:GetParent()

    if parent ~= nil then
        fx.AnimState:SetFrame(parent.AnimState:GetCurrentAnimationFrame())
    end

    fx:RemoveComponent("updatelooper")
end

local function ShowBase_Client(inst)
    local fx = ShowBase(inst)

    fx:AddComponent("updatelooper")
    fx.components.updatelooper:AddPostUpdateFn(Base_PostUpdate_Client)
end

local function CanHitTarget(inst, target)
    if target == nil or not target:IsValid() or target == inst.caster then
        return false
    end

    local combat = inst.caster ~= nil and inst.caster:IsValid() and inst.caster.components.combat or inst.components.combat

    if combat == nil then
        return false
    end

    if not target.entity:IsVisible() then
        return false
    end

    if not combat:CanTarget(target) then
        return false
    end

    return true
end

local function FindAOETargetsAtXZ(inst, x, z, radius, fn)
    local caster = inst.caster

    if caster == nil or not caster:IsValid() then
        return
    end

    local combat = caster.components.combat

    if combat == nil then
        return
    end

    local AOE_TARGET = combat.target
    local CANT_TAGS = TheNet:GetPVPEnabled() and AOE_NO_TAGS_PVP or AOE_NO_TAGS

    for _, v in ipairs(TheSim:FindEntities(x, 0, z, radius, AOE_MUST_TAGS, CANT_TAGS)) do
        if v ~= caster and v ~= inst and v.entity:IsVisible() and combat:CanTarget(v)
        and (v == AOE_TARGET or (v.components.combat ~= nil and v.components.combat:TargetIs(caster))
        or not v.components.combat:IsAlly(caster, v)) then
            fn(v, caster)
        end
    end
end

local function DoHit(inst, target, combat)
    if not CanHitTarget(inst, target) then
        return
    end

    if inst.targets[target] then
        return
    end

    local x, _, z = inst.Transform:GetWorldPosition()
    local range = RADIUS + target:GetPhysicsRadius(0)

    if target:GetDistanceSqToPoint(x, 0, z) >= range * range then
        return
    end

    inst.targets[target] = true

    local damage = inst.bishop_damage or TUNING.BISHOP_DAMAGE
    local stimuli = inst.bishop_stimuli or "electric"
    local caster = combat.inst

    local oldproc = caster._bishophead_proc
    local olddamage = combat.defaultdamage

    caster._bishophead_proc = true

    if IsEntityElectricImmune(target) then
        combat:SetDefaultDamage(damage * TUNING.BISHOP_INSULATED_DAMAGE_MULT)
    else
        combat:SetDefaultDamage(damage)
    end

    combat:DoAttack(target, nil, nil, stimuli)
    combat:SetDefaultDamage(olddamage)

    caster._bishophead_proc = oldproc

    target:PushEventImmediate("electrocute", { attacker = caster, stimuli = stimuli, numforks = 0 })
end

local function OnUpdate(inst, dt)
    if not inst._soundplayed then
        inst._soundplayed = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/bishop/shotexplo")
    end

    if dt > 0 then
        inst.fadet = inst.fadet + dt
        inst.fadeflicker = (inst.fadeflicker + 1) % 4
    end

    local light = easing.inQuad(inst.fadet, 0.4, -0.4, HIT_DURATION)

    inst.Light:SetIntensity(inst.fadeflicker < 2 and light or light * 0.65)

    local caster = inst.caster

    if caster == nil or not caster:IsValid() then
        return
    end

    local combat = caster.components.combat

    if combat == nil then
        return
    end

    combat.ignorehitrange = true

    local x, _, z = inst.Transform:GetWorldPosition()

    FindAOETargetsAtXZ(inst, x, z, RADIUS + PADDING, function(v)
        DoHit(inst, v, combat)
    end)

    combat.ignorehitrange = false
end

local function DisableHits(inst)
    if inst.components.updatelooper ~= nil then
        inst.components.updatelooper:RemoveOnUpdateFn(OnUpdate)
    end

    inst.Light:Enable(false)

    inst.targets = nil
end

local function KeepTargetFn(inst)
    return false
end

local function SetupCaster(inst, caster)
    inst.caster = caster

    inst:SetPrefabNameOverride(caster.prefab)

    if not inst._soundplayed then
        inst._soundplayed = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/bishop/shotexplo")
    end

    if inst.targets ~= nil then
        OnUpdate(inst, 0)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetRadius(0.5)
    inst.Light:SetIntensity(0.4)
    inst.Light:SetFalloff(0.625)
    inst.Light:SetColour(255/255, 255/255, 236/255)

    inst.AnimState:SetBuild("wx78_taser_blast_fx")
    inst.AnimState:SetBank("wx78_taser_blast_fx")
    inst.AnimState:PlayAnimation("crackle_hit")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetLightOverride(1)
    inst.AnimState:SetScale(FX_SCALE, FX_SCALE)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst:AddComponent("updatelooper")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.components.updatelooper:AddPostUpdateFn(ShowBase_Client)

        return inst
    end

    if not TheNet:IsDedicated() then
        ShowBase(inst)
    end

    inst.components.updatelooper:AddOnUpdateFn(OnUpdate)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(TUNING.BISHOP_DAMAGE)
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)
    inst.components.combat.ignorehitrange = true

    inst.targets = {}
    inst.fadet = 0
    inst.fadeflicker = 0
    inst.bishop_damage = TUNING.BISHOP_DAMAGE
    inst.bishop_stimuli = "electric"
    inst.SetupCaster = SetupCaster

    inst:DoTaskInTime(HIT_DURATION, DisableHits)
    inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength() + 2 * FRAMES, inst.Remove)

    inst.persists = false

    return inst
end

return Prefab("bishophead_charge", fn, assets)