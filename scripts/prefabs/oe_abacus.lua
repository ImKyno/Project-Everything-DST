local assets =
{
    Asset("ANIM", "anim/abacus.zip"),
    Asset("ANIM", "anim/swap_abacus.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local function OnGetKnowledge(owner)
    if owner == nil then
        return "normal"
    end

    for _, prefab in ipairs(TUNING.OE_ABACUS.SMART_CHARACTERS) do
        if owner.prefab == prefab then
            return "very_smart"
        end
    end

    for _, prefab in ipairs(TUNING.OE_ABACUS.DUMB_CHARACTERS) do
        if owner.prefab == prefab then
            return "dumb_as_heck"
        end
    end

    return "normal"
end

local function OnGetDamage(owner)
    local min = TUNING.OE_ABACUS.DAMAGE.MIN
    local max = TUNING.OE_ABACUS.DAMAGE.MAX
    local exponent = TUNING.OE_ABACUS.EXPONENT

    local smartness = OnGetKnowledge(owner)

    if smartness == "very_smart" then
        max = max * 1.5
        exponent = exponent * 0.5
    elseif smartness == "dumb_as_heck" then
        max = max * 0.5
        exponent = exponent * 2
    end

    local roll = math.random() ^ exponent

    return min + (max - min) * roll
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("book_closed", skin_build, "swap_abacus", inst.GUID, "swap_abacus")
        else
            owner.AnimState:OverrideSymbol("book_closed", "swap_abacus", "swap_abacus")
        end
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("unequipskinneditem", inst:GetSkinName())
        end

        owner.AnimState:ClearOverrideSymbol("book_closed")

        if owner.prefab == "sewing_mannequin" then
            owner.AnimState:Hide("ARM_carry")
            owner.AnimState:Show("ARM_normal")
        end
    end
end

local function OnEquipToModel(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, "swap_abacus", inst.GUID, "swap_abacus")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_abacus", "swap_abacus")
        end

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("abacus")
    inst.AnimState:SetBuild("abacus")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("abacus")
    inst:AddTag("weapon")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(true)

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(OnGetDamage)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModel)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_ABACUS.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ABACUS.USES)
    inst.components.finiteuses:SetOnFinished(inst.Remove)

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("abacus", fn, assets)