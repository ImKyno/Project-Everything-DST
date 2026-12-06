local SpDamageUtil = require("components/spdamageutil")
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/blowpipe.zip"),
    Asset("ANIM", "anim/blowpipeammo.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local AOE_RADIUS_PADDING       = 3
local AOE_TARGET_MUST_TAGS     = { "_combat", "_health" }
local AOE_TARGET_CANT_TAGS     = { "INLIMBO", "notarget", "noattack", "flight", "invisible", "playerghost", "companion", "player", "wall" }
local AOE_TARGET_CANT_TAGS_PVP = { "INLIMBO", "notarget", "noattack", "flight", "invisible", "playerghost" }

local function HasValidCombatTarget(ent)
    if ent == nil or not ent:IsValid() or ent.components.combat == nil then
        return false
    end

    local current_target = ent.components.combat.target

    return current_target ~= nil and current_target:IsValid()
    and current_target.components.health ~= nil and not current_target.components.health:IsDead()
end

local function DoAOECallback(inst, x, z, radius, cb, attacker, target)
    local combat = attacker and attacker.components.combat or nil

    if combat == nil then
        return
    end

    for i, v in ipairs(TheSim:FindEntities(x, 0, z, radius + AOE_RADIUS_PADDING, AOE_TARGET_MUST_TAGS, TheNet:GetPVPEnabled()
    and AOE_TARGET_CANT_TAGS_PVP or AOE_TARGET_CANT_TAGS)) do
        if v ~= target and combat:CanTarget(v) and v.components.combat:CanBeAttacked(attacker) and not combat:IsAlly(v) then
            local range = radius + v:GetPhysicsRadius(0)

            if v:GetDistanceSqToPoint(x, 0, z) < range * range then
                cb(inst, attacker, v)
            end
        end
    end
end

local function DoAOEDamage(inst, attacker, target, damage, radius)
    local combat = attacker ~= nil and attacker.components.combat or nil

    if combat ~= nil and target ~= nil then
        local x, y, z = target.Transform:GetWorldPosition()

        local _ignorehitrange = combat.ignorehitrange
        combat.ignorehitrange = true

        for i, v in ipairs(TheSim:FindEntities(x, y, z, radius + AOE_RADIUS_PADDING, AOE_TARGET_MUST_TAGS, TheNet:GetPVPEnabled()
        and AOE_TARGET_CANT_TAGS_PVP or AOE_TARGET_CANT_TAGS)) do
            if v ~= target and combat:CanTarget(v) and v.components.combat:CanBeAttacked(attacker) and not combat:IsAlly(v) then
                local range = radius + v:GetPhysicsRadius(0)

                if v:GetDistanceSqToPoint(x, y, z) < range * range then
                    local spdmg = SpDamageUtil.CollectSpDamage(inst)

                    local stimuli = inst.ammo_def ~= nil and inst.ammo_def.stimuli
                    or inst.components.blowpipeprojectile ~= nil and inst.components.blowpipeprojectile.stimuli
                    or inst.components.projectile ~= nil and inst.components.projectile.stimuli

                    v.components.combat:GetAttacked(attacker, damage, inst, stimuli, spdmg)
                end
            end
        end

        combat.ignorehitrange = _ignorehitrange
    end
end

local function OnNoAggro(attacker, target)
    local targets_target = target.components.combat ~= nil and target.components.combat.target or nil

    return targets_target ~= nil and targets_target:IsValid() and targets_target ~= attacker and attacker ~= nil
    and attacker:IsValid() and (GetTime() - target.components.combat.lastwasattackedbytargettime) < 4
    and (targets_target.components.health ~= nil and not targets_target.components.health:IsDead())
end

local function OnImpact(inst, attacker, target)
    if not inst.noimpactfx and target ~= nil and target:IsValid() then
        local impactfx_prefab

        if inst.fired_weapon ~= nil and inst.fired_weapon:IsValid() then
            impactfx_prefab = inst.fired_weapon.impactfx
        end

        if impactfx_prefab == nil and inst.ammo_def ~= nil then
            impactfx_prefab = inst.ammo_def.impactfx
        end

        impactfx_prefab = impactfx_prefab or "impact"

        local impactfx = SpawnPrefab(impactfx_prefab)

        if impactfx ~= nil then
            impactfx.Transform:SetPosition(target.Transform:GetWorldPosition())
        end
    end
end

local function OnAttack(inst, attacker, target)
    if target ~= nil and target:IsValid() and attacker ~= nil and attacker:IsValid() then
        if inst.ammo_def ~= nil and inst.ammo_def.onhit ~= nil then
            inst.ammo_def.onhit(inst, attacker, target)
        end

        OnImpact(inst, attacker, target)
    end
end

local function OnPreHit(inst, attacker, target)
    if inst.ammo_def ~= nil and inst.ammo_def.onprehit ~= nil then
        inst.ammo_def.onprehit(inst, attacker, target)
    end

    if target ~= nil and target:IsValid() and target.components.combat ~= nil and OnNoAggro(attacker, target) then
        target.components.combat:SetShouldAvoidAggro(attacker)
    end
end

local function OnHit(inst, attacker, target)
    if target ~= nil and target:IsValid() and target.components.combat ~= nil then
        target.components.combat:RemoveShouldAvoidAggro(attacker)
    end

    inst:Remove()
end

local function OnMiss(inst, owner, target)
    inst:Remove()
end

local function OnThrown(inst, owner, target, attacker)
    inst.fired_weapon = owner

    if inst.ammo_def ~= nil and inst.ammo_def.onlaunch ~= nil then
        inst.ammo_def.onlaunch(inst, owner, target, attacker)
    end

    if not target:HasTag("CLASSIFIED") then
        return
    end

    inst._attacker = attacker

    local x, y, z = inst.Transform:GetWorldPosition()

    inst._last_x = x
    inst._last_y = y
    inst._last_z = z

    inst.components.projectile:SetHitDist(.7)
    inst.components.updatelooper:AddOnWallUpdateFn(OnUpdateSkillshot)
end

local function OnUpdateSkillshot(inst)
    if not (inst.components.projectile.owner and inst:IsValid()) then
        return
    end

    local attacker = inst._attacker

    if not (attacker ~= nil and attacker.components.combat ~= nil and attacker:IsValid()) then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    for i, v in ipairs(TheSim:FindEntities(x, 0, z, 4, AOE_TARGET_MUST_TAGS, TheNet:GetPVPEnabled()
    and AOE_TARGET_CANT_TAGS_PVP or AOE_TARGET_CANT_TAGS)) do
        local range = v:GetPhysicsRadius(.5) + inst.components.projectile.hitdist

        if v:GetDistanceSqToPoint(x, y, z) < range * range and attacker.components.combat:CanTarget(v)
        and v.components.combat:CanBeAttacked(attacker) and not attacker.components.combat:IsAlly(v) then
            inst.components.projectile:Hit(v)
            break
        end
    end
end

-- Sundering Darts
-- I would make them ignore armor but that would make Howlitzer useless...?
-- Now they will apply a debuff that makes the target take increased damage from all sources.
local function OnHitDartsSundering(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        if target.SoundEmitter ~= nil then
            target.SoundEmitter:PlaySound("dontstarve/characters/walter/slingshot/stinger")
        end

        if target:IsValid() then
            OEDebuffsDefs.Sunder_Apply(target)

            target:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
        end
    end
end

-- Fire Darts
local function OnHitDartsFire(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        if target.SoundEmitter ~= nil then
            target.SoundEmitter:PlaySound("dontstarve/wilson/blowdart_impact_fire")
        end

        if inst.ammo_def ~= nil and inst.ammo_def.burn_type then
            if attacker ~= nil and not attacker._controlled_burner then
                attacker._controlled_burner = true
            end
        end

        if target:IsValid() then
            if target.components.burnable ~= nil then
                target.components.burnable:Ignite(nil, attacker)
            end

            if target.components.freezable ~= nil then
                target.components.freezable:Unfreeze()
            end

            if target.components.health ~= nil then
                target.components.health:DoFireDamage(0, attacker)
            end

            if target.components.combat ~= nil then
                target.components.combat:SuggestTarget(attacker)
            end

            target:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
        end
    end
end

-- Sleep Darts
local function OnHitDartsSleep(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        if target.SoundEmitter ~= nil then
            target.SoundEmitter:PlaySound("dontstarve/wilson/blowdart_impact_sleep")
        end

        local SLEEPINESS = TUNING.OE_BLOWPIPEAMMO.SLEEP.SLEEPINESS
        local SLEEP_TIME = TUNING.OE_BLOWPIPEAMMO.SLEEP.SLEEP_TIME

        if target:IsValid() then
            if target.components.sleeper ~= nil then
                target.components.sleeper:AddSleepiness(SLEEPINESS, SLEEP_TIME, inst)
            elseif target.components.grogginess ~= nil then
                target.components.grogginess:AddGrogginess(SLEEPINESS, SLEEP_TIME)
            end

            target:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
        end
    end
end

-- Electric Darts
local function OnHitDartsElectric(inst, attacker, target)
    SpawnElectricHitSparks(attacker and attacker:IsValid() and attacker or inst, target, true)
end

local function OnCommonPostInitElectric(inst)
    inst.AnimState:SetSymbolBloom("dart")
    inst.AnimState:SetSymbolLightOverride("dart", .3)
    inst.AnimState:SetSymbolMultColour("dart", 255/255, 255/255, 175/255, 1)
end

local function OnMasterPostInitElectric(inst, attacker, target)
    inst.components.weapon:SetElectric(TUNING.OE_BLOWPIPEAMMO.ELECTRIC.DRY_MULT, TUNING.OE_BLOWPIPEAMMO.ELECTRIC.WET_MULT)
end

-- Twister Darts
local function DoHitDartsMoose(inst, attacker, target)
    local tornado = SpawnPrefab("blowpipeammo_moose_tornado")

    tornado.WINDSTAFF_CASTER = attacker
    tornado.WINDSTAFF_CASTER_ISPLAYER = attacker ~= nil and attacker:HasTag("player")

    local x, y, z

    if target ~= nil and target:IsValid() then
        x, y, z = target.Transform:GetWorldPosition()

        tornado.Transform:SetPosition(x, 0, z)

        if tornado.components.knownlocations ~= nil then
            tornado.components.knownlocations:RememberLocation("target", target:GetPosition())
        end
    else
        x, y, z = inst.Transform:GetWorldPosition()
        tornado.Transform:SetPosition(x, 0, z)

        if tornado.components.knownlocations ~= nil then
            tornado.components.knownlocations:RememberLocation("target", Vector3(x, 0, z))
        end
    end

    if tornado.WINDSTAFF_CASTER_ISPLAYER then
        tornado.overridepkname = attacker:GetDisplayName()
        tornado.overridepkpet = true
    end
end

local function RollDoHitDartsMoose(inst, attacker, target)
    if TryLuckRoll(attacker, TUNING.OE_BLOWPIPEAMMO.MOOSE.TORNADO.CHANCE, OELuckFormulas.BlowpipeAmmoTornadoSpawn) then
        DoHitDartsMoose(inst, attacker, target)
    end
end

local function OnHitDartsMoose(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        RollDoHitDartsMoose(inst, attacker, target)
    else
        RollDoHitDartsMoose(inst, attacker, nil)
    end
end

-- Winged Darts
local function OnHitDartsMalbatross(inst, attacker, target)
    DoAOEDamage(inst, attacker, target, TUNING.OE_BLOWPIPEAMMO.MALBATROSS.AOE.DAMAGE, TUNING.OE_BLOWPIPEAMMO.MALBATROSS.AOE.RADIUS)

    if target ~= nil then
        local x, y, z = target.Transform:GetWorldPosition()

        local feathers = SpawnPrefab("debuff_malbatross_particles_fx")
        feathers.Transform:SetPosition(x, y, z)
    end
end

-- Creature Darts
local function OnHitDartsCreature(inst, attacker, target)
    if target ~= nil then
        local x, y, z = target.Transform:GetWorldPosition()

        local creature = SpawnPrefab(inst.ammo_def.creature_name)

        if creature ~= nil then
            creature.Transform:SetPosition(x, y, z)

            if creature.components.combat ~= nil then
                creature.components.combat:SuggestTarget(target)
            end
        end

        local MUST_TAGS = inst.ammo_def.creature_tags
        local CANT_TAGS = { "INLIMBO", "notarget", "noattack" }

        local nearby_creatures = TheSim:FindEntities(x, 0, z, inst.ammo_def.creature_aggro, MUST_TAGS, CANT_TAGS)

        for _, othercreatures in ipairs(nearby_creatures) do
            if othercreatures ~= creature and othercreatures ~= target and othercreatures:IsValid()
            and creature.components.combat ~= nil and not HasValidCombatTarget(othercreatures) then
                othercreatures.components.combat:SuggestTarget(target)
            end
        end
    end
end

local function projfn(ammo_def)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeProjectilePhysics(inst)

    inst.AnimState:SetBank("blowpipe")
    inst.AnimState:SetBuild("blowpipe")
    inst.AnimState:PlayAnimation(ammo_def.anim)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)

    inst:AddTag("projectile")

    if ammo_def.tags then
        for _, tag in pairs(ammo_def.tags) do
            inst:AddTag(tag)
        end
    end

    if ammo_def.proj_common_postinit then
        ammo_def.proj_common_postinit(inst)
    end

    inst:AddComponent("updatelooper")

    inst.ammo_def = ammo_def

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    if ammo_def.planar then
        inst:AddComponent("planardamage")
        inst.components.planardamage:SetBaseDamage(ammo_def.planar)
    end

    if ammo_def.damagetypebonus then
        inst:AddComponent("damagetypebonus")

        for k, v in pairs(ammo_def.damagetypebonus) do
            inst.components.damagetypebonus:AddBonus(k, inst, v)
        end
    end

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(ammo_def.damage)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(ammo_def.speed or 25)
    inst.components.projectile:SetHoming(ammo_def.homing or false)
    inst.components.projectile:SetHitDist(3)
    inst.components.projectile:SetLaunchOffset(Vector3(1, 1, 0))
    inst.components.projectile:SetOnPreHitFn(OnPreHit)
    inst.components.projectile:SetOnHitFn(OnHit)
    inst.components.projectile:SetOnMissFn(OnMiss)
    inst.components.projectile:SetOnThrownFn(OnThrown)
    inst.components.projectile.range = 30
    inst.components.projectile.has_damage_set = true

    if ammo_def.proj_master_postinit then
        ammo_def.proj_master_postinit(inst)
    end

    return inst
end

local function invfn(ammo_def)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("blowpipeammo")
    inst.AnimState:SetBuild("blowpipeammo")
    inst.AnimState:PlayAnimation("idle", true)
    inst.AnimState:SetRayTestOnBB(true)

    inst.AnimState:OverrideSymbol("common", "blowpipeammo", ammo_def.symbol)

    inst:AddTag("dartsammo")
    inst:AddTag("reloaditem_ammo")

    if ammo_def.elemental then
        inst:AddTag("molebait")
    else
        MakeInventoryFloatable(inst, "small", .2, { .85, .9, .85 })
    end

    if ammo_def.inv_common_postinit then
        ammo_def.inv_common_postinit(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.ammo_def = ammo_def

    inst:AddComponent("tradable")
    inst:AddComponent("reloaditem")

    inst:AddComponent("inspectable")
    inst.components.inspectable.nameoverride = ammo_def.nameoverride or nil

    if ammo_def.elemental then
        inst:AddComponent("bait")
    end

    if ammo_def.elemental then
        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.ELEMENTAL
        inst.components.edible.hungervalue = 1
    end

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_PELLET

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(ammo_def.elemental)

    if ammo_def.fuelvalue ~= nil then
        inst:AddComponent("fuel")
        inst.components.fuel.fuelvalue = ammo_def.fuelvalue
    end

    if ammo_def.onloadammo ~= nil and ammo_def.onunloadammo ~= nil then
        inst:ListenForEvent("ammoloaded", ammo_def.onloadammo)
        inst:ListenForEvent("ammounloaded", ammo_def.onunloadammo)
        inst:ListenForEvent("onremove", ammo_def.onunloadammo)
    end

    if ammo_def.inv_master_postinit ~= nil then
        ammo_def.inv_master_postinit(inst, ammo_def)
    end

    MakeHauntableLaunch(inst)

    return inst
end

local darts =
{
    {
        name                 = "common",
        symbol               = "common",
        anim                 = "dart_common",
        tags                 = { "sharp" },

        damage               = TUNING.OE_BLOWPIPEAMMO.COMMON.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.COMMON.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.COMMON.SPEED,
    },
    {
        name                 = "heavy",
        symbol               = "heavy",
        anim                 = "dart_heavy",
        tags                 = { "sharp" },

        damage               = TUNING.OE_BLOWPIPEAMMO.HEAVY.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.HEAVY.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.HEAVY.SPEED,
    },
    {
        name                 = "sundering",
        symbol               = "sundering",
        anim                 = "dart_sundering",
        tags                 = { "sharp" },

        onhit                = OnHitDartsSundering,

        damage               = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.SUNDERING.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.SUNDERING.SPEED,

        prefabs              = { "debuff_sunder" },
    },
    {
        name                 = "fire",
        symbol               = "fire",
        anim                 = "dart_fire",
        tags                 = { "sharp", "firedart" },

        nameoverride         = "BLOWDART_FIRE",
        onhit                = OnHitDartsFire,

        damage               = TUNING.OE_BLOWPIPEAMMO.FIRE.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.FIRE.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.FIRE.SPEED,
        burn_type            = TUNING.OE_BLOWPIPEAMMO.FIRE.BURN_TYPE,
    },
    {
        name                 = "sleep",
        symbol               = "sleep",
        anim                 = "dart_sleep",
        tags                 = { "sharp", "tranquilizer" },

        nameoverride         = "BLOWDART_SLEEP",
        onhit                = OnHitDartsSleep,

        damage               = TUNING.OE_BLOWPIPEAMMO.SLEEP.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.SLEEP.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.SLEEP.SPEED,
    },
    {
        name                 = "electric",
        symbol               = "electric",
        anim                 = "dart_electric",
        tags                 = { "sharp" },

        nameoverride         = "BLOWDART_YELLOW",
        onhit                = OnHitDartsElectric,

        inv_common_postinit  = OnCommonPostInitElectric,
        proj_common_postinit = OnCommonPostInitElectric,
        proj_master_postinit = OnMasterPostInitElectric,

        damage               = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.SPEED,
        stimuli              = "electric",
    },
    {
        name                 = "moose",
        symbol               = "moose",
        anim                 = "dart_moose",
        tags                 = { "sharp" },

        onhit                = OnHitDartsMoose,

        damage               = TUNING.OE_BLOWPIPEAMMO.MOOSE.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.MOOSE.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.MOOSE.SPEED,

        prefabs              = { "blowpipeammo_moose_tornado" },
    },
    {
        name                 = "malbatross",
        symbol               = "malbatross",
        anim                 = "dart_malbatross",
        tags                 = { "sharp" },

        onhit                = OnHitDartsMalbatross,

        damage               = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.SPEED,

        prefabs              = { "debuff_malbatross_particles_fx" },
    },
    {
        name                 = "bee",
        projectile           = "blowpipeammo_bee",
        anim                 = "dart_bee",
        tags                 = { "sharp" },
        no_inv_item          = true,

        onhit                = OnHitDartsCreature,

        creature_name        = "bee",
        creature_tags        = { "bee" },
        creature_aggro       = TUNING.OE_BLOWPIPEAMMO.BEE.AGGRO_RADIUS,

        damage               = TUNING.OE_BLOWPIPEAMMO.BEE.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.BEE.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.BEE.SPEED,
    },
    {
        name                 = "killerbee",
        projectile           = "blowpipeammo_killerbee",
        anim                 = "dart_killerbee",
        tags                 = { "sharp" },
        no_inv_item          = true,

        onhit                = OnHitDartsCreature,

        creature_name        = "killerbee",
        creature_tags        = { "bee", "killerbee" },
        creature_aggro       = TUNING.OE_BLOWPIPEAMMO.BEE.AGGRO_RADIUS,

        damage               = TUNING.OE_BLOWPIPEAMMO.BEE.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.BEE.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.BEE.SPEED,
    },
    {
        name                 = "mosquito",
        projectile           = "blowpipeammo_mosquito",
        anim                 = "dart_mosquito",
        tags                 = { "sharp" },
        no_inv_item          = true,

        onhit                = OnHitDartsCreature,

        creature_name        = "mosquito",
        creature_tags        = { "mosquito" },
        creature_aggro       = TUNING.OE_BLOWPIPEAMMO.MOSQUITO.AGGRO_RADIUS,

        damage               = TUNING.OE_BLOWPIPEAMMO.MOSQUITO.DAMAGE,
        range                = TUNING.OE_BLOWPIPEAMMO.MOSQUITO.RANGE,
        speed                = TUNING.OE_BLOWPIPEAMMO.MOSQUITO.SPEED,
    },
}

local darts_prefabs = {}

local function AddDartsAmmoPrefab(name, data, fn, prefabs)
    table.insert(darts_prefabs, Prefab(name, function() return fn(data) end, assets, prefabs))
end

for _, data in ipairs(darts) do
    data.impactfx = data.impactfx or "impact"

    if not data.no_inv_item then
        AddDartsAmmoPrefab("blowpipeammo_"..data.name, data, invfn, { "blowpipeammo_"..data.name.."_proj" })
    end

    local prefabs = { data.impactfx }

    if data.prefabs then
        ConcatArrays(prefabs, data.prefabs)
    end

    AddDartsAmmoPrefab("blowpipeammo_"..data.name.."_proj", data, projfn, prefabs)
end

return unpack(darts_prefabs)