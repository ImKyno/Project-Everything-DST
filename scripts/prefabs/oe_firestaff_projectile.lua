local assets =
{
    Asset("ANIM", "anim/fireball_2_fx.zip"),
    Asset("ANIM", "anim/deer_fire_charge.zip"),
}

local prefabs =
{
    "boards",
    "oe_firestaff_projectile_hit_fx",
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

    if data.burn_type then
        if attacker ~= nil and not attacker._controlled_burner then
            attacker._controlled_burner = true
        end
    end

    if attacker ~= nil and attacker.SoundEmitter ~= nil then
        attacker.SoundEmitter:PlaySound(inst.skin_sound or "dontstarve/wilson/fireball_explo")
    end

    if not target:IsValid() then
        return
    elseif target.components.burnable ~= nil and not target.components.burnable:IsBurning() then
        if target.components.freezable ~= nil and target.components.freezable:IsFrozen() then
            target.components.freezable:Unfreeze()
        elseif target.components.fueled == nil
        or (target.components.fueled.fueltype ~= FUELTYPE.BURNABLE
        and target.components.fueled.secondaryfueltype ~= FUELTYPE.BURNABLE) then
            if target.components.burnable.canlight or target.components.combat ~= nil then
                target.components.burnable:Ignite(true, attacker)
            end
        elseif target.components.fueled.accepting then
            -- Cut Grass fuel value is very low, if you're using this to light up campfires,
            -- at least give it some good amount of fire to burn!
            local fuel = SpawnPrefab("boards")

            if fuel ~= nil then
                if fuel.components.fuel ~= nil and fuel.components.fuel.fueltype == FUELTYPE.BURNABLE then
                    target.components.fueled:TakeFuelItem(fuel)
                else
                    fuel:Remove()
                end
            end
        end
    end

    if target.components.freezable ~= nil then
        target.components.freezable:AddColdness(-1)

        if target.components.freezable:IsFrozen() then
            target.components.freezable:Unfreeze()
        end
    end

    if target.components.sleeper ~= nil and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end

    if target.components.combat ~= nil then
        target.components.combat:SuggestTarget(attacker)
    end

    target:PushEvent("attacked", { attacker = attacker, nil, weapon = inst })
end

local function OnHit(inst, attacker, target)
    local data = inst.projectile_data

    local fx = SpawnPrefab(data.fx_prefab)

    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    end

    if data.burn_type then
        if attacker ~= nil and attacker._controlled_burner then
            attacker._controlled_burner = false
        end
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
        inst.Light:SetColour(235/255, 121/255, 12/255)
        inst.Light:Enable(true)

        MakeInventoryPhysics(inst)
        RemovePhysicsColliders(inst)

        inst.AnimState:SetBank(data.bank)
        inst.AnimState:SetBuild(data.build)
        inst.AnimState:PlayAnimation(data.anim, true)

        inst.AnimState:SetAddColour(unpack(data.addcolour))
        inst.AnimState:SetLightOverride(data.lightoverride)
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

        inst.AnimState:SetBank("fireball_fx")
        inst.AnimState:SetBuild("deer_fire_charge")
        inst.AnimState:PlayAnimation("blast")
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

        inst.AnimState:SetAddColour(unpack(data.addcolour))
        inst.AnimState:SetLightOverride(1)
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
        name            = "oe_firestaff_projectile",
        bank            = "fireball_fx",
        build           = "fireball_2_fx",
        anim            = "idle_loop",

        speed           = TUNING.OE_FIRESTAFF.PROJECTILE.SPEED,
        damage          = TUNING.OE_FIRESTAFF.PROJECTILE.DAMAGE,

        sanity          = TUNING.OE_FIRESTAFF.SANITY,
        burn_type       = TUNING.OE_FIRESTAFF.BURN_TYPE,

        lightoverride   = 1,
        addcolour       = { 0.15, 0.05, 0, 0 },
        multcolour      = nil,

        fx_prefab       = "oe_firestaff_projectile_fx",
        prefab_name     = "firestaff",
    },
    {
        name            = "oe_firestaff_projectile_upgraded",
        bank            = "fireball_fx",
        build           = "fireball_2_fx",
        anim            = "idle_loop",

        speed           = TUNING.OE_FIRESTAFF_UPGRADED.PROJECTILE.SPEED,
        damage          = TUNING.OE_FIRESTAFF_UPGRADED.PROJECTILE.DAMAGE,

        sanity          = TUNING.OE_FIRESTAFF_UPGRADED.SANITY,
        burn_type       = TUNING.OE_FIRESTAFF_UPGRADED.BURN_TYPE,

        lightoverride   = 1,
        addcolour       = { 0.15, 0.05, 0, 0 },
        multcolour      = nil,

        fx_prefab       = "oe_firestaff_projectile_fx",
        prefab_name     = "oe_firestaff_upgraded",
    },
}

local projectile_prefabs = {}

for _, data in ipairs(projectiles) do
    table.insert(projectile_prefabs, MakeProjectile(data))
end

local fx_data = projectiles[1]
table.insert(projectile_prefabs, MakeProjectileFX(fx_data))

return unpack(projectile_prefabs)