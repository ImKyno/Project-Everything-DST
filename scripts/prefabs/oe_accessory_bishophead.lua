local assets =
{
    Asset("ANIM", "anim/accessory_bishophead.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "bishop_charge2_fx",
}

local function OnRepaired(inst, doer)
    if doer ~= nil then
        doer:PushEvent("repair")
    end
end

local function OnHitOther(owner, data)
    if owner ~= nil then
        if owner._bishophead_proc then
            return
        end

        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil then
            local target = data ~= nil and data.target or nil

            if target ~= nil then
                if accessory.components.rechargeable ~= nil and not accessory.components.rechargeable:IsCharged() then
                    return
                end

                if accessory.components.finiteuses ~= nil and accessory.components.finiteuses:GetUses() <= 0 then
                    return
                end

                local fx = SpawnPrefab("bishophead_charge")

                if fx ~= nil then
                    fx.Transform:SetPosition(target.Transform:GetWorldPosition())

                    fx.bishop_damage = accessory.bishop_damage
                    fx.bishop_stimuli = accessory.bishop_stimuli

                    fx:SetupCaster(owner)

                    if accessory.components.rechargeable ~= nil then
                        accessory.components.rechargeable:Discharge(TUNING.OE_ACCESSORIES.BISHOPHEAD.COOLDOWN)
                    end

                    if accessory.components.finiteuses ~= nil then
                        accessory.components.finiteuses:Use(1)
                    end
                end
            end
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("onhitother", OnHitOther)
        inst._owner = owner
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("onhitother", OnHitOther)
    end

    inst._owner = nil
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

    inst.AnimState:SetBank("accessory_bishophead")
    inst.AnimState:SetBuild("accessory_bishophead")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("rechargeable")

    inst.pickupsound = "metal"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._owner = nil

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(TUNING.OE_ACCESSORIES.BISHOPHEAD.COOLDOWN)
    inst.components.rechargeable:Discharge(0)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.BISHOPHEAD.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.BISHOPHEAD.USES)
    inst.components.finiteuses:SetOnFinished(inst.Remove)

    inst:AddComponent("repairable")
    inst.components.repairable.repairmaterial = MATERIALS.GEARS
    inst.components.repairable.finiteusesrepairable = true
    inst.components.repairable.noannounce = true
    inst.components.repairable.onrepaired = OnRepaired

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.walkspeedmult = TUNING.OE_ACCESSORIES.BISHOPHEAD.SLOW

    inst.bishop_damage = TUNING.OE_ACCESSORIES.BISHOPHEAD.DAMAGE
    inst.bishop_stimuli = "electric"

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_bishophead", fn, assets, prefabs)