local assets =
{
    Asset("ANIM", "anim/accessory_minotaurblood.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local function OnApplyStatus(inst, bonus)
    if inst._bonusstats then
        return false
    end

    inst._bonusstats = bonus

    if inst.components.health ~= nil then
        local current_health = inst.health_percent or inst.components.health:GetPercent()
        inst.health_percent = nil

        inst.components.health:SetMaxHealth(inst.components.health.maxhealth + bonus)
        inst.components.health:SetPercent(current_health)
    end

    if inst.components.sanity ~= nil then
        local current_sanity = inst.sanity_percent or inst.components.sanity:GetPercent()
        inst.sanity_percent = nil

        inst.components.sanity:SetMax(inst.components.sanity.max - bonus)
        inst.components.sanity:SetPercent(current_sanity)
    end

    return true
end

local function OnRemoveStatus(inst)
    if not inst._bonusstats then
        return
    end

    if inst.components.health ~= nil then
        local current_health = inst.health_percent or inst.components.health:GetPercent()
        inst.health_percent = nil

        inst.components.health:SetMaxHealth(inst.components.health.maxhealth - inst._bonusstats)
        inst.components.health:SetPercent(current_health)
    end

    if inst.components.sanity ~= nil then
        local current_sanity = inst.sanity_percent or inst.components.sanity:GetPercent()
        inst.sanity_percent = nil

        inst.components.sanity:SetMax(inst.components.sanity.max + inst._bonusstats)
        inst.components.sanity:SetPercent(current_sanity)
    end

    inst._bonusstats = nil
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OnApplyStatus(owner, TUNING.OE_ACCESSORIES.MINOTAURBLOOD.BONUS)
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

    inst.AnimState:SetBank("accessory_minotaurblood")
    inst.AnimState:SetBuild("accessory_minotaurblood")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("shadowlevel")

    inst.pickupsound = "metal"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_ACCESSORIES.MINOTAURBLOOD.SHADOWLEVEL)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.dapperness = -TUNING.DAPPERNESS_MED_LARGE
    inst.components.equippable.is_magic_dapperness = true

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_minotaurblood", fn, assets)