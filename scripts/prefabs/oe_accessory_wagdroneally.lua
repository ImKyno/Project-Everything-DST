local assets =
{
    Asset("ANIM", "anim/accessory_wagdroneally.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "wagdroneally",
}

local function OnWagDroneRemoved(inst)
    if inst.wagdrone ~= nil then
        inst:RemoveEventCallback("onremove", OnWagDroneRemoved, inst.wagdrone)
        inst.wagdrone = nil
    end
end

local function OnTestWagDroneSpawn(inst)
    if not inst.wagdrone and inst.components.spawner ~= nil and not inst.components.spawner:IsSpawnPending() then
        inst.components.spawner:ReleaseChild()
    end
end

local function OnGoAway(inst)
    if inst.wagdronetask ~= nil then
        inst.wagdronetask:Cancel()
        inst.wagdronetask = nil
    end

    local wagdrone = inst.wagdrone

    if wagdrone ~= nil then
        inst:RemoveEventCallback("onremove", OnWagDroneRemoved, wagdrone)

        inst.wagdrone = nil

        if wagdrone:IsValid() then
            wagdrone:PushEvent("despawn")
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
    inst.wagdrone = nil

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

        child.wagdrone = inst
        inst.wagdrone = child

        inst:ListenForEvent("onremove", OnWagDroneRemoved, child)

        if inst.components.fueled ~= nil and not inst.components.fueled:IsEmpty() and child.components.burnable ~= nil then
            child.components.burnable:Ignite()
        end
    end
end

local function OnFinished(inst)
    inst:Remove()
end

local function OnAttack(inst, drone)
    if inst.components.finiteuses ~= nil then
        if inst.components.finiteuses:GetUses() <= 0 then
            return
        end

        inst.components.finiteuses:Use(1)

        if inst.components.finiteuses:GetUses() <= 0 then
            OnGoAway(inst)
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst.wagdronetask = inst:DoTaskInTime(inst.wagdronespawndelay or 0, function()
            inst.wagdronetask = nil
            inst.worn = true

            OnTestWagDroneSpawn(inst)

            local wagdrone = inst.components.spawner.child

            if wagdrone ~= nil then
                inst.wagdrone = wagdrone

                if wagdrone.components.follower ~= nil then
                    wagdrone.components.follower:SetLeader(owner)
                end

                wagdrone.sg:GoToState("idle_off")
            end
        end)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        inst.worn = nil

        OnGoAway(inst)
    end
end

local function OnMigration(inst)
    local wagdrone = inst.components.spawner ~= nil and inst.components.spawner.child
    return wagdrone or nil
end

local function OnPlayerDespawn(inst)
    local wagdrone = inst.components.spawner ~= nil and inst.components.spawner.child

    if not wagdrone then
        return
    end

    if wagdrone:IsValid() then
        if not (wagdrone.sg:HasStateTag("death") or wagdrone.sg:HasStateTag("busy")) then
            wagdrone.sg:GoToState("turnoff")
        else
            wagdrone.sg:GoToState("death")
        end
    end
end

local function OnSetup(inst)
    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
end

local function OnBroken(inst)
    if inst.components.equippable ~= nil then
        inst:RemoveComponent("equippable")

        inst:AddTag("broken")

        if inst.components.inspectable ~= nil then
            inst.components.inspectable.nameoverride = "BROKEN_FORGEDITEM"
        end
    end
end

local function OnRepaired(inst)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

    if owner ~= nil then
        owner:PushEvent("repair")
    end

    if inst.components.equippable == nil then
        OnSetup(inst)

        inst:RemoveTag("broken")

        if inst.components.inspectable ~= nil then
            inst.components.inspectable.nameoverride = nil
        end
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

    inst.AnimState:SetBank("accessory_wagdroneally")
    inst.AnimState:SetBuild("accessory_wagdroneally")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("show_broken_ui")
    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    inst.pickupsound = "metal"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("migrationpetowner")
    inst.components.migrationpetowner:SetPetFn(OnMigration)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.WAGDRONEALLY.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.WAGDRONEALLY.USES)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("spawner")
    inst.components.spawner:Configure("wagdroneally", 0)
    inst.components.spawner.onvacate = OnVacate
    inst.components.spawner.onoccupied = OnOccupied
    inst.components.spawner.overridespawnlocation = OnGetSpawnPoint
    inst.components.spawner.savenonpersistingchildasoccupied = true
    inst.components.spawner:CancelSpawning()

    inst:ListenForEvent("wagdroneallyattack", OnAttack)
    inst:ListenForEvent("player_despawn", OnPlayerDespawn)

    MakeHauntableLaunch(inst)
    MakeForgeRepairable(inst, FORGEMATERIALS.WAGPUNKBITS, OnBroken, OnRepaired)

    return inst
end

return Prefab("accessory_wagdroneally", fn, assets, prefabs)