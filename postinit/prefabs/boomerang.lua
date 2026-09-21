local _G = GLOBAL

local RICOCHET_MUST_TAGS = { "_combat" }
local RICOCHET_CANT_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "wall", "companion", "player" }
local RICOCHET_CANT_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }

local function IsDepleted(inst)
    return inst.components.finiteuses ~= nil and inst.components.finiteuses:GetUses() <= 0
end

local function ReduceRicochetDamage(inst)
    local damage_loss = TUNING.OE_BOOMERANG.RICOCHET.DAMAGE_LOSS
    local minimum = TUNING.OE_BOOMERANG.RICOCHET.DAMAGE_MIN

    inst._ricochet_damage = inst._ricochet_damage or TUNING.OE_BOOMERANG.DAMAGE
    damage_loss = math.max(0, math.min(1, damage_loss))
    inst._ricochet_damage = math.max( minimum, inst._ricochet_damage * (1 - damage_loss))

    return inst._ricochet_damage
end

local function IsBeefaloAlly(beefalo)
    if beefalo ~= nil and beefalo:HasTag("beefalo") then
        local follower = beefalo.components.follower
        local leader = follower ~= nil and follower:GetLeader() or nil

        return leader ~= nil and leader:HasTag("bell")
    end

    return false
end

local function IsValidRicochetTarget(inst, owner, target)
    if target ~= nil and owner ~= nil then
        if inst._ricochets[target] or target == owner or IsBeefaloAlly(target) then
            return false
        end
    end

    if target ~= nil and target:HasTag("player") then
        return _G.TheNet:GetPVPEnabled()
    end

    if owner ~= nil and owner.components.combat ~= nil then
        if not owner.components.combat:CanTarget(target) then
            return false
        end

        if owner.components.combat:IsAlly(target) then
            return false
        end
    end

    return true
end

local function OnFindValidTargets(inst, owner)
    if inst._ricochets == nil then
        return nil
    end

    if (inst._ricochets_number or 0) >= TUNING.OE_BOOMERANG.RICOCHET.MAX_TARGETS then
        return nil
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local DIST = TUNING.OE_BOOMERANG.RICOCHET.DISTANCE
    local CANT_TAGS = _G.TheNet:GetPVPEnabled() and RICOCHET_CANT_TAGS_PVP or RICOCHET_CANT_TAGS

    local ents = _G.TheSim:FindEntities(x, y, z, DIST, RICOCHET_MUST_TAGS, CANT_TAGS)
    local valid_targets = {}

    for _, target in ipairs(ents) do
        if IsValidRicochetTarget(inst, owner, target) then
            table.insert(valid_targets, target)
        end
    end

    if #valid_targets <= 0 then
        return nil
    end

    table.sort(valid_targets, function(a, b)
        local ax, ay, az = a.Transform:GetWorldPosition()
        local bx, by, bz = b.Transform:GetWorldPosition()

        local adist = _G.distsq(x, z, ax, az)
        local bdist = _G.distsq(x, z, bx, bz)

        return adist < bdist
    end)

    return valid_targets[1]
end

local function OnDeath(player)
    return player and player.deathcause
end

local function OnDropped(inst)
    inst._ricochets_number = 0
    inst._ricochets = {}
    inst._ricochet_damage = TUNING.OE_BOOMERANG.DAMAGE

    inst._returning = false
    inst._ricocheting = false

    inst.AnimState:PlayAnimation("idle")

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.pushlandedevents = true
        inst:PushEvent("on_landed")
    end

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(TUNING.OE_BOOMERANG.DAMAGE)
    end
end

local function OnPutInInventory(inst)
    inst._ricochets_number = 0
    inst._ricochets = {}
    inst._ricochet_damage = TUNING.OE_BOOMERANG.DAMAGE

    inst._returning = false
    inst._ricocheting = false

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(TUNING.OE_BOOMERANG.DAMAGE)
    end
end

local function OnThrown(inst, owner, target)
    if target ~= owner then
        owner.SoundEmitter:PlaySound("dontstarve/wilson/boomerang_throw")
    end

    inst.AnimState:PlayAnimation("spin_loop", true)

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.pushlandedevents = false
    end
end

local function OnCaught(inst, catcher)
    if catcher ~= nil and catcher.components.inventory ~= nil and catcher.components.inventory.isopen then
        if inst.components.equippable ~= nil
        and not catcher.components.inventory:GetEquippedItem(inst.components.equippable.equipslot) then
            catcher.components.inventory:Equip(inst)
        else
            catcher.components.inventory:GiveItem(inst)
        end

        catcher:PushEvent("catch")
    end
end

local function ReturnToOwner(inst, owner)
    if IsDepleted(inst) then
        return
    end

    if owner ~= nil and not (IsDepleted(inst)) then
        owner.SoundEmitter:PlaySound("dontstarve/wilson/boomerang_return")

        inst._ricocheting = false
        inst._returning = true

        if inst.components.projectile ~= nil then
            inst.components.projectile:Throw(owner, owner)
        end
    end
end

local function OnRicochet(inst, owner, target)
    if target == nil then
        ReturnToOwner(inst, owner)
        return
    end

    inst._ricochets_number = (inst._ricochets_number or 0) + 1

    inst._returning = false
    inst._ricocheting = true

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(ReduceRicochetDamage(inst))
    end

    inst.components.projectile:Throw(owner, target)
end

local function OnHit(inst, owner, target)
    if IsDepleted(inst) then
        return
    end

    if inst._returning then
        inst._returning = false
        inst._ricocheting = false

        if inst.components.weapon ~= nil then
            inst.components.weapon:SetDamage(TUNING.OE_BOOMERANG.DAMAGE)
        end

        if owner == target then
            if inst._auto_catch then
                OnCaught(inst, owner)
            else
                OnDropped(inst)
            end

            return
        end

        return
    end

    if OnDeath(owner) then
        OnDropped(inst)
        return
    end

    if owner == target then
        OnCaught(inst, owner)
        return
    end

    inst._ricochets = inst._ricochets or {}
    inst._ricochets[target or 1] = true

    local next_target = nil

    if TUNING.OE_BOOMERANG.RICOCHET.CAN_RICOCHET then
        next_target = OnFindValidTargets(inst, owner)
    end

    if next_target ~= nil then
        OnRicochet(inst, owner, next_target)
    else
        ReturnToOwner(inst, owner)
    end

    if target ~= nil and target:IsValid() and target.components.combat ~= nil and not target:HasTag("player") then
        local impactfx = _G.SpawnPrefab("impact")

        if impactfx ~= nil then
            local follower = impactfx.entity:AddFollower()

            follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
            impactfx:FacePoint(inst.Transform:GetWorldPosition())
        end
    end
end

local function OnMiss(inst, owner, target)
    if owner == target then
        OnDropped(inst)
    else
        ReturnToOwner(inst, owner)
    end
end

local function BoomerangPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return
    end

    inst._ricochets_number = 0
    inst._ricochets = {}
    inst._ricochet_damage = TUNING.OE_BOOMERANG.DAMAGE

    inst._returning = false
    inst._ricocheting = false
    inst._auto_catch = TUNING.OE_BOOMERANG.CAN_AUTO_CATCH

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
        inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    end

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(TUNING.OE_BOOMERANG.DAMAGE)
        inst.components.weapon:SetRange(TUNING.OE_BOOMERANG.RANGE.MIN, TUNING.OE_BOOMERANG.RANGE.MAX)
    end

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:SetMaxUses(TUNING.OE_BOOMERANG.USES)
        inst.components.finiteuses:SetUses(TUNING.OE_BOOMERANG.USES)
    end

    if inst.components.projectile ~= nil then
        inst.components.projectile:SetCanCatch(true)
        inst.components.projectile:SetSpeed(14)
        inst.components.projectile:SetHitDist(1.5)
        inst.components.projectile:SetOnHitFn(OnHit)
        inst.components.projectile:SetOnMissFn(OnMiss)
        inst.components.projectile:SetOnCaughtFn(OnCaught)
        inst.components.projectile:SetOnThrownFn(OnThrown)
        inst.components.projectile:SetLaunchOffset(_G.Vector3(0, 0.2, 0))
    end

    inst:ListenForEvent("onputininventory", OnPutInInventory)
end

if TUNING.OE_BOOMERANG.ENABLED then
    AddPrefabPostInit("boomerang", BoomerangPostInit)
end