local assets =
{
    Asset("ANIM", "anim/amulets_upgraded.zip"),
    Asset("ANIM", "anim/torso_amulets_upgraded.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs = {}

-- Black Amulet.
local BLACKAMULET_KEY             = "blackamulet"
local BLACKAMULET_DEBUFF_MULT     = TUNING.OE_AMULETS.BLACK.DEBUFF.MULT
local BLACKAMULET_DEBUFF_HEALTH   = TUNING.OE_AMULETS.BLACK.DEBUFF.HEALTH
local BLACKAMULET_DEBUFF_PERIOD   = TUNING.OE_AMULETS.BLACK.DEBUFF.PERIOD
local BLACKAMULET_DEBUFF_MODIFIER = TUNING.OE_AMULETS.BLACK.DEBUFF.MODIFIER

local function OnUpdateBlackAmuletDamage(inst, owner, healthpercent)
    if owner ~= nil and owner.components.combat ~= nil and owner.components.health ~= nil then
        healthpercent = healthpercent or owner.components.health:GetPercent()

        local bonus = math.min(math.floor((1 - healthpercent) / BLACKAMULET_DEBUFF_MULT) * BLACKAMULET_DEBUFF_MULT, 2.00)

        if healthpercent <= 0.10 then
            bonus = 2.00
        end

        owner.components.combat.externaldamagemultipliers:SetModifier(owner, 1 + bonus, BLACKAMULET_KEY)
    end
end

local function OnEquipBlack(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("swap_body", skin_build, "swap_body", inst.GUID, "torso_amulets_upgraded")
        else
            owner.AnimState:OverrideSymbol("swap_body", "torso_amulets_upgraded", "blackamulet")
        end

        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end

        if owner.components.health ~= nil then
            owner.components.health.externalabsorbmodifiers:SetModifier(owner, BLACKAMULET_DEBUFF_MODIFIER, BLACKAMULET_KEY)
        end

        if inst._blackamulet_draintask ~= nil then
            inst._blackamulet_draintask:Cancel()
            inst._blackamulet_draintask = nil
        end

        inst._blackamulet_draintask = owner:DoPeriodicTask(BLACKAMULET_DEBUFF_PERIOD, function()
            if owner.components.health ~= nil and not owner.components.health:IsDead() then
                owner.components.health:DoDelta(BLACKAMULET_DEBUFF_HEALTH, true, BLACKAMULET_KEY, nil, nil, true)
            end
        end)

        OnUpdateBlackAmuletDamage(inst, owner)

        inst._blackamulet_healthfn = function(owner, data)
            OnUpdateBlackAmuletDamage(inst, owner, data.newpercent)
        end

        owner:ListenForEvent("healthdelta", inst._blackamulet_healthfn)
    end
end

local function OnUnequipBlack(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("unequipskinneditem", inst:GetSkinName())
        end

        owner.AnimState:ClearOverrideSymbol("swap_body")

        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

        if inst._blackamulet_healthfn ~= nil then
            owner:RemoveEventCallback("healthdelta", inst._blackamulet_healthfn)
            inst._blackamulet_healthfn = nil
        end

        if inst._blackamulet_draintask ~= nil then
            inst._blackamulet_draintask:Cancel()
            inst._blackamulet_draintask = nil
        end

        if owner.components.combat ~= nil then
            owner.components.combat.externaldamagemultipliers:RemoveModifier(owner, BLACKAMULET_KEY)
        end

        if owner.components.health ~= nil then
            owner.components.health.externalabsorbmodifiers:RemoveModifier(owner, BLACKAMULET_KEY)
        end
    end
end

local function OnEquipToModelBlack(inst, owner, from_ground)
    if owner ~= nil then
        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

        if inst._blackamulet_healthfn ~= nil then
            owner:RemoveEventCallback("healthdelta", inst._blackamulet_healthfn)
            inst._blackamulet_healthfn = nil
        end

        if inst._blackamulet_draintask ~= nil then
            inst._blackamulet_draintask:Cancel()
            inst._blackamulet_draintask = nil
        end

        if owner.components.combat ~= nil then
            owner.components.combat.externaldamagemultipliers:RemoveModifier(owner, BLACKAMULET_KEY)
        end

        if owner.components.health ~= nil then
            owner.components.health.externalabsorbmodifiers:RemoveModifier(owner, BLACKAMULET_KEY)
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

local function fn(anim, tags, should_sink, can_refuel)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    if not should_sink then
        MakeInventoryFloatable(inst, "med", nil, 0.6)
    end

    inst.AnimState:SetBank("amulets_upgraded")
    inst.AnimState:SetBuild("amulets_upgraded")
    inst.AnimState:PlayAnimation(anim)

    inst:AddTag("shadowlevel")

    if tags ~= nil then
        for _, tag in pairs(tags) do
            inst:AddTag(tag)
        end
    end

    if can_refuel then
        inst.playfuelsound = net_event(inst.GUID, "amulet.playfuelsound")

        if not TheWorld.ismastersim then
            inst:DoTaskInTime(0, inst.ListenForEvent, "amulet.playfuelsound", CLIENT_PlayFuelSound)
        end
    end

    inst.foleysound = "dontstarve/movement/foley/jewlery"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    
    if should_sink then
        inst.components.inventoryitem:SetSinks(true)
    end

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.AMULET_SHADOW_LEVEL)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function black()
    local inst = fn("blackamulet", { "blackamulet", "damageamplifier", "healthdrain", "shadow_item" }, nil, true)

    if not TheWorld.ismastersim then
        return inst
    end

    inst.components.equippable:SetOnEquip(OnEquipBlack)
    inst.components.equippable:SetOnUnequip(OnUnequipBlack)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModelBlack)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_MED

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.NIGHTMARE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_AMULETS.BLACK.FUEL)
    inst.components.fueled:SetFirstPeriod(TUNING.TURNON_FUELED_CONSUMPTION, TUNING.TURNON_FULL_FUELED_CONSUMPTION)
    inst.components.fueled:SetTakeFuelFn(SERVER_PlayFuelSound)
    inst.components.fueled:SetDepletedFn(inst.Remove)
    inst.components.fueled.accepting = true

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("blackamulet", black, assets, prefabs)