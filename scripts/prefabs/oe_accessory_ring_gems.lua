local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/accessory_ring_gems.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs = {}

local function OnFinished(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst:Remove()
end

local function OnRepaired(inst, doer)
    if doer ~= nil then
        doer:PushEvent("repair")
    end
end

-- Red Ring
local REDRING_DEBUFF_KEY = "redring"
local REDRING_TEMPERATURE_MIN = TUNING.OE_ACCESSORIES.RING_GEMS.RED.TEMPERATURE.MIN
local REDRING_TEMPERATURE_MAX = TUNING.OE_ACCESSORIES.RING_GEMS.RED.TEMPERATURE.MAX

local function OnRepairRed(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "redgem"
end

local function OnKilledRed(owner, data)
    if owner ~= nil and data ~= nil then
        local victim = data.victim

        if victim == nil then
            return
        end

        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil and accessory.components.finiteuses ~= nil then
            accessory.components.finiteuses:Use(1)
        end

        if owner.components.temperature ~= nil then
            owner.components.temperature:DoDelta(math.random(REDRING_TEMPERATURE_MIN, REDRING_TEMPERATURE_MAX))
        end
    end
end

local function OnEquipRed(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("killed", OnKilledRed)
    end
end

local function OnUnequipRed(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("killed", OnKilledRed)
    end
end

-- Blue Ring
local BLUERING_DEBUFF_KEY = "bluering"
local BLUERING_TEMPERATURE_MIN = TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.TEMPERATURE.MIN
local BLUERING_TEMPERATURE_MAX = TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.TEMPERATURE.MAX

local function OnRepairBlue(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "bluegem"
end

local function OnKilledBlue(owner, data)
    if owner ~= nil and data ~= nil then
        local victim = data.victim

        if victim == nil then
            return
        end

        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil and accessory.components.finiteuses ~= nil then
            accessory.components.finiteuses:Use(1)
        end

        if owner.components.temperature ~= nil then
            owner.components.temperature:DoDelta(math.random(BLUERING_TEMPERATURE_MIN, BLUERING_TEMPERATURE_MAX))
        end
    end
end

local function OnEquipBlue(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("killed", OnKilledBlue)
    end
end

local function OnUnequipBlue(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("killed", OnKilledBlue)
    end
end

-- Purple Ring
local PURPLERING_CRITDAMAGE_CHANCE_MIN = TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.CRITDAMAGE.CHANCE.MIN
local PURPLERING_CRITDAMAGE_CHANCE_MAX = TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.CRITDAMAGE.CHANCE.MAX
local PURPLERING_CRITDAMAGE_MODIFIER = TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.CRITDAMAGE.MODIFIER

local function OnRepairPurple(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "purplegem"
end

local function OnCritDamagePurple(inst)
    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:Use(1)
    end
end

local function OnEquipPurple(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_AddBonus(owner, inst, function(target)
            return OEDebuffsDefs.CritDamage_GetSanityChance(target,
            {
                chance_min     = PURPLERING_CRITDAMAGE_CHANCE_MIN,
                chance_max     = PURPLERING_CRITDAMAGE_CHANCE_MAX,
                reverse_sanity = true,
            })
        end, PURPLERING_CRITDAMAGE_MODIFIER, function()
            OnCritDamagePurple(inst)
        end)
    end
end

local function OnUnequipPurple(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(owner, inst)
    end
end

-- Orange Ring
local ORANGERING_DEBUFF_KEY = "orangering"
local ORANGERING_ALLOWED_ACTIONS = TUNING.OE_ACCESSORIES.RING_GEMS.ORANGE.ALLOWED_ACTIONS
local ORANGERING_WORKEFFICIENCY_MULT = TUNING.OE_ACCESSORIES.RING_GEMS.ORANGE.WORKEFFICIENCY_MULT

local function OnRepairOrange(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "orangegem"
end

local function OnWorkingOrange(owner, data)
    if owner ~= nil then
        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil then
            if accessory.components.finiteuses ~= nil then
                accessory.components.finiteuses:Use(1)
            end
        end
    end
end

local function OnPerformActionOrange(owner, data)
    if owner ~= nil and data ~= nil then
        local bufferedaction = data.action
        local allowed_action = bufferedaction ~= nil and bufferedaction.action

        if allowed_action ~= nil then
            if not ORANGERING_ALLOWED_ACTIONS[allowed_action] then
                return
            end

            local accessory = owner.components.inventory ~= nil
            and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

            if accessory ~= nil then
                if accessory.components.finiteuses ~= nil then
                    accessory.components.finiteuses:Use(1)
                end
            end
        end
    end
end

local function OnEquipOrange(inst, owner)
    if owner ~= nil then
        if owner.components.workmultiplier ~= nil then
            owner.components.workmultiplier:AddMultiplier(ACTIONS.CHOP,   ORANGERING_WORKEFFICIENCY_MULT, inst)
            owner.components.workmultiplier:AddMultiplier(ACTIONS.MINE,   ORANGERING_WORKEFFICIENCY_MULT, inst)
            owner.components.workmultiplier:AddMultiplier(ACTIONS.HAMMER, ORANGERING_WORKEFFICIENCY_MULT, inst)

            owner:ListenForEvent("working", OnWorkingOrange)
            owner:ListenForEvent("performaction", OnPerformActionOrange)
        end
    end
end

local function OnUnequipOrange(inst, owner)
    if owner ~= nil then
        if owner.components.workmultiplier ~= nil then
            owner.components.workmultiplier:RemoveMultiplier(ACTIONS.CHOP,   inst)
            owner.components.workmultiplier:RemoveMultiplier(ACTIONS.MINE,   inst)
            owner.components.workmultiplier:RemoveMultiplier(ACTIONS.HAMMER, inst)

            owner:RemoveEventCallback("working", OnWorkingOrange)
            owner:RemoveEventCallback("performaction", OnPerformActionOrange)
        end
    end
end

-- Yellow Ring
local YELLOWRING_DEBUFF_KEY = "yellowring"
local YELLOWRING_SANITY_MIN = TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.SANITY.MIN
local YELLOWRING_SANITY_MAX = TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.SANITY.MAX
local YELLOWRING_ALLOWED_ACTIONS = TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.ALLOWED_ACTIONS
local YELLOWRING_MIN_ATTACK_PERIOD_MULT = TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.MIN_ATTACK_PERIOD_MULT

local function OnRepairYellow(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "yellowgem"
end

local function OnKilledYellow(owner, data)
    if owner ~= nil and data ~= nil then
        local victim = data.victim

        if victim == nil then
            return
        end

        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil then
            if accessory.components.finiteuses ~= nil then
                accessory.components.finiteuses:Use(1)
            end
        end

        if owner.components.sanity ~= nil then
            owner.components.sanity:DoDelta(math.random(YELLOWRING_SANITY_MIN, YELLOWRING_SANITY_MAX), false)
        end
    end
end

local function OnPerformActionYellow(owner, data)
    if owner ~= nil and data ~= nil then
        local bufferedaction = data.action
        local allowed_action = bufferedaction ~= nil and bufferedaction.action

        if allowed_action ~= nil then
            if not YELLOWRING_ALLOWED_ACTIONS[allowed_action] then
                return
            end

            local accessory = owner.components.inventory ~= nil
            and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

            if accessory ~= nil then
                if accessory.components.finiteuses ~= nil then
                    accessory.components.finiteuses:Use(1)
                end
            end
        end
    end
end

local function OnPerformSpinActionYellow(owner, didattack)
    if owner ~= nil and didattack then
        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil and accessory.components.finiteuses ~= nil then
            accessory.components.finiteuses:Use(1)
        end
    end
end

local function OnEquipYellow(inst, owner)
    if owner ~= nil then
        if owner.components.combat ~= nil then
            inst._min_attack_period = owner.components.combat.min_attack_period
            owner.components.combat:SetAttackPeriod(inst._min_attack_period * inst.attackspeedsource_mult)
        end

        owner:ListenForEvent("killed", OnKilledYellow)
        owner:ListenForEvent("performaction", OnPerformActionYellow)
        owner:ListenForEvent("wx_performedspinaction", OnPerformSpinActionYellow)
    end
end

local function OnUnequipYellow(inst, owner)
    if owner ~= nil then
        if owner.components.combat ~= nil then
            if inst._min_attack_period ~= nil then
                owner.components.combat:SetAttackPeriod(inst._min_attack_period)
            end
        end

        owner:RemoveEventCallback("killed", OnKilledYellow)
        owner:RemoveEventCallback("performaction", OnPerformActionYellow)
        owner:RemoveEventCallback("wx_performedspinaction", OnPerformSpinActionYellow)
    end

    inst._min_attack_period = nil
end

-- Green Ring
local GREENRING_DEBUFF_KEY = "greenring"
local GREENRING_DUPLICATE_CHANCE = TUNING.OE_ACCESSORIES.RING_GEMS.GREEN.DUPLICATE_CHANCE
local GREENRING_RECIPE_BLACKLIST = TUNING.OE_ACCESSORIES.RING_GEMS.GREEN.RECIPE_BLACKLIST

local function OnRepairGreen(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "greengem"
end

local function OnValidItemGreen(owner, item, recipe)
    if owner == nil or item == nil then
        return false
    end

    local recipe_name = recipe ~= nil and (recipe.name or recipe.product) or nil

    if recipe_name ~= nil and table.contains(GREENRING_RECIPE_BLACKLIST, recipe_name) then
        return false
    end

    if recipe.name ~= nil and string.find(recipe.name, "blueprint") then
        return false
    end

    if recipe.name ~= nil and string.find(recipe.name, "craftingset") then
        return false
    end

    if recipe.actionstr ~= nil and string.find(recipe.actionstr, "SHOP") then
        return false
    end

    if recipe.name ~= nil and string.find(recipe.name, "shop") then
        return false
    end

    if recipe.actionstr ~= nil and string.find(recipe.actionstr, "TRADER") then
        return false
    end

    if recipe.name ~= nil and string.find(recipe.name, "trader") then
        return false
    end

    if recipe.hint_msg ~= nil and string.find(recipe.hint_msg, "HERMITCRAB") then
        return false
    end

    if recipe.name ~= nil and string.find(recipe.name, "hermitcrab") then
        return false
    end

    if item.components.inventoryitem == nil then
        return false
    end

    if not item.components.inventoryitem.cangoincontainer then
        return false
    end

    return true
end

local function OnBuildItemGreen(owner, data)
    if owner ~= nil and data ~= nil then
        local item = data.item
        local recipe = data.recipe

        if item ~= nil and data.recipe ~= nil then
            if not OnValidItemGreen(owner, item, recipe) then
                return
            end

            if TryLuckRoll(owner, GREENRING_DUPLICATE_CHANCE, OELuckFormulas.GreenRingDuplicateItem) then
                -- This allows the duplicate to spawn with skins too!
                local duplicate = SpawnPrefab(item.prefab, item.skinname, item.skin_id)

                if duplicate ~= nil then
                    if owner.components.inventory ~= nil then
                        if duplicate.components.stackable ~= nil then
                            local stacks = owner.components.inventory:FindItems(function(item)
                                return item.prefab == duplicate.prefab and item.components.stackable ~= nil
                                and not item.components.stackable:IsFull()
                            end)

                            local stack = stacks ~= nil and stacks[1] or nil

                            if stack ~= nil then
                                local leftover = stack.components.stackable:Put(duplicate)

                                if leftover ~= nil then
                                    owner.components.inventory:GiveItem(leftover, nil, owner:GetPosition())
                                end
                            else
                                owner.components.inventory:GiveItem(duplicate, nil, owner:GetPosition())
                            end
                        else
                            owner.components.inventory:GiveItem(duplicate, nil, owner:GetPosition())
                        end
                    else
                        LaunchAt(duplicate, owner, nil, 1, 1)
                    end
                end

                local accessory = owner.components.inventory ~= nil
                and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

                if accessory ~= nil then
                    if accessory.components.finiteuses ~= nil then
                        accessory.components.finiteuses:Use(1)
                    end
                end
            end
        end
    end
end

local function OnEquipGreen(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("builditem", OnBuildItemGreen)
    end
end

local function OnUnequipGreen(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("builditem", OnBuildItemGreen)
    end
end

-- Black Ring
local BLACKRING_DEBUFF_KEY = "blackring"
local BLACKRING_AOE_RANGE = TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.AOE.RANGE
local BLACKRING_DAMAGE_MULT = TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.AOE.DAMAGE_MULT
local BLACKRING_DAMAGE_PERCENT = TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.AOE.DAMAGE_PERCENT

local function OnRepairBlack(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "blackgem"
end

local function OnHitOtherBlack(owner, data)
    if owner == nil or owner._blackring_consumed_use then
        return
    end

    owner._blackring_consumed_use = true

    local accessory = owner.components.inventory ~= nil
    and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

    if accessory ~= nil and accessory.components.finiteuses ~= nil then
        accessory.components.finiteuses:Use(1)
    end

    owner:DoTaskInTime(0, function()
        if owner ~= nil then
            owner._blackring_consumed_use = nil
        end
    end)
end

local function OnEquipBlack(inst, owner)
    if owner ~= nil and owner.components.combat ~= nil then
        if inst._blackring_data ~= nil then
            return
        end

        inst._blackring_data =
        {
            owner                = owner,
            areahitrange         = owner.components.combat.areahitrange,
            areahitdamagepercent = owner.components.combat.areahitdamagepercent,
            areahitcheck         = owner.components.combat.areahitcheck,
            damage_multiplier    = owner.components.combat.externaldamagemultipliers,
        }

        owner.components.combat:SetAreaDamage(BLACKRING_AOE_RANGE, BLACKRING_DAMAGE_PERCENT)
        owner.components.combat.externaldamagemultipliers:SetModifier(inst, BLACKRING_DAMAGE_MULT, BLACKRING_DEBUFF_KEY)

        owner:ListenForEvent("onhitother", OnHitOtherBlack)
    end
end

local function OnUnequipBlack(inst, owner)
    local data = inst._blackring_data

    if data == nil then
        return
    end

    owner = data.owner or owner

    if owner ~= nil and owner.components.combat ~= nil then
        owner.components.combat.externaldamagemultipliers:RemoveModifier(inst, BLACKRING_DEBUFF_KEY)

        if data.areahitrange ~= nil then
            owner.components.combat:SetAreaDamage(data.areahitrange, data.areahitdamagepercent, data.areahitcheck)
        else
            owner.components.combat:SetAreaDamage(nil)
        end

        owner:RemoveEventCallback("onhitother", OnHitOtherBlack)
    end

    inst._blackring_data = nil
end

-- Opal Precious Ring
local OPALPRECIOUSRING_DEBUFF_KEY = "opalpreciousring"
local OPALPRECIOUSRING_GODMODE_THRESHOLD = TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.DEBUFF.THRESHOLD
local OPALPRECIOUSRING_GODMODE_DURATION = TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.DEBUFF.DURATION
local OPALPRECIOUSRING_GODMODE_COOLDOWN = TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.DEBUFF.COOLDOWN

local function OnRepairOpalPrecious(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "opalpreciousgem"
end

local function OnDroppedOpalPrecious(inst)
    inst.Light:Enable(true)
end

local function OnPutInInventoryOpalPrecious(inst)
    inst.Light:Enable(false)
end

local function OnActivateOpalPrecious(owner, data)
    if owner ~= nil then
        local accessory = owner.components.inventory ~= nil
        and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.PLAYERACCESSORY) or nil

        if accessory ~= nil then
            if accessory._triggered then
                return
            end

            local percent = owner.components.health:GetPercent()
            local threshold = owner.prefab == "wanda" and OPALPRECIOUSRING_GODMODE_THRESHOLD.WANDA
            or OPALPRECIOUSRING_GODMODE_THRESHOLD.NORMAL

            if percent <= threshold then
                if accessory.components.rechargeable ~= nil then
                    accessory.components.rechargeable:Discharge(OPALPRECIOUSRING_GODMODE_COOLDOWN)
                end

                if accessory.components.finiteuses ~= nil then
                    accessory.components.finiteuses:Use(1)
                end

                accessory._triggered = true

                OEDebuffsDefs.GodMode_Apply(owner, OPALPRECIOUSRING_GODMODE_DURATION)
            end
        end
    end
end

local function OnDischargedOpalPrecious(inst)
    inst._triggered = true
end

local function OnChargedOpalPrecious(inst)
    inst._triggered = false

    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

    if owner ~= nil then
        if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
            OnActivateOpalPrecious(owner)
        end
    end
end

local function OnEquipOpalPrecious(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("healthdelta", OnActivateOpalPrecious)

        inst:DoTaskInTime(0, function()
            OnActivateOpalPrecious(owner)
        end)
    end
end

local function OnUnequipOpalPrecious(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("healthdelta", OnActivateOpalPrecious)

        OEDebuffsDefs.GodMode_Remove(owner)
    end
end

local function fn(anim, tags, has_light, has_shadowlevel)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    if has_light then
        inst.entity:AddLight()

        inst.Light:SetFalloff(0.4)
        inst.Light:SetIntensity(.3)
        inst.Light:SetRadius(0.5)
        inst.Light:SetColour(237/255, 237/255, 209/255)
        inst.Light:Enable(true)
    end

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_ring_gems")
    inst.AnimState:SetBuild("accessory_ring_gems")
    inst.AnimState:PlayAnimation(anim)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

    inst:AddTag("ringgem")
    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    if has_shadowlevel then
        inst:AddTag("shadowlevel")
    end

    if tags ~= nil then
        for _, tag in pairs(tags) do
            inst:AddTag(tag)
        end
    end

    inst.foleysound = "dontstarve/movement/foley/jewlery"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    if has_shadowlevel then
        inst:AddComponent("shadowlevel")
        inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_ACCESSORIES.RING_GEMS.SHADOWLEVEL)
    end

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetOnFinished(OnFinished)

    -- inst:AddComponent("repairable")
    -- inst.components.repairable.repairmaterial = MATERIALS.GEM
    -- inst.components.repairable.onrepaired = OnRepaired
    -- inst.components.repairable.finiteusesrepairable = true
    -- inst.components.repairable.noannounce = true

    MakeHauntableLaunch(inst)

    return inst
end

local function red()
    local inst = fn("redring", { "redring", "absorbsfreezing" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairRed

    inst.freezing_damage = TUNING.OE_ACCESSORIES.RING_GEMS.RED.FREEZING_DAMAGE

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.RED.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.RED.USES)

    inst.components.equippable:SetOnEquip(OnEquipRed)
    inst.components.equippable:SetOnUnequip(OnUnequipRed)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(TUNING.INSULATION_SMALL)

    return inst
end

local function blue()
    local inst = fn("bluering", { "bluering", "absorbsoverheat" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairBlue

    inst.overheat_damage = TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.OVERHEAT_DAMAGE

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.USES)

    inst.components.equippable:SetOnEquip(OnEquipBlue)
    inst.components.equippable:SetOnUnequip(OnUnequipBlue)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(TUNING.INSULATION_SMALL)
    inst.components.insulator:SetSummer()

    return inst
end

local function purple()
    local inst = fn("purplering", { "purplering", "critdamagesource" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairPurple

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.USES)

    inst.components.equippable:SetOnEquip(OnEquipPurple)
    inst.components.equippable:SetOnUnequip(OnUnequipPurple)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_MED
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function orange()
    local inst = fn("orangering", { "orangering", "hastesource" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairOrange

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.ORANGE.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.ORANGE.USES)

    inst.components.equippable:SetOnEquip(OnEquipOrange)
    inst.components.equippable:SetOnUnequip(OnUnequipOrange)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function yellow()
    local inst = fn("yellowring", { "yellowring", "attackspeedsource" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    inst.attackspeedsource_mult = YELLOWRING_MIN_ATTACK_PERIOD_MULT

    -- inst.components.repairable.checkmaterialfn = OnRepairYellow

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.USES)

    inst.components.equippable:SetOnEquip(OnEquipYellow)
    inst.components.equippable:SetOnUnequip(OnUnequipYellow)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function green()
    local inst = fn("greenring", { "greenring", "itemduplicator" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairGreen

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.GREEN.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.GREEN.USES)

    inst.components.equippable:SetOnEquip(OnEquipGreen)
    inst.components.equippable:SetOnUnequip(OnUnequipGreen)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function black()
    local inst = fn("blackring", { "blackring", "shadow_item" }, false, true)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.components.repairable.checkmaterialfn = OnRepairBlack

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.USES)

    inst.components.equippable:SetOnEquip(OnEquipBlack)
    inst.components.equippable:SetOnUnequip(OnUnequipBlack)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_MED
    inst.components.equippable.is_magic_dapperness = true

    return inst
end

local function opalprecious()
    local inst = fn("opalpreciousring", { "opalpreciousring", "invincibilitysource" }, true, false)

    if not TheWorld.ismastersim then
        return inst
    end

    inst._triggered = false

    -- inst.components.repairable.checkmaterialfn = OnRepairOpalPrecious

    inst.components.inventoryitem:SetOnDroppedFn(OnDroppedOpalPrecious)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventoryOpalPrecious)

    inst.components.finiteuses:SetMaxUses(TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.USES)

    inst.components.equippable:SetOnEquip(OnEquipOpalPrecious)
    inst.components.equippable:SetOnUnequip(OnUnequipOpalPrecious)
    inst.components.equippable.dapperness = TUNING.DAPPERNESS_MED_LARGE
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(OPALPRECIOUSRING_GODMODE_COOLDOWN)
    inst.components.rechargeable:SetOnDischargedFn(OnDischargedOpalPrecious)
    inst.components.rechargeable:SetOnChargedFn(OnChargedOpalPrecious)
    inst.components.rechargeable:Discharge(0)

    return inst
end

return Prefab("accessory_redring", red, assets, prefabs),
Prefab("accessory_bluering", blue, assets, prefabs),
Prefab("accessory_purplering", purple, assets, prefabs),
Prefab("accessory_orangering", orange, assets, prefabs),
Prefab("accessory_yellowring", yellow, assets, prefabs),
Prefab("accessory_greenring", green, assets, prefabs),
Prefab("accessory_blackring", black, assets, prefabs),
Prefab("accessory_opalpreciousring", opalprecious, assets, prefabs)