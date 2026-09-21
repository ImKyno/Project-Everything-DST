local BRWDebuffsUtil = require("prefabs/oe_debuffs_util")

local assets =
{
    Asset("ANIM", "anim/oe_iceball_2_fx.zip"),
    Asset("ANIM", "anim/deer_ice_charge.zip"),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

local prefabs =
{
    "oe_icestaff_projectile_hit_fx",
}

local function CreateTrail(bank, build, lightoverride, addcolour, multcolour)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.entity:SetCanSleep(false)
    inst.persists = false

    MakeInventoryPhysics(inst)
    inst.Physics:ClearCollisionMask()

    inst.AnimState:SetBank(bank)
    inst.AnimState:SetBuild(build)
    inst.AnimState:PlayAnimation("disappear")

    if addcolour ~= nil then
        inst.AnimState:SetAddColour(unpack(addcolour))
    end

    if multcolour ~= nil then
        inst.AnimState:SetMultColour(unpack(multcolour))
    end

    if lightoverride > 0 then
        inst.AnimState:SetLightOverride(lightoverride)
    end

    inst.AnimState:SetFinalOffset(-1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

local function OnUpdateTrail(inst, bank, build, speed, lightoverride, addcolour, multcolour, fx_prefab, trail_fx)
    local x, y, z = inst.Transform:GetWorldPosition()

    for trail, _ in pairs(trail_fx) do
        trail:ForceFacePoint(x, y, z)
    end

    if inst.entity:IsVisible() then
        local trail = CreateTrail(bank, build, lightoverride, addcolour, multcolour)
        local rotation = inst.Transform:GetRotation()

        trail.Transform:SetRotation(rotation)
        rotation = rotation * DEGREES

        local offset_angle = math.random() * 2 * PI
        local offset_radius = math.random() * 0.2 + 0.2
        local horizontal_offset = math.cos(offset_angle) * offset_radius
        local vertical_offset = math.sin(offset_angle) * offset_radius

        local tx = x + math.sin(rotation) * horizontal_offset
        local ty = y + vertical_offset
        local tz = z + math.cos(rotation) * horizontal_offset

        trail.Transform:SetPosition(tx, ty, tz)
        trail.Physics:SetMotorVel(speed * (0.2 + math.random() * 0.3), 0, 0)

        trail_fx[trail] = true

        inst:ListenForEvent("onremove", function()
            trail_fx[trail] = nil
        end, trail)

        trail:ListenForEvent("onremove", function()
            trail.Transform:SetRotation(trail.Transform:GetRotation() + math.random() * 30 - 15)
        end, inst)
    end
end

local function OnAttack(inst, attacker, target, skipsanity)
    local data = inst.projectile_data

    if not skipsanity and attacker ~= nil then
        if attacker.components.staffsanity then
            attacker.components.staffsanity:DoCastingDelta(data.sanity)
        elseif attacker.components.sanity ~= nil then
            attacker.components.sanity:DoDelta(data.sanity)
        end
    end

    if attacker ~= nil and attacker.SoundEmitter ~= nil then
        attacker.SoundEmitter:PlaySound(inst.skin_sound or "dontstarve/characters/walter/slingshot/freeze")
    end

    if data.freezes then
        if target.components.burnable ~= nil then
            if target.components.burnable:IsBurning() then
                target.components.burnable:Extinguish()
            elseif target.components.burnable:IsSmoldering() then
                target.components.burnable:SmotherSmolder()
            end
        end

        if target.components.combat ~= nil then
            target.components.combat:SuggestTarget(attacker)
        end

        if target.sg ~= nil and not target.sg:HasStateTag("frozen") then
            target:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
        end

        if target.components.freezable ~= nil and target:IsValid() then
            target.components.freezable:AddColdness(inst.icestaff_coldness or 1)
            target.components.freezable:SpawnShatterFX()
        end
    else
        if target.components.combat ~= nil then
            target.components.combat:SuggestTarget(attacker)
        end

        if target.components.freezable ~= nil and target:IsValid() then
            target.components.freezable:SpawnShatterFX()
        end

        target:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
    end

    if data.chilled and target:IsValid() then
        BRWDebuffsUtil.Chilled_Apply(target, data.chilled_stacks, data.chilled_damage)
    end

    if target.components.sleeper ~= nil and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end

    if target.SoundEmitter ~= nil then
        target.SoundEmitter:PlaySound("oe_sounds/common/debuffs/frozen/start")
    end
end

local function OnHit(inst, attacker, target)
    local data = inst.projectile_data

    local fx = SpawnPrefab(data.fx_prefab)

    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    end

    inst:Remove()
end

local function OnMiss(inst, attacker, target)
    inst:Remove()
end

local function MakeProjectile(data)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddLight()
        inst.entity:AddNetwork()

        inst.Light:SetFalloff(0.8)
        inst.Light:SetIntensity(0.8)
        inst.Light:SetRadius(1.3)
        inst.Light:SetColour(80/255, 110/255, 180/255)
        inst.Light:Enable(true)

        MakeInventoryPhysics(inst)
        RemovePhysicsColliders(inst)

        inst.AnimState:SetBank(data.bank)
        inst.AnimState:SetBuild(data.build)
        inst.AnimState:PlayAnimation(data.anim, true)

        if data.addcolour ~= nil then
            inst.AnimState:SetAddColour(unpack(data.addcolour))
        end

        if data.multcolour ~= nil then
            inst.AnimState:SetMultColour(unpack(data.multcolour))
        end

        if data.lightoverride > 0 then
            inst.AnimState:SetLightOverride(data.lightoverride)
        end

        inst.AnimState:SetFinalOffset(-1)

        inst:AddTag("NOBLOCK")
        inst:AddTag("NOCLICK")
        inst:AddTag("projectile")
        inst:AddTag("rangedlighter")

        if not TheNet:IsDedicated() then
            inst:AddComponent("updatelooper")

            local trail_fx = {}

            inst.components.updatelooper:AddOnUpdateFn(function(inst, dt)
                OnUpdateTrail(inst, data.bank, data.build, data.speed, data.lightoverride, data.addcolour, data.multcolour, data.fx_prefab, trail_fx)
            end)
        end

        inst:SetPrefabNameOverride(data.prefab_name)

        inst.projectile_data = data

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        inst:AddComponent("weapon")
        inst.components.weapon:SetDamage(data.damage)
        inst.components.weapon:SetOnAttack(OnAttack)

        inst:AddComponent("projectile")
        inst.components.projectile:SetSpeed(data.speed)
        inst.components.projectile:SetHitDist(0.5)
        inst.components.projectile:SetOnHitFn(OnHit)
        inst.components.projectile:SetOnMissFn(OnMiss)
        inst.components.projectile.has_damage_set = true

        inst.OnLoad = inst.Remove

        return inst
    end

    return Prefab(data.name, fn, assets, data.prefabs)
end

local function MakeProjectileFX(data)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        inst.AnimState:SetBank("iceball_fx")
        inst.AnimState:SetBuild("deer_ice_charge")
        inst.AnimState:PlayAnimation("blast")
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

        if data.fx_addcolour ~= nil then
            inst.AnimState:SetAddColour(unpack(data.fx_addcolour))
        end

        if data.fx_multcolour ~= nil then
            inst.AnimState:SetMultColour(unpack(data.fx_multcolour))
        end

        if data.fx_lightoverride > 0 then
            inst.AnimState:SetLightOverride(data.fx_lightoverride)
        end

        inst.AnimState:SetFinalOffset(-1)

        inst:AddTag("FX")
        inst:AddTag("NOBLOCK")
        inst:AddTag("NOCLICK")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        inst:ListenForEvent("animover", inst.Remove)

        return inst
    end

    return Prefab(data.fx_prefab, fn, assets)
end

local projectiles =
{
    {
        name             = "oe_icestaff_projectile",
        bank             = "oe_iceball_fx",
        build            = "oe_iceball_2_fx",
        anim             = "idle_loop",

        speed            = TUNING.OE_ICESTAFF.PROJECTILE.SPEED,
        damage           = TUNING.OE_ICESTAFF.PROJECTILE.DAMAGE,
        sanity           = TUNING.OE_ICESTAFF.SANITY,

        freezes          = true,
        chilled          = false,

        lightoverride    = 1,
        addcolour        = nil,
        multcolour       = nil, -- { 0.35, 0.40, 0.60, 1 }

        fx_prefab        = "icestaff_projectile_fx",
        fx_lightoverride = 1,
        fx_addcolour     = nil,
        fx_multcolour    = nil,

        prefab_name      = "icestaff",
    },
    {
        name             = "oe_icestaff_projectile_2",
        bank             = "oe_iceball_fx",
        build            = "oe_iceball_2_fx",
        anim             = "idle_loop",

        speed            = TUNING.OE_ICESTAFF.PROJECTILE.SPEED,
        damage           = TUNING.OE_ICESTAFF.PROJECTILE.DAMAGE,
        sanity           = TUNING.OE_ICESTAFF.SANITY,

        freezes          = true,
        chilled          = true,
        chilled_damage   = false,
        chilled_stacks   = 1,

        lightoverride    = 1,
        addcolour        = nil,
        multcolour       = nil,

        fx_prefab        = "oe_icestaff_projectile_fx",
        fx_lightoverride = 1,
        fx_addcolour     = nil,
        fx_multcolour    = nil,

        prefab_name      = "icestaff",
    },
    {
        name             = "oe_icestaff_projectile_3",
        bank             = "oe_iceball_fx",
        build            = "oe_iceball_2_fx",
        anim             = "idle_loop",

        speed            = TUNING.OE_ICESTAFF.PROJECTILE.SPEED,
        damage           = TUNING.OE_ICESTAFF.PROJECTILE.DAMAGE,
        sanity           = TUNING.OE_ICESTAFF.SANITY,

        freezes          = true,
        chilled          = true,
        chilled_damage   = true,
        chilled_stacks   = 1,

        lightoverride    = 1,
        addcolour        = nil,
        multcolour       = nil,

        fx_prefab        = "oe_icestaff_projectile_fx",
        fx_lightoverride = 1,
        fx_addcolour     = nil,
        fx_multcolour    = nil,

        prefab_name      = "icestaff",
    },
    {
        name             = "oe_icestaff_projectile_upgraded",

        bank             = "oe_iceball_fx",
        build            = "oe_iceball_2_fx",
        anim             = "idle_loop",

        speed            = TUNING.OE_ICESTAFF_UPGRADED.PROJECTILE.SPEED,
        damage           = TUNING.OE_ICESTAFF_UPGRADED.PROJECTILE.DAMAGE,
        sanity           = TUNING.OE_ICESTAFF_UPGRADED.SANITY,

        freezes          = false,
        chilled          = true,
        chilled_damage   = true,
        chilled_stacks   = nil,

        lightoverride    = 1,
        addcolour        = nil,
        multcolour       = nil,

        fx_prefab        = "oe_icestaff_projectile_fx",
        fx_lightoverride = 1,
        fx_addcolour     = nil,
        fx_multcolour    = nil,

        prefab_name      = "oe_icestaff_upgraded",
    },
}

local projectile_prefabs = {}

for _, data in ipairs(projectiles) do
    table.insert(projectile_prefabs, MakeProjectile(data))
end

local fx_data = projectiles[1]
table.insert(projectile_prefabs, MakeProjectileFX(fx_data))

return unpack(projectile_prefabs)