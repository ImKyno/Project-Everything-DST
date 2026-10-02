
local assets =

{
    Asset("ANIM", "anim/compass_pointer.zip"),

    Asset("ANIM", "anim/compass_klaus.zip"),
    Asset("ANIM", "anim/swap_compass_klaus.zip"),

    -- Widget assets.
    Asset("ANIM", "anim/compass_klaus_bg.zip"),
    Asset("ANIM", "anim/compass_klaus_hud.zip"),
    Asset("ANIM", "anim/compass_klaus_needle.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local UPDATE_PERIOD = TUNING.OE_COMPASS_KLAUS.UPDATE_PERIOD

local function OnUpdateTarget(inst)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner

    if owner == nil or (inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped())
    or (inst.components.fueled ~= nil and inst.components.fueled.currentfuel <= 0) then
        inst.tracked_item = nil
        inst._hastarget:set(false)

        return
    end

    local target = inst.tracked_item

    if target ~= nil then
        if target:IsInLimbo() or not target.entity:IsVisible() then
            inst.tracked_item = nil
            target = nil
        end
    end

    if target == nil then
        target = inst.components.compassentitytracker ~= nil and inst.components.compassentitytracker:FindTarget(owner)
        inst.tracked_item = target
    end

    if target ~= nil then
        local x, _, z = target.Transform:GetWorldPosition()

        inst._targetpos.x:set(x)
        inst._targetpos.z:set(z)
        inst._hastarget:set(true)
    else
        inst._hastarget:set(false)
    end
end

local function OnRemovePointer(inst)
    if inst.pointer ~= nil then
        inst.pointer:Remove()
        inst.pointer = nil
    end
end

local function OnCreatePointer(inst)
    if TheNet:IsDedicated() or ThePlayer == nil then
        return nil
    end

    local pointer = CreateEntity()

    pointer.entity:AddTransform()
    pointer.entity:AddAnimState()

    pointer.AnimState:SetBank("compass_pointer")
    pointer.AnimState:SetBuild("compass_pointer")
    pointer.AnimState:PlayAnimation("idle")

    pointer.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    pointer.AnimState:SetLayer(LAYER_BACKGROUND)
    pointer.AnimState:SetSortOrder(4)

    pointer:AddTag("CLASSIFIED")
    pointer:AddTag("NOBLOCK")
    pointer:AddTag("NOCLICK")

    pointer.persists = false

    pointer.entity:SetParent(ThePlayer.entity)
    pointer.Transform:SetPosition(0, 0, 0)

    return pointer
end

local function OnUpdatePointer(inst)
    if TheNet:IsDedicated() or ThePlayer == nil then
        OnRemovePointer(inst)

        return
    end

    local inventory = ThePlayer.replica.inventory
    local isheld = inventory ~= nil and inventory:IsHolding(inst, true)

    if not isheld or not inst._hastarget:value() then
        OnRemovePointer(inst)

        return
    end

    if inst.pointer == nil then
        inst.pointer = OnCreatePointer(inst)
    end

    if inst.pointer == nil then
        return
    end

    local tx = inst._targetpos.x:value()
    local tz = inst._targetpos.z:value()
    local x, _, z = ThePlayer.Transform:GetWorldPosition()

    local angle = math.atan2(tz - z, tx - x) / DEGREES
    local player_rotation = ThePlayer.Transform:GetRotation()

    inst.pointer.Transform:SetRotation(-angle + 90 - player_rotation)
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        owner.AnimState:OverrideSymbol("swap_object", "swap_compass_klaus", "swap_compass_klaus")

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")

        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end

        if owner.components.maprevealable ~= nil then
            owner.components.maprevealable:AddRevealSource(inst, "compassklausbearer")
        end

        owner:AddTag("compassklausbearer")

        inst.tracked_item = nil

        OnUpdateTarget(inst)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")

        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

        if owner.components.maprevealable ~= nil then
            owner.components.maprevealable:RemoveRevealSource(inst)
        end

        owner:RemoveTag("compassklausbearer")

        inst.tracked_item = nil
        inst._hastarget:set(false)
    end
end

local function OnEquipToModel(inst, owner, from_ground)
    if inst.components.fueled ~= nil then
        inst.components.fueled:StopConsuming()
    end

    if owner.components.maprevealable ~= nil then
        owner.components.maprevealable:RemoveRevealSource(inst)
    end

    owner:RemoveTag("compassklausbearer")

    inst.tracked_item = nil
    inst._hastarget:set(false)
end

local function OnDepleted(inst)
    if inst.components.equippable ~= nil and inst.components.inventoryitem ~= nil
    and inst.components.inventoryitem.owner ~= nil then
        local data =
        {
            prefab    = inst.prefab,
            equipslot = inst.components.equippable.equipslot,
            announce  = "ANNOUNCE_COMPASS_OUT",
        }

        inst.components.inventoryitem.owner:PushEvent("itemranout", data)
    end

    inst.tracked_item = nil
    inst._hastarget:set(false)

    inst:Remove()
end

local function OnAttack(inst, attacker, target)
    if inst.components.fueled ~= nil then
        inst.components.fueled:DoDelta(inst.components.fueled.maxfuel * TUNING.COMPASS_ATTACK_DECAY_PERCENT)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "med", 0.1, 0.6)

    inst.AnimState:SetBank("compass_klaus")
    inst.AnimState:SetBuild("compass_klaus")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("weapon")
    inst:AddTag("compass_klaus")
    inst:AddTag("compassentitytracker")

    inst._targetmode = net_byte(inst.GUID, "compass_klaus._targetmode")
    inst._targetmode:set(1)

    inst._hastarget = net_bool(inst.GUID, "_hastarget")
    inst._targetpos = { x = net_float(inst.GUID, "_targetpos.x"), z = net_float(inst.GUID, "_targetpos.z") }
    inst._hastarget:set(false)

    inst._targetcount = net_smallbyte(inst.GUID, "compass_klaus.targetcount")
    inst._targetcount:set(#TUNING.OE_COMPASS_KLAUS.TARGETS)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:DoPeriodicTask(FRAMES, OnUpdatePointer)
        inst:ListenForEvent("onremove", OnRemovePointer)

        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.UNARMED_DAMAGE)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModel)

    -- inst:AddComponent("fueled")
    -- inst.components.fueled.fueltype = FUELTYPE.MAGIC
    -- inst.components.fueled:InitializeFuelLevel(TUNING.OE_COMPASS_KLAUS.FUEL)
    -- inst.components.fueled:SetDepletedFn(OnDepleted)

    inst:AddComponent("compassentitytracker")
    inst.components.compassentitytracker:SetTargets(TUNING.OE_COMPASS_KLAUS.TARGETS)
    inst.components.compassentitytracker:SetTargetMode(inst._targetmode)
    inst.components.compassentitytracker:SetUpdateTargetFn(OnUpdateTarget)

    inst.tracked_item = nil
    inst._update_target_fn = OnUpdateTarget

    inst:DoPeriodicTask(UPDATE_PERIOD, OnUpdateTarget)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("compass_klaus", fn, assets)