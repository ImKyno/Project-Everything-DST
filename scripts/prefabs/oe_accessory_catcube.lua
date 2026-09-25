local assets =
{
    Asset("ANIM", "anim/accessory_catcube.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local CONVERSION_TIME   = TUNING.OE_ACCESSORIES.CATCUBE.CONVERSION.TIME
local CONVERSION_AMOUNT = TUNING.OE_ACCESSORIES.CATCUBE.CONVERSION.AMOUNT
local HEALTH_THRESHOLD  = TUNING.OE_ACCESSORIES.CATCUBE.CONVERSION.HEALTH_THRESHOLD
local SANITY_THRESHOLD  = TUNING.OE_ACCESSORIES.CATCUBE.CONVERSION.SANITY_THRESHOLD
local DAMAGE_MULT       = TUNING.OE_ACCESSORIES.CATCUBE.CONVERSION.DAMAGE_MULT

local function OnMeow(inst)
    inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/catcoon/pickup")
end

local function OnIsInCombat(inst)
    local combat = inst.components.combat

    if not combat then
        return false
    end

    local lastattacker = combat.lastattacker

    if lastattacker and lastattacker:IsValid()
    and (lastattacker.components.health == nil or not lastattacker.components.health:IsDead()) then
        if lastattacker.components.combat and lastattacker.components.combat.target == inst then
            return true
        end
    end

    local t = GetTime()

    return (math.max(combat.laststartattacktime or 0, combat.lastdoattacktime or 0) + 6 > t)
    or (combat:GetLastAttackedTime() + 6 > t)
end

local function OnHeal(inst, owner)
    if owner.components.health ~= nil and owner.components.health:GetPercent() < HEALTH_THRESHOLD and not owner.components.oldager
    and owner.components.hunger ~= nil and owner.components.hunger.current > 5
    and owner.components.sanity ~= nil and owner.components.sanity:GetPercent() > SANITY_THRESHOLD
    and not OnIsInCombat(owner) then
        owner.components.health:DoDelta(CONVERSION_AMOUNT, false, "accessory_catcube")
        owner.components.hunger:DoDelta(-CONVERSION_AMOUNT)
    end
end

local function OnGetBonusDamage(inst, target)
    return (target:HasAnyTag("hound", "warg") and DAMAGE_MULT) or 1
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst.task = inst:DoPeriodicTask(CONVERSION_TIME, OnHeal, nil, owner)

        if owner.components.damagetypebonus ~= nil then
            owner.components.damagetypebonus:AddBonusCallback(OnGetBonusDamage)
        end

        OnMeow(inst)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        if inst.task ~= nil then
            inst.task:Cancel()
            inst.task = nil
        end

        if owner.components.damagetypebonus ~= nil then
            owner.components.damagetypebonus:RemoveBonusCallback(OnGetBonusDamage)
        end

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
    inst:AddTag("_named")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:RemoveTag("_named")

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