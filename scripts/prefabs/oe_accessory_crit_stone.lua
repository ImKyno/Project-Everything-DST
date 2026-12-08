local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/accessory_crit_stone.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local CRIT_STONE_STACK = TUNING.OE_ACCESSORIES.CRIT_STONE.STACK
local CRIT_STONE_MAX_STACKS = TUNING.OE_ACCESSORIES.CRIT_STONE.MAX_STACKS
local CRIT_STONE_CRIT_DAMAGE = TUNING.OE_ACCESSORIES.CRIT_STONE.CRITDAMAGE.MODIFIER

local function IsValidTarget(inst, target)
    if target ~= nil then
        for _, tag in pairs(TUNING.OE_ACCESSORIES.CRIT_STONE.VALID_TARGET_TAGS) do
            if target:HasTag(tag) then
                return true
            end
        end

        return target:HasTag("epic") and not target:HasTag("smallepic")
        and not TUNING.OE_ACCESSORIES.CRIT_STONE.INVALID_TARGET_PREFABS[target.prefab]
    end

    return false
end

local function OnMaxStacks(inst)
    local maxstacks = TUNING.OE_ACCESSORIES.CRIT_STONE.MAX_STACKS

    if inst.stacks >= maxstacks then
        inst:AddTag("hide_percentage")
    else
        inst:RemoveTag("hide_percentage")
    end
end

local function OnUpdateCritChance(inst)
    if inst._owner ~= nil then
        local critchance = inst.stacks * CRIT_STONE_STACK
        local damagebonus = inst.stacks >= CRIT_STONE_MAX_STACKS and CRIT_STONE_CRIT_DAMAGE or 0

        OEDebuffsDefs.CritDamage_AddBonus(inst._owner, inst, critchance, damagebonus)
    end
end

local function OnTargetDeath(inst, target)
    inst:RemoveEventCallback("death", inst.ontargetdeath, target)
    inst:RemoveEventCallback("onremove", inst.ontargetremoved, target)

    inst.trackedentities[target] = nil

    local maxstacks = CRIT_STONE_MAX_STACKS

    if inst.stacks >= maxstacks then
        return
    end

    inst.stacks = inst.stacks + 1

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:SetUses(inst.stacks)
    end

    -- Say something when gaining stacks!
    if inst._owner ~= nil then
        inst._owner:PushEvent("ongainstack", { item = inst })
    end

    OnMaxStacks(inst)
    OnUpdateCritChance(inst)
end

local function OnTargetRemoved(inst, target)
    inst:RemoveEventCallback("death", inst.ontargetdeath, target)

    inst.trackedentities[target] = nil
end

local function OnTrackTarget(inst, target)
    if inst.trackedentities[target] ~= nil then
        return
    end

    if not IsValidTarget(inst, target) then
        return
    end

    inst.trackedentities[target] = true

    inst:ListenForEvent("death", inst.ontargetdeath, target)
    inst:ListenForEvent("onremove", inst.ontargetremoved, target)

    if target.components.health ~= nil and target.components.health:IsDead() then
        inst.ontargetdeath(target)
    end
end

local function OnForgetTarget(inst, target)
    if inst.trackedentities == nil or inst.trackedentities[target] == nil then
        return
    end

    inst:RemoveEventCallback("death", inst.ontargetdeath, target)
    inst:RemoveEventCallback("onremove", inst.ontargetremoved, target)

    inst.trackedentities[target] = nil
end

local function OnForgetAllTargets(inst)
    inst.trackedentities = inst.trackedentities or {}

    for target in pairs(inst.trackedentities) do
        inst:OnForgetTarget(target)
    end
end

local function OnHitOther(owner, data, inst)
    local target = data ~= nil and data.target or nil

    if target ~= nil then
        OnTrackTarget(inst, target)
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst._owner = owner

        inst._onhitotherfn = function(owner, data)
            OnHitOther(owner, data, inst)
        end

        owner:ListenForEvent("onhitother", inst._onhitotherfn)

        OnUpdateCritChance(inst)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        if inst._onhitotherfn ~= nil then
            owner:RemoveEventCallback("onhitother", inst._onhitotherfn)
            inst._onhitotherfn = nil
        end

        OEDebuffsDefs.CritDamage_RemoveBonus(owner, inst)
    end

    inst._owner = nil

    inst:OnForgetAllTargets()
end

local function OnSparkle(inst)
    if not inst.AnimState:IsCurrentAnimation("sparkle") then
        inst.AnimState:PlayAnimation("sparkle")
        inst.AnimState:PushAnimation("idle", true)
    end

    inst:DoTaskInTime(10 + math.random(), OnSparkle)
end

local function GetStatus(inst, viewer)
    if inst.components.finiteuses ~= nil then
        local uses = inst.components.finiteuses:GetUses()
        local maxuses = inst.components.finiteuses.total
        local percent = uses / maxuses

        if percent >= 1 then
            return "SHARPENED"
        elseif percent >= 0.5 then
            return "HALF"
        else
            return "DULL"
        end
    end
end

local function OnSave(inst, data)
    data.stacks = inst.stacks
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst.stacks = math.min(data.stacks or 0, CRIT_STONE_MAX_STACKS)

        if inst.components.finiteuses ~= nil then
            inst.components.finiteuses:SetUses(inst.stacks)
        end

        OnMaxStacks(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("accessory_crit_stone")
    inst.AnimState:SetBuild("accessory_crit_stone")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    inst.pickupsound = "rock"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.stacks = 0
    inst.trackedentities = {}

    inst.OnTrackTarget = OnTrackTarget
    inst.OnForgetTarget = OnForgetTarget
    inst.OnForgetAllTargets = OnForgetAllTargets

    inst:AddComponent("furnituredecor")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(true)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(CRIT_STONE_MAX_STACKS)
    inst.components.finiteuses:SetUses(0)
    inst.components.finiteuses:SetDoesNotStartFull(true)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:DoTaskInTime(1, OnSparkle)

    inst.ontargetdeath = function(target)
        OnTargetDeath(inst, target)
    end

    inst.ontargetremoved = function(target)
        OnTargetRemoved(inst, target)
    end

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_crit_stone", fn, assets)