local assets =
{
    Asset("ANIM", "anim/accessory_moon_pendant.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local MOON_BUFF_KEY = "accessory_moon_pendant"
local MOON_FUEL_REGEN_TICK = TUNING.OE_ACCESSORIES.MOON_PENDANT.FUEL_REGEN_TICK
local MOON_FUEL_REGEN_PERCENT = TUNING.OE_ACCESSORIES.MOON_PENDANT.FUEL_REGEN_PERCENT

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

local function IsMoonBuffActive()
    if TheWorld:HasTag("cave") then
        return false -- No moon in the Caves!
    end

    return TheWorld.state.isnight == true
end

local function OnRemoveDamageBuff(inst, owner)
    if owner ~= nil and owner.components.combat ~= nil then
        owner.components.combat.externaldamagemultipliers:RemoveModifier(inst, MOON_BUFF_KEY)
    end
end

local function OnRemoveHealthTask(inst)
    if inst._healthtask ~= nil then
        inst._healthtask:Cancel()
        inst._healthtask = nil
    end
end

local function OnStartHealthRegen(inst, owner)
    OnRemoveHealthTask(inst)

    inst._healthtask = inst:DoPeriodicTask(2, function()
        if inst._owner ~= owner then
            OnRemoveHealthTask(inst)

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

local function OnRemoveFuelRegenTask(inst)
    if inst._fuelregentask ~= nil then
        inst._fuelregentask:Cancel()
        inst._fuelregentask = nil
    end
end

local function OnStartFuelRegen(inst)
    OnRemoveFuelRegenTask(inst)

    if inst.components.fueled ~= nil and inst.components.equippable ~= nil and inst.components.inventoryitem ~= nil then
        inst._fuelregentask = inst:DoPeriodicTask(MOON_FUEL_REGEN_TICK, function()
            if inst.components.equippable:IsEquipped() or inst.components.inventoryitem:IsHeld() then
                OnRemoveFuelRegenTask(inst)

                return
            end

            if not TheWorld.state.isfullmoon then
                OnRemoveFuelRegenTask(inst)

                return
            end

            if inst.components.fueled.currentfuel < inst.components.fueled.maxfuel then
                inst.components.fueled:SetPercent(math.min(1, inst.components.fueled:GetPercent() + MOON_FUEL_REGEN_PERCENT))
            end
        end)
    end
end

local function OnUpdateMoonState(inst)
    if inst.components.fueled ~= nil and inst.components.equippable ~= nil and inst.components.inventoryitem ~= nil then
        local equipped = inst.components.equippable:IsEquipped()
        local held = inst.components.inventoryitem:IsHeld()

        if equipped and inst._owner ~= nil then
            OnRemoveFuelRegenTask(inst)
            OnRemoveDamageBuff(inst, inst._owner)
            OnRemoveHealthTask(inst)

            inst.components.equippable.walkspeedmult = 1
            inst.components.equippable.dapperness = 0

            if not IsMoonBuffActive() then
                inst.components.fueled:StopConsuming()

                return
            end

            local moonphase = TheWorld.state.moonphase
            local buff = MOON_BUFFS[moonphase]

            if buff == nil then
                inst.components.fueled:StopConsuming()

                return
            end

            inst.components.equippable.walkspeedmult = buff.speed or 1
            inst.components.equippable.dapperness = buff.sanity or 0

            if inst._owner.components.combat ~= nil and buff.damage ~= nil then
                inst._owner.components.combat.externaldamagemultipliers:SetModifier(inst, buff.damage, MOON_BUFF_KEY)
            end

            inst.components.fueled:StartConsuming()

            if buff.health ~= nil then
                OnStartHealthRegen(inst, inst._owner)
            end

            return
        end

        OnRemoveDamageBuff(inst, inst._owner)
        OnRemoveHealthTask(inst)

        inst.components.equippable.walkspeedmult = 1
        inst.components.equippable.dapperness = 0

        if held then
            OnRemoveFuelRegenTask(inst)

            inst.components.fueled:StopConsuming()

            return
        end

        inst.components.fueled:StopConsuming()

        if not TheWorld:HasTag("cave") and TheWorld.state.isfullmoon then
            OnStartFuelRegen(inst)
        else
            OnRemoveFuelRegenTask(inst)
        end
    end
end

local function OnMoonBuffChanged(inst)
    OnUpdateMoonState(inst)
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        inst._owner = owner

        inst:WatchWorldState("isnight", OnMoonBuffChanged)
        inst:WatchWorldState("moonphase", OnMoonBuffChanged)

        OnUpdateMoonState(inst)
    end
end

local function OnUnequip(inst, owner)
    inst:StopWatchingWorldState("isnight", OnMoonBuffChanged)
    inst:StopWatchingWorldState("moonphase", OnMoonBuffChanged)

    if owner ~= nil then
        OnRemoveDamageBuff(inst, owner)
    end

    OnRemoveHealthTask(inst)
    OnRemoveFuelRegenTask(inst)

    if inst.components.equippable ~= nil then
        inst.components.equippable.walkspeedmult = 1
        inst.components.equippable.dapperness = 0
    end

    if inst.components.fueled ~= nil then
        inst.components.fueled:StopConsuming()
    end

    inst._owner = nil
end

local function OnDropped(inst)
    inst.Light:Enable(true)
    inst:WatchWorldState("moonphase", OnMoonBuffChanged)

    OnUpdateMoonState(inst)
end

local function OnPutInInventory(inst)
    inst.Light:Enable(false)
    inst:StopWatchingWorldState("moonphase", OnMoonBuffChanged)

    OnRemoveFuelRegenTask(inst)
    OnUpdateMoonState(inst)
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
    inst.Light:SetColour(237/255, 237/255, 209/255)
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
    inst._fuelregentask = nil

    inst:AddComponent("inspectable")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.MAGIC
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.MOON_PENDANT.FUEL)
    inst.components.fueled:SetDepletedFn(inst.Remove)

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