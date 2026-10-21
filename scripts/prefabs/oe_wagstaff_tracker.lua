local assets =
{
    Asset("ANIM", "anim/diviningrod_fx.zip"),

    Asset("ANIM", "anim/wagstaff_tracker.zip"),
    Asset("ANIM", "anim/swap_wagstaff_tracker.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/oe_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/oe_minimapimages.xml"),
}

local prefabs =
{
    "dr_hot_loop",
    "dr_warmer_loop",
    "dr_warm_loop_2",
    "dr_warm_loop_1",
}

local SPECIAL_PREFAB_LIST = TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST

local SEARCH_RADIUS = 150
local MAX_TRACK_RADIUS = SEARCH_RADIUS * 5

local EFFECTS =
{
    hot    = "dr_hot_loop",
    warmer = "dr_warmer_loop",
    warm   = "dr_warm_loop_2",
    cold   = "dr_warm_loop_1",
}

local POS_TABLE =
{
    { 0,          0   },
    { 1,          0   },
    { 1,          60  },
    { 1,          120 },
    { 1,          180 },
    { 1,          240 },
    { 1,          300 },
    { 2,          0   },
    { 1.7320508,  30  },
    { 2,          60  },
    { 1.7320508,  90  },
    { 2,          120 },
    { 1.7320508,  150 },
    { 2,          180 },
    { 1.7320508,  210 },
    { 2,          240 },
    { 1.7320508,  270 },
    { 2,          300 },
    { 1.7320508,  330 },
}

local function OnGetTrackerCloseness(inst)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner
    local target = inst.tracked_item

    if owner ~= nil and target ~= nil and target:IsValid() then
        local distsq = owner:GetDistanceSqToInst(target)

        for _, v in ipairs(TUNING.OE_WAGSTAFF_TRACKER.DISTANCES) do
            if v.maxdist and distsq <= v.maxdist * v.maxdist then
                return v, distsq
            end
        end
    end

    return nil, nil
end

local function OnTrackerPing(inst)
    inst.tracker_ping_task = nil

    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner

    if owner == nil or (inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped())
    or inst.tracked_item == nil then
        return
    end

    local closeness, distsq = OnGetTrackerCloseness(inst)

    local intensity = 0
    local fxname = nil
    local nextpingtime = TUNING.OE_WAGSTAFF_TRACKER.DEFAULT_PING or 8

    if closeness ~= nil then
        fxname = EFFECTS[closeness.describe]
        intensity = math.max(0, 1 - (distsq / (TUNING.OE_WAGSTAFF_TRACKER.MAX_DISTANCE * TUNING.OE_WAGSTAFF_TRACKER.MAX_DISTANCE)))
        nextpingtime = closeness.pingtime or 8
    end

    if closeness ~= inst.tracker_closeness then
        inst.tracker_closeness = closeness

        if inst.components.inspectable ~= nil then
            local desc = inst.components.inspectable:GetDescription(owner)

            if desc ~= nil and owner.components.talker ~= nil then
                owner.components.talker:Say(desc)
            end
        end
    end

    if fxname ~= nil then
        local fx = SpawnPrefab(fxname)

        if fx ~= nil then
            fx.entity:AddFollower()
            fx.Follower:FollowSymbol(owner.GUID, "swap_object", 80, -320, 0)
        end
    end

    inst.SoundEmitter:KillSound("ping")
    inst.SoundEmitter:PlaySound("dontstarve/common/diviningrod_ping", "ping")
    inst.SoundEmitter:SetParameter("ping", "intensity", intensity)

    inst.tracker_ping_task = inst:DoTaskInTime(nextpingtime, OnTrackerPing)
end

local function OnCanGiveLoot(inst, goal)
    local prefab = goal.prefab

    if not (inst.components.inventoryitem and inst.components.inventoryitem.owner ~= nil)
    and (inst:HasTag("IGNORE_INLIMBO") or not inst:IsInLimbo()) then
        if inst.prefab == prefab then
            return true
        elseif SPECIAL_PREFAB_LIST[prefab] and SPECIAL_PREFAB_LIST[prefab][inst.prefab] then
            return true
        elseif inst.components.pickable ~= nil and inst.components.pickable:CanBePicked()
        and inst.components.pickable.product == prefab then
            return true
        elseif inst.components.harvestable ~= nil and inst.components.harvestable:CanBeHarvested()
        and inst.components.harvestable.product == prefab then
            return true
        elseif inst.components.dryable ~= nil and inst.components.dryable.product == prefab then
            return true
        elseif inst.components.cookable ~= nil and inst.components.cookable.product == prefab then
            return true
        elseif inst.components.lootdropper ~= nil then
            local possible_loots = inst.components.lootdropper:GetAllPossibleLoot()

            if possible_loots[prefab] then
                return true
            end
        end
    end

    return false
end

local function OnTrackNext(x, y, z, inst, goal)
    if not goal then
        return
    end

    local ents = TheSim:FindEntities(x, y, z, SEARCH_RADIUS, nil, { "INLIMBO", "ignoreitemtracker" })

    for _, v in ipairs(ents) do
        if v ~= inst and v.entity:IsVisible() and OnCanGiveLoot(v, goal) then
            return v
        end
    end
end

local function OnReSetTrackingData(inst)
    if inst.target_item_update ~= nil then
        inst.target_item_update:Cancel()
        inst.target_item_update = nil
    end

    if inst.tracker_ping_task ~= nil then
        inst.tracker_ping_task:Cancel()
        inst.tracker_ping_task = nil
    end

    inst.SoundEmitter:KillSound("ping")

    inst.track_data = {}
    inst.track_data.index = 1
    inst.track_data.baserandom = math.random() * 360
    inst.track_data.start_pos = inst:GetPosition()

    inst.tracked_item = nil
    inst.tracker_closeness = nil

    inst._hastarget:set(false)
    inst._istracking:set(false)
end

local function OnServerUpdateTargetPos(inst, x, y, z)
    inst._targetpos.x:set(x)
    inst._targetpos.z:set(z)
end

local function OnStartTracking(inst)
    OnReSetTrackingData(inst)

    inst.announced_nothing_found = nil
    inst._istracking:set(true)

    inst:OnTryTracking()
end

local function OnTryTracking(inst)
    inst.target_item_update = nil

    local update_time = FRAMES

    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner

    if inst.tracked_item ~= nil and inst.components.container ~= nil then
        if not inst.tracked_item:IsValid()or (inst.tracked_item:IsInLimbo() and not inst.tracked_item:HasTag("ignoreitemtracker"))
        or not OnCanGiveLoot(inst.tracked_item, inst.components.container:GetItemInSlot(1))
        or not (inst:GetDistanceSqToInst(inst.tracked_item) <= MAX_TRACK_RADIUS * MAX_TRACK_RADIUS) then
            OnReSetTrackingData(inst)
            inst._istracking:set(true)
        else
            inst:OnServerUpdateTargetPos(inst.tracked_item.Transform:GetWorldPosition())
            inst._hastarget:set(true)
        end
    end

    if inst.tracked_item == nil then
        local x, _, z = inst.track_data.start_pos:Get()
        local index = inst.track_data.index

        if inst.components.container ~= nil then
            local item = inst.components.container:GetItemInSlot(1)

            if index > #POS_TABLE then
                OnReSetTrackingData(inst)

                inst._istracking:set(true)

                if not inst.announced_nothing_found then
                    inst.announced_nothing_found = true

                    if owner ~= nil then
                        owner:PushEvent("oncanttrackitem")
                    end
                end
            else
                local radius = POS_TABLE[index][1] * SEARCH_RADIUS * 2 * 0.866025
                local angle = (POS_TABLE[index][2] + inst.track_data.baserandom) * DEGREES
                local offset = Vector3(radius * math.cos(angle), 0, radius * math.sin(angle))

                x = x + offset.x
                z = z + offset.z

                local target_item = OnTrackNext(x, 0, z, inst, item)

                inst.track_data.index = index + 1

                if target_item ~= nil then
                    inst.tracked_item = target_item
                    inst.announced_nothing_found = nil

                    inst:OnServerUpdateTargetPos(inst.tracked_item.Transform:GetWorldPosition())

                    inst._hastarget:set(true)

                    inst.track_data.index = 1
                    inst.track_data.baserandom = math.random() * 360
                    inst.track_data.start_pos = inst:GetPosition()

                    OnTrackerPing(inst)
                else
                    update_time = 8 * FRAMES
                end
            end
        end
    end

    inst.target_item_update = inst:DoTaskInTime(update_time, inst.OnTryTracking)
end

local function OnEquip(inst, owner, force)
    if owner ~= nil then
        owner.AnimState:OverrideSymbol("swap_object", "swap_wagstaff_tracker", "swap_wagstaff_tracker")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")

        if inst.components.container ~= nil then
            if inst.components.container:GetItemInSlot(1) ~= nil then
                OnStartTracking(inst)
            end

            inst.components.container:Open(owner)
        end
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")
        owner.AnimState:ClearOverrideSymbol("swap_object")

        OnReSetTrackingData(inst)

        inst.announced_nothing_found = nil

        if inst.components.container ~= nil then
            inst.components.container:Close()
        end
    end
end

local function OnEquipToModel(inst, owner, from_ground)
    if inst.components.container ~= nil then
        inst.components.container:Close()
    end

    if inst.tracker_ping_task ~= nil then
        inst.tracker_ping_task:Cancel()
        inst.tracker_ping_task = nil
    end

    inst.SoundEmitter:KillSound("ping")
end

local function OnItemLose(inst, data)
    OnReSetTrackingData(inst)
    inst.announced_nothing_found = nil
end

local function OnItemGet(inst, data)
    if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
        OnStartTracking(inst)
    end
end

local function OnInit(inst)
    if inst.components.container ~= nil and inst.components.equippable ~= nil then
        if inst.components.container:GetItemInSlot(1) ~= nil and inst.components.equippable:IsEquipped() then
            OnStartTracking(inst)
        end
    end
end

local function GetStatus(inst, viewer)
    if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
        local closeness = OnGetTrackerCloseness(inst)

        if closeness ~= nil and closeness.describe ~= nil then
            return string.upper(closeness.describe)
        end

        return "COLD"
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("wagstaff_radio.tex")

    MakeInventoryPhysics(inst)

    local FLOATER_DATA = { sym_build = "swap_wagstaff_tracker", anim = "idle" }
    MakeInventoryFloatable(inst, "large", 0.1, { 0.8, 0.5, 0.8 }, true, -30, FLOATER_DATA)

    inst.AnimState:SetBank("wagstaff_tracker")
    inst.AnimState:SetBuild("wagstaff_tracker")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("nopunch")
    inst:AddTag("itemtracker")

    inst._istracking = net_bool(inst.GUID, "_istracking")
    inst._hastarget = net_bool(inst.GUID, "_hastarget")
    inst._targetpos = { x = net_float(inst.GUID, "_targetpos.x"), z = net_float(inst.GUID, "_targetpos.z") }

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.track_data = {}

    inst:AddComponent("tradable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("wagstaff_tracker")

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModel)

    inst:DoTaskInTime(0, OnInit)

    inst.OnServerUpdateTargetPos = OnServerUpdateTargetPos
    inst.OnTryTracking = OnTryTracking

    inst:ListenForEvent("itemget", OnItemGet)
    inst:ListenForEvent("itemlose", OnItemLose)

    return inst
end

return Prefab("wagstaff_tracker", fn, assets, prefabs)