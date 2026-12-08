local _G            = GLOBAL
local require       = _G.require
local allybrain     = require("brains/powdermonkeyallybrain")
local originalbrain = require("brains/powdermonkeybrain")

local LOYALTY_PER_HUNGER          = TUNING.OE_POWDERMONKEYALLY.LOYALTY.PER_HUNGER
local LOYALTY_MAX_TIME            = TUNING.OE_POWDERMONKEYALLY.LOYALTY.MAX_TIME
local LOYALTY_MAX_TIME_POLITENESS = TUNING.OE_POWDERMONKEYALLY.LOYALTY.MAX_TIME_POLITENESS

local function IsAllyFood(item)
    if item == nil then
        return false
    end

    if table.contains(TUNING.OE_POWDERMONKEYALLY.ALLY_FOOD_PREFABS, item.prefab) then
        return true
    end

    for _, tag in ipairs(TUNING.OE_POWDERMONKEYALLY.ALLY_FOOD_TAGS) do
        if item:HasTag(tag) then
            return true
        end
    end

    return false
end

local function IsValidItem(item)
    if item == nil then
        return false
    end

    if item.components.equippable ~= nil then
        if item.components.equippable.equipslot == _G.EQUIPSLOTS.HEAD then
            return true
        end

        if item.components.equippable.equipslot == _G.EQUIPSLOTS.HANDS then
            return true
        end
    end

    return false
end

local function OnAbleToAcceptTest(inst, item, giver, count)
    if _G.OEIsMonkeyRoyalty(giver) then
        if (IsAllyFood(item) or IsValidItem(item)) then
            return true
        end

        return false, "GENERIC"
    end

    return false, "NOTAMONKEY"
end

local function OnSetAcceptTest(inst, item, giver)
    return _G.OEIsMonkeyRoyalty(giver) and item ~= nil and (IsAllyFood(item) or IsValidItem(item))
end

local function OnGetItemFromPlayer(inst, giver, item)
    if _G.OEIsMonkeyRoyalty(giver) and item.components.edible ~= nil and IsAllyFood(item) then
        if inst.components.combat:TargetIs(giver) then
            inst.components.combat:SetTarget(nil)
        else
            local maxfollowtime = giver:HasTag("polite") and LOYALTY_MAX_TIME + LOYALTY_MAX_TIME_POLITENESS or LOYALTY_MAX_TIME

            if giver.components.leader ~= nil then
                giver:PushEvent("makefriend")
            end

            if inst.components.follower ~= nil then
                inst.components.follower.maxfollowtime = maxfollowtime
                inst.components.follower:SetLeader(giver)
                inst.components.follower:AddLoyaltyTime(item.components.edible:GetHunger() * LOYALTY_PER_HUNGER)
            end

            inst:RemoveTag("hostile")
            inst:AddTag("companion")

            inst:SetBrain(allybrain)
        end

        if inst.components.sleeper ~= nil and inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
        end
    end

    if inst.components.inventory ~= nil and item.components.equippable ~= nil then
        if item.components.equippable.equipslot == _G.EQUIPSLOTS.HEAD then
            local current = inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HEAD)

            if current ~= nil then
                inst.components.inventory:DropItem(current)
            end

            inst.components.inventory:Equip(item)
        elseif item.components.equippable.equipslot == _G.EQUIPSLOTS.HANDS then
            local current = inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HANDS)

            if current ~= nil then
                inst.components.inventory:DropItem(current)
            end

            inst.components.inventory:Equip(item)
        end
    end
end

local function OnLoyaltyLost(inst, data)
    local home = inst.components.homeseeker ~= nil and inst.components.homeseeker:GetHome() or nil

    if home ~= nil and home:IsValid() and inst.components.knownlocations ~= nil then
        inst.components.knownlocations:RememberLocation("home", home:GetPosition())
    end

    allybrain.DisableRowing(inst)

    inst:RemoveTag("companion")
    inst:AddTag("hostile")

    inst:SetBrain(originalbrain)
end

local function GetStatus(inst, viewer)
    return (inst.components.follower ~= nil and inst.components.follower:GetLeader() and "FRIENDLY") or nil
end

local function PowderMonkeyPostInit(inst)
    inst:AddTag("trader")

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if not inst.components.follower then
        inst:AddComponent("follower")
    end

    if not inst.components.trader then
        inst:AddComponent("trader")
    end

    if inst.components.inspectable ~= nil then
        inst.components.inspectable.getstatus = GetStatus
    end

    if inst.components.trader ~= nil then
        inst.components.trader:SetAbleToAcceptTest(OnAbleToAcceptTest)
        inst.components.trader:SetAcceptTest(OnSetAcceptTest)
        inst.components.trader:SetOnAccept(OnGetItemFromPlayer)
        inst.components.trader.deleteitemonaccept = false
        inst.components.trader.acceptnontradable = true
    end

    inst:ListenForEvent("loseloyalty", OnLoyaltyLost)
end

AddPrefabPostInit("powder_monkey", PowderMonkeyPostInit)