local assets =
{
    Asset("ANIM", "anim/rockyclaw.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("rockyclaw")
    inst.AnimState:SetBuild("rockyclaw")
    inst.AnimState:PlayAnimation("r2")

    inst.pickupsound = "rock"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("bait")
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(true)

    inst:AddComponent("tradable")
    inst.components.tradable.rocktribute = TUNING.OE_ROCKYGAUNTLET.ROCK_TRIBUTE

    inst:AddComponent("repairer")
    inst.components.repairer.repairmaterial = MATERIALS.STONE
    inst.components.repairer.healthrepairvalue = TUNING.REPAIR_CUTSTONE_HEALTH * 2 -- 100

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("rockyclaw", fn, assets)