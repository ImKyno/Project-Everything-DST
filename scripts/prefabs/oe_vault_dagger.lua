local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/vault_dagger.zip"),
    Asset("ANIM", "anim/swap_vault_dagger.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "reticulelong",
    "reticulelongping",

    "itemmimic_puff",
    "tophat_shadow_fx",
}

local function OnUltTarget()
    return Vector3(ThePlayer.entity:LocalToWorldSpace(TUNING.OE_VAULT_DAGGER.ULT.RANGE, 0, 0))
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

    if distance > TUNING.OE_VAULT_DAGGER.ULT.RANGE then
        local scale = TUNING.OE_VAULT_DAGGER.ULT.RANGE / distance

        dx = dx * scale
        dz = dz * scale
    end

    return Vector3(x + dx, 0, z + dz)
end

local function OnUltUpdatePosition(inst, targetpos, reticule, smoothrotation, rotation_speed, dt)
    local x, y, z = inst.Transform:GetWorldPosition()

    reticule.Transform:SetPosition(x, 0, z)

    local rotation = -math.atan2(targetpos.z - z, targetpos.x - x) / DEGREES

    if smoothrotation and dt ~= nil then
        local current_rotation = reticule.Transform:GetRotation()
        local difference = rotation - current_rotation

        if difference > 180 then
            current_rotation = current_rotation + 360
        elseif difference < -180 then
            current_rotation = current_rotation - 360
        end

        rotation = Lerp(current_rotation, rotation, dt * rotation_speed)
    end

    reticule.Transform:SetRotation(rotation)
end

local function OnCanUseUlt(inst)
    return TUNING.OE_VAULT_DAGGER.ULT.CAN_ULT and inst.components.rechargeable ~= nil
    and inst.components.rechargeable:IsCharged()
end

local function OnCanCastUlt(inst, doer, targetpos)
    if not OnCanUseUlt(inst) or targetpos == nil then
        return false
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    local dx = targetpos.x - x
    local dz = targetpos.z - z

    return dx * dx + dz * dz <= TUNING.OE_VAULT_DAGGER.ULT.RANGE * TUNING.OE_VAULT_DAGGER.ULT.RANGE
end

local function OnUpdateUltTargeting(inst)
    if inst.components.aoetargeting ~= nil then
        inst.components.aoetargeting:SetEnabled(OnCanUseUlt(inst))
    end
end

local function OnDischarged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnCharged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnResetThrownDagger(inst)
    inst:RemoveTag("NOCLICK")

    inst.ismoving = false
    inst._ult_returning = nil

    inst.Physics:Stop()
    inst.Physics:SetCollisionGroup(COLLISION.OBSTACLES)
    inst.Physics:CollidesWith(COLLISION.WORLD)
    inst.Physics:CollidesWith(COLLISION.OBSTACLES)
    inst.Physics:CollidesWith(COLLISION.SMALLOBSTACLES)

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.canbepickedup = true
    end

    inst.AnimState:PlayAnimation("return")
    inst.AnimState:PushAnimation("idle", true)

    inst.AnimState:SetMultColour(1, 1, 1, 1)
end

local function OnReturnDagger(inst)
    if inst._ult_returning then
        return
    end

    inst._ult_returning = true

    if inst.components.blowpipeprojectile ~= nil then
        inst.components.blowpipeprojectile:Stop()
    end

    local owner = inst._ult_owner

    inst:DoTaskInTime(15 * FRAMES, function()
        if not inst:IsValid() then
            return
        end

        inst.Physics:Stop()

        inst.AnimState:SetMultColour(0, 0, 0, 0)

        inst:DoTaskInTime(12 * FRAMES, function()
            if not inst:IsValid() then
                return
            end

            if owner ~= nil and owner:IsValid() and owner.entity:IsVisible() and owner.components.inventory ~= nil then
                inst.Transform:SetPosition(owner.Transform:GetWorldPosition())

                OnResetThrownDagger(inst)

                owner.components.inventory:Equip(inst)
            else
                OnResetThrownDagger(inst)
            end

            inst._ult_owner = nil
        end)
    end)
end

local function OnUltThrown(inst, attacker, owner)
    owner = owner or attacker
    inst._ult_owner = owner

    if owner ~= nil and owner.components.inventory ~= nil then
        owner.components.inventory:DropItem(inst)
    end

    inst:AddTag("NOCLICK")

    inst.Physics:ClearCollisionMask()

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.canbepickedup = false
    end

    inst.AnimState:PlayAnimation("spin_loop", true)

    inst.ismoving = true
end

local function OnUltHit(inst)
    OnReturnDagger(inst)
end

local function OnUltMiss(inst)
    OnReturnDagger(inst)
end

local function OnCastUlt(inst, caster, targetpos)
    if not OnCanCastUlt(inst, caster, targetpos) or caster == nil or inst.components.blowpipeprojectile == nil then
        return false
    end

    if inst.components.blowpipeprojectile ~= nil then
        inst.components.blowpipeprojectile:Throw(inst, caster, targetpos)
    end

    if inst.components.rechargeable ~= nil then
        inst.components.rechargeable:Discharge(TUNING.OE_VAULT_DAGGER.COOLDOWN)
    end

    OnUpdateUltTargeting(inst)

    return true
end

local function OnFinished(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst:Remove()
end

local function OnAttack(inst, owner, target)
    if inst._is_multithrust or owner == nil then
        return
    end

    if target == nil or not target:IsValid() then
        inst._combo_target = nil
        inst._combo_count = 0

        return
    end

    if inst._combo_target ~= target then
        inst._combo_target = target
        inst._combo_count = 0
    end

    inst._combo_count = inst._combo_count + 1

    if inst._combo_count >= TUNING.OE_VAULT_DAGGER.COMBO_AMOUNT then
        inst._combo_target = nil
        inst._combo_count = 0

        if inst.components.multithruster ~= nil then
            inst.components.multithruster:SetReady(true)

            if inst.components.multithruster:StartThrusting(owner) then
                inst._is_multithrust = true

                inst.components.multithruster:DoThrust(owner, target)

                inst._is_multithrust = nil

                inst.components.multithruster:StopThrusting(owner)
            else
                inst.components.multithruster:SetReady(false)
            end
        end
    end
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

local function OnEquip(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_AddBonus(owner, inst, TUNING.OE_VAULT_DAGGER.CRITDAMAGE.CHANCE)

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, "swap_vault_dagger", inst.GUID, "swap_vault_dagger")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_vault_dagger", "swap_vault_dagger")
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

    inst.AnimState:SetBank("vault_dagger")
    inst.AnimState:SetBuild("vault_dagger")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sharp")
    inst:AddTag("weapon")
    inst:AddTag("throw_line")
    inst:AddTag("shadowlevel")
    inst:AddTag("rechargeable")
    inst:AddTag("weaponreticulespawner")

    inst:AddComponent("aoetargeting")
    inst.components.aoetargeting:SetAllowWater(true)
    inst.components.aoetargeting:SetRange(TUNING.OE_VAULT_DAGGER.ULT.RANGE)
    inst.components.aoetargeting.reticule.reticuleprefab = "reticulelong"
    inst.components.aoetargeting.reticule.pingprefab = "reticulelongping"
    inst.components.aoetargeting.reticule.targetfn = OnUltTarget
    inst.components.aoetargeting.reticule.mousetargetfn = OnUltMouseTarget
    inst.components.aoetargeting.reticule.updatepositionfn = OnUltUpdatePosition
    inst.components.aoetargeting.reticule.validcolour = { 1, 0.75, 0, 1 }
    inst.components.aoetargeting.reticule.invalidcolour = { 0.5, 0, 0, 1 }
    inst.components.aoetargeting.reticule.ease = true
    inst.components.aoetargeting.reticule.mouseenabled = true

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.ult_cooldown = TUNING.OE_VAULT_DAGGER.COOLDOWN
    inst.ult_reticule_prefab = "reticulelong"

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_VAULT_DAGGER.SHADOWLEVEL)

    inst:AddComponent("multithruster")
    inst.components.multithruster:SetActivationMode("alternative")
    inst.components.multithruster:SetEnabled(true)

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.OE_VAULT_DAGGER.DAMAGE)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(OnCastUlt)
    inst.components.aoespell:SetCanCastFn(OnCanCastUlt)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_VAULT_DAGGER.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_VAULT_DAGGER.USES)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(TUNING.OE_VAULT_DAGGER.COOLDOWN)
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)
    inst.components.rechargeable:Discharge(0)

    inst:AddComponent("blowpipeprojectile")
    inst.components.blowpipeprojectile:SetHitDist(1.5)
    inst.components.blowpipeprojectile:SetSpeed(30)
    inst.components.blowpipeprojectile:SetStimuli("strong")
    inst.components.blowpipeprojectile:SetOnThrownFn(OnUltThrown)
    inst.components.blowpipeprojectile:SetOnHitFn(OnUltHit)
    inst.components.blowpipeprojectile:SetOnMissFn(OnUltMiss)

    inst:ListenForEvent("enterlimbo", OnEnterLimbo)
    inst:ListenForEvent("exitlimbo", OnExitLimbo)

    local owner = inst.components.equippable ~= nil and inst.components.equippable:IsEquipped()
    and inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

    if owner ~= nil then
        OnShowEquippedFX(inst, owner)
    elseif not inst:IsInLimbo() then
        OnShowGroundFX(inst)
    end

    OnUpdateUltTargeting(inst)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("vault_dagger", fn, assets, prefabs)