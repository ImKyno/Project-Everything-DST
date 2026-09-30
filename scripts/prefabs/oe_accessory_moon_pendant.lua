local assets =
{
    Asset("ANIM", "anim/accessory_moon_pendant.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local MOON_BUFF_KEY = "accessory_moon_pendant"

local MOON_BUFFS =
{
    quarter =
    {
        damage = TUNING.OE_ACCESSORIES.MOON_PENDANT.DAMAGE.QUARTER,
        speed = TUNING.OE_ACCESSORIES.MOON_PENDANT.SPEED.QUARTER,
        sanity = TUNING.DAPPERNESS_MED,
    },

    half =
    {
        damage = TUNING.OE_ACCESSORIES.MOON_PENDANT.DAMAGE.HALF,
        speed = TUNING.OE_ACCESSORIES.MOON_PENDANT.SPEED.HALF,
        sanity = TUNING.DAPPERNESS_MED_LARGE,
    },

    threequarter =
    {
        damage = TUNING.OE_ACCESSORIES.MOON_PENDANT.DAMAGE.THREEQUARTER,
        speed = TUNING.OE_ACCESSORIES.MOON_PENDANT.SPEED.THREEQUARTER,
        sanity = TUNING.DAPPERNESS_LARGE,
    },

    full =
    {
        damage = TUNING.OE_ACCESSORIES.MOON_PENDANT.DAMAGE.FULL,
        speed = TUNING.OE_ACCESSORIES.MOON_PENDANT.SPEED.FULL,
        sanity = TUNING.DAPPERNESS_HUGE,
        health = TUNING.OE_ACCESSORIES.MOON_PENDANT.HEALTH.FULL,
    },

    glassed =
    {
        damage = TUNING.OE_ACCESSORIES.MOON_PENDANT.DAMAGE.GLASSED,
        speed = TUNING.OE_ACCESSORIES.MOON_PENDANT.SPEED.GLASSED,
        sanity = TUNING.DAPPERNESS_HUGE,
        health = TUNING.OE_ACCESSORIES.MOON_PENDANT.HEALTH.FULL,
    },
}

local function OnDropped(inst)
    inst.Light:Enable(true)
end

local function OnPutInInventory(inst)
    inst.Light:Enable(false)
end

local function IsMoonBuffActive()
    if TheWorld:HasTag("cave") then
        return false -- No moon in caves!
    end

    return TheWorld.state.isnight == true
end

local function RemoveDamageBuff(inst, owner)
    if owner ~= nil and owner.components.combat ~= nil then
        owner.components.combat.externaldamagemultipliers:RemoveModifier(inst, MOON_BUFF_KEY)
    end
end

local function RemoveHealthTask(inst)
    if inst._healthtask ~= nil then
        inst._healthtask:Cancel()
        inst._healthtask = nil
    end
end

local function StartHealthRegen(inst, owner)
    RemoveHealthTask(inst)

    inst._healthtask = inst:DoPeriodicTask(2, function()
        if inst._owner ~= owner then
            RemoveHealthTask(inst)

            return
        end

        if not IsMoonBuffActive() then
            return
        end

        local moonphase = TheWorld.state.moonphase
        local buff = MOON_BUFFS[moonphase]

        if buff == nil or buff.health == nil then
            return
        end

        if owner.components.health ~= nil and not owner.components.health:IsDead() then
            owner.components.health:DoDelta(buff.health, false, MOON_BUFF_KEY)
        end
    end)
end

local function RemoveMoonBuffs(inst, owner)
    RemoveDamageBuff(inst, owner)
    RemoveHealthTask(inst)

    if inst.components.equippable ~= nil then
        inst.components.equippable.walkspeedmult = 1
        inst.components.equippable.dapperness = 0
    end
end

local function OnUpdateMoonBuff(inst, owner)
    if owner == nil or inst._owner ~= owner then
        return
    end

    RemoveDamageBuff(inst, owner)
    RemoveHealthTask(inst)

    inst.components.equippable.walkspeedmult = 1
    inst.components.equippable.dapperness = 0

    if not IsMoonBuffActive() then
        return
    end

    local moonphase = TheWorld.state.moonphase
    local buff = MOON_BUFFS[moonphase]

    if buff == nil then
        return
    end

    inst.components.equippable.walkspeedmult = buff.speed or 1
    inst.components.equippable.dapperness = buff.sanity or 0

    if owner.components.combat ~= nil and buff.damage ~= nil then
        owner.components.combat.externaldamagemultipliers:SetModifier(inst, buff.damage, MOON_BUFF_KEY)
    end

    if buff.health ~= nil then
        StartHealthRegen(inst, owner)
    end
end

local function OnMoonBuffChanged(inst)
    if inst._owner ~= nil then
        OnUpdateMoonBuff(inst, inst._owner)
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst._owner = owner

        inst:WatchWorldState("isnight", OnMoonBuffChanged)
        inst:WatchWorldState("moonphase", OnMoonBuffChanged)

        OnUpdateMoonBuff(inst, owner)
    end
end

local function OnUnequip(inst, owner)
    inst:StopWatchingWorldState("isnight", OnMoonBuffChanged)
    inst:StopWatchingWorldState("moonphase", OnMoonBuffChanged)

    if owner ~= nil then
        RemoveMoonBuffs(inst, owner)
    else
        RemoveHealthTask(inst)

        if inst.components.equippable ~= nil then
            inst.components.equippable.walkspeedmult = 1
            inst.components.equippable.dapperness = 0
        end
    end

    inst._owner = nil
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetFalloff(0.4)
    inst.Light:SetIntensity(.3)
    inst.Light:SetRadius(0.5)
    inst.Light:SetColour(237 / 255, 237 / 255, 209 / 255)
    inst.Light:Enable(true)

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_moon_pendant")
    inst.AnimState:SetBuild("accessory_moon_pendant")
    inst.AnimState:PlayAnimation("idle")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._owner = nil
    inst._healthtask = nil

    inst:AddComponent("inspectable")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.walkspeedmult = 1
    inst.components.equippable.dapperness = 0

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_moon_pendant", fn, assets)