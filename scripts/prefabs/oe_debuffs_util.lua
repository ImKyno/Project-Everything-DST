local function GetTargetBBSize(target)
    local x1, y1, x2, y2 = target.AnimState:GetVisualBB()
    local width, height = x2 - x1, y2 - y1
    local scale = target.Transform:GetScale()

    return width * scale, height * scale
end

--------------------------------------------------------------------------
-- Sundered Debuff --
--------------------------------------------------------------------------
local SUNDER_BIG_TAGS = { "epic", "largecreature" }
local SUNDER_DEBUFF_KEY = "oe_debuff_sunder"

local SUNDER_MODIFIER = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DEBUFF.MODIFIER
local SUNDER_DURATION = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DEBUFF.DURATION
local SUNDER_MAX_STACKS = TUNING.OE_BLOWPIPEAMMO.SUNDERING.DEBUFF.MAX_STACKS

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
    data.marker = SpawnPrefab("oe_debuff_sunder_fx_marker")

    if data.marker == nil then
        return
    end

    data.marker.entity:SetParent(target.entity)
    data.marker.Transform:SetPosition(0, 0, 0)

    data.fx = SpawnPrefab("oe_debuff_sunder_fx")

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
        for _, task in ipairs(data.tasks) do
            if task ~= nil then
                task:Cancel()
            end
        end
    end

    Sunder_RemoveModifier(target)

    if data.fx ~= nil and data.fx:IsValid() then
        data.fx:KillFX(data.marker)
    elseif data.marker ~= nil and data.marker:IsValid() then
        data.marker:Remove()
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

local function Sunder_Apply(target)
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

    if #data.tasks >= SUNDER_MAX_STACKS then
        local oldest = table.remove(data.tasks, 1)

        if oldest ~= nil then
            oldest:Cancel()
        end
    end

    local task = target:DoTaskInTime(SUNDER_DURATION, Sunder_RemoveStack, data)

    table.insert(data.tasks, task)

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
local CHILLED_DEBUFF_KEY = "oe_debuff_chilled"

local CHILLED_SPEED_MODIFIER = TUNING.OE_ICESTAFF_UPGRADED.DEBUFF.MODIFIER.SPEED
local CHILLED_DAMAGE_MODIFIER = TUNING.OE_ICESTAFF_UPGRADED.DEBUFF.MODIFIER.DAMAGE
local CHILLED_DURATION = TUNING.OE_ICESTAFF_UPGRADED.DEBUFF.DURATION
local CHILLED_MAX_STACKS = TUNING.OE_ICESTAFF_UPGRADED.DEBUFF.MAX_STACKS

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
    data.marker = SpawnPrefab("oe_debuff_chilled_fx_marker")

    if data.marker == nil then
        return
    end

    data.marker.entity:SetParent(target.entity)
    data.marker.Transform:SetPosition(0, 0, 0)

    data.fx = SpawnPrefab("oe_debuff_chilled_fx")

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

local function Chilled_SetModifier(target, data)
    local stacks = #data.tasks

    if target.components.locomotor ~= nil then
        target.components.locomotor:SetExternalSpeedMultiplier(target, CHILLED_DEBUFF_KEY, CHILLED_SPEED_MODIFIER ^ stacks)
    end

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
        for _, task in ipairs(data.tasks) do
            if task ~= nil then
                task:Cancel()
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

local function Chilled_Apply(target, maxstacks, affectdamage)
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

        target:ListenForEvent("death", data.deathfn)
    elseif affectdamage then
        data.affectdamage = true
    end

    local stacklimit = maxstacks or CHILLED_MAX_STACKS

    if #data.tasks >= stacklimit then
        local oldest = table.remove(data.tasks, 1)

        if oldest ~= nil then
            oldest:Cancel()
        end
    end

    local task = target:DoTaskInTime(CHILLED_DURATION, Chilled_RemoveStack, data)

    table.insert(data.tasks, task)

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

return
{
    -- Common Helpers.
    GetTargetBBSize         = GetTargetBBSize,

    -- Sundered Debuff.
    SUNDER_BIG_TAGS         = SUNDER_BIG_TAGS,
    SUNDER_DEBUFF_KEY       = SUNDER_DEBUFF_KEY,
    SUNDER_MODIFIER         = SUNDER_MODIFIER,
    SUNDER_DURATION         = SUNDER_DURATION,
    SUNDER_MAX_STACKS       = SUNDER_MAX_STACKS,
    Sunder_IsBigTarget      = Sunder_IsBigTarget,
    Sunder_Remove           = Sunder_Remove,
    Sunder_RemoveStack      = Sunder_RemoveStack,
    Sunder_Apply            = Sunder_Apply,
    Sunder_GetStacks        = Sunder_GetStacks,
    Sunder_IsSundered       = Sunder_IsSundered,
    Sunder_GetModifier      = Sunder_GetModifier,
    Sunder_GetMaxStacks     = Sunder_GetMaxStacks,
    Sunder_GetDuration      = Sunder_GetDuration,

    -- Chilled Debuff.
    CHILLED_DEBUFF_KEY      = CHILLED_DEBUFF_KEY,
    CHILLED_SPEED_MODIFIER  = CHILLED_SPEED_MODIFIER,
    CHILLED_DAMAGE_MODIFIER = CHILLED_DAMAGE_MODIFIER,
    CHILLED_DURATION        = CHILLED_DURATION,
    CHILLED_MAX_STACKS      = CHILLED_MAX_STACKS,
    Chilled_Remove          = Chilled_Remove,
    Chilled_RemoveStack     = Chilled_RemoveStack,
    Chilled_Apply           = Chilled_Apply,
    Chilled_GetStacks       = Chilled_GetStacks,
    Chilled_IsChilled       = Chilled_IsChilled,
    Chilled_GetModifier     = Chilled_GetModifier,
    Chilled_GetMaxStacks    = Chilled_GetMaxStacks,
    Chilled_GetDuration     = Chilled_GetDuration,
    Chilled_GetDamage       = Chilled_GetDamage,
}