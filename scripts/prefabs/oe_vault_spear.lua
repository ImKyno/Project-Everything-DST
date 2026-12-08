local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/vault_spear.zip"),
    Asset("ANIM", "anim/swap_vault_spear.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

local prefabs =
{
    "reticuleaoe_1_6",
    "reticuleaoeping_1_6",

    "impact",
    "vault_spear_fx",
    "tophat_shadow_fx",
    "groundpoundring_fx",

    "debuff_lifesteal_particles_fx",

    "firestaff_projectile_meteor_crater",
}

local CRIT_DAMAGE = TUNING.OE_VAULT_SPEAR.CRITDAMAGE.MODIFIER

local LIFESTEAL_AMOUNT = TUNING.OE_VAULT_SPEAR.LIFESTEAL.AMOUNT
local LIFESTEAL_DURATION = TUNING.OE_VAULT_SPEAR.LIFESTEAL.DURATION

local COLLAPSIBLE_WORK_ACTIONS =
{
    CHOP   = true,
    DIG    = true,
    HAMMER = true,
    MINE   = true,
}

local COLLAPSIBLE_TAGS = { "_combat", "NPC_workable", "frozen", "oceanfish" }

for k, v in pairs(COLLAPSIBLE_WORK_ACTIONS) do
    table.insert(COLLAPSIBLE_TAGS, k.."_workable")
end

local NON_COLLAPSIBLE_TAGS = { "epic", "boat", "flying", "shadow", "ghost", "playerghost", "player", "FX", "INLIMBO" }

local function OnFinished(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst:Remove()
end

local function OnUltTarget()
    return Vector3(ThePlayer.entity:LocalToWorldSpace(TUNING.OE_VAULT_SPEAR.ULT.RANGE, 0, 0))
end

local function OnUltMouseTarget(inst, mousepos)
    if mousepos == nil then
        return nil
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    local dx = mousepos.x - x
    local dz = mousepos.z - z
    local distance_sq = dx * dx + dz * dz

    if distance_sq <= 0 then
        return Vector3(x, 0, z)
    end

    local distance = math.sqrt(distance_sq)

    if distance > TUNING.OE_VAULT_SPEAR.ULT.RANGE then
        local scale = TUNING.OE_VAULT_SPEAR.ULT.RANGE / distance

        dx = dx * scale
        dz = dz * scale
    end

    return Vector3(x + dx, 0, z + dz)
end

local function OnCanUseUlt(inst)
    return TUNING.OE_VAULT_SPEAR.ULT.CAN_ULT and inst.components.rechargeable ~= nil
    and inst.components.rechargeable:IsCharged()
end

local function OnCanCastUlt(inst, caster, targetpos)
    if caster == nil or targetpos == nil or not OnCanUseUlt(inst) then
        return false
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local dx = targetpos.x - x
    local dz = targetpos.z - z

    return dx * dx + dz * dz <= TUNING.OE_VAULT_SPEAR.ULT.RANGE * TUNING.OE_VAULT_SPEAR.ULT.RANGE
end

local function OnUpdateUltTargeting(inst)
    if inst.components.aoetargeting ~= nil then
        inst.components.aoetargeting:SetEnabled(OnCanUseUlt(inst))
    end
end

local function OnCanWork(inst, x, z)
    local ents = TheSim:FindEntities(x, 0, z, 3, nil, NON_COLLAPSIBLE_TAGS, COLLAPSIBLE_TAGS)

    for _, ent in ipairs(ents) do
        if ent:IsValid() and ent.components.workable ~= nil then
            local workable = ent.components.workable
            local work_action = workable:GetWorkAction()

            local isworkable = (work_action == nil and ent:HasTag("NPC_workable"))
            or (work_action ~= nil and workable:CanBeWorked() and COLLAPSIBLE_WORK_ACTIONS[work_action.id])

            if isworkable then
                workable:Destroy(inst)
            end
        end
    end
end

local function OnSpawnBoatLeak(inst, x, z)
    inst:DoTaskInTime(0, function()
        local leaks = TheSim:FindEntities(x, 0, z, 3, { "boatleak" })

        -- Only create new leaks if the structure we just destroyed didn't cause one.
        if #leaks > 0 then
            return
        end

        local boat = TheWorld.Map:GetPlatformAtPoint(x, z)

        if boat ~= nil and boat:IsValid() then
            boat:PushEvent("spawnnewboatleak", { pt = Vector3(x, 0, z), leak_size = "med_leak", playsoundfx = true })
        end
    end)
end

local function OnLeap(inst, caster, weapon, targetpos)
    local leapfx = SpawnPrefab("vault_spear_fx")

    if leapfx ~= nil then
        leapfx:OnSetTarget(inst)
    end

    local x, y, z

    if caster ~= nil and caster:IsValid() then
        x, y, z = caster.Transform:GetWorldPosition()
    else
        x, y, z = targetpos:Get()
    end

    local boat = TheWorld.Map:GetPlatformAtPoint(x, z)

    if boat ~= nil then
        if boat:IsValid() and boat.components.hullhealth ~= nil and boat.components.health ~= nil then
            boat.components.health:DoDelta(-TUNING.OE_VAULT_SPEAR.HULL_DAMAGE)
        end

        OnCanWork(inst, x, z)
        OnSpawnBoatLeak(inst, x, z)
    else
        local crater = SpawnPrefab("firestaff_projectile_meteor_crater")

        if crater ~= nil then
            crater.Transform:SetPosition(x, 0, z)
            crater.Transform:SetScale(0.7, 0.7, 0.7)
        end
    end

    local ringfx = SpawnPrefab("groundpoundring_fx")

    if ringfx ~= nil then
        ringfx.Transform:SetPosition(x, 0, z)
    end

    if inst.components.rechargeable ~= nil then
        inst.components.rechargeable:Discharge(inst.ult_cooldown)
    end

    if caster ~= nil then
        caster.SoundEmitter:KillSound("land")
        caster.SoundEmitter:PlaySound("oe_sounds/common/vault_spear/land", "land", 0.4)

        local cooldown = inst.ult_cooldown + TUNING.OE_MISC.ULT_ANNOUNCEMENT_COOLDOWN
        caster:PushEvent("oncastultimate", { cooldown = cooldown, item = inst })
    end

    ShakeAllCameras(CAMERASHAKE.FULL, .25, .03, .5, inst, 6)
end

local function OnLeapHit(caster, target, inner_targets)
    OEDebuffsDefs.Lifesteal_Apply(caster, { victim = target }, LIFESTEAL_DURATION, nil, LIFESTEAL_AMOUNT, true)

    if inner_targets then
        OEDebuffsDefs.Sunder_Apply(target)
    end
end

local function OnLeapUse(attacker, target)
    return TUNING.OE_VAULT_SPEAR.ULT.USES
end

local function OnDischarged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnCharged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnCastUlt(inst, caster, targetpos)
    if not OnCanCastUlt(inst, caster, targetpos) then
        return false
    end

    if caster ~= nil then
        caster.SoundEmitter:KillSound("leap")
        caster.SoundEmitter:PlaySound("oe_sounds/common/vault_spear/leap", "leap", 0.4)

        caster:PushEvent("combat_superjump", { targetpos = targetpos, weapon = inst })
    end

    return true
end

local function OnHideFX(inst)
    if inst.fx ~= nil then
        inst.fx:Remove()
        inst.fx = nil
    end
end

local function OnShowGroundFX(inst)
    if inst.fx == nil then
        inst.fx = SpawnPrefab("tophat_shadow_fx")
    else
        inst.fx.Follower:StopFollowing()
        inst.fx.Transform:SetPosition(0, 0, 0)
    end

    inst.fx.entity:SetParent(inst.entity)
end

local function OnShowEquippedFX(inst, owner)
    if inst.fx == nil then
        inst.fx = SpawnPrefab("tophat_shadow_fx")
    end

    inst.fx.entity:SetParent(owner.entity)
    inst.fx.Follower:FollowSymbol(owner.GUID, "swap_object", 30, 85, 0, true)
end

local function OnAttack(inst, owner, target)
    if target ~= nil and target:IsValid() and target.components.combat ~= nil then
        if inst.components.weapon ~= nil and not inst.components.weapon.isultattacking then
            local impactfx = SpawnPrefab("impact")

            if impactfx ~= nil and owner ~= nil then
                local follower = impactfx.entity:AddFollower()

                follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
                impactfx:FacePoint(owner.Transform:GetWorldPosition())
            end
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_AddBonus(owner, inst, nil, CRIT_DAMAGE)

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, "swap_vault_spear", inst.GUID, "swap_vault_spear")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_vault_spear", "swap_vault_spear")
        end

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")

        OnShowEquippedFX(inst, owner)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(owner, inst)

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("unequipskinneditem", inst:GetSkinName())
        end

        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")

        if inst:IsInLimbo() then
            OnHideFX(inst)
        else
            OnShowGroundFX(inst)
        end
    end
end

local function OnEnterLimbo(inst, owner)
    if inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped() then
        OnHideFX(inst)
    end
end

local function OnExitLimbo(inst)
    if inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped() then
        OnShowGroundFX(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "med", 0.05, { 1.1, 0.5, 1.1 }, true, -9)

    inst.AnimState:SetBank("vault_spear")
    inst.AnimState:SetBuild("vault_spear")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("jab")
    inst:AddTag("sharp")
    inst:AddTag("pointy")
    inst:AddTag("weapon")
    inst:AddTag("superjump")
    inst:AddTag("aoeweapon_leap")
    inst:AddTag("shadow_item")
    inst:AddTag("shadowlevel")
    inst:AddTag("rechargeable")
    inst:AddTag("weaponultimate")
    inst:AddTag("weaponreticulespawner")

    inst:AddComponent("aoetargeting")
    inst.components.aoetargeting:SetAllowWater(false)
    inst.components.aoetargeting:SetRange(TUNING.OE_VAULT_SPEAR.ULT.RANGE)
    inst.components.aoetargeting.reticule.reticuleprefab = "reticuleaoe_1_6"
    inst.components.aoetargeting.reticule.pingprefab = "reticuleaoeping_1_6"
    inst.components.aoetargeting.reticule.targetfn = OnUltTarget
    inst.components.aoetargeting.reticule.mousetargetfn = OnUltMouseTarget
    inst.components.aoetargeting.reticule.validcolour = { 1, 0, 0, 1 }
    inst.components.aoetargeting.reticule.invalidcolour = { 0.5, 0, 0, 1 }
    inst.components.aoetargeting.reticule.ease = true
    inst.components.aoetargeting.reticule.mouseenabled = true

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.components.floater:SetBankSwapOnFloat(true, -9, { sym_build = "swap_vault_spear", sym_name = "swap_vault_spear" })

    inst.ult_cooldown = TUNING.OE_VAULT_SPEAR.COOLDOWN
    inst.ult_reticule_prefab = "reticuleaoe_1_6"

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_VAULT_SPEAR.SHADOWLEVEL)

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(OnCastUlt)
    inst.components.aoespell:SetCanCastFn(OnCanCastUlt)

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.OE_VAULT_SPEAR.DAMAGE)
    inst.components.weapon:SetUltAttack(TUNING.OE_VAULT_SPEAR.DAMAGE * 2, 1,
    TUNING.OE_VAULT_SPEAR.ULT.RADIUS, nil, nil, OnCanUseUlt, nil, CRIT_DAMAGE)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_VAULT_SPEAR.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_VAULT_SPEAR.USES)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_MED
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(TUNING.OE_VAULT_SPEAR.COOLDOWN)
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)
    inst.components.rechargeable:Discharge(0)

    inst:AddComponent("weaponleap")
    inst.components.weaponleap:SetRadius(TUNING.OE_VAULT_SPEAR.ULT.RADIUS)
    inst.components.weaponleap:SetCritRadius(TUNING.OE_VAULT_SPEAR.ULT.CRIT_RADIUS)
    inst.components.weaponleap:SetOnLeapFn(OnLeap)
    inst.components.weaponleap:SetOnLeapHitFn(OnLeapHit)
    inst.components.weaponleap:SetOnLeapUseFn(OnLeapUse)
    inst.components.weaponleap:SetStimuli("strong")

    -- superjump state looks up this component by its original name.
    inst.components.aoeweapon_leap = inst.components.weaponleap

    local owner = inst.components.equippable ~= nil and inst.components.equippable:IsEquipped()
    and inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

    if owner ~= nil then
        OnShowEquippedFX(inst, owner)
    elseif not inst:IsInLimbo() then
        OnShowGroundFX(inst)
    end

    inst:ListenForEvent("enterlimbo", OnEnterLimbo)
    inst:ListenForEvent("exitlimbo", OnExitLimbo)

    OnUpdateUltTargeting(inst)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("vault_spear", fn, assets, prefabs)