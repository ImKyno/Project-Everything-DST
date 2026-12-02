local assets =
{
    Asset("ANIM", "anim/accessory_boots_moose.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local SPEEDMULT = TUNING.OE_ACCESSORIES.BOOTS_MOOSE.SPEEDMULT
local THRESHOLD = TUNING.OE_ACCESSORIES.BOOTS_MOOSE.MOISTURE_THRESHOLD

-- TO DO: REMEMBER ME TO ACTIVATE THIS DURING THE ALPHA SO IT CAN ANNOY PEOPLE LOL
local function OnStartFoleySound(inst, owner)
    if inst._foleytask == nil and TUNING.OE_ACCESSORIES.BOOTS_MOOSE.ANNOYANCE then
        inst._foleytask = inst:DoPeriodicTask(0.5, function()
            if inst._owner ~= owner then
                OnStopFoleySound(inst)
                return
            end

            if owner ~= nil and owner.components.locomotor ~= nil then
                if owner.components.locomotor.wantstomoveforward then
                    inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/moose/attack", nil, 0.18)
                end
            end
        end)
    end
end

local function OnStopFoleySound(inst)
    if inst._foleytask ~= nil then
        inst._foleytask:Cancel()
        inst._foleytask = nil
    end
end

local function OnCheckSpeed(owner)
    return TheWorld.state.israining
    or (owner ~= nil and owner.components.moisture ~= nil and owner.components.moisture:GetMoisture() >= THRESHOLD)
end

local function OnUpdateSpeed(inst, owner)
    if owner ~= nil then
        if OnCheckSpeed(owner) then
            inst.components.equippable.walkspeedmult = SPEEDMULT
        else
            inst.components.equippable.walkspeedmult = 1
        end
    end
end

local function OnMoistureDelta(owner, data)
    if owner ~= nil then
        if owner._boots ~= nil then
            OnUpdateSpeed(owner._boots, owner)
        end
    end
end

local function OnRainChange(inst, israining)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner

    if owner ~= nil then
        OnUpdateSpeed(inst, owner)
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OnStopFoleySound(inst)

        if inst._owner ~= nil then
            inst:RemoveEventCallback("locomote", inst._onlocomote, inst._owner)
        end

        owner._boots = inst
        inst._owner = owner

        if owner.components.moisture ~= nil then
            inst:ListenForEvent("moisturedelta", OnMoistureDelta, owner)
        end

        inst:WatchWorldState("israining", OnRainChange)

        OnUpdateSpeed(inst, owner)

        inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/moose/attack", nil, 0.5)

        inst:ListenForEvent("locomote", inst._onlocomote, owner)

        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        owner._boots = nil

        OnStopFoleySound(inst)

        if inst._onlocomote ~= nil then
            inst:RemoveEventCallback("locomote", inst._onlocomote, owner)
        end

        if inst.components.equippable ~= nil then
            inst.components.equippable.walkspeedmult = 1
        end

        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

        inst:RemoveEventCallback("moisturedelta", OnMoistureDelta, owner)
        inst:StopWatchingWorldState("israining", OnRainChange)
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

    inst.AnimState:SetBank("accessory_boots_moose")
    inst.AnimState:SetBuild("accessory_boots_moose")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("waterproofer")
    inst:AddTag("_named")

    inst.pickupsound = "cloth"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:RemoveTag("_named")

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(TUNING.WATERPROOFNESS_SMALLMED)

    inst:AddComponent("named")
    inst.components.named.possiblenames = STRINGS.NAMES.ACCESSORY_BOOTS_MOOSE_RANDOM
    inst.components.named:PickNewName()

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.USAGE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.BOOTS_MOOSE.PERISHTIME)
    inst.components.fueled:SetDepletedFn(inst.Remove)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.walkspeedmult = 1

    inst._onlocomote = function(owner)
        if owner ~= nil and owner.components.locomotor ~= nil then
            if owner.components.locomotor.wantstomoveforward then
                OnStartFoleySound(inst, owner)
            else
                OnStopFoleySound(inst)
            end
        end
    end

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_boots_moose", fn, assets)