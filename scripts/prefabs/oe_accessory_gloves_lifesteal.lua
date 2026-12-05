local assets =
{
    Asset("ANIM", "anim/accessory_gloves_lifesteal.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local AMOUNT_MIN = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.AMOUNT.MIN
local AMOUNT_MAX = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.AMOUNT.MAX

local function OnKilled(owner, data)
    local victim = data ~= nil and data.victim or nil

    if victim ~= nil and not victim:HasAnyTag(NON_LIFEFORM_TARGET_TAGS) or victim:HasTag("lifedrainable") then
        if owner ~= nil and owner.components.health ~= nil then
            owner.components.health:DoDelta(math.random(AMOUNT_MIN, AMOUNT_MAX), nil, "accessory_gloves_lifesteal")
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst:ListenForEvent("killed", OnKilled, owner)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        inst:RemoveEventCallback("killed", OnKilled, owner)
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

    inst.AnimState:SetBank("accessory_gloves_lifesteal")
    inst.AnimState:SetBuild("accessory_gloves_lifesteal")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    inst.pickupsound = "cloth"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.USAGE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.PERISHTIME)
    inst.components.fueled:SetDepletedFn(inst.Remove)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable.dapperness = -TUNING.DAPPERNESS_MED
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("oe_accessory_gloves_lifesteal", fn, assets)