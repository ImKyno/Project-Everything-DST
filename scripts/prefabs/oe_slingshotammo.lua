local SpDamageUtil = require("components/spdamageutil")
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/slingshotammo_upgraded.zip"),
    Asset("ANIM", "anim/slingshot_streaks.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

local AOE_TARGET_MUST_TAGS     = { "_combat", "_health" }
local AOE_TARGET_CANT_TAGS     = { "INLIMBO", "notarget", "noattack", "flight", "invisible", "playerghost", "companion", "player", "wall" }
local AOE_TARGET_CANT_TAGS_PVP = { "INLIMBO", "notarget", "noattack", "flight", "invisible", "playerghost" }

local AOE_RADIUS_PADDING = 3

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
        local impactfx = SpawnPrefab(inst.ammo_def.impactfx)

        impactfx.Transform:SetPosition(target.Transform:GetWorldPosition())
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

local function OnRemoveCriticalStrikeListener(inst)
    if inst.crit_target ~= nil and inst.crit_target:IsValid() and inst.crit_listener ~= nil then
        inst.crit_target:RemoveEventCallback("oncritreceived", inst.crit_listener)
    end

    inst.crit_target = nil
    inst.crit_listener = nil
end

local function OnHit(inst, attacker, target)
    OnRemoveCriticalStrikeListener(inst)

    if attacker and target and target:IsValid() then
        if attacker:IsValid() then
            if inst.ammo_def and inst.ammo_def.onhit then
                inst.ammo_def.onhit(inst, attacker, target)
            end

            if not target:IsValid() then
                target = nil
            elseif attacker:IsValid() then
                OnImpact(inst, attacker, target)
            end
        end

        if target and target.components.combat then
            target.components.combat:RemoveShouldAvoidAggro(attacker)
        end
    end

    inst:Remove()
end

local function OnMiss(inst, owner, target)
    OnRemoveCriticalStrikeListener(inst)

    inst:Remove()
end

local tails =
{
    ["tail_5_2"] = 0.15,
    ["tail_5_3"] = 0.15,
    ["tail_5_4"] = 0.2,
    ["tail_5_5"] = 0.8,
    ["tail_5_6"] = 1,
    ["tail_5_7"] = 1,
}

local thintails =
{
    ["tail_5_8"] = 1,
    ["tail_5_9"] = 0.5,
}

local function OnCreateTail(thintail)
    local inst = CreateEntity()

    inst.entity:SetCanSleep(false)

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.AnimState:SetBank("slingshot_streaks")
    inst.AnimState:SetBuild("slingshot_streaks")
    inst.AnimState:PlayAnimation(weighted_random_choice(thintail and thintails or tails))
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)

    if thintail then
        inst.AnimState:SetMultColour(1, 1, 1, 0.6)
    end

    inst.AnimState:SetSaturation(0)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function OnUpdateProjectileTail(inst)
    if not inst:IsValid() then
        return
    elseif inst.checkhightail then
        inst.checkhightail = nil

        if inst.AnimState:IsCurrentAnimation(inst.ammo_def.spinloopmounted or "spin_loop_mount") then
            inst.thintailcount = inst.thintailcount - 1

            inst.taildelay2 = inst.AnimState:GetCurrentAnimationNumFrames() - 2
            inst.taildelay1 = math.min(4, inst.taildelay2)

            local ff = math.max(0, inst.AnimState:GetCurrentAnimationFrame() - (TheWorld.ismastersim and 1 or 2))

            if ff > 0 then
                inst.taildelay2 = inst.taildelay2 > ff and inst.taildelay2 - ff or nil
                if inst.taildelay1 > ff then
                    inst.taildelay1 = inst.taildelay1 - ff
                else
                    inst.thintailcount = math.max(0, inst.thintailcount - (ff - inst.taildelay1))
                    inst.taildelay1 = nil
                end
            end
        end
    end

    if inst.taildelay1 == nil then
        local x, y, z

        if inst.taildelay2 then
            x, y, z = inst.Transform:GetWorldPosition()
            y = y + 2

            inst.taildelay2 = inst.taildelay2 > 1 and inst.taildelay2 - 1 or nil
        else
            x, y, z = inst.AnimState:GetSymbolPosition(inst.ammo_def.spinsymbol or "rock")
        end

        if x and y and z then
            local tail = OnCreateTail(inst.thintailcount > 0)

            tail.Transform:SetPosition(x, y, z)
            tail.Transform:SetRotation(inst.Transform:GetRotation())

            if inst.thintailcount > 0 then
                inst.thintailcount = inst.thintailcount - 1
            end
        end
    else
        inst.taildelay1 = inst.taildelay1 > 1 and inst.taildelay1 - 1 or nil
        inst.taildelay2 = inst.taildelay2 > 1 and inst.taildelay2 - 1 or nil
    end
end

local function OnHasTail(inst)
    inst.thintailcount = math.random(2, 4)
    inst.checkhightail = true

    if inst.components.updatelooper ~= nil then
        inst.components.updatelooper:AddOnUpdateFn(OnUpdateProjectileTail)
    end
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

    if inst.components.projectile ~= nil then
        for i, v in ipairs(TheSim:FindEntities(x, 0, z, 4, AOE_TARGET_MUST_TAGS, TheNet:GetPVPEnabled()
        and AOE_TARGET_CANT_TAGS_PVP or AOE_TARGET_CANT_TAGS)) do
            local range = v:GetPhysicsRadius(.5) + inst.components.projectile.hitdist

            if v:GetDistanceSqToPoint(x, y, z) < range * range and attacker.components.combat:CanTarget(v) and
            v.components.combat:CanBeAttacked(attacker) and not attacker.components.combat:IsAlly(v) then
                inst.components.projectile:Hit(v)

                break
            end
        end
    end
end

local function OnThrown(inst, owner, target, attacker)
    if inst.ammo_def ~= nil and inst.ammo_def.onlaunch ~= nil then
        inst.ammo_def.onlaunch(inst, owner, target, attacker)
    end

    if not target:HasTag("CLASSIFIED") then
        return
    end

    inst._attacker = attacker

    if inst.components.projectile ~= nil then
        inst.components.projectile:SetHitDist(.7)
    end

    if inst.components.updatelooper ~= nil then
        inst.components.updatelooper:AddOnWallUpdateFn(OnUpdateSkillshot)
    end
end

local function OnSetHighProjectile(inst)
    inst.AnimState:PlayAnimation(inst.ammo_def.spinloopmounted or "spin_loop_mount")
    inst.AnimState:PushAnimation(inst.ammo_def.spinloop or "spin_loop")
end

local function OnSetChargedMultiplier(inst, mult)
    local damagemult = 1 + (TUNING.SLINGSHOT_MAX_CHARGE_DAMAGE_MULT - 1) * mult
    local speedmult = 1 + (TUNING.SLINGSHOT_MAX_CHARGE_SPEED_MULT - 1) * mult

    if inst.components.weapon ~= nil then
        local dmg = inst.components.weapon.damage

        if dmg and dmg > 0 then
            inst.components.weapon:SetDamage(dmg * damagemult)
        end

        if inst.components.planardamage then
            inst.components.planardamage:AddMultiplier(inst, damagemult, "chargedattack")
        end

        if inst.components.projectile ~= nil then
            inst.components.projectile:SetSpeed(inst.components.projectile.speed * speedmult)
        end

        inst.hastail:set(true)

        if not TheNet:IsDedicated() then
            OnHasTail(inst)
        end
    end
end

local function OnSetMagicAmplified(inst)
    if inst.ammo_def.canmagicamp then
        inst.magicamplified = true
        inst.hastail:set(true)

        if not TheNet:IsDedicated() then
            OnHasTail(inst)
        end
    end
end

------------------------------------------------------------------------------------------------------------------------------
-- Lethality Rounds
local function OnBlacklist_Execute(target)
    local EXECUTE_TUNING = TUNING.OE_SLINGSHOTAMMO.EXECUTE

    for _, tag in ipairs(EXECUTE_TUNING.TAGS_BLACKLIST or {}) do
        if target:HasTag(tag) then
            return true
        end
    end

    for _, prefab in ipairs(EXECUTE_TUNING.PREFABS_BLACKLIST or {}) do
        if target.prefab == prefab then
            return true
        end
    end

    return false
end

-- Get crazy when using them.
local function OnLoadAmmo_Execute(inst, data)
    if data ~= nil and data.slingshot then
        local slingshot = data.slingshot

        if slingshot.components.equippable ~= nil then
            slingshot.components.equippable.dapperness = TUNING.CRAZINESS_SMALL
            slingshot.components.equippable.is_magic_dapperness = true
        end
    end
end

local function OnUnloadAmmo_Execute(inst, data)
    if data ~= nil and data.slingshot then
        local slingshot = data.slingshot

        if slingshot.components.equippable ~= nil then
            slingshot.components.equippable.dapperness = nil
            slingshot.components.equippable.is_magic_dapperness = false
        end
    end
end

local function OnBurst_Execute(target)
    if target == nil then
        return
    end

    local fx = SpawnPrefab("debuff_slingshotammo_execute_particles_fx")

    if fx ~= nil then
        fx.entity:SetParent(target.entity)
        fx.Transform:SetPosition(0, 0, 0)

        local size

        if target:HasTag("largecreature") then
            size = 1.3
        elseif target:HasTag("smallcreature") then
            size = 0.5
        else
            size = 1
        end

        fx.Transform:SetScale(size, size, size)
        fx.SoundEmitter:PlaySound("oe_sounds/common/slingshotammo/execute/burst")
    end
end

local function OnPreHit_Execute(inst, attacker, target)
    OnRemoveCriticalStrikeListener(inst)

    inst.was_critical = false

    if target ~= nil and target:IsValid() then
        inst.crit_target = target

        inst.crit_listener = function()
            inst.was_critical = true
        end

        target:ListenForEvent("oncritreceived", inst.crit_listener)
    end
end

local function OnDoHit_Execute(inst, attacker, target)
    if target.components.sleeper ~= nil and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end

    if target.components.burnable ~= nil then
        if target.components.burnable:IsBurning() then
            target.components.burnable:Extinguish()
        elseif target.components.burnable:IsSmoldering() then
            target.components.burnable:SmotherSmolder()
        end
    end

    if not OnNoAggro(attacker, target) and target.components.combat ~= nil then
        target.components.combat:SuggestTarget(attacker)
    end
end

local function OnHit_Execute(inst, attacker, target)
    local kill_chance =  TUNING.OE_SLINGSHOTAMMO.EXECUTE.KILL_CHANCE

    if target and target:IsValid() then
        OnDoHit_Execute(inst, attacker, target)

        if inst.was_critical and target.components.health ~= nil and not target.components.health:IsDead()
        and not OnBlacklist_Execute(target) and TryLuckRoll(attacker, kill_chance, OELuckFormulas.SlingshotAmmoExecute) then
            OnBurst_Execute(target)
            target.components.health:Kill()
        end

        if inst.magicamplified then
            local x, y, z = target.Transform:GetWorldPosition()

            DoAOECallback(inst, x, z, TUNING.SLINGSHOT_MAGIC_AMP_RANGE, OnDoHit_Execute, attacker, target)

            local fx = SpawnPrefab("slingshot_aoe_fx")

            fx.Transform:SetPosition(x, 0, z)
            fx:SetColorType("shadow")
        end
    end
end

-- Iridescent Rounds
local function OnPostInit_Opalprecious(inst)
    if not inst.AnimState:IsCurrentAnimation("sparkle") then
        inst.AnimState:PlayAnimation("sparkle")
        inst.AnimState:PushAnimation("idle", true)
    end

    inst:DoTaskInTime(5 + math.random(), OnPostInit_Opalprecious)
end

local function OnLoadAmmo_Opalprecious(inst, data)
    if data ~= nil and data.slingshot then
        local slingshot = data.slingshot

        if slingshot.components.equippable ~= nil then
            slingshot.components.equippable.dapperness = TUNING.DAPPERNESS_MED_LARGE
            slingshot.components.equippable.is_magic_dapperness = true
        end
    end
end

local function OnUnloadAmmo_Opalprecious(inst, data)
    if data ~= nil and data.slingshot then
        local slingshot = data.slingshot

        if slingshot.components.equippable ~= nil then
            slingshot.components.equippable.dapperness = nil
            slingshot.components.equippable.is_magic_dapperness = false
        end
    end
end

local function OnPreHit_Opalprecious(inst, attacker, target)
    OnRemoveCriticalStrikeListener(inst)

    inst.was_critical = false

    if target ~= nil and target:IsValid() then
        inst.crit_target = target

        inst.crit_listener = function()
            inst.was_critical = true
        end

        target:ListenForEvent("oncritreceived", inst.crit_listener)
    end
end

local function OnDoHit_Opalprecious(inst, attacker, target)
    if target.components.sleeper ~= nil and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end

    if not OnNoAggro(attacker, target) and target.components.combat ~= nil then
        target.components.combat:SuggestTarget(attacker)
    end
end

local function OnHit_Opalprecious(inst, attacker, target)
    if target and target:IsValid() then
        OnDoHit_Opalprecious(inst, attacker, target)

        if inst.was_critical and target.components.health ~= nil then
            OEDebuffsDefs.GodMode_Apply(attacker, TUNING.OE_SLINGSHOTAMMO.OPALPRECIOUS.DURATION)
        end

        if inst.magicamplified then
            local x, y, z = target.Transform:GetWorldPosition()

            DoAOECallback(inst, x, z, TUNING.SLINGSHOT_MAGIC_AMP_RANGE, OnDoHit_Opalprecious, attacker, target)

            local fx = SpawnPrefab("slingshot_aoe_fx")

            fx.Transform:SetPosition(x, 0, z)
            fx:SetColorType("lunar")
        end
    end
end
------------------------------------------------------------------------------------------------------------------------------

local function projectilefn(ammo_def)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetFourFaced()

    MakeProjectilePhysics(inst)

    inst.AnimState:SetBank("slingshotammo_upgraded")
    inst.AnimState:SetBuild("slingshotammo_upgraded")

    if ammo_def.spinloop then
        inst.AnimState:PlayAnimation(ammo_def.spinloop, true)
    else
        inst.AnimState:PlayAnimation("spin_loop", true)

        if ammo_def.symbol then
            inst.AnimState:OverrideSymbol("rock", "slingshotammo_upgraded", ammo_def.symbol)
        end
    end

    if ammo_def.bloom then
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    end

    inst:AddTag("projectile")

    if ammo_def.tags then
        for _, tag in pairs(ammo_def.tags) do
            inst:AddTag(tag)
        end
    end

    if ammo_def.proj_common_postinit then
        ammo_def.proj_common_postinit(inst)
    end

    inst.hastail = net_bool(inst.GUID, ammo_def.name.."_proj.hastail", "hastaildirty")

    inst:AddComponent("updatelooper")

    inst.ammo_def = ammo_def

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:ListenForEvent("hastaildirty", OnHasTail)

        return inst
    end

    inst.SetHighProjectile = OnSetHighProjectile
    inst.SetChargedMultiplier = OnSetChargedMultiplier
    inst.SetMagicAmplified = OnSetMagicAmplified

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

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(25)
    inst.components.projectile:SetHoming(false)
    inst.components.projectile:SetHitDist(1.5)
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

local function fn(ammo_def)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("slingshotammo_upgraded")
    inst.AnimState:SetBuild("slingshotammo_upgraded")
    inst.AnimState:SetRayTestOnBB(true)

    if ammo_def.idleanim then
        inst.AnimState:PlayAnimation(ammo_def.idleanim, ammo_def.idlelooping)
    else
        inst.AnimState:PlayAnimation("idle")

        if ammo_def.symbol then
            inst.AnimState:OverrideSymbol("rock", "slingshotammo_upgraded", ammo_def.symbol)
        end
    end

    if ammo_def.bloom then
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    end

    inst:AddTag("slingshotammo")
    inst:AddTag("reloaditem_ammo")

    if ammo_def.elemental then
        inst:AddTag("molebait")
    else
        MakeInventoryFloatable(inst, "small", .2, { .85, .9, .85 })
    end

    inst.REQUIRED_SKILL = ammo_def.skill

    if ammo_def.inv_common_postinit then
        ammo_def.inv_common_postinit(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.ammo_def = ammo_def

    if ammo_def.idlelooping then
        inst.AnimState:SetFrame(math.random(inst.AnimState:GetCurrentAnimationNumFrames()) - 1)
    end

    inst:AddComponent("tradable")
    inst:AddComponent("reloaditem")
    inst:AddComponent("inspectable")

    if ammo_def.elemental then
        inst:AddComponent("bait")
    end

    if ammo_def.elemental then
        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.ELEMENTAL
        inst.components.edible.healthvalue = 10
        inst.components.edible.hungervalue = 1
        inst.components.edible.sanityvalue = 0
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

local ammo =
{
    {
        name                = "slingshotammo_execute",
        symbol              = "execute",
        tags                = { "critammo", "executionsource" },

        damage              = TUNING.OE_SLINGSHOTAMMO.EXECUTE.DAMAGE,

        onprehit            = OnPreHit_Execute,
        onhit               = OnHit_Execute,
        onloadammo          = OnLoadAmmo_Execute,
        onunloadammo        = OnUnloadAmmo_Execute,

        elemental           = true,
        canmagicamp         = true,

        prefabs             = { "shatter", "slingshot_aoe_fx", "debuff_slingshotammo_execute_particles_fx" },
    },
    {
        name                = "slingshotammo_opalprecious",
        symbol              = "opalprecious",
        tags                = { "critammo", "invincibilitysource" },

        damage              = TUNING.OE_SLINGSHOTAMMO.OPALPRECIOUS.DAMAGE,

        onprehit            = OnPreHit_Opalprecious,
        onhit               = OnHit_Opalprecious,
        onloadammo          = OnLoadAmmo_Opalprecious,
        onunloadammo        = OnUnloadAmmo_Opalprecious,

        elemental           = true,
        canmagicamp         = true,

        inv_common_postinit = OnPostInit_Opalprecious,

        prefabs             = { "shatter", "slingshot_aoe_fx" },
    },
}

local ammo_prefabs = {}

local function AddAmmoPrefab(name, data, fn, prefabs)
    table.insert(ammo_prefabs, Prefab(name, function()return fn(data) end, assets, prefabs))
end

for _, data in ipairs(ammo) do
    data.impactfx = "slingshotammo_hitfx_"..(data.symbol or "rock")

    if not data.no_inv_item then
        AddAmmoPrefab(data.name, data, fn, { data.name.."_proj" })
    end

    local prefabs = { data.impactfx }

    if data.prefabs then
        ConcatArrays(prefabs, data.prefabs)
    end

    AddAmmoPrefab(data.name.."_proj", data, projectilefn, prefabs)
end

return unpack(ammo_prefabs)