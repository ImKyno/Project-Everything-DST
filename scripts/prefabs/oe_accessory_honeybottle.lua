local assets =
{
    Asset("ANIM", "anim/accessory_honeybottle.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local function OnEquip(inst, owner)
    if owner ~= nil then
        
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    local FLOATER_DATA = { sym_build = "accessory_honeybottle", anim = "idle" }
    MakeInventoryFloatable(inst, "small", 0.1, { 0.8, 0.5, 0.8 }, true, -30, FLOATER_DATA)

    inst.AnimState:SetBank("accessory_honeybottle")
    inst.AnimState:SetBuild("accessory_honeybottle")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("show_spoilage")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.OE_ACCESSORIES.HONEYBOTTLE.PERISHTIME)
    inst.components.perishable:SetOnPerishFn(inst.Remove)
    inst.components.perishable:StartPerishing()

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_honeybottle", fn, assets, prefabs)