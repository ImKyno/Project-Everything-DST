local function GetTargetBBSize(target)
    local x1, y1, x2, y2 = target.AnimState:GetVisualBB()
    local width, height = x2 - x1, y2 - y1
    local scale = target.Transform:GetScale()

    return width * scale, height * scale
end

local function AddDebuffPersistence(inst, key, getdata, apply)
    if inst == nil or not inst:IsValid() then
        return
    end

    local savekey = "_saved_debuffs"

    inst._debuff_persistence = inst._debuff_persistence or {}

    if inst._debuff_persistence[key] then
        return
    end

    inst._debuff_persistence[key] = true

    local _OnSave = inst.OnSave
    local _OnLoad = inst.OnLoad

    inst.OnSave = function(inst, data, ...)
        if _OnSave ~= nil then
            _OnSave(inst, data, ...)
        end

        local debuffdata = getdata(inst)

        if debuffdata ~= nil then
            data[savekey] = data[savekey] or {}
            data[savekey][key] = debuffdata
        end
    end

    inst.OnLoad = function(inst, data, ...)
        if _OnLoad ~= nil then
            _OnLoad(inst, data, ...)
        end

        local saved = data ~= nil and data[savekey] ~= nil and data[savekey][key] or nil

        if saved == nil then
            return
        end

        inst:DoTaskInTime(0, function(inst)
            if inst.components.health ~= nil and inst.components.health:IsDead() then
                return
            end

            apply(inst, saved)
        end)
    end
end

--------------------------------------------------------------------------
-- Sundered Debuff
--------------------------------------------------------------------------
local SUNDER_BIG_TAGS = { "epic", "largecreature" }
local SUNDER_DEBUFF_KEY = "debuff_sunder"

local SUNDER_MODIFIER = TUNING.OE_DEBUFFS.SUNDER.MODIFIER
local SUNDER_DURATION = TUNING.OE_DEBUFFS.SUNDER.DURATION
local SUNDER_MAX_STACKS = TUNING.OE_DEBUFFS.SUNDER.MAX_STACKS

local function Sunder_IsBigTarget(target)
    return target ~= nil and target:HasTags(SUNDER_BIG_TAGS)
end

local function Sunder_UpdateFX(target, data)
    if data == nil or data.fx == nil or not data.fx:IsValid() then
        return
    end

    local stacks = #data.tasks
    local base_scale = Sunder_IsBigTarget(target) and 1.2 or 0.8

    if stacks >= 3 then
        local scale = base_scale * 1.30

        data.fx.Transform:SetScale(scale, scale, scale)
        data.fx.AnimState:SetMultColour(1, 0.35, 0.25, 1)
    elseif stacks == 2 then
        local scale = base_scale * 1.20

        data.fx.Transform:SetScale(scale, scale, scale)
        data.fx.AnimState:SetMultColour(1, 0.65, 0.25, 1)
    else
        data.fx.Transform:SetScale(base_scale, base_scale, base_scale)
        data.fx.AnimState:SetMultColour(1, 1, 1, 1)
    end
end

local function Sunder_CreateFX(target, data)
    data.marker = SpawnPrefab("debuff_sunder_fx_marker")

    if data.marker == nil then
        return
    end

    data.marker.entity:SetParent(target.entity)
    data.marker.Transform:SetPosition(0, 0, 0)

    data.fx = SpawnPrefab("debuff_sunder_fx")

    if data.fx == nil then
        return
    end

    local _, height = GetTargetBBSize(target)
    local offset = Sunder_IsBigTarget(target) and -5000 or -3000

    data.fx.Follower:FollowSymbol(data.marker.GUID, "marker", 0, height + offset, 0)
    data.fx:StartFX()

    data.marker:ListenForEvent("onremove", function()
        if data.fx ~= nil and data.fx:IsValid() then
            data.fx:KillFX()
        end
    end)

    Sunder_UpdateFX(target, data)
end

local function Sunder_SetModifier(target, data)
    local stacks = #data.tasks

    if target.components.health ~= nil then
        target.components.health.externalabsorbmodifiers:SetModifier(target, SUNDER_MODIFIER * stacks, SUNDER_DEBUFF_KEY)
    end
end

local function Sunder_RemoveModifier(target)
    if target.components.health ~= nil then
        target.components.health.externalabsorbmodifiers:RemoveModifier(target, SUNDER_DEBUFF_KEY)
    end
end

local function Sunder_Remove(target)
    if target == nil then
        return
    end

    local data = target._sundering_data

    if data == nil then
        return
    end

    if data.tasks ~= nil then
        for _, entry in ipairs(data.tasks) do
            if entry ~= nil and entry.task ~= nil then
                entry.task:Cancel()
            end
        end
    end

    Sunder_RemoveModifier(target)

    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:KillFX(data.marker)
    elseif data.marker ~= nil and data.marker:IsValid() then
        data.marker:Remove()
    end

    if data.deathfn ~= nil then
        target:RemoveEventCallback("death", data.deathfn)
    end

    target._sundering_data = nil
end

local function Sunder_RemoveStack(target, data)
    if target == nil or not target:IsValid() then
        return
    end

    if target._sundering_data ~= data then
        return
    end

    if #data.tasks > 0 then
        table.remove(data.tasks, 1)
    end

    if #data.tasks > 0 then
        Sunder_SetModifier(target, data)
        Sunder_UpdateFX(target, data)
    else
        Sunder_Remove(target)
    end
end

local function Sunder_Apply(target, duration, extra_stacks)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    local data = target._sundering_data

    if data == nil then
        data = { tasks = {}, fx = nil, marker = nil }

        target._sundering_data = data

        Sunder_CreateFX(target, data)

        data.deathfn = function()
            Sunder_Remove(target)
        end

        target:ListenForEvent("death", data.deathfn)
    end

    duration = duration or SUNDER_DURATION
    extra_stacks = extra_stacks or 0

    local stacks = math.min(1 + extra_stacks, SUNDER_MAX_STACKS)

    for i = 1, stacks do
        if #data.tasks >= SUNDER_MAX_STACKS then
            local oldest = table.remove(data.tasks, 1)

            if oldest ~= nil and oldest.task ~= nil then
                oldest.task:Cancel()
            end
        end

        local expires = GetTime() + duration
        local task = target:DoTaskInTime(duration, Sunder_RemoveStack, data)

        table.insert(data.tasks, { task = task, expires = expires })
    end

    Sunder_SetModifier(target, data)
    Sunder_UpdateFX(target, data)
end

local function Sunder_GetStacks(target)
    if target == nil then
        return 0
    end

    local data = target._sundering_data

    return data ~= nil and #data.tasks or 0
end

local function Sunder_GetSaveData(target)
    local data = target._sundering_data

    if data == nil or #data.tasks <= 0 then
        return nil
    end

    local stacks = {}
    local now = GetTime()

    for _, entry in ipairs(data.tasks) do
        if entry ~= nil and entry.expires ~= nil then
            local remaining = math.max(0, entry.expires - now)

            if remaining > 0 then
                table.insert(stacks, remaining)
            end
        end
    end

    if #stacks <= 0 then
        return nil
    end

    return { stacks = stacks }
end

local function Sunder_SetSaveData(inst)
    AddDebuffPersistence(inst, "sundered", function(target)
        return Sunder_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" then
            return
        end

        local stacks = saved.stacks

        if type(stacks) == "number" then
            for i = 1, math.min(stacks, SUNDER_MAX_STACKS) do
                Sunder_Apply(target)
            end
        elseif type(stacks) == "table" then
            for _, remaining in ipairs(stacks) do
                if type(remaining) == "number" and remaining > 0 then
                    Sunder_Apply(target, remaining)
                end
            end
        end
    end)
end

local function Sunder_IsSundered(target)
    return Sunder_GetStacks(target) > 0
end

local function Sunder_GetModifier(target)
    return SUNDER_MODIFIER * Sunder_GetStacks(target)
end

local function Sunder_GetMaxStacks()
    return SUNDER_MAX_STACKS
end

function Sunder_GetDuration()
    return SUNDER_DURATION
end

--------------------------------------------------------------------------
-- Chilled Debuff
--------------------------------------------------------------------------
local CHILLED_COLOUR = { 45 / 255, 85 / 255, 105 / 255, 0 }
local CHILLED_DEBUFF_KEY = "debuff_chilled"

local CHILLED_SPEED_MODIFIER = TUNING.OE_DEBUFFS.CHILLED.MODIFIER.SPEED
local CHILLED_DAMAGE_MODIFIER = TUNING.OE_DEBUFFS.CHILLED.MODIFIER.DAMAGE
local CHILLED_DURATION = TUNING.OE_DEBUFFS.CHILLED.DURATION
local CHILLED_MAX_STACKS = TUNING.OE_DEBUFFS.CHILLED.MAX_STACKS

local function Chilled_PushColour(target, r, g, b, a)
    if target.components.colouradder ~= nil then
        target.components.colouradder:PushColour(CHILLED_DEBUFF_KEY, r, g, b, a)
    elseif target.AnimState ~= nil then
        target.AnimState:SetAddColour(r, g, b, a)
    end
end

local function Chilled_PopColour(target)
    if target.components.colouradder ~= nil then
        target.components.colouradder:PopColour(CHILLED_DEBUFF_KEY)
    elseif target.AnimState ~= nil then
        target.AnimState:SetAddColour(0, 0, 0, 0)
    end
end

local function Chilled_UpdateFX(target, data)
    if data == nil then
        return
    end

    local stacks = #data.tasks

    if data.fx ~= nil and data.fx:IsValid() then
        if data.fx.SetFXLevel ~= nil then
            data.fx:SetFXLevel(stacks)
        end
    end

    if target.AnimState ~= nil then
        local intensity = 1 + ((stacks - 1) * 0.35)

        local R = math.min(CHILLED_COLOUR[1] * intensity, 1)
        local G = math.min(CHILLED_COLOUR[2] * intensity, 1)
        local B = math.min(CHILLED_COLOUR[3] * intensity, 1)
        local A = CHILLED_COLOUR[4]

        Chilled_PushColour(target, R, G, B, A)
    end
end

local function Chilled_CreateFX(target, data)
    data.marker = SpawnPrefab("debuff_chilled_fx_marker")

    if data.marker == nil then
        return
    end

    data.marker.entity:SetParent(target.entity)
    data.marker.Transform:SetPosition(0, 0, 0)

    data.fx = SpawnPrefab("debuff_chilled_fx")

    if data.fx == nil then
        return
    end

    data.fx.Follower:FollowSymbol(data.marker.GUID, "marker", 0, 0, 0)
    data.fx:StartFX(target)

    data.marker:ListenForEvent("onremove", function()
        if data.fx ~= nil and data.fx:IsValid() then
            data.fx:KillFX()
        end
    end)

    Chilled_UpdateFX(target, data)
end

local function Chilled_UpdateSpeed(target, data)
    local stacks = #data.tasks

    if target.components.locomotor ~= nil then
        if target.components.rider ~= nil and target.components.rider:IsRiding() then
            target.components.locomotor:RemoveExternalSpeedMultiplier(target, CHILLED_DEBUFF_KEY)
        else
            if stacks > 0 then
                target.components.locomotor:SetExternalSpeedMultiplier(target, CHILLED_DEBUFF_KEY, CHILLED_SPEED_MODIFIER ^ stacks)
            else
                target.components.locomotor:RemoveExternalSpeedMultiplier(target, CHILLED_DEBUFF_KEY)
            end
        end
    end
end

local function Chilled_OnMounted(target)
    local data = target._chilling_data

    if data ~= nil then
        Chilled_UpdateSpeed(target, data)
    end
end

local function Chilled_OnDismounted(target)
    local data = target._chilling_data

    if data ~= nil then
        Chilled_UpdateSpeed(target, data)
    end
end

local function Chilled_SetModifier(target, data)
    local stacks = #data.tasks

    Chilled_UpdateSpeed(target, data)

    if target.components.combat ~= nil then
        if data.affectdamage then
            target.components.combat.externaldamagemultipliers:SetModifier(target, CHILLED_DAMAGE_MODIFIER ^ stacks, CHILLED_DEBUFF_KEY)
        else
            target.components.combat.externaldamagemultipliers:RemoveModifier(target, CHILLED_DEBUFF_KEY)
        end
    end
end

local function Chilled_RemoveModifier(target)
    if target.components.locomotor ~= nil then
        target.components.locomotor:RemoveExternalSpeedMultiplier(target, CHILLED_DEBUFF_KEY)
    end

    if target.components.combat ~= nil then
        target.components.combat.externaldamagemultipliers:RemoveModifier(target, CHILLED_DEBUFF_KEY)
    end

    Chilled_PopColour(target)
end

local function Chilled_Remove(target)
    if target == nil then
        return
    end

    local data = target._chilling_data

    if data == nil then
        return
    end

    if data.tasks ~= nil then
        for _, entry in ipairs(data.tasks) do
            if entry ~= nil and entry.task ~= nil then
                entry.task:Cancel()
            end
        end
    end

    Chilled_RemoveModifier(target)

    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:KillFX(data.marker)
    elseif data.marker ~= nil and data.marker:IsValid() then
        data.marker:Remove()
    end

    if data.deathfn ~= nil then
        target:RemoveEventCallback("death", data.deathfn)
    end

    if data.mountedfn ~= nil then
        target:RemoveEventCallback("mounted", data.mountedfn)
    end

    if data.dismountedfn ~= nil then
        target:RemoveEventCallback("dismounted", data.dismountedfn)
    end

    target._chilling_data = nil
end

local function Chilled_RemoveStack(target, data)
    if target == nil or not target:IsValid() then
        return
    end

    if target._chilling_data ~= data then
        return
    end

    if #data.tasks > 0 then
        table.remove(data.tasks, 1)
    end

    if #data.tasks > 0 then
        Chilled_SetModifier(target, data)
        Chilled_UpdateFX(target, data)
    else
        Chilled_Remove(target)
    end
end

local function Chilled_Apply(target, maxstacks, affectdamage, duration)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    local data = target._chilling_data

    if data == nil then
        data = { tasks = {}, fx = nil, marker = nil, affectdamage = affectdamage == true }

        target._chilling_data = data

        Chilled_CreateFX(target, data)

        data.deathfn = function()
            Chilled_Remove(target)
        end

        data.mountedfn = function()
            Chilled_OnMounted(target)
        end

        data.dismountedfn = function()
            Chilled_OnDismounted(target)
        end

        target:ListenForEvent("death", data.deathfn)
        target:ListenForEvent("mounted", data.mountedfn)
        target:ListenForEvent("dismounted", data.dismountedfn)
    elseif affectdamage then
        data.affectdamage = true
    end

    local stacklimit = maxstacks or CHILLED_MAX_STACKS

    if #data.tasks >= stacklimit then
        local oldest = table.remove(data.tasks, 1)

        if oldest ~= nil and oldest.task ~= nil then
            oldest.task:Cancel()
        end
    end

    duration = duration or CHILLED_DURATION

    local expires = GetTime() + duration
    local task = target:DoTaskInTime(duration, Chilled_RemoveStack, data)

    table.insert(data.tasks, { task = task, expires = expires })

    Chilled_SetModifier(target, data)
    Chilled_UpdateFX(target, data)
end

local function Chilled_GetStacks(target)
    if target == nil then
        return 0
    end

    local data = target._chilling_data

    return data ~= nil and #data.tasks or 0
end

local function Chilled_IsChilled(target)
    return Chilled_GetStacks(target) > 0
end

local function Chilled_GetModifier(target)
    return CHILLED_SPEED_MODIFIER * Chilled_GetStacks(target)
end

local function Chilled_GetMaxStacks()
    return CHILLED_MAX_STACKS
end

local function Chilled_GetDuration()
    return CHILLED_DURATION
end

local function Chilled_GetDamage(target)
    if target == nil or target._chilling_data == nil then
        return false
    end

    return target._chilling_data.affectdamage == true
end

local function Chilled_GetSaveData(target)
    local data = target._chilling_data

    if data == nil or #data.tasks <= 0 then
        return nil
    end

    local stacks = {}
    local now = GetTime()

    for _, entry in ipairs(data.tasks) do
        if entry ~= nil and entry.expires ~= nil then
            local remaining = math.max(0, entry.expires - now)

            if remaining > 0 then
                table.insert(stacks, remaining)
            end
        end
    end

    if #stacks <= 0 then
        return nil
    end

    return { stacks = stacks, affectdamage = data.affectdamage == true }
end

local function Chilled_SetSaveData(inst)
    AddDebuffPersistence(inst, "chilled", function(target)
        return Chilled_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" or type(saved.stacks) ~= "table" then
            return
        end

        for _, remaining in ipairs(saved.stacks) do
            if type(remaining) == "number" and remaining > 0 then
                Chilled_Apply(target, nil, saved.affectdamage, remaining)
            end
        end
    end)
end

--------------------------------------------------------------------------
-- Looting Debuff
--------------------------------------------------------------------------
local LOOTING_DEBUFF_KEY = "debuff_looting"

local LOOTING_MODIFIER = TUNING.OE_DEBUFFS.LOOTING.MODIFIER
local LOOTING_DURATION = TUNING.OE_DEBUFFS.LOOTING.DURATION
local LOOTING_RADIUS = TUNING.OE_DEBUFFS.LOOTING.RADIUS
local LOOTING_MAX_STACKS = TUNING.OE_DEBUFFS.LOOTING.MAX_STACKS

local function Looting_Update(target, data)
    if target.components.lootdropper == nil then
        return
    end
end

local function Looting_Remove(target)
    if target == nil then
        return
    end

    local data = target._looting_data

    if data == nil then
        return
    end

    if data.tasks ~= nil then
        for _, entry in ipairs(data.tasks) do
            if entry ~= nil and entry.task ~= nil then
                entry.task:Cancel()
            end
        end
    end

    target._looting_data = nil
end

local function Looting_RemoveStack(target, data)
    if target == nil or not target:IsValid() then
        return
    end

    if target._looting_data ~= data then
        return
    end

    if #data.tasks > 0 then
        table.remove(data.tasks, 1)
    end

    if #data.tasks <= 0 then
        Looting_Remove(target)
    else
        Looting_Update(target, data)
    end
end

local function Looting_Apply(target, duration)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.lootdropper == nil then
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    local data = target._looting_data

    if data == nil then
        data = { tasks = {} }

        target._looting_data = data
    end

    if #data.tasks >= LOOTING_MAX_STACKS then
        local oldest = table.remove(data.tasks, 1)

        if oldest ~= nil and oldest.task ~= nil then
            oldest.task:Cancel()
        end
    end

    duration = duration or LOOTING_DURATION

    local expires = GetTime() + duration
    local task = target:DoTaskInTime(duration, Looting_RemoveStack, data)

    table.insert(data.tasks, { task = task, expires = expires })

    Looting_Update(target, data)
end

local function Looting_GetStacks(target)
    if target == nil then
        return 0
    end

    local data = target._looting_data

    return data ~= nil and #data.tasks or 0
end

local function Looting_GetModifier(target)
    return LOOTING_MODIFIER ^ Looting_GetStacks(target)
end

local function Looting_IsLooted(target)
    return Looting_GetStacks(target) >= LOOTING_MAX_STACKS
end

local function Looting_ApplyToArea(doer)
    if doer == nil then
        return 0, {}
    end

    local x, y, z = doer.Transform:GetWorldPosition()

    local MUST_TAGS = { "_health", "_combat" }
    local CANT_TAGS = { "INLIMBO", "FX", "DECOR", "invisible", "companion", "player" }

    local ents = TheSim:FindEntities(x, y, z, LOOTING_RADIUS, MUST_TAGS, CANT_TAGS)
    local affected = {}

    for _, ent in ipairs(ents) do
        if ent ~= doer and ent.components.lootdropper ~= nil
        and not (ent.components.health ~= nil and ent.components.health:IsDead()) and not Looting_IsLooted(ent) then
            Looting_Apply(ent)

            local x, y, z = ent.Transform:GetWorldPosition()

            table.insert(affected, { x = x, y = y, z = z })
        end
    end

    return #affected, affected
end

local function Looting_ApplyTemporary(stacks, modifier)
    stacks = math.max(0, math.floor(stacks or 0))
    modifier = modifier or LOOTING_MODIFIER

    return modifier ^ stacks
end

local function Looting_GetSaveData(target)
    local data = target._looting_data

    if data == nil or #data.tasks <= 0 then
        return nil
    end

    local stacks = {}
    local now = GetTime()

    for _, entry in ipairs(data.tasks) do
        if entry ~= nil and entry.expires ~= nil then
            local remaining = math.max(0, entry.expires - now)

            if remaining > 0 then
                table.insert(stacks, remaining)
            end
        end
    end

    if #stacks <= 0 then
        return nil
    end

    return { stacks = stacks }
end

local function Looting_SetSaveData(inst)
    AddDebuffPersistence(inst, "looting", function(target)
        return Looting_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" or type(saved.stacks) ~= "table" then
            return
        end

        for _, remaining in ipairs(saved.stacks) do
            if type(remaining) == "number" and remaining > 0 then
                Looting_Apply(target, remaining)
            end
        end
    end)
end

--------------------------------------------------------------------------
-- Crit Damage Debuff
--------------------------------------------------------------------------
local CRITDAMAGE_DEBUFF_KEY = "debuff_critdamage"

local CRITDAMAGE_CHANCE_MIN = TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MIN
local CRITDAMAGE_CHANCE_MAX = TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MAX
local CRITDAMAGE_DAMAGE_MULT = TUNING.OE_DEBUFFS.CRITDAMAGE.MODIFIER

local function CritDamage_GetBonusChance(target, data)
    local chance = 0

    for _, bonus in pairs(data.bonuses or {}) do
        local bonus_chance = bonus.chance

        if type(bonus_chance) == "function" then
            bonus_chance = bonus_chance(target)
        end

        chance = chance + (bonus_chance or 0)
    end

    return chance
end

local function CritDamage_GetChance(target, data)
    if target == nil or data == nil then
        return CRITDAMAGE_CHANCE_MIN
    end

    local chance

    if data.getchance ~= nil then
        chance = data.getchance(target, data)
    else
        local minchance = data.chance_min or CRITDAMAGE_CHANCE_MIN
        local maxchance = data.chance_max or CRITDAMAGE_CHANCE_MAX

        chance = minchance + (maxchance - minchance) * (data.chance or 0)
    end

    return chance + CritDamage_GetBonusChance(target, data)
end

local function CritDamage_GetSanityChance(target, data)
    if target == nil or target.components.sanity == nil then
        return data.chance_min or CRITDAMAGE_CHANCE_MIN
    end

    local sanity = math.max(0, target.components.sanity.current)
    local maxsanity = math.max(0, target.components.sanity.max)

    if maxsanity <= 0 then
        return data.chance_max or CRITDAMAGE_CHANCE_MAX
    end

    local percent = math.clamp(sanity / maxsanity, 0, 1)

    if data.reverse_sanity then
        percent = 1 - percent
    end

    local minchance = data.chance_min or CRITDAMAGE_CHANCE_MIN
    local maxchance = data.chance_max or CRITDAMAGE_CHANCE_MAX

    return minchance + (maxchance - minchance) * percent
end

local function CritDamage_SpawnTargetFX(target)
    if target == nil then
        return
    end

    local fx = SpawnPrefab("debuff_critdamage_target_fx")

    if fx ~= nil then
        target._critdamage_target_fx = fx

        fx.entity:SetParent(target.entity)
        fx.Transform:SetPosition(0, 0, 0)

        local size

        if target:HasTag("largecreature") then
            size = 1.1
        elseif target:HasTag("smallcreature") then
            size = 0.5
        else
            size = 1
        end

        fx.Transform:SetScale(size, size, size)
        fx.SoundEmitter:PlaySound("dontstarve/characters/walter/slingshot/poop", nil, 0.5)
    end
end

local function CritDamage_SpawnPlayerFX(player)
    if player == nil then
        return
    end

    local fx = SpawnPrefab("debuff_critdamage_player_fx")

    if fx ~= nil then
        player._critdamage_player_fx = fx

        fx.entity:SetParent(player.entity)
        fx.Transform:SetPosition(0, 0, 0)
    end
end

local function CritDamage_ApplyDamageMultInternal(target, victim, weapon, multiplier, mount, critchance, critdamage, skipcustom)
    local data = target._critdamage_data

    if data == nil then
        return 1
    end

    local mult = 1

    if not skipcustom and data.customdamagemultfn ~= nil then
        mult = data.customdamagemultfn(target, victim, weapon, multiplier, mount) or 1
    end

    local chance = critchance ~= nil and critchance + CritDamage_GetBonusChance(target, data) or CritDamage_GetChance(target, data)

    if not TryLuckRoll(target, chance, OELuckFormulas.CritDamage) then
        return mult
    end

    if data.oncrit ~= nil then
        data.oncrit(target, victim, data)
    end

    local bonus_damage_mult = 0

    for _, bonus in pairs(data.bonuses or {}) do
        local damage_mult = bonus.damage_mult

        if type(damage_mult) == "function" then
            damage_mult = damage_mult(target)
        end

        bonus_damage_mult = bonus_damage_mult + (damage_mult or 0)

        if bonus.oncrit ~= nil then
            bonus.oncrit(target, victim, data)
        end
    end

    if victim ~= nil then
        if victim.entity:IsVisible() then
            CritDamage_SpawnTargetFX(victim)
        end

        victim:PushEvent("oncritreceived")
    end

    if target ~= nil then
        if target.entity:IsVisible() then
            CritDamage_SpawnPlayerFX(target)
        end

        target:PushEvent("oncritlanded")
    end

    local damage_mult = (critdamage ~= nil and critdamage or data.damage_mult or CRITDAMAGE_DAMAGE_MULT) + bonus_damage_mult

    return mult * (1 + damage_mult / 100)
end

local function CritDamage_ApplyDamageMult(target, victim, weapon, multiplier, mount)
    local weaponcomponent = weapon ~= nil and weapon.components ~= nil and weapon.components.weapon or nil

    if weaponcomponent ~= nil and weaponcomponent.isultattacking then
        return CritDamage_ApplyDamageMultInternal(target, victim, weapon, multiplier, mount, weaponcomponent.ultcritchance, weaponcomponent.ultcritdamage)
    end

    return CritDamage_ApplyDamageMultInternal(target, victim, weapon, multiplier, mount)
end

local function CritDamage_ApplyUltDamageMult(target, victim, weapon, multiplier, critchance, critdamage)
    return CritDamage_ApplyDamageMultInternal(target, victim, weapon, multiplier, nil, critchance, critdamage, true)
end

local function CritDamage_Remove(target)
    if target == nil then
        return
    end

    local data = target._critdamage_data

    if data == nil then
        return
    end

    if target.components.combat ~= nil and target.components.combat.customdamagemultfn == CritDamage_ApplyDamageMult then
        target.components.combat.customdamagemultfn = data.customdamagemultfn
    end

    if data.deathfn ~= nil then
        target:RemoveEventCallback("death", data.deathfn)
    end

    if target.components.timer ~= nil then
        target.components.timer:StopTimer(CRITDAMAGE_DEBUFF_KEY)
    end

    target._critdamage_data = nil
end

local function CritDamage_Apply(target, duration, config)
    if target == nil then
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    config = config or {}

    local data = target._critdamage_data

    if data ~= nil then
        if duration ~= nil then
            if target.components.timer == nil then
                target:AddComponent("timer")
            end

            target.components.timer:StopTimer(CRITDAMAGE_DEBUFF_KEY)
            target.components.timer:StartTimer(CRITDAMAGE_DEBUFF_KEY, duration)

            data.duration = duration
        end

        for key, value in pairs(config) do
            data[key] = value
        end

        return
    end

    data =
    {
        chance_min         = config.chance_min or CRITDAMAGE_CHANCE_MIN,
        chance_max         = config.chance_max or CRITDAMAGE_CHANCE_MAX,
        damage_mult        = config.damage_mult or CRITDAMAGE_DAMAGE_MULT,
        getchance          = config.getchance,
        reverse_sanity     = config.reverse_sanity,
        oncrit             = config.oncrit,
        bonuses            = {},
        removeondeath      = config.removeondeath ~= false,
        customdamagemultfn = nil,
        deathfn            = nil,
        duration           = duration or nil,
    }

    target._critdamage_data = data

    if target.components.combat ~= nil then
        data.customdamagemultfn = target.components.combat.customdamagemultfn
        target.components.combat.customdamagemultfn = CritDamage_ApplyDamageMult
    end

    if duration ~= nil then
        if target.components.timer == nil then
            target:AddComponent("timer")
        end

        target.components.timer:StartTimer(CRITDAMAGE_DEBUFF_KEY, duration)
    end

    if data.removeondeath then
        data.deathfn = function()
            CritDamage_Remove(target)
        end

        target:ListenForEvent("death", data.deathfn)
    end

    if config.onapply ~= nil then
        config.onapply(target, data)
    end
end

local function CritDamage_AddBonus(target, source, chance, damage_mult, oncrit)
    if target == nil or source == nil then
        return
    end

    local function validate_bonus(value, name)
        if value ~= nil and type(value) ~= "number" and type(value) ~= "function" then
            error("CritDamage_AddBonus expects "..name.." to be a number or function", 2)
        end
    end

    validate_bonus(chance, "chance")
    validate_bonus(damage_mult, "damage_mult")

    if oncrit ~= nil and type(oncrit) ~= "function" then
        error("CritDamage_AddBonus expects oncrit to be a function", 2)
    end

    if target._critdamage_data == nil then
        CritDamage_Apply(target, nil,
        {
            chance_min    = 0,
            chance_max    = 0,
            damage_mult   = CRITDAMAGE_DAMAGE_MULT,
            removeondeath = false,
        })
    end

    if target._critdamage_data == nil then
        return
    end

    local bonuses = target._critdamage_data.bonuses

    if bonuses == nil then
        bonuses = {}
        target._critdamage_data.bonuses = bonuses
    end

    bonuses[source] =
    {
        chance      = chance or 0,
        damage_mult = damage_mult or 0,
        oncrit      = oncrit,
    }
end

local function CritDamage_RemoveBonus(target, source)
    local data = target ~= nil and target._critdamage_data or nil

    if data ~= nil and data.bonuses ~= nil then
        data.bonuses[source] = nil
    end
end

local function CritDamage_OnTimerDone(target, data)
    if data.name == CRITDAMAGE_DEBUFF_KEY then
        CritDamage_Remove(target)
    end
end

local function CritDamage_GetSaveData(target)
    local data = target ~= nil and target._critdamage_data or nil

    if data == nil then
        return nil
    end

    local saved =
    {
        chance_min    = data.chance_min,
        chance_max    = data.chance_max,
        damage_mult   = data.damage_mult,
        removeondeath = data.removeondeath,
    }

    if target.components.timer ~= nil and target.components.timer:TimerExists(CRITDAMAGE_DEBUFF_KEY) then
        saved.expires = target.components.timer:GetTimeLeft(CRITDAMAGE_DEBUFF_KEY)
    end

    return saved
end

local function CritDamage_SetSaveData(inst)
    AddDebuffPersistence(inst, "crit", function(target)
        return CritDamage_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" then
            return
        end

        CritDamage_Apply(target, saved.expires,
        {
            chance_min    = saved.chance_min,
            chance_max    = saved.chance_max,
            damage_mult   = saved.damage_mult,
            removeondeath = saved.removeondeath,
        })
    end)
end

local function CritDamage_IsCritDamage(target)
    return target ~= nil and target._critdamage_data ~= nil
end

local function CritDamage_GetData(target)
    return target ~= nil and target._critdamage_data or nil
end

--------------------------------------------------------------------------
-- God Mode Debuff
--------------------------------------------------------------------------
local GODMODE_DEBUFF_KEY = "debuff_godmode"

local GODMODE_THRESHOLD = TUNING.OE_DEBUFFS.GODMODE.THRESHOLD
local GODMODE_DURATION = TUNING.OE_DEBUFFS.GODMODE.DURATION

local function GodMode_SetModifier(target)
    if target.components.health ~= nil then
        target.components.health:SetInvincible(true)
    end

    if target.AnimState ~= nil then
        target.AnimState:SetHaunted(true)
    end

    if target.SoundEmitter ~= nil then
        target.SoundEmitter:PlaySound("dontstarve/common/lava_arena/spell/start_light_orb")
    end
end

local function GodMode_RemoveModifier(target)
    if target.components.health ~= nil then
        target.components.health:SetInvincible(false)
    end

    if target.AnimState ~= nil then
        target.AnimState:SetHaunted(false)
    end

    if target.SoundEmitter ~= nil then
        target.SoundEmitter:PlaySound("dontstarve/common/lava_arena/spell/stop_light_orb")
    end
end

local function GodMode_CreateFX(target, data)
    local fx = SpawnPrefab("battlesong_instant_panic_fx")

    if fx ~= nil then
        fx.Transform:SetNoFaced()
        target:AddChild(fx)

        data.fx = fx
    end

    local godmode_ground_fx = SpawnPrefab("debuff_godmode_ground_fx")

    if godmode_ground_fx ~= nil then
        target:AddChild(godmode_ground_fx)

        data.godmode_ground_fx = godmode_ground_fx
    end

    local godmode_particles_fx = SpawnPrefab("debuff_godmode_particles_fx")

    if godmode_particles_fx ~= nil then
        target:AddChild(godmode_particles_fx)

        data.godmode_particles_fx = godmode_particles_fx
    end
end

local function GodMode_RemoveFX(target, data)
    if data == nil then
        return
    end

    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:Remove()
    end

    if data.godmode_ground_fx ~= nil and data.godmode_ground_fx:IsValid() then
        data.godmode_ground_fx.AnimState:PushAnimation("buff_pst", false)
        data.godmode_ground_fx:ListenForEvent("animover", data.godmode_ground_fx.Remove)
    end

    if data.godmode_particles_fx ~= nil and data.godmode_particles_fx:IsValid() then
        data.godmode_particles_fx.AnimState:PushAnimation("level1_pst", false)
        data.godmode_particles_fx:ListenForEvent("animover", data.godmode_particles_fx.Remove)
    end
end

local function GodMode_Remove(target)
    if target == nil then
        return
    end

    local data = target._godmode_data

    if data == nil then
        return
    end

    if data.task ~= nil then
        data.task:Cancel()
        data.task = nil
    end

    if data.deathfn ~= nil then
        target:RemoveEventCallback("death", data.deathfn)
    end

    target._godmode_data = nil

    GodMode_RemoveModifier(target)
    GodMode_RemoveFX(target, data)
end

local function GodMode_Apply(target, duration)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    duration = duration or GODMODE_DURATION

    local data = target._godmode_data

    if data == nil then
        data = { task = nil, expires = nil, fx = nil, godmode_ground_fx = nil, godmode_particles_fx = nil }

        target._godmode_data = data

        GodMode_CreateFX(target, data)
        GodMode_SetModifier(target)

        data.deathfn = function()
            GodMode_Remove(target)
        end

        target:ListenForEvent("death", data.deathfn)
    elseif data.task ~= nil then
        data.task:Cancel()
    end

    data.expires = GetTime() + duration
    data.task = target:DoTaskInTime(duration, GodMode_Remove)
end

local function GodMode_IsActive(target)
    return target ~= nil and target._godmode_data ~= nil and target._godmode_data.task ~= nil
end

local function GodMode_GetDuration(target)
    local data = target ~= nil and target._godmode_data or nil

    if data == nil or data.expires == nil then
        return 0
    end

    return math.max(0, data.expires - GetTime())
end

local function GodMode_GetSaveData(target)
    local data = target._godmode_data

    if data == nil or data.expires == nil then
        return nil
    end

    local remaining = math.max(0, data.expires - GetTime())

    if remaining <= 0 then
        return nil
    end

    return { remaining = remaining }
end

local function GodMode_SetSaveData(inst)
    AddDebuffPersistence(inst, "godmode", function(target)
        return GodMode_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" then
            return
        end

        local remaining = saved.remaining

        if type(remaining) == "number" and remaining > 0 then
            GodMode_Apply(target, remaining)
        end
    end)
end

--------------------------------------------------------------------------
-- Lifesteal Debuff
--------------------------------------------------------------------------
local LIFESTEAL_DEBUFF_KEY = "debuff_lifesteal"

-- The FX is shared, it only goes away when the last Lifesteal is over.
local function Lifesteal_RemoveFX(owner)
    owner._lifesteal_count = math.max(0, (owner._lifesteal_count or 0) - 1)

    if owner._lifesteal_count > 0 then
        return
    end

    local fx = owner.lifestealing

    if fx ~= nil and fx:IsValid() then
        fx.AnimState:PlayAnimation("level1_pst")
    end
end

local function Lifesteal_CreateFX(owner)
    owner._lifesteal_count = (owner._lifesteal_count or 0) + 1

    if owner.lifestealing ~= nil and owner.lifestealing:IsValid() then
        if owner.lifestealing.AnimState:IsCurrentAnimation("level1_pst") then
            owner.lifestealing.AnimState:PlayAnimation("level1_pre")
            owner.lifestealing.AnimState:PushAnimation("level1_loop", true)
        end

        return
    end

    local fx = SpawnPrefab("debuff_lifesteal_particles_fx")

    if fx ~= nil then
        owner.lifestealing = fx

        fx.entity:SetParent(owner.entity)
        fx.Transform:SetPosition(0, 0, 0)

        fx:ListenForEvent("onremove", function()
            if owner:IsValid() then
                owner.lifestealing = nil
            end
        end)

        fx:ListenForEvent("animover", function()
            if fx.AnimState:IsCurrentAnimation("level1_pst") then
                fx:Remove()
            end
        end)
    end
end

local function Lifesteal_Apply(owner, data, debuff_duration, debuff_interval, debuff_amount, instant)
    local victim = data ~= nil and data.victim or nil

    local LIFESTEAL_DURATION = debuff_duration
    local LIFESTEAL_INTERVAL = debuff_interval
    local LIFESTEAL_AMOUNT   = debuff_amount

    if victim ~= nil and (not victim:HasAnyTag(NON_LIFEFORM_TARGET_TAGS) or victim:HasTag("lifedrainable")) then
        if owner ~= nil and owner.components.health ~= nil and victim.components.health ~= nil then
            local health = owner.components.health

            -- Min 1 health because low HP creatures like butterflies glitches the UI.
            local amount = math.max(1, victim.components.health.maxhealth * LIFESTEAL_AMOUNT)

            if amount <= 0 or health:IsDead() or health:IsInvincible() or not health:IsHurt() then
                return
            end

            if not instant then
                local ticks = math.min(math.ceil(LIFESTEAL_DURATION / LIFESTEAL_INTERVAL), math.max(1, math.floor(amount)))
                local heal = amount / ticks
                local remaining = amount
                local finished = false

                local function OnFinished()
                    if not finished then
                        finished = true
                        Lifesteal_RemoveFX(owner)
                    end
                end

                Lifesteal_CreateFX(owner)

                for i = 1, ticks do
                    owner:DoTaskInTime(i * LIFESTEAL_INTERVAL, function()
                        if not owner:IsValid() or owner.components.health == nil or owner.components.health:IsDead() then
                            OnFinished()

                            return
                        end

                        local health = owner.components.health

                        if remaining <= 0 or not health:IsHurt() then
                            OnFinished()

                            return
                        end

                        local actualheal = math.min(heal, remaining, health.maxhealth - health.currenthealth)

                        if actualheal > 0 then
                            health:DoDelta(actualheal, nil, LIFESTEAL_DEBUFF_KEY)
                            remaining = remaining - actualheal
                        end

                        if remaining <= 0 or not health:IsHurt() or i == ticks then
                            OnFinished()
                        end
                    end)
                end
            else
                Lifesteal_CreateFX(owner)

                health:DoDelta(amount, nil, LIFESTEAL_DEBUFF_KEY)

                owner:DoTaskInTime(LIFESTEAL_DURATION, function()
                    if owner:IsValid() then
                        Lifesteal_RemoveFX(owner)
                    end
                end)
            end
        end
    end
end

--------------------------------------------------------------------------
-- Bleeding Debuff
--------------------------------------------------------------------------
local BLEEDING_DEBUFF_KEY = "debuff_bleeding"

local BLEEDING_MODIFIER = TUNING.OE_DEBUFFS.BLEEDING.MODIFIER
local BLEEDING_INTERVAL = TUNING.OE_DEBUFFS.BLEEDING.INTERVAL
local BLEEDING_DURATION = TUNING.OE_DEBUFFS.BLEEDING.DURATION
local BLEEDING_MAX_STACKS = TUNING.OE_DEBUFFS.BLEEDING.MAX_STACKS
local BLEEDING_ALLOWED_PREFABS = TUNING.OE_DEBUFFS.BLEEDING.ALLOWED_PREFABS
local BLEEDING_TAGS_BLACKLIST = TUNING.OE_DEBUFFS.BLEEDING.TAGS_BLACKLIST
local BLEEDING_PREFABS_BLACKLIST = TUNING.OE_DEBUFFS.BLEEDING.PREFABS_BLACKLIST

-- The bleedimmune flag and the nobleed tag blocks it no matter what, even for the allowed prefabs.
-- Use bleedimmune whenever possible for players since the game has a tag limit, the nobleed tag is meant for creatures.
local function Bleeding_CanBleed(target)
    if target == nil or target.bleedimmune or target:HasTag("nobleed") then
        return false
    end

    if table.contains(BLEEDING_ALLOWED_PREFABS, target.prefab) then
        return true
    end

    return IsLifeDrainable(target)
    and not target:HasAnyTag(BLEEDING_TAGS_BLACKLIST)
    and not table.contains(BLEEDING_PREFABS_BLACKLIST, target.prefab)
end

-- Armors only prevent new stacks, they don't stop what is already active.
local function Bleeding_IsProtected(target)
    return target.components.inventory ~= nil and target.components.inventory:EquipHasTag("bleedprotection") == true
end

local function Bleeding_UpdateFX(target, data)
    if data ~= nil and data.fx ~= nil and data.fx:IsValid() then
        data.fx:SetFXLevel(#data.tasks)
    end
end

-- Mounts are hidden while someone is riding them, so the rider shows the effect instead.
local function Bleeding_GetFXParent(target)
    local rider = target.components.rideable ~= nil and target.components.rideable:GetRider() or nil

    return rider ~= nil and rider:IsValid() and rider or target
end

local function Bleeding_CreateFX(target, data)
    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:KillFX()
    end

    data.fx = SpawnPrefab(data.fxprefab)

    if data.fx ~= nil then
        data.fx:StartFX(target, Bleeding_GetFXParent(target))
    end

    Bleeding_UpdateFX(target, data)
end

-- Shared by Bleeding and Hemorrhage.
local function Bleeding_CreateData(target, fxprefab, onremove)
    local data = { tasks = {}, fx = nil, fxprefab = fxprefab }

    data.deathfn = function()
        onremove(target)
    end

    data.riderchangedfn = function()
        Bleeding_CreateFX(target, data)
    end

    target:ListenForEvent("death", data.deathfn)
    target:ListenForEvent("riderchanged", data.riderchangedfn)

    return data
end

local function Bleeding_GetAttacker(data)
    return data.attacker ~= nil and data.attacker:IsValid() and data.attacker or nil
end

local function Bleeding_RunCustomFn(target, data, entry, name)
    local custom_data = entry.custom_data

    if custom_data ~= nil and custom_data[name] ~= nil and target:IsValid() then
        custom_data[name](target, Bleeding_GetAttacker(data), custom_data)
    end
end

local function Bleeding_ClearData(target, data)
    for _, entry in ipairs(data.tasks) do
        if entry.task ~= nil then
            entry.task:Cancel()
        end
    end

    if data.ticktask ~= nil then
        data.ticktask:Cancel()
    end

    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:KillFX()
    end

    target:RemoveEventCallback("death", data.deathfn)
    target:RemoveEventCallback("riderchanged", data.riderchangedfn)
end

-- Each stack can have its own damage.
local function Bleeding_GetStacksDamage(data, default_damage)
    local damage = 0

    if data ~= nil then
        for _, entry in ipairs(data.tasks) do
            damage = damage + (entry.custom_data ~= nil and entry.custom_data.damage or default_damage)
        end
    end

    return damage
end

-- Without a duration the stack never ends.
local function Bleeding_AddStacks(target, data, stacks, max_stacks, duration, custom_data, onremovestack)
    local added, removed = {}, {}

    for i = 1, math.min(stacks, max_stacks) do
        if #data.tasks >= max_stacks then
            local oldest = table.remove(data.tasks, 1)

            if oldest.task ~= nil then
                oldest.task:Cancel()
            end

            table.insert(removed, oldest)
        end

        local entry = { custom_data = custom_data }

        if duration ~= nil then
            entry.expires = GetTime() + duration
            entry.task = target:DoTaskInTime(duration, onremovestack, data, entry)
        end

        table.insert(data.tasks, entry)
        table.insert(added, entry)
    end

    Bleeding_UpdateFX(target, data)

    for _, entry in ipairs(removed) do
        Bleeding_RunCustomFn(target, data, entry, "onremovefn")
    end

    for _, entry in ipairs(added) do
        Bleeding_RunCustomFn(target, data, entry, "onapplyfn")
    end
end

-- Without an entry it removes the oldest stack.
local function Bleeding_RemoveEntry(target, data, entry)
    for i, v in ipairs(data.tasks) do
        if entry == nil or v == entry then
            table.remove(data.tasks, i)

            if v.task ~= nil then
                v.task:Cancel()
            end

            Bleeding_UpdateFX(target, data)
            Bleeding_RunCustomFn(target, data, v, "onremovefn")

            return
        end
    end
end

-- Functions and tables from the custom data can't be saved.
local function Bleeding_GetStacksSaveData(data)
    if data == nil then
        return nil
    end

    local stacks = {}

    for _, entry in ipairs(data.tasks) do
        local remaining = entry.expires ~= nil and entry.expires - GetTime() or nil

        if remaining == nil or remaining > 0 then
            local custom_data

            for k, v in pairs(entry.custom_data or {}) do
                if type(v) == "number" or type(v) == "string" or type(v) == "boolean" then
                    custom_data = custom_data or {}
                    custom_data[k] = v
                end
            end

            table.insert(stacks, { remaining = remaining, custom_data = custom_data })
        end
    end

    return #stacks > 0 and { stacks = stacks } or nil
end

-- Player only, used by the arrow in the healthbadge widget.
local function Bleeding_UpdateNetVar(target)
    if target.isbleeding ~= nil then
        target.isbleeding:set(target._bleeding_data ~= nil or target._hemorrhage_data ~= nil)
    end

    if target.ishemorrhaging ~= nil then
        target.ishemorrhaging:set(target._hemorrhage_data ~= nil)
    end
end

local function Bleeding_Remove(target)
    if target == nil then
        return
    end

    local data = target._bleeding_data

    if data == nil then
        return
    end

    Bleeding_ClearData(target, data)

    target._bleeding_data = nil

    Bleeding_UpdateNetVar(target)

    for _, entry in ipairs(data.tasks) do
        Bleeding_RunCustomFn(target, data, entry, "onremovefn")
    end

    target:PushEvent("onstopbleeding")
end

local function Bleeding_RemoveStack(target, data, entry)
    if target == nil or not target:IsValid() then
        return
    end

    if data == nil or target._bleeding_data ~= data then
        return
    end

    if #data.tasks > 1 then
        Bleeding_RemoveEntry(target, data, entry)
    else
        Bleeding_Remove(target)
    end
end

-- Damage over time, it doesn't interrupt the target and does not counts as an attack.
local function Bleeding_DealDamage(target, data, damage, key)
    local health = target.components.health

    if health == nil or health:IsDead() or health:IsInvincible() then
        return false
    end

    if damage > 0 then
        local attacker = Bleeding_GetAttacker(data)

        health:DoDelta(-damage, true, key, nil, attacker)

        if health:IsDead() then
            if attacker ~= nil then
                attacker:PushEvent("killed", { victim = target, attacker = attacker })
            end

            return false
        end
    end

    return true
end

local function Bleeding_RunTickFns(target, data)
    local entries = {}

    for _, entry in ipairs(data.tasks) do
        table.insert(entries, entry)
    end

    for _, entry in ipairs(entries) do
        -- The effect of a previous stack may have cured or killed the target.
        if table.contains(data.tasks, entry) and (target._bleeding_data == data or target._hemorrhage_data == data) then
            Bleeding_RunCustomFn(target, data, entry, "ontickfn")
        end
    end
end

local function Bleeding_OnTick(target, data)
    if Bleeding_DealDamage(target, data, Bleeding_GetStacksDamage(data, BLEEDING_MODIFIER), BLEEDING_DEBUFF_KEY) then
        Bleeding_RunTickFns(target, data)
    end
end

-- custom_data is optional and can have anything, it's given to its own functions. These are the ones used here:
-- duration   - Duration of the stack.
-- damage     - Damage of the stack.
-- onapplyfn  - function(target, attacker, custom_data) When the stack is applied.
-- ontickfn   - function(target, attacker, custom_data) Each time the stack deals damage.
-- onremovefn - function(target, attacker, custom_data) When the stack ends, is replaced or cured.
local function Bleeding_Apply(target, attacker, duration, extra_stacks, ignoreprotection, custom_data)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.health == nil or target.components.health:IsDead() or not Bleeding_CanBleed(target) then
        return
    end

    if not ignoreprotection and Bleeding_IsProtected(target) then
        return
    end

    local data = target._bleeding_data

    if data == nil then
        data = Bleeding_CreateData(target, "debuff_bleeding_fx", Bleeding_Remove)

        target._bleeding_data = data

        Bleeding_UpdateNetVar(target)
        Bleeding_CreateFX(target, data)

        data.ticktask = target:DoPeriodicTask(BLEEDING_INTERVAL, Bleeding_OnTick, nil, data)

        target:PushEvent("onstartbleeding")
    end

    data.attacker = attacker or data.attacker

    duration = duration or (custom_data ~= nil and custom_data.duration) or BLEEDING_DURATION

    Bleeding_AddStacks(target, data, 1 + (extra_stacks or 0), BLEEDING_MAX_STACKS, duration, custom_data, Bleeding_RemoveStack)
end

local function Bleeding_GetStacks(target)
    if target == nil then
        return 0
    end

    local data = target._bleeding_data

    return data ~= nil and #data.tasks or 0
end

local function Bleeding_IsBleeding(target)
    return Bleeding_GetStacks(target) > 0
end

local function Bleeding_GetModifier(target)
    return Bleeding_GetStacksDamage(target ~= nil and target._bleeding_data or nil, BLEEDING_MODIFIER)
end

local function Bleeding_GetMaxStacks()
    return BLEEDING_MAX_STACKS
end

local function Bleeding_GetDuration()
    return BLEEDING_DURATION
end

local function Bleeding_GetSaveData(target)
    return Bleeding_GetStacksSaveData(target._bleeding_data)
end

local function Bleeding_SetSaveData(inst)
    AddDebuffPersistence(inst, "bleeding", function(target)
        return Bleeding_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" or type(saved.stacks) ~= "table" then
            return
        end

        for _, saved_stack in ipairs(saved.stacks) do
            -- Older saves only have the remaining time.
            if type(saved_stack) == "number" then
                saved_stack = { remaining = saved_stack }
            end

            if type(saved_stack) == "table" and type(saved_stack.remaining) == "number" and saved_stack.remaining > 0 then
                Bleeding_Apply(target, nil, saved_stack.remaining, nil, true, saved_stack.custom_data)
            end
        end
    end)
end

--------------------------------------------------------------------------
-- Hemorrhage Debuff
-- Stronger variant of Bleeding, never ends unless the target uses one of the cures.
--------------------------------------------------------------------------
local HEMORRHAGE_DEBUFF_KEY = "debuff_hemorrhage"

local HEMORRHAGE_MODIFIER = TUNING.OE_DEBUFFS.HEMORRHAGE.MODIFIER
local HEMORRHAGE_INTERVAL = TUNING.OE_DEBUFFS.HEMORRHAGE.INTERVAL
local HEMORRHAGE_MAX_STACKS = TUNING.OE_DEBUFFS.HEMORRHAGE.MAX_STACKS
local HEMORRHAGE_PREFABS_BLACKLIST = TUNING.OE_DEBUFFS.HEMORRHAGE.PREFABS_BLACKLIST
local HEMORRHAGE_ENRAGED_BLACKLIST = TUNING.OE_DEBUFFS.HEMORRHAGE.ENRAGED_BLACKLIST

-- Whatever can't bleed can't have Hemorrhage either, but the opposite is possible.
local function Hemorrhage_CanHemorrhage(target)
    if not Bleeding_CanBleed(target) or target.hemorrhageimmune or target:HasTag("nohemorrhage") then
        return false
    end

    if (target.enraged or target.rage or target.isenraged)
    and table.contains(HEMORRHAGE_ENRAGED_BLACKLIST, target.prefab) then
        return false
    end

    return not table.contains(HEMORRHAGE_PREFABS_BLACKLIST, target.prefab)
end

local function Hemorrhage_Remove(target)
    if target == nil then
        return
    end

    local data = target._hemorrhage_data

    if data == nil then
        return
    end

    Bleeding_ClearData(target, data)

    target._hemorrhage_data = nil

    Bleeding_UpdateNetVar(target)

    for _, entry in ipairs(data.tasks) do
        Bleeding_RunCustomFn(target, data, entry, "onremovefn")
    end

    target:PushEvent("onstophemorrhage")
end

-- Only used by stacks that have a custom duration.
local function Hemorrhage_RemoveStack(target, data, entry)
    if target == nil or not target:IsValid() then
        return
    end

    if data == nil or target._hemorrhage_data ~= data then
        return
    end

    if #data.tasks > 1 then
        Bleeding_RemoveEntry(target, data, entry)
    else
        Hemorrhage_Remove(target)
    end
end

-- Removes all stacks of both Bleeding and Hemorrhage.
local function Bleeding_Cure(target)
    Bleeding_Remove(target)
    Hemorrhage_Remove(target)
end

-- They may become enraged while it's active.
local function Hemorrhage_OnTick(target, data)
    if not Hemorrhage_CanHemorrhage(target) then
        Hemorrhage_Remove(target)

        return
    end

    if Bleeding_DealDamage(target, data, Bleeding_GetStacksDamage(data, HEMORRHAGE_MODIFIER), HEMORRHAGE_DEBUFF_KEY) then
        Bleeding_RunTickFns(target, data)
    end
end

-- custom_data works like the one from Bleeding, but the stack only ends if it has a duration.
local function Hemorrhage_Apply(target, attacker, extra_stacks, ignoreprotection, custom_data)
    if target == nil or not target:IsValid() then
        return
    end

    if target.components.health == nil or target.components.health:IsDead() or not Hemorrhage_CanHemorrhage(target) then
        return
    end

    if not ignoreprotection and Bleeding_IsProtected(target) then
        return
    end

    local data = target._hemorrhage_data

    if data == nil then
        data = Bleeding_CreateData(target, "debuff_hemorrhage_fx", Hemorrhage_Remove)

        target._hemorrhage_data = data

        Bleeding_UpdateNetVar(target)
        Bleeding_CreateFX(target, data)

        data.ticktask = target:DoPeriodicTask(HEMORRHAGE_INTERVAL, Hemorrhage_OnTick, nil, data)

        target:PushEvent("onstarthemorrhage")
    end

    data.attacker = attacker or data.attacker

    local duration = custom_data ~= nil and custom_data.duration or nil
    local stacks = 1 + (extra_stacks or 0)

    -- Default stacks never end, so they can't push out a stronger one.
    if custom_data == nil then
        stacks = math.min(stacks, HEMORRHAGE_MAX_STACKS - #data.tasks)
    end

    Bleeding_AddStacks(target, data, stacks, HEMORRHAGE_MAX_STACKS, duration, custom_data, Hemorrhage_RemoveStack)
end

local function Hemorrhage_GetStacks(target)
    if target == nil then
        return 0
    end

    local data = target._hemorrhage_data

    return data ~= nil and #data.tasks or 0
end

local function Hemorrhage_IsHemorrhaging(target)
    return Hemorrhage_GetStacks(target) > 0
end

local function Hemorrhage_GetModifier(target)
    return Bleeding_GetStacksDamage(target ~= nil and target._hemorrhage_data or nil, HEMORRHAGE_MODIFIER)
end

local function Hemorrhage_GetMaxStacks()
    return HEMORRHAGE_MAX_STACKS
end

local function Hemorrhage_GetSaveData(target)
    return Bleeding_GetStacksSaveData(target._hemorrhage_data)
end

local function Hemorrhage_SetSaveData(inst)
    AddDebuffPersistence(inst, "hemorrhage", function(target)
        return Hemorrhage_GetSaveData(target)
    end, function(target, saved)
        if type(saved) ~= "table" then
            return
        end

        -- Older saves only have the number of stacks.
        if type(saved.stacks) == "number" and saved.stacks > 0 then
            Hemorrhage_Apply(target, nil, saved.stacks - 1, true)

            return
        end

        if type(saved.stacks) ~= "table" then
            return
        end

        for _, saved_stack in ipairs(saved.stacks) do
            local custom_data = saved_stack.custom_data

            if saved_stack.remaining ~= nil then
                custom_data = custom_data or {}
                custom_data.duration = saved_stack.remaining
            end

            Hemorrhage_Apply(target, nil, nil, true, custom_data)
        end
    end)
end

return
{
    -- Common Helpers.
    GetTargetBBSize               = GetTargetBBSize,

    -- Sundered Debuff.
    SUNDER_BIG_TAGS               = SUNDER_BIG_TAGS,
    SUNDER_DEBUFF_KEY             = SUNDER_DEBUFF_KEY,
    SUNDER_MODIFIER               = SUNDER_MODIFIER,
    SUNDER_DURATION               = SUNDER_DURATION,
    SUNDER_MAX_STACKS             = SUNDER_MAX_STACKS,
    Sunder_IsBigTarget            = Sunder_IsBigTarget,
    Sunder_Remove                 = Sunder_Remove,
    Sunder_RemoveStack            = Sunder_RemoveStack,
    Sunder_Apply                  = Sunder_Apply,
    Sunder_GetStacks              = Sunder_GetStacks,
    Sunder_IsSundered             = Sunder_IsSundered,
    Sunder_GetModifier            = Sunder_GetModifier,
    Sunder_GetMaxStacks           = Sunder_GetMaxStacks,
    Sunder_GetDuration            = Sunder_GetDuration,
    Sunder_GetSaveData            = Sunder_GetSaveData,
    Sunder_SetSaveData            = Sunder_SetSaveData,

    -- Chilled Debuff.
    CHILLED_DEBUFF_KEY            = CHILLED_DEBUFF_KEY,
    CHILLED_SPEED_MODIFIER        = CHILLED_SPEED_MODIFIER,
    CHILLED_DAMAGE_MODIFIER       = CHILLED_DAMAGE_MODIFIER,
    CHILLED_DURATION              = CHILLED_DURATION,
    CHILLED_MAX_STACKS            = CHILLED_MAX_STACKS,
    Chilled_Remove                = Chilled_Remove,
    Chilled_RemoveStack           = Chilled_RemoveStack,
    Chilled_Apply                 = Chilled_Apply,
    Chilled_GetStacks             = Chilled_GetStacks,
    Chilled_IsChilled             = Chilled_IsChilled,
    Chilled_GetModifier           = Chilled_GetModifier,
    Chilled_GetMaxStacks          = Chilled_GetMaxStacks,
    Chilled_GetDuration           = Chilled_GetDuration,
    Chilled_GetDamage             = Chilled_GetDamage,
    Chilled_GetSaveData           = Chilled_GetSaveData,
    Chilled_SetSaveData           = Chilled_SetSaveData,

    -- Looting Debuff.
    LOOTING_DEBUFF_KEY            = LOOTING_DEBUFF_KEY,
    LOOTING_MODIFIER              = LOOTING_MODIFIER,
    LOOTING_DURATION              = LOOTING_DURATION,
    LOOTING_MAX_STACKS            = LOOTING_MAX_STACKS,
    LOOTING_RADIUS                = LOOTING_RADIUS,
    Looting_Remove                = Looting_Remove,
    Looting_RemoveStack           = Looting_RemoveStack,
    Looting_Apply                 = Looting_Apply,
    Looting_ApplyToArea           = Looting_ApplyToArea,
    Looting_ApplyTemporary        = Looting_ApplyTemporary,
    Looting_GetStacks             = Looting_GetStacks,
    Looting_GetModifier           = Looting_GetModifier,
    Looting_IsLooted              = Looting_IsLooted,
    Looting_GetSaveData           = Looting_GetSaveData,
    Looting_SetSaveData           = Looting_SetSaveData,

    -- Crit Damage Debuff.
    CRITDAMAGE_DEBUFF_KEY         = CRITDAMAGE_DEBUFF_KEY,
    CRITDAMAGE_CHANCE_MIN         = CRITDAMAGE_CHANCE_MIN,
    CRITDAMAGE_CHANCE_MAX         = CRITDAMAGE_CHANCE_MAX,
    CRITDAMAGE_DAMAGE_MULT        = CRITDAMAGE_DAMAGE_MULT,
    CritDamage_Apply              = CritDamage_Apply,
    CritDamage_Remove             = CritDamage_Remove,
    CritDamage_IsCritDamage       = CritDamage_IsCritDamage,
    CritDamage_GetData            = CritDamage_GetData,
    CritDamage_GetChance          = CritDamage_GetChance,
    CritDamage_GetSanityChance    = CritDamage_GetSanityChance,
    CritDamage_AddBonus           = CritDamage_AddBonus,
    CritDamage_RemoveBonus        = CritDamage_RemoveBonus,
    CritDamage_ApplyUltDamageMult = CritDamage_ApplyUltDamageMult,
    CritDamage_GetSaveData        = CritDamage_GetSaveData,
    CritDamage_SetSaveData        = CritDamage_SetSaveData,

    -- God Mode Debuff.
    GODMODE_DEBUFF_KEY            = GODMODE_DEBUFF_KEY,
    GODMODE_THRESHOLD             = GODMODE_THRESHOLD,
    GODMODE_DURATION              = GODMODE_DURATION,
    GodMode_Remove                = GodMode_Remove,
    GodMode_Apply                 = GodMode_Apply,
    GodMode_IsActive              = GodMode_IsActive,
    GodMode_GetDuration           = GodMode_GetDuration,
    GodMode_GetSaveData           = GodMode_GetSaveData,
    GodMode_SetSaveData           = GodMode_SetSaveData,

    -- Lifesteal Debuff.
    LIFESTEAL_DEBUFF_KEY          = LIFESTEAL_DEBUFF_KEY,
    Lifesteal_Apply               = Lifesteal_Apply,

    -- Bleeding Debuff.
    BLEEDING_DEBUFF_KEY           = BLEEDING_DEBUFF_KEY,
    BLEEDING_MODIFIER             = BLEEDING_MODIFIER,
    BLEEDING_INTERVAL             = BLEEDING_INTERVAL,
    BLEEDING_DURATION             = BLEEDING_DURATION,
    BLEEDING_MAX_STACKS           = BLEEDING_MAX_STACKS,
    Bleeding_Remove               = Bleeding_Remove,
    Bleeding_Cure                 = Bleeding_Cure,
    Bleeding_RemoveStack          = Bleeding_RemoveStack,
    Bleeding_Apply                = Bleeding_Apply,
    Bleeding_CanBleed             = Bleeding_CanBleed,
    Bleeding_IsProtected          = Bleeding_IsProtected,
    Bleeding_GetStacks            = Bleeding_GetStacks,
    Bleeding_IsBleeding           = Bleeding_IsBleeding,
    Bleeding_GetModifier          = Bleeding_GetModifier,
    Bleeding_GetMaxStacks         = Bleeding_GetMaxStacks,
    Bleeding_GetDuration          = Bleeding_GetDuration,
    Bleeding_GetSaveData          = Bleeding_GetSaveData,
    Bleeding_SetSaveData          = Bleeding_SetSaveData,

    -- Hemorrhage Debuff.
    HEMORRHAGE_DEBUFF_KEY         = HEMORRHAGE_DEBUFF_KEY,
    HEMORRHAGE_MODIFIER           = HEMORRHAGE_MODIFIER,
    HEMORRHAGE_INTERVAL           = HEMORRHAGE_INTERVAL,
    HEMORRHAGE_MAX_STACKS         = HEMORRHAGE_MAX_STACKS,
    Hemorrhage_Remove             = Hemorrhage_Remove,
    Hemorrhage_RemoveStack        = Hemorrhage_RemoveStack,
    Hemorrhage_Apply              = Hemorrhage_Apply,
    Hemorrhage_CanHemorrhage      = Hemorrhage_CanHemorrhage,
    Hemorrhage_GetStacks          = Hemorrhage_GetStacks,
    Hemorrhage_IsHemorrhaging     = Hemorrhage_IsHemorrhaging,
    Hemorrhage_GetModifier        = Hemorrhage_GetModifier,
    Hemorrhage_GetMaxStacks       = Hemorrhage_GetMaxStacks,
    Hemorrhage_GetSaveData        = Hemorrhage_GetSaveData,
    Hemorrhage_SetSaveData        = Hemorrhage_SetSaveData,
}