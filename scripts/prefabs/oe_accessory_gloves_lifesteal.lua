local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/accessory_gloves_lifesteal.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "debuff_lifesteal_particles_fx",
}

local LIFESTEAL_AMOUNT = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.AMOUNT
local LIFESTEAL_DURATION = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.DURATION
local LIFESTEAL_INTERVAL = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.INTERVAL

local function OnKilled(owner, data)
    OEDebuffsDefs.Lifesteal_Apply(owner, data, LIFESTEAL_DURATION, LIFESTEAL_INTERVAL, LIFESTEAL_AMOUNT, false)
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end

        inst:ListenForEvent("killed", OnKilled, owner)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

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
    inst.components.equippable.dapperness = TUNING.CRAZINESS_SMALL
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_gloves_lifesteal", fn, assets, prefabs)