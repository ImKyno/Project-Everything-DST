local assets =
{
    Asset("ANIM", "anim/accessory_magic_candle.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "magic_candle",
}

local function OnUpdateMagicCandleLight(inst)
    if inst.magic_candle == nil or not inst.magic_candle:IsValid() then
        return
    end

    local candle = inst.magic_candle
    local fueled = inst.components.fueled
    local burnable = candle.components.burnable

    if burnable == nil then
        return
    end

    if fueled:IsEmpty() then
        if burnable:IsBurning() then
            burnable:Extinguish()
        end

        return
    end

    if not burnable:IsBurning() then
        burnable:Ignite()
    end

    burnable:SetFXLevel(fueled:GetCurrentSection(), fueled:GetSectionPercent())
end

local function OnCreateMagicCandle(inst, owner)
    if owner == nil then
        return
    end

    if inst.magic_candle_marker == nil then
        inst.magic_candle_marker = SpawnPrefab("magic_candle_marker")

        if inst.magic_candle_marker then
            inst.magic_candle_marker.entity:SetParent(owner.entity)
            inst.magic_candle_marker.Transform:SetPosition(0, 0, 0)
        end
    end

    if inst.magic_candle == nil then
        inst.magic_candle = SpawnPrefab("magic_candle")

        if inst.magic_candle then
            inst.magic_candle.Follower:FollowSymbol(inst.magic_candle_marker.GUID, "marker", 2200, -100, 0)
        end
    end

    if inst.magic_candle ~= nil then
        OnUpdateMagicCandleLight(inst)
    end

    inst.magic_candle_marker:ListenForEvent("onremove", function()
        if inst.magic_candle ~= nil and inst.magic_candle:IsValid() then
            inst.magic_candle:Remove()
            inst.magic_candle = nil
        end
    end)
end

local function OnSpawnFX(inst)
    local fx = SpawnPrefab("shadow_puff")

    if fx.Follower == nil then
        fx.entity:AddFollower()
    end

    if fx ~= nil then
        fx.Follower:FollowSymbol(inst.GUID, "candle", 0, 0, 0)
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OnCreateMagicCandle(inst, owner)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        OnSpawnFX(inst)

        if inst.magic_candle ~= nil then
            inst.magic_candle:Remove()
            inst.magic_candle = nil
        end

        if inst.magic_candle_marker ~= nil then
            inst.magic_candle_marker:Remove()
            inst.magic_candle_marker = nil
        end
    end
end

local function CLIENT_PlayFuelSound(inst)
    local parent = inst.entity:GetParent()
    local container = parent ~= nil and (parent.replica.inventory or parent.replica.container) or nil

    if container ~= nil and container:IsOpenedBy(ThePlayer) then
        TheFocalPoint.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
    end
end

local function SERVER_PlayFuelSound(inst)
    local owner = inst.components.inventoryitem.owner

    if owner == nil then
        inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
    elseif inst.components.equippable:IsEquipped() and owner.SoundEmitter ~= nil then
        owner.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
    else
        inst.playfuelsound:push()

        if not TheNet:IsDedicated() then
            CLIENT_PlayFuelSound(inst)
        end
    end
end

local function OnTakeFuel(inst)
    SERVER_PlayFuelSound(inst)
end

local function OnDepleted(inst, data)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")

    OnSpawnFX(inst)
    
    if inst.magic_candle ~= nil then
        inst.magic_candle:Remove()
        inst.magic_candle = nil
    end

    if inst.magic_candle_marker ~= nil then
        inst.magic_candle_marker:Remove()
        inst.magic_candle_marker = nil
    end
end

local function OnFuelChange(newsection, oldsection, inst)
    OnUpdateMagicCandleLight(inst)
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

    inst.AnimState:SetBank("accessory_magic_candle")
    inst.AnimState:SetBuild("accessory_magic_candle")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("shadowlevel")

    inst.playfuelsound = net_event(inst.GUID, "accessory_magic_candle.playfuelsound")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:DoTaskInTime(0, inst.ListenForEvent, "accessory_magic_candle.playfuelsound", CLIENT_PlayFuelSound)

        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_ACCESSORIES.MAGIC_CANDLE.SHADOWLEVEL)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.NIGHTMARE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.MAGIC_CANDLE.FUEL)
    inst.components.fueled:SetTakeFuelFn(OnTakeFuel)
    inst.components.fueled:SetDepletedFn(OnDepleted)
    inst.components.fueled:SetSectionCallback(OnFuelChange)
    inst.components.fueled:SetUpdateFn(OnUpdateMagicCandleLight)
    inst.components.fueled.accepting = true

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_magic_candle", fn, assets, prefabs)