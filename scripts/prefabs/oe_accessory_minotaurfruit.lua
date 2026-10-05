local assets =
{
    Asset("ANIM", "anim/accessory_minotaurfruit.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "tophat_shadow_fx",
}

local BONUS_STATS = TUNING.OE_ACCESSORIES.MINOTAURFRUIT.BONUS
local PENALTY_STATS = TUNING.OE_ACCESSORIES.MINOTAURFRUIT.PENALTY

local function OnApplyStatus(inst, bonus, penalty)
    if inst._bonusstats then
        return false
    end

    inst._bonusstats = bonus
    inst._penaltystats = penalty

    if inst.components.health ~= nil then
        local current_health = inst.health_percent or inst.components.health:GetPercent()
        inst.health_percent = nil

        inst.components.health:SetMaxHealth(inst.components.health.maxhealth - penalty)
        inst.components.health:SetPercent(current_health)
    end

    if inst.components.hunger ~= nil then
        local current_hunger = inst.hunger_percent or inst.components.hunger:GetPercent()
        inst.hunger_percent = nil

        inst.components.hunger:SetMax(inst.components.hunger.max + bonus)
        inst.components.hunger:SetPercent(current_hunger)
    end

    if inst.components.sanity ~= nil then
        local current_sanity = inst.sanity_percent or inst.components.sanity:GetPercent()
        inst.sanity_percent = nil

        inst.components.sanity:SetMax(inst.components.sanity.max - penalty)
        inst.components.sanity:SetPercent(current_sanity)
    end

    return true
end

local function OnRemoveStatus(inst)
    if not (inst._bonusstats and inst._penaltystats) then
        return
    end

    if inst.components.health ~= nil then
        local current_health = inst.health_percent or inst.components.health:GetPercent()
        inst.health_percent = nil

        inst.components.health:SetMaxHealth(inst.components.health.maxhealth + inst._penaltystats)
        inst.components.health:SetPercent(current_health)
    end

    if inst.components.hunger ~= nil then
        local current_hunger = inst.hunger_percent or inst.components.hunger:GetPercent()
        inst.hunger_percent = nil

        inst.components.hunger:SetMax(inst.components.hunger.max - inst._bonusstats)
        inst.components.hunger:SetPercent(current_hunger)
    end

    if inst.components.sanity ~= nil then
        local current_sanity = inst.sanity_percent or inst.components.sanity:GetPercent()
        inst.sanity_percent = nil

        inst.components.sanity:SetMax(inst.components.sanity.max + inst._penaltystats)
        inst.components.sanity:SetPercent(current_sanity)
    end

    inst._bonusstats = nil
end

local function OnHideFX(inst)
    if inst.fx ~= nil then
        inst.fx:Remove()
        inst.fx = nil
    end
end

local function OnShowFX(inst)
    if inst.fx == nil then
        inst.fx = SpawnPrefab("tophat_shadow_fx")
        inst.fx.entity:SetParent(inst.entity)

        inst.fx.Follower:FollowSymbol(inst.GUID, "accessory", 0, 20, 0, true)
    end
end

local function OnUpdateFX(inst)
    if inst.components.inventoryitem ~= nil then
        if inst.components.inventoryitem:IsHeld() then
            OnHideFX(inst)
        else
            OnShowFX(inst)
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OnApplyStatus(owner, BONUS_STATS, PENALTY_STATS)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        OnRemoveStatus(owner)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_minotaurfruit")
    inst.AnimState:SetBuild("accessory_minotaurfruit")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("shadowlevel")

    inst.pickupsound = "vegetation_firm"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnUpdateFX)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnUpdateFX)

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_ACCESSORIES.MINOTAURFRUIT.SHADOWLEVEL)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.dapperness = -TUNING.DAPPERNESS_MED_LARGE
    inst.components.equippable.is_magic_dapperness = true

    inst:DoTaskInTime(0, OnUpdateFX)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_minotaurfruit", fn, assets, prefabs)