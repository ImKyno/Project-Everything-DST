local assets = {}

local prefabs =
{
    "deer_ice_circle",
    "deer_ice_fx",
    "deer_ice_flakes",
    "deer_ice_burst",
    "rock_ice",
}

local RANDOM_SEGS = 8
local SEG_ANGLE = 360 / RANDOM_SEGS
local ANGLE_VARIANCE = SEG_ANGLE * 2 / 3

local ICE_COLOUR = { 60/255, 120/255, 255/255 }

local ICE_POOL_RADIUS = 3.6
local ICE_POOL_DURATION = 10
local ICE_POOL_ACTIVATION_RADIUS = ICE_POOL_RADIUS * 0.83

local ICE_HEATROCK_COOLDOWN_RATE = 8
local ICE_HEATROCK_COOLDOWN_INTERVAL = 0.1

local ICE_PREFABS_TO_CONVERT = TUNING.OE_ICESTAFF_UPGRADED.ULT.PREFABS_TO_CONVERT

local ICE_POOL_CANT_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "companion", "playerghost", "shadowcreature" }

local BOAT_MUST_TAGS = { "boat" }

local COLLAPSIBLE_WORK_ACTIONS =
{
    CHOP   = true,
    DIG    = true,
    HAMMER = true,
    MINE   = true,
}

local COLLAPSIBLE_TAGS = { "_combat", "NPC_workable", "frozen", "oceanfish" }

for k, v in pairs(COLLAPSIBLE_WORK_ACTIONS) do
    table.insert(COLLAPSIBLE_TAGS, k.."_workable")
end

local NON_COLLAPSIBLE_TAGS = { "epic", "boat", "flying", "shadow", "ghost", "playerghost", "player", "FX", "INLIMBO" }

local ICE_TILE_DURATION = TUNING.OE_ICESTAFF_UPGRADED.ULT.ICE_TILE.DURATION

local function CanAffectTarget(pool, target)
    if target == nil or not target:IsValid() or target:IsInLimbo() then
        return false
    end

    if target:HasAnyTag(unpack(ICE_POOL_CANT_TAGS)) then
        return false
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return false
    end

    return true
end

local function CanFreezeTarget(pool, target)
    if not CanAffectTarget(pool, target) then
        return false
    end

    if target:HasTag("player") then
        local is_caster = pool.caster ~= nil and target == pool.caster

        if not TheNet:GetPVPEnabled() and not is_caster then
            return false
        end
    end

    return true
end

local function CoolTarget(target)
    local temperature = GetEntityTemperature(target)

    if temperature ~= nil and temperature > TUNING.DEER_ICE_TEMPERATURE then
        SetEntityTemperature(target, TUNING.DEER_ICE_TEMPERATURE)
    end
end

local function GetHeatRockMinimumTemperature(target)
    return GetLocalTemperature(target) - 60
end

local function CoolHeatRock(target)
    if target == nil or not target:IsValid() or target.prefab ~= "heatrock" or target.components.temperature == nil then
        return true
    end

    local current_temperature = target.components.temperature:GetCurrent()
    local minimum_temperature = GetHeatRockMinimumTemperature(target)

    if current_temperature <= minimum_temperature then
        target.components.temperature:SetTemperature(minimum_temperature)

        return true
    end

    local temperature_delta = ICE_HEATROCK_COOLDOWN_RATE * ICE_HEATROCK_COOLDOWN_INTERVAL

    target.components.temperature:SetTemperature(math.max(minimum_temperature, current_temperature - temperature_delta))

    return false
end

local function StartHeatRockCooling(target)
    if target == nil or not target:IsValid() or target.prefab ~= "heatrock" or target.components.temperature == nil then
        return
    end

    if target._icestaff_cooling_task ~= nil then
        return
    end

    target._icestaff_cooling_task = target:DoPeriodicTask(ICE_HEATROCK_COOLDOWN_INTERVAL, function(rock)
        if not rock:IsValid() then
            if rock._icestaff_cooling_task ~= nil then
                rock._icestaff_cooling_task:Cancel()
                rock._icestaff_cooling_task = nil
            end

            return
        end

        if CoolHeatRock(rock) then
            if rock._icestaff_cooling_task ~= nil then
                rock._icestaff_cooling_task:Cancel()
                rock._icestaff_cooling_task = nil
            end
        end
    end)
end

local function CoolHeatRockInsideInventory(item, checked)
    if item == nil or not item:IsValid() or checked[item] then
        return
    end

    checked[item] = true

    if item.prefab == "heatrock" then
        StartHeatRockCooling(item)
        return
    end

    if item.components.inventory ~= nil then
        local inventory = item.components.inventory

        if inventory.itemslots ~= nil then
            for _, slotitem in pairs(inventory.itemslots) do
                if slotitem ~= nil then
                    CoolHeatRockInsideInventory(slotitem, checked)
                end
            end
        end

        if inventory.equipslots ~= nil then
            for _, equipitem in pairs(inventory.equipslots) do
                if equipitem ~= nil then
                    CoolHeatRockInsideInventory(equipitem, checked)
                end
            end
        end
    end

    if item.components.container ~= nil then
        local container = item.components.container

        if container.slots ~= nil then
            for _, slotitem in pairs(container.slots) do
                if slotitem ~= nil then
                    CoolHeatRockInsideInventory(slotitem, checked)
                end
            end
        end
    end
end

local function CoolInventoryHeatRocks(target)
    if target == nil
        or not target:IsValid() then

        return
    end

    local checked = {}

    if target.components.inventory ~= nil then
        local inventory = target.components.inventory

        if inventory.itemslots ~= nil then
            for _, item in pairs(inventory.itemslots) do
                if item ~= nil then
                    CoolHeatRockInsideInventory(item, checked)
                end
            end
        end

        if inventory.equipslots ~= nil then
            for _, item in pairs(inventory.equipslots) do
                if item ~= nil then
                    CoolHeatRockInsideInventory(item, checked)
                end
            end
        end
    end

    if target.components.container ~= nil then
        local container = target.components.container

        if container.slots ~= nil then
            for _, item in pairs(container.slots) do
                if item ~= nil then
                    CoolHeatRockInsideInventory(item, checked)
                end
            end
        end
    end
end

local function SpawnIceBoulderFX(x, y, z, big)
    if not big then
        return
    end

    local amount = math.random(1, 2)

    for i = 1, amount do
        local fx = SpawnPrefab("deer_ice_burst")

        if fx ~= nil then
            fx.Transform:SetPosition(x, y, z)
            fx.Transform:SetScale(1.2, 1.2, 1.2)
        end
    end

    local crackle = SpawnPrefab("fx_ice_crackle")

    if crackle ~= nil then
        crackle.Transform:SetPosition(x, y, z)
    end
end

local function TryConvertPrefabs(target)
    local data = ICE_PREFABS_TO_CONVERT[target.prefab]

    if data == nil or target._icestaff_boulder_converted then
        return
    end

    if target.components.inventoryitem ~= nil and target.components.inventoryitem:GetContainer() ~= nil then
        return
    end

    local chance = data.chance or 0

    if chance <= 0 or math.random() > chance then
        target._icestaff_boulder_converted = true
        return
    end

    local x, y, z = target.Transform:GetWorldPosition()
    local rotation = target.Transform:GetRotation()

    local ice_rock = SpawnPrefab(data.prefab)

    if ice_rock == nil then
        return
    end

    target._icestaff_boulder_converted = true

    if target.components.stackable ~= nil and ice_rock.components.stackable ~= nil then
        local stacksize = target.components.stackable:StackSize()

        ice_rock.components.stackable:SetStackSize(stacksize)

        ice_rock.Transform:SetPosition(x, y, z)
        ice_rock.Transform:SetRotation(rotation)

        target:Remove()

        SpawnIceBoulderFX(x, y, z)

        return
    end

    ice_rock.Transform:SetPosition(x, y, z)
    ice_rock.Transform:SetRotation(rotation)

    ice_rock.stage = "medium"

    if ice_rock.SetStage ~= nil then
        ice_rock:SetStage("tall", "grow", true)
    end

    target:Remove()

    SpawnIceBoulderFX(x, y, z, true)
end


local function CleanUpAreaForIceTile(inst, x, z)
    local ents = TheSim:FindEntities(x, 0, z, TILE_SCALE, nil, NON_COLLAPSIBLE_TAGS, COLLAPSIBLE_TAGS)

    for _, ent in ipairs(ents) do
        if ent:IsValid() and ent:IsOnOcean(false) then
            local isworkable = false

            if ent.components.workable ~= nil then
                local work_action = ent.components.workable:GetWorkAction()

                isworkable = (work_action == nil and ent:HasTag("NPC_workable"))
                or (work_action ~= nil and ent.components.workable:CanBeWorked() and COLLAPSIBLE_WORK_ACTIONS[work_action.id])
            end

            local health = ent.components.health
            local locomotor = ent.components.locomotor

            if ent:HasTag("frozen") and ent.components.inventoryitem ~= nil then
                ent:Remove()
            elseif isworkable and ent.components.inventoryitem == nil then
                ent.components.workable:Destroy(inst)

                if ent:IsValid() and ent:HasTag("stump") then
                    ent:Remove()
                end
            elseif health ~= nil and locomotor ~= nil and locomotor:IsAquatic() then
                if not health:IsDead() then
                    health:Kill()
                end
            elseif ent:HasTag("oceanfish") then
                ent:Remove()
            end
        end
    end
end

local function DoSpawnIceTileAtPoint(inst, caster, x, z)
    local width, height = TheWorld.Map:GetWorldSize()

    local tile_x, tile_y = TheWorld.Map:GetTileCoordsAtPoint(x, 0, z)

    local nx = (tile_x - width / 2) * TILE_SCALE
    local nz = (tile_y - height / 2) * TILE_SCALE

    if TheSim:CountEntities(nx, 0, nz, 8, BOAT_MUST_TAGS) > 0 then
        return false
    end

    if TheWorld.Map:IsVisualGroundAtPoint(nx, 0, nz) then
        return false
    end

    if TheWorld.Map:GetTile(tile_x, tile_y) == WORLD_TILES.OCEAN_ICE then
        return false
    end

    CleanUpAreaForIceTile(inst, nx, nz)

    if TheWorld.components.oceanicemanager ~= nil then
        TheWorld.components.oceanicemanager:CreateIceAtPoint(nx, 0, nz)
        
        SpawnIceBoulderFX(nx, 0, nz, true)

        TheWorld.components.oceanicemanager:QueueDestroyForIceAtPoint(nx, 0, nz, { destroytime = ICE_TILE_DURATION })
    end

    return true
end

local function GetRandomAngle(inst)
    if inst.angles == nil then
        inst.angles = {}

        local offset = math.random() * 360

        for i = 0, RANDOM_SEGS - 1 do
            table.insert(inst.angles, offset + i * SEG_ANGLE)
        end
    end

    local rnd = math.random()

    rnd = rnd * rnd

    local angle = table.remove(inst.angles, math.max(1, math.ceil(rnd * rnd * RANDOM_SEGS)))

    table.insert(inst.angles, angle)

    return (angle + math.random() * ANGLE_VARIANCE) * DEGREES
end

local function DoBurst(inst, x, z, minr, maxr)
    if inst.burstprefab ~= nil then
        local fx = SpawnPrefab(inst.burstprefab)

        local theta = GetRandomAngle(inst)
        local rad = GetRandomMinMax(minr, maxr)

        if fx ~= nil then
            fx.Transform:SetPosition(x + rad * math.cos(theta), 0, z + rad * math.sin(theta))
        end
    end
end

local function OnIceCircleTargetUpdate(inst, pool, x, z)
    if not inst:IsValid() then
        return
    end

    if inst.fx ~= nil then
        inst.burstdelay = (inst.burstdelay or -1) - 1

        if inst.burstdelay < 0 then
            inst.burstdelay = math.random(5, 6)

            DoBurst(inst, x, z, inst._rad:value() - 0.7, inst._rad:value() - 0.2)
        end
    end

    inst._track1 = inst._track2 or {}
    inst._track2 = {}

    for _, v in ipairs(TheSim:FindEntities(x, 0, z, inst._rad:value(), nil, ICE_POOL_CANT_TAGS)) do
        if CanAffectTarget(pool, v) then
            if v.prefab == "heatrock" then
                StartHeatRockCooling(v)
            end

            CoolInventoryHeatRocks(v)

            if v.components.locomotor ~= nil then
                v.components.locomotor:PushTempGroundSpeedMultiplier(TUNING.DEER_ICE_SPEED_PENALTY)
            end

            if v.components.burnable ~= nil then
                v.components.burnable:Extinguish()
            end

            if v.components.freezable ~= nil and CanFreezeTarget(pool, v) then
                if inst.fx ~= nil then
                    if v.components.freezable:IsFrozen() then
                        inst._track2[v] = TUNING.DEER_ICE_FREEZE_LOCK_FRAMES

                        v.components.freezable:AddColdness(0.1, 1)
                    else
                        inst._track2[v] = (inst._track1[v] or 0) > 0 and inst._track1[v] - 1 or nil

                        if inst._track2[v] == nil then
                            local resistance = v.components.freezable:ResolveResistance()

                            if resistance ~= nil then
                                v.components.freezable:AddColdness(math.max(1, resistance - v.components.freezable.coldness + 1), 1)
                            end
                        elseif v.components.freezable.coldness < v.components.freezable:ResolveResistance() * 0.7 then
                            v.components.freezable:AddColdness(0.1, 1, true)
                        end
                    end
                else
                    local resistance = v.components.freezable:ResolveResistance()

                    if resistance ~= nil and not v.components.freezable:IsFrozen()
                    and v.components.freezable.coldness < resistance * 0.7 then
                        v.components.freezable:AddColdness(0.1, 1, true)
                    end
                end
            end

            if v.prefab ~= "heatrock" then
                CoolTarget(v)
            end

            if v.components.grogginess ~= nil and not v.components.grogginess:IsKnockedOut() then
                local grog_amount = v.components.grogginess.grog_amount

                if grog_amount < TUNING.DEER_ICE_FATIGUE then
                    v.components.grogginess:AddGrogginess(TUNING.DEER_ICE_FATIGUE)
                end
            end

            inst:DoTaskInTime(3.5, function()
                TryConvertPrefabs(v)
            end)
        end
    end
end

local function SpawnIceCircle(pool)
    local circle = SpawnPrefab("deer_ice_circle")

    if circle == nil then
        return nil
    end

    local x, y, z = pool.Transform:GetWorldPosition()

    circle.Transform:SetPosition(x, 0, z)

    if circle.SoundEmitter ~= nil then
        circle.SoundEmitter:PlaySound("brw_sounds/common/debuffs/frozen/start")
    end

    circle.caster = pool.caster

    if circle.task ~= nil then
        circle.task:Cancel()
        circle.task = nil
    end

    if circle._rad ~= nil then
        circle._rad:set(0.25)
    end

    circle.angles = nil
    circle.burstdelay = nil

    circle._track1 = {}
    circle._track2 = {}

    circle._icestaff_task = circle:DoPeriodicTask(0, function(fx)
        if not fx:IsValid() then
            return
        end

        fx._rad:set(fx._rad:value() * 0.98 + ICE_POOL_RADIUS * 0.02)

        local radius = fx._rad:value()

        if fx.fx == nil and radius >= ICE_POOL_ACTIVATION_RADIUS then
            fx._rad:set(ICE_POOL_RADIUS)

            if fx.TriggerFX ~= nil then
                fx:TriggerFX()
            end

            fx.burstdelay = -1
        end

        OnIceCircleTargetUpdate(fx, pool, x, z)
    end)

    if circle:IsValid() then
        circle._rad:set(circle._rad:value() * 0.98 + ICE_POOL_RADIUS * 0.02)
        OnIceCircleTargetUpdate(circle, pool, x, z)
    end

    circle:DoTaskInTime(ICE_POOL_DURATION, function(fx)
        if not fx:IsValid() then
            return
        end

        if fx._icestaff_task ~= nil then
            fx._icestaff_task:Cancel()
            fx._icestaff_task = nil
        end

        if fx.KillFX ~= nil then
            fx:KillFX()
        else
            fx:Remove()
        end
    end)

    return circle
end

local function SpawnIcePool(inst)
    if not inst:IsValid() then
        return
    end

    inst.circle = SpawnIceCircle(inst)

    if inst.circle == nil then
        inst:Remove()
        return
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.DoSpawnIceTileAtPoint = function(inst, caster, x, z)
        return DoSpawnIceTileAtPoint(inst, caster, x, z)
    end

    inst.SpawnIcePool = function(inst, caster, staff)
        inst.caster = caster
        inst.staff = staff

        SpawnIcePool(inst)
    end

    inst.persists = false

    inst.OnLoad = inst.Remove

    return inst
end

return Prefab("oe_icestaff_projectile_geyser", fn, assets, prefabs)