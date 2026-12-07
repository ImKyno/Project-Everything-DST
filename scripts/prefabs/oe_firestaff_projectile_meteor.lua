local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/antlion_sinkhole.zip"),
    Asset("ANIM", "anim/lavaarena_fire_fx.zip"),
    Asset("ANIM", "anim/lavaarena_firestaff_meteor.zip"),
}

local prefabs =
{
    "firestaff_projectile_meteor_impact",
    "firestaff_projectile_meteor_shadow",
    "firestaff_projectile_meteor_splash",
    "firestaff_projectile_meteor_crater",
    "firestaff_projectile_meteor_light",

    "deer_fire_circle",
    "meteorwarning",
    "splash_green_large",
    "wave_med",
}

local DAMAGE = TUNING.OE_FIRESTAFF_UPGRADED.ULT.DAMAGE
local RADIUS = TUNING.OE_FIRESTAFF_UPGRADED.ULT.RADIUS

local METEOR_GROUND_FX_FADE_TIME = 5.8
local METEOR_CRATER_FADE_INTERVAL = METEOR_GROUND_FX_FADE_TIME / 64
local METEOR_CRATER_CHECK_RADIUS = 4

local METEOR_LIGHT_INTENSITY = 0.9
local METEOR_LIGHT_RADIUS = 5.0
local METEOR_LIGHT_FALLOFF = 0.7
local METEOR_LIGHT_GROW_TIME = 0.15
local METEOR_LIGHT_FADE_TIME = 1.5
local METEOR_LIGHT_START_RADIUS = 0.5

local MAGMA_POOL_RADIUS = 3.6
local MAGMA_POOL_DURATION = 5
local MAGMA_POOL_INTERVAL = 1

local HEAT_HEATROCK_WARMUP_RATE = 8
local HEAT_HEATROCK_WARMUP_INTERVAL = 0.1

local SMASHABLE_WORK_ACTIONS =
{
    CHOP   = true,
    DIG    = true,
    HAMMER = true,
    MINE   = true,
}

local SMASHABLE_TAGS =
{
    "_combat",
    "_inventoryitem",
    "NPC_workable",
}

for k, v in pairs(SMASHABLE_WORK_ACTIONS) do
    table.insert(SMASHABLE_TAGS, k.."_workable")
end

local NON_SMASHABLE_TAGS =
{
    "INLIMBO",
    "playerghost",
    "meteor_protection",
}

local IMPACT_CANT_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "companion" }
local IMPACT_CANT_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }

local function OnStartFade(inst)
    if not inst:IsValid() or inst._fading then
        return
    end

    inst._fading = true
    inst._fadestart = GetTime()

    inst.Light:SetRadius(METEOR_LIGHT_RADIUS)
    inst.Light:SetIntensity(METEOR_LIGHT_INTENSITY)
end

local function OnCraterFadeDirty(inst)
    local alpha = (64 - inst._fade:value()) / 65
    inst.AnimState:OverrideMultColour(1, 1, 1, alpha)
end

local function UpdateCraterFade(inst)
    if inst._fade:value() < 63 then
        inst._fade:set_local(inst._fade:value() + 1)
        OnCraterFadeDirty(inst)
    elseif TheWorld.ismastersim then
        inst:Remove()
    else
        inst.AnimState:OverrideMultColour(1, 1, 1, 0)
    end
end

-- Ughhh SpawnAttackWaves is not letting me spawn the damn waves!!!
local function SpawnMeteorWaves(inst)
    local position = inst:GetPosition()

    local numWaves = 10
    local totalAngle = 360
    local waveSpeed = 4
    local wavePrefab = "wave_med"
    local spawnRadius = 1.5
    local idleTime = 2

    local startAngle = math.random(-180, 180)
    local anglePerWave = totalAngle / numWaves

    for i = 0, numWaves - 1 do
        local angle = startAngle + i * anglePerWave
        local offset_direction = Vector3(math.cos(angle * DEGREES), 0, -math.sin(angle * DEGREES)):Normalize()

        local wavepos = position + offset_direction * spawnRadius
        local wave = SpawnPrefab(wavePrefab)

        if wave ~= nil then
            wave.Transform:SetPosition(wavepos:Get())
            wave.Transform:SetRotation(angle)
            wave.Transform:SetScale(1.5, 1.5, 1.5) -- BIIIIG WAVE! Ah, T.K. Baha would be proud!

            wave.idle_time = idleTime

            if wave.Physics ~= nil then
                wave.Physics:SetMotorVel(waveSpeed, 0, 0)
            end
        end
    end
end

local function GetHeatRockMaximumTemperature(target)
    return GetLocalTemperature(target) + 60
end

local function WarmupHeatRock(target)
    if target == nil or not target:IsValid() or target.prefab ~= "heatrock" or target.components.temperature == nil then
        return true
    end

    local current_temperature = target.components.temperature:GetCurrent()
    local maximum_temperature = GetHeatRockMaximumTemperature(target)

    if current_temperature >= maximum_temperature then
        target.components.temperature:SetTemperature(maximum_temperature)

        return true
    end

    local temperature_delta = HEAT_HEATROCK_WARMUP_RATE * HEAT_HEATROCK_WARMUP_INTERVAL

    target.components.temperature:SetTemperature(math.min(maximum_temperature, current_temperature + temperature_delta))

    return false
end

local function StartHeatRockWarmup(target)
    if target == nil or not target:IsValid() or target.prefab ~= "heatrock" or target.components.temperature == nil then
        return
    end

    if target._firestaff_heating_task ~= nil then
        return
    end

    target._firestaff_heating_task = target:DoPeriodicTask(HEAT_HEATROCK_WARMUP_INTERVAL, function(rock)
        if not rock:IsValid() then
            if rock._firestaff_heating_task ~= nil then
                rock._firestaff_heating_task:Cancel()
                rock._firestaff_heating_task = nil
            end

            return
        end

        if WarmupHeatRock(rock) then
            if rock._firestaff_heating_task ~= nil then
                rock._firestaff_heating_task:Cancel()
                rock._firestaff_heating_task = nil
            end
        end
    end)
end

local function WarmupHeatRockInsideInventory(item, checked)
    if item == nil or not item:IsValid() or checked[item] then
        return
    end

    checked[item] = true

    if item.prefab == "heatrock" then
        StartHeatRockWarmup(item)
        return
    end

    if item.components.inventory ~= nil then
        local inventory = item.components.inventory

        if inventory.itemslots ~= nil then
            for _, slotitem in pairs(inventory.itemslots) do
                if slotitem ~= nil then
                    WarmupHeatRockInsideInventory(slotitem, checked)
                end
            end
        end

        if inventory.equipslots ~= nil then
            for _, equipitem in pairs(inventory.equipslots) do
                if equipitem ~= nil then
                    WarmupHeatRockInsideInventory(equipitem, checked)
                end
            end
        end
    end

    if item.components.container ~= nil then
        local container = item.components.container

        if container.slots ~= nil then
            for _, slotitem in pairs(container.slots) do
                if slotitem ~= nil then
                    WarmupHeatRockInsideInventory(slotitem, checked)
                end
            end
        end
    end
end

local function WarmupInventoryHeatRocks(target)
    if target == nil or not target:IsValid() then
        return
    end

    local checked = {}

    if target.components.inventory ~= nil then
        local inventory = target.components.inventory

        if inventory.itemslots ~= nil then
            for _, item in pairs(inventory.itemslots) do
                if item ~= nil then
                    WarmupHeatRockInsideInventory(item, checked)
                end
            end
        end

        if inventory.equipslots ~= nil then
            for _, item in pairs(inventory.equipslots) do
                if item ~= nil then
                    WarmupHeatRockInsideInventory(item, checked)
                end
            end
        end
    end

    if target.components.container ~= nil then
        local container = target.components.container

        if container.slots ~= nil then
            for _, item in pairs(container.slots) do
                if item ~= nil then
                    WarmupHeatRockInsideInventory(item, checked)
                end
            end
        end
    end
end

local function DoBurn(target, caster, burn_type, burn_source)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.freezable ~= nil then
        target.components.freezable:AddColdness(-1)

        if target.components.freezable:IsFrozen() then
            target.components.freezable:Unfreeze()
        end
    end

    if target.components.burnable ~= nil then
        if not target.components.burnable:IsBurning() then
            if target.components.freezable ~= nil and target.components.freezable:IsFrozen() then
                target.components.freezable:Unfreeze()
            elseif target.components.burnable.canlight or target.components.combat ~= nil then
                target.components.burnable:Ignite(true, burn_source)
            end
        else
            target.components.burnable:ExtendBurning()
        end
    end

    if target.components.sleeper ~= nil and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end

    if target.components.combat ~= nil then
        target.components.combat:SuggestTarget(caster)
    end
end

local function DoMagmaPoolTick(pool)
    if not pool:IsValid() then
        return
    end

    local x, y, z = pool.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, MAGMA_POOL_RADIUS, nil, IMPACT_CANT_TAGS)

    for _, ent in ipairs(ents) do
        ent:DoTaskInTime(0, DoBurn, pool.caster, pool.burn_type, pool)
    end
end

local function SpawnMagmaPool(inst)
    local pool = SpawnPrefab("deer_fire_circle")

    if pool == nil then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    pool.Transform:SetPosition(x, 0, z)

    pool.caster = inst.caster
    pool.burn_type = inst.staff ~= nil and inst.staff.burn_type or false

    if pool.caster ~= nil and pool.caster:HasTag("controlled_burner") then
        pool._controlled_burner = true
    elseif pool.burn_type then
        pool._controlled_burner = true
    end

    pool:DoTaskInTime(0.5, DoMagmaPoolTick, 0.15)

    pool:DoTaskInTime(MAGMA_POOL_DURATION, function(pool)
        if pool:IsValid() then
            if pool.KillFX ~= nil then
                pool:KillFX()
            else
                pool:Remove()
            end
        end
    end)
end

local function TossLaunch(inst, launcher, basespeed, startheight)
    local x0, y0, z0 = launcher.Transform:GetWorldPosition()
    local x1, y1, z1 = inst.Transform:GetWorldPosition()

    local dx, dz = x1 - x0, z1 - z0
    local dsq = dx * dx + dz * dz
    local angle

    if dsq > 0 then
        local dist = math.sqrt(dsq)
        angle = math.atan2(dz / dist, dx / dist) + (math.random() * 20 - 10) * DEGREES
    else
        angle = TWOPI * math.random()
    end

    local sina, cosa = math.sin(angle), math.cos(angle)
    local speed = basespeed + math.random()

    inst.Physics:Teleport(x1, startheight, z1)
    inst.Physics:SetVel(cosa * speed, speed * 5 + math.random() * 2, sina * speed)
end

local function SetTarget(inst, target)
    if target == nil or not target:IsValid() then
        inst:Remove()

        return
    end

    inst.Transform:SetPosition(target:GetPosition():Get())

    local scale = target:HasTag("minion") and 0.5 or (target:HasTag("largecreature") and 1.3 or 0.8)
    inst.AnimState:SetScale(scale, scale)
end

local function IsIgnoredTarget(target, ignore_prefabs, ignore_tags)
    if ignore_prefabs ~= nil then
        for _, prefab in ipairs(ignore_prefabs) do
            if target.prefab == prefab then
                return true
            end
        end
    end

    if ignore_tags ~= nil then
        for _, tag in ipairs(ignore_tags) do
            if target:HasTag(tag) then
                return true
            end
        end
    end

    return false
end

local function CanWorkTarget(inst, target)
    if target == nil or not target:IsValid() or target:IsInLimbo() then
        return false
    end

    local ult = TUNING.OE_FIRESTAFF_UPGRADED.ULT

    if IsIgnoredTarget(target, ult.WORKABLE_IGNORE_PREFABS, ult.WORKABLE_IGNORE_TAGS) then
        return false
    end

    return true
end

local function CanDamageTarget(inst, target)
    if target == nil or not target:IsValid() or target:IsInLimbo() then
        return false
    end

    local ult = TUNING.OE_FIRESTAFF_UPGRADED.ULT

    if IsIgnoredTarget(target, ult.COMBAT_IGNORE_PREFABS, ult.COMBAT_IGNORE_TAGS) then
        return false
    end

    for _, tag in ipairs(IMPACT_CANT_TAGS) do
        if target:HasTag(tag) then
            return false
        end
    end

    local is_player = target:HasTag("player")
    local is_caster = inst.caster ~= nil and target == inst.caster

    -- Players don't receive damage if PVP is off, caster always does.
    if is_player and not TheNet:GetPVPEnabled() and not is_caster then
        return false
    end

    if TheNet:GetPVPEnabled() then
        for _, tag in ipairs(IMPACT_CANT_TAGS_PVP) do
            if target:HasTag(tag) then
                return false
            end
        end
    end

    if is_caster then
        return true
    end

    if inst.caster ~= nil and OEIsEntityAlly(target, inst.caster) then
        return false
    end

    return true
end

local function CanAffectItem(inst, ent)
    if ent == nil or not ent:IsValid() or ent.components.inventoryitem == nil then
        return
    end

    if ent.Physics == nil or ent.components.inventoryitem.nobounce then
        return
    end

    DeactivateInventoryItemBeforeLaunch(ent)

    if ent.components.container ~= nil then
        ent.components.container:DropEverything()

        TossLaunch(ent, inst, 1.2, 0.1)

        return
    end

    if ent.components.mine ~= nil then
        if not ent.components.mine.inactive then
            ent.components.mine:Deactivate()
        end

        TossLaunch(ent, inst, 1.2, 0.1)

        return
    end

    TossLaunch(ent, inst, 1.2, 0.1)
end

local function HasNearbyMeteorCrater(x, y, z)
    local craters = TheSim:FindEntities(x, y, z, METEOR_CRATER_CHECK_RADIUS, { "meteor_crater" }, { "INLIMBO", "antlion_sinkhole" })
    return #craters > 0
end

local function OnRemoveMeteorWarning(inst)
    if inst.meteorwarning ~= nil then
        if inst.meteorwarning:IsValid() then
            inst.meteorwarning:Remove()
        end

        inst.meteorwarning = nil
    end
end

local function OnImpact(inst)
    if not inst:IsValid() then
        return
    end

    OnRemoveMeteorWarning(inst)

    local x, y, z = inst.Transform:GetWorldPosition()

    if TheWorld.Map:IsOceanTileAtPoint(x, y, z) then
        local splash = SpawnPrefab("splash_green_large")

        if splash ~= nil then
            splash.Transform:SetPosition(x, 0, z)
        end

        SpawnMeteorWaves(inst)

        return
    end

    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/impacts/lava_arena/meteor_strike")
    end

    local fx = SpawnPrefab("firestaff_projectile_meteor_impact")

    if fx ~= nil then
        fx.Transform:SetPosition(x, y, z)
    end

    ShakeAllCameras(CAMERASHAKE.FULL, 0.7, 0.02, 0.5, inst, 40)

    if not inst:IsOnValidGround() then
        return
    end

    SpawnMagmaPool(inst)

    if not HasNearbyMeteorCrater(x, 0, z) then
        local sinkhole = SpawnPrefab("firestaff_projectile_meteor_crater")

        if sinkhole ~= nil then
            sinkhole.Transform:SetPosition(x, 0, z)
        end
    end

    local ents = TheSim:FindEntities(x, y, z, RADIUS, nil, NON_SMASHABLE_TAGS, SMASHABLE_TAGS)

    for _, ent in ipairs(ents) do
        if ent:IsValid() and not ent:IsInLimbo() then
            if ent.components.workable ~= nil and CanWorkTarget(inst, ent) and ent.components.workable:CanBeWorked()
            and not (ent.sg ~= nil and ent.sg:HasStateTag("busy")) then
                local work_action = ent.components.workable:GetWorkAction()

                if (work_action == nil and ent:HasTag("NPC_workable"))
                or (work_action ~= nil and SMASHABLE_WORK_ACTIONS[work_action.id]) then
                    if work_action ~= ACTIONS.DIG or (ent.components.spawner == nil and ent.components.childspawner == nil) then
                        ent.components.workable:WorkedBy(inst, 20)
                    end
                end
            end

            if ent.components.combat ~= nil and CanDamageTarget(inst, ent) then
                local attacker = inst.caster ~= nil and inst.caster:IsValid() and inst.caster or inst
                local critweapon = inst.staff ~= nil and inst.staff:IsValid() and inst.staff or inst
                local critmult = attacker.components ~= nil and attacker.components.combat ~= nil
                and OEDebuffsDefs.CritDamage_ApplyUltDamageMult(attacker, ent, critweapon, 1, nil, nil) or 1

                ent.components.combat:GetAttacked(attacker, DAMAGE * critmult, inst)

                local hitfx = SpawnPrefab("firestaff_projectile_meteor_splash")

                if hitfx ~= nil then
                    hitfx:SetTarget(ent)
                end
            end

            if ent.components.inventoryitem ~= nil then
                CanAffectItem(inst, ent)

                if ent.prefab == "heatrock" then
                    StartHeatRockWarmup(ent)
                end

                WarmupInventoryHeatRocks(ent)
            end
        end
    end
end

local function meteorfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.Transform:SetScale(1.2, 1.2, 1.2)

    inst.AnimState:SetBank("lavaarena_firestaff_meteor")
    inst.AnimState:SetBuild("lavaarena_firestaff_meteor")
    inst.AnimState:PlayAnimation("crash")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.caster = nil
    inst.staff = nil
    inst.ignoreplanardefense = true

    inst.meteorwarning = SpawnPrefab("meteorwarning")
    inst.meteorwarning.entity:SetParent(inst.entity)
    inst.meteorwarning.Transform:SetPosition(0, 0, 0)

    inst.meteorlight = SpawnPrefab("firestaff_projectile_meteor_light")
    inst.meteorlight.entity:SetParent(inst.entity)
    inst.meteorlight.Transform:SetPosition(0, 0, 0)

    inst:ListenForEvent("animover", function(inst)
        if not inst:IsValid() then
            return
        end

        local x, y, z = inst.Transform:GetWorldPosition()

        if inst.meteorlight ~= nil then
            if inst.meteorlight:IsValid() then
                inst.meteorlight.entity:SetParent(nil)
                inst.meteorlight.Transform:SetPosition(x, y, z)
                inst.meteorlight:OnStartFade()
            end

            inst.meteorlight = nil
        end

        OnImpact(inst)

        inst:Remove()
    end)

    inst.OnLoad = inst.Remove

    return inst
end

local function impactfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("lavaarena_fire_fx")
    inst.AnimState:SetBuild("lavaarena_fire_fx")
    inst.AnimState:PlayAnimation("firestaff_ult")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.SoundEmitter:PlaySound("dontstarve/impacts/lava_arena/meteor_strike")

    local x, y, z = inst.Transform:GetWorldPosition()

    local base = SpawnPrefab("firestaff_projectile_meteor_shadow")
    base.Transform:SetPosition(x, y, z)

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

local function shadowfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("lavaarena_fire_fx")
    inst.AnimState:SetBuild("lavaarena_fire_fx")
    inst.AnimState:PlayAnimation("firestaff_ult_projection")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(3)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

local function splashfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("lavaarena_fire_fx")
    inst.AnimState:SetBuild("lavaarena_fire_fx")
    inst.AnimState:PlayAnimation("firestaff_ult_hit")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.SetTarget = SetTarget

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

local function craterfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.Transform:SetEightFaced()

    inst.AnimState:SetBank("sinkhole")
    inst.AnimState:SetBuild("antlion_sinkhole")
    inst.AnimState:PlayAnimation("idle", true)

    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(4)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")
    inst:AddTag("meteor_crater")
    inst:AddTag("antlion_sinkhole_blocker")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst._fade = net_smallbyte(inst.GUID, "firestaff_projectile_meteor_crater._fade", "fadedirty")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:DoPeriodicTask(METEOR_CRATER_FADE_INTERVAL, UpdateCraterFade, math.random())
        inst:ListenForEvent("fadedirty", OnCraterFadeDirty)

        inst._fade:set_local(0)
        OnCraterFadeDirty(inst)

        return inst
    end

    inst.persists = false

    inst:DoPeriodicTask(METEOR_CRATER_FADE_INTERVAL, UpdateCraterFade, math.max(0, METEOR_CRATER_FADE_INTERVAL - math.random()))

    inst._fade:set(0)
    OnCraterFadeDirty(inst)

    inst.OnLoad = inst.Remove

    return inst
end

local function poolfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.SpawnMagmaPool = function(inst, caster, staff)
        inst.caster = caster
        inst.staff = staff

        SpawnMagmaPool(inst)
    end

    inst.persists = false

    inst.OnLoad = inst.Remove

    return inst
end

local function lightfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetFalloff(METEOR_LIGHT_FALLOFF)
    inst.Light:SetIntensity(0)
    inst.Light:SetRadius(METEOR_LIGHT_START_RADIUS)
    inst.Light:SetColour(1, 0.35, 0.05)
    inst.Light:Enable(true)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    inst:SetPrefabNameOverride("firestaff_projectile_meteor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst._starttime = GetTime()
    inst._fading = false

    local function UpdateLight(inst)
        if not inst:IsValid() then
            return
        end

        local elapsed = GetTime() - inst._starttime

        if not inst._fading and elapsed < METEOR_LIGHT_GROW_TIME then
            local progress = math.clamp(elapsed / METEOR_LIGHT_GROW_TIME, 0, 1)

            progress = 1 - (1 - progress) * (1 - progress)

            inst.Light:SetRadius(Lerp(METEOR_LIGHT_START_RADIUS, METEOR_LIGHT_RADIUS, progress))
            inst.Light:SetIntensity(Lerp(0, METEOR_LIGHT_INTENSITY, progress))

            inst:DoTaskInTime(FRAMES, UpdateLight)

            return
        end

        if not inst._fading then
            inst.Light:SetRadius(METEOR_LIGHT_RADIUS)
            inst.Light:SetIntensity(METEOR_LIGHT_INTENSITY)

            inst:DoTaskInTime(FRAMES, UpdateLight)

            return
        end

        local fade_elapsed = GetTime() - inst._fadestart
        local progress = math.clamp(fade_elapsed / METEOR_LIGHT_FADE_TIME, 0, 1)

        inst.Light:SetRadius(METEOR_LIGHT_RADIUS)
        inst.Light:SetIntensity(Lerp(METEOR_LIGHT_INTENSITY, 0, progress))

        if progress >= 1 then
            inst.Light:Enable(false)
            inst:Remove()
            return
        end

        inst:DoTaskInTime(FRAMES, UpdateLight)
    end

    inst.OnStartFade = OnStartFade

    inst:DoTaskInTime(0, UpdateLight)

    inst.OnLoad = inst.Remove

    return inst
end

return Prefab("firestaff_projectile_meteor", meteorfn, assets, prefabs),
Prefab("firestaff_projectile_meteor_impact", impactfn, assets, prefabs),
Prefab("firestaff_projectile_meteor_shadow", shadowfn, assets, prefabs),
Prefab("firestaff_projectile_meteor_splash", splashfn, assets, prefabs),
Prefab("firestaff_projectile_meteor_crater", craterfn, assets, prefabs),
Prefab("firestaff_projectile_meteor_pool",   poolfn,   assets, prefabs),
Prefab("firestaff_projectile_meteor_light",  lightfn,  assets, prefabs)