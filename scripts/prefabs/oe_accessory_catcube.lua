local assets =
{
    Asset("ANIM", "anim/accessory_catcube.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local DOG_TAGS = { "hound", "warg" }
local DAMAGE_MULT = TUNING.OE_ACCESSORIES.CATCUBE.DAMAGE_MULT
local DEFENSE_MULT = TUNING.OE_ACCESSORIES.CATCUBE.DEFENSE_MULT

local function OnMeow(inst)
    inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/catcoon/pickup")
end

local function OnGetBonusDamage(inst, target)
    return (target:HasAnyTag(DOG_TAGS) and DAMAGE_MULT) or 1
end

local function OnAddTypeResist(inst, tags, src, pct, key)
    if inst.components.damagetyperesist ~= nil then
        for _, tag in ipairs(tags) do
            inst.components.damagetyperesist:AddResist(tag, src, pct, key)
        end
    end
end

local function OnRemoveTypeResist(inst, tags, src, key)
    if inst.components.damagetyperesist ~= nil then
        for _, tag in ipairs(tags) do
            inst.components.damagetyperesist:RemoveResist(tag, src, key)
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        if owner.components.damagetypebonus ~= nil then
            owner.components.damagetypebonus:AddBonusCallback(OnGetBonusDamage)
        end

        OnAddTypeResist(owner, DOG_TAGS, inst, DEFENSE_MULT, "catcube")

        OnMeow(inst)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        if owner.components.damagetypebonus ~= nil then
            owner.components.damagetypebonus:RemoveBonusCallback(OnGetBonusDamage)
        end

        OnRemoveTypeResist(owner, DOG_TAGS, inst, "catcube")

        OnMeow(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_catcube")
    inst.AnimState:SetBuild("accessory_catcube")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("show_spoilage")
    inst:AddTag("pigelderfood")
    inst:AddTag("_named")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:RemoveTag("_named")

    inst:AddComponent("tradable")
    inst:AddComponent("inspectable")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnMeow)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnMeow)

    inst:AddComponent("named")
    inst.components.named.possiblenames = STRINGS.NAMES.ACCESSORY_CATCUBE_RANDOM
    inst.components.named:PickNewName()

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.OE_ACCESSORIES.CATCUBE.PERISHTIME)
    inst.components.perishable:SetOnPerishFn(inst.Remove)
    inst.components.perishable:StartPerishing()

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)
    AddHauntableCustomReaction(inst, OnMeow, true, nil, true)

    return inst
end

return Prefab("accessory_catcube", fn, assets)