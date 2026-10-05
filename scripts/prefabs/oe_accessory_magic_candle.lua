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
    "shadow_puff",
}

local function OnLanded(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
	
    if TheWorld.Map:IsOceanAtPoint(x, y, z, false) then
        inst.AnimState:PlayAnimation("float")
    else
        inst.AnimState:PlayAnimation("idle")
    end
end

local function OnSpawnFX(inst)
    local fx = SpawnPrefab("shadow_puff")

    if fx ~= nil and inst.magiccandle ~= nil then
        if fx.Follower == nil then
            fx.entity:AddFollower()
        end

        fx.Follower:FollowSymbol(inst.magiccandle.GUID, "candle", 0, 100, 0)
    end
end

local function OnMagicCandleRemoved(inst)
    if inst.magiccandle ~= nil then
        inst:RemoveEventCallback("onremove", OnMagicCandleRemoved, inst.magiccandle)
        inst.magiccandle = nil
    end
end

local function OnTestMagicCandleSpawn(inst)
    if not inst.magiccandle and inst.components.spawner ~= nil and not inst.components.spawner:IsSpawnPending() then
        inst.components.spawner:ReleaseChild()
    end
end

local function OnGoAway(inst)
    if inst.magiccandletask ~= nil then
        inst.magiccandletask:Cancel()
        inst.magiccandletask = nil
    end

    local candle = inst.magiccandle

    if candle ~= nil then
        OnSpawnFX(inst, candle)

        inst:RemoveEventCallback("onremove", OnMagicCandleRemoved, candle)

        inst.magiccandle = nil

        if candle:IsValid() then
            candle:Remove()
        end
    end
end

local function OnGetSpawnPoint(inst)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or inst

    local pos = Vector3(owner.Transform:GetWorldPosition())
    local offset = nil
    local count = 0

    while offset == nil and count < 12 do
        local radius = 2 + math.random() * 2

        offset = FindWalkableOffset(pos, math.random() * TWOPI, radius, 12, false, false, nil, false, true)
        count = count + 1
    end

    if offset ~= nil then
        pos.x = pos.x + offset.x
        pos.z = pos.z + offset.z
    end

    return pos.x, 0, pos.z
end

local function OnOccupied(inst, child)
    inst.magiccandle = nil

    if child.components.follower ~= nil then
        child.components.follower:StopFollowing()
    end
end

local function OnVacate(inst, child)
    if not inst.worn then
        if inst.components.spawner ~= nil then
            inst.components.spawner:GoHome(child)
        end

        return
    end

    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

    if owner ~= nil then
        if child.components.follower ~= nil then
            child.components.follower:SetLeader(owner)
        end

        child.Transform:SetRotation(math.random() * 180)

        if child.components.locomotor ~= nil then
            child.components.locomotor:StopMoving()
        end

        child.magiccandle = inst
        inst.magiccandle = child

        inst:ListenForEvent("onremove", OnMagicCandleRemoved, child)

        if inst.components.fueled ~= nil and not inst.components.fueled:IsEmpty() and child.components.burnable ~= nil then
            child.components.burnable:Ignite()
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst.magiccandletask = inst:DoTaskInTime(inst.magiccandlespawndelay or 0, function()
            inst.magiccandletask = nil
            inst.worn = true

            OnTestMagicCandleSpawn(inst)

            local candle = inst.components.spawner.child

            if candle ~= nil then
                inst.magiccandle = candle

                if candle.components.follower ~= nil then
                    candle.components.follower:SetLeader(owner)
                end

                OnSpawnFX(inst, candle)
            end
        end)

        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        inst.worn = nil

        OnSpawnFX(inst)
        OnGoAway(inst)

        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end
    end
end

local function OnDepleted(inst, owner)
    if owner ~= nil and owner.SoundEmitter ~= nil then
        owner.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    else
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end

    OnSpawnFX(inst)
    OnGoAway(inst)

    inst:Remove()
end

local function OnMigration(inst)
    local candle = inst.components.spawner ~= nil and inst.components.spawner.child
    return candle or nil
end

local function OnPlayerDespawn(inst)
    local candle = inst.components.spawner ~= nil and inst.components.spawner.child

    if not candle then
        return
    end

    candle:PushEvent("despawn")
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

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_magic_candle")
    inst.AnimState:SetBuild("accessory_magic_candle")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("shadowlevel")
    inst:AddTag("shadow_item")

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

    inst:AddComponent("migrationpetowner")
    inst.components.migrationpetowner:SetPetFn(OnMigration)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_MED
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.NIGHTMARE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.MAGIC_CANDLE.FUEL)
    inst.components.fueled:SetTakeFuelFn(SERVER_PlayFuelSound)
    inst.components.fueled:SetDepletedFn(OnDepleted)
    inst.components.fueled.accepting = true

    inst:AddComponent("spawner")
    inst.components.spawner:Configure("magic_candle", 0)
    inst.components.spawner.onvacate = OnVacate
    inst.components.spawner.onoccupied = OnOccupied
    inst.components.spawner.overridespawnlocation = OnGetSpawnPoint
    inst.components.spawner.savenonpersistingchildasoccupied = true
    inst.components.spawner:CancelSpawning()
    
    inst:ListenForEvent("on_landed", OnLanded)
    inst:ListenForEvent("player_despawn", OnPlayerDespawn)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_magic_candle", fn, assets, prefabs)