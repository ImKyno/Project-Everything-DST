local easing = require("easing")

local assets =
{
    Asset("ANIM", "anim/wagdrone_projectile.zip"),
}

local RADIUS = 2
local PADDING = 3

local DAMAGE = TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.DAMAGE
local DAMAGE_MULT = TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.DAMAGE_MULT

local AOE_MUST_TAGS = { "_combat" }
local AOE_NO_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "wall", "companion", "player" }
local AOE_NO_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }

local REGISTERED_TARGET_TAGS

local function FindAllyTargets(x, z, radius)
    if REGISTERED_TARGET_TAGS == nil then
        REGISTERED_TARGET_TAGS = TheSim:RegisterFindTags(AOE_MUST_TAGS, TheNet:GetPVPEnabled() and AOE_NO_TAGS_PVP or AOE_NO_TAGS)
    end

    return TheSim:FindEntities_Registered(x, 0, z, radius, REGISTERED_TARGET_TAGS)
end

local function FxPostUpdate(fx)
    fx.AnimState:SetFrame(fx.entity:GetParent().AnimState:GetCurrentAnimationFrame())
    fx:RemoveComponent("updatelooper")
end

local function OnShowBase(inst)
    if not inst.showbase:value() then
        return
    end

    local fx = CreateEntity()

    fx.entity:AddTransform()
    fx.entity:AddAnimState()

    fx.AnimState:SetBank("wagdrone_projectile")
    fx.AnimState:SetBuild("wagdrone_projectile")
    fx.AnimState:PlayAnimation("crackle_projection")

    fx.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    fx.AnimState:SetLayer(LAYER_BACKGROUND)
    fx.AnimState:SetLightOverride(1)
    fx.AnimState:SetSortOrder(3)

    fx:AddTag("FX")
    fx:AddTag("NOCLICK")

    fx.persists = false

    fx.entity:SetParent(inst.entity)

    fx:ListenForEvent("animover", fx.Remove)

    if not TheWorld.ismastersim then
        if inst.AnimState:IsCurrentAnimation("crackle_hit") then
            fx.AnimState:SetFrame(inst.AnimState:GetCurrentAnimationFrame())
        else
            fx:AddComponent("updatelooper")
            fx.components.updatelooper:AddPostUpdateFn(FxPostUpdate)
        end
    end
end

local function DisableHits(inst, OnUpdate)
    inst.showbase:set_local(false)

    if inst.components.updatelooper ~= nil then
        inst.components.updatelooper:RemoveOnUpdateFn(OnUpdate)
    end

    inst.Light:Enable(false)
end

local function IsValidAllyTarget(inst, target)
    if target == nil then
        return false
    end

    if target:IsInLimbo() then
        return false
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return false
    end

    if target.components.combat == nil then
        return false
    end

    if inst.components.combat ~= nil and not inst.components.combat:CanTarget(target) then
        return false
    end

    local weapon = inst.weapon

    if weapon ~= nil and weapon:IsValid() then
        local leader = weapon.components.follower ~= nil and weapon.components.follower:GetLeader() or nil

        if leader ~= nil then
            if target == leader then
                return false
            end

            if leader.components.combat ~= nil and leader.components.combat:IsAlly(target) then
                return false
            end
        end

        if target == weapon then
            return false
        end

        if weapon.components.combat ~= nil and weapon.components.combat:IsAlly(target) then
            return false
        end
    end

    return true
end

local function OnUpdate(inst, dt)
    local hitduration = 18 * FRAMES

    local x, y, z = inst.Transform:GetWorldPosition()

    if inst.targets == nil then
        if y < 0.1 then
            inst.Physics:Stop()
            inst.Physics:Teleport(x, 0, z)
            inst.Physics:SetActive(false)

            inst.AnimState:PlayAnimation("crackle_hit")

            if inst._launchtime == nil or inst._launchtime + 0.5 <= GetTime() then
                inst.SoundEmitter:PlaySound("rifts5/wagdrone_flying/electro_ball_explode")
            end

            inst:DoTaskInTime(hitduration, DisableHits, OnUpdate)
            inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength() + 2 * FRAMES, inst.Remove)

            inst.showbase:set(true)

            if not TheNet:IsDedicated() then
                OnShowBase(inst)
            end

            inst.targets = {}

            inst.fadet = 0
            inst.fadeflicker = 0

            inst.Light:SetRadius(0.5)
            inst.Light:SetFalloff(0.625)
        else
            local k = math.max(0, 5 - y)

            k = easing.outQuad(k, 0, 1, 5)

            inst.Light:SetRadius(0.5 - k * 0.1)
            inst.Light:SetFalloff(0.5 + k * 0.35)
            inst.Light:SetIntensity(0.8 + k * 0.15)

            return
        end
    end

    if dt > 0 then
        inst.fadet = inst.fadet + dt
        inst.fadeflicker = (inst.fadeflicker + 1) % 4
    end

    local light = easing.inQuad(inst.fadet, 0.4, -0.4, hitduration)

    inst.Light:SetIntensity(inst.fadeflicker < 2 and light or light * 0.65)

    for _, v in ipairs(FindAllyTargets(x, z, RADIUS + PADDING)) do
        if inst.targets[v] == nil and IsValidAllyTarget(inst, v) then
            local range = RADIUS + v:GetPhysicsRadius(0)

            if v:GetDistanceSqToPoint(x, 0, z) < range * range then
                if IsEntityElectricImmune(v) then
                    inst.components.combat:SetDefaultDamage(inst.damage * inst.insulated_dmg_mult)
                    inst.components.combat:DoAttack(v, nil, nil, "electric")
                    inst.components.combat:SetDefaultDamage(inst.damage)
                else
                    inst.components.combat:DoAttack(v, nil, nil, "electric")
                end

                v:PushEventImmediate("electrocute")

                inst.targets[v] = true

                if inst._OnAttackedTarget ~= nil then
                    inst:_OnAttackedTarget(v)
                end
            end
        end
    end
end

local function Launch(inst, x, y, z)
    inst.Follower:StopFollowing()
    inst.entity:SetParent(nil)

    inst.Physics:SetActive(true)
    inst.Physics:Teleport(x, y, z)
    inst.Physics:SetMotorVel(0, -15, 0)

    inst.AnimState:SetScale(1, 1)

    inst.Light:Enable(true)

    if inst.components.updatelooper ~= nil then
        inst.components.updatelooper:AddOnUpdateFn(OnUpdate)
    end

    inst.SoundEmitter:KillSound("charging")
    inst.SoundEmitter:PlaySound("rifts5/wagdrone_flying/electro_ball_explode")

    inst._launchtime = GetTime()
end

local function AttachTo(inst, parent)
    inst.weapon = parent
    inst.entity:SetParent(parent.entity)

    inst.Physics:SetActive(false)
    inst.Follower:FollowSymbol(parent.GUID, "light")

    inst.SoundEmitter:PlaySound("rifts5/wagdrone_rolling/beamlp_a", "charging")
end

local function KeepTargetFn(inst)
    return false
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddPhysics()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Physics:SetMass(1)
    inst.Physics:SetSphere(0.5)

    inst.Light:SetRadius(0.5)
    inst.Light:SetIntensity(0.8)
    inst.Light:SetFalloff(0.5)
    inst.Light:SetColour(255/255, 255/255, 236/255)
    inst.Light:Enable(false)

    inst.AnimState:SetScale(0.65, 0.65)

    inst.AnimState:SetBuild("wagdrone_projectile")
    inst.AnimState:SetBank("wagdrone_projectile")
    inst.AnimState:PlayAnimation("projectile_loop", true)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetLightOverride(1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst.showbase = net_bool(inst.GUID, "wagdroneally_projectile.showbase", "showbasedirty")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:ListenForEvent("showbasedirty", OnShowBase)

        return inst
    end

    inst:AddComponent("updatelooper")

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(DAMAGE)
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)
    inst.components.combat.ignorehitrange = true

    inst.AttachTo = AttachTo
    inst.Launch = Launch

    inst.damage = DAMAGE
    inst.insulated_dmg_mult = DAMAGE_MULT

    inst.persists = false

    return inst
end

return Prefab("wagdroneally_projectile", fn, assets)