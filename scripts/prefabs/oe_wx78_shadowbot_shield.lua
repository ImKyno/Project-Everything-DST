-- Bone Armor-style shield for WX-78 when the required Shadow Atrium is active.
local SANITY_COST     = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWSHIELD.SANITY
local SHIELD_DURATION = 10 * FRAMES
local SHIELD_COOLDOWN = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWSHIELD.COOLDOWN
local MAIN_SHIELD_CD  = 1.2

local RESISTANCES =
{
    "_combat",
    "explosive",
    "quakedebris",
    "lunarhaildebris",
    "caveindebris",
    "trapdamage",
    "rock_tree",
    "darkness",
}

local function OnHasEnoughSanity(wx)
    local sanity = wx.components.sanity return sanity ~= nil and sanity.current >= SANITY_COST
end

local function OnRemoveResistances(wx)
    local resistance = wx.components.resistance

    if resistance ~= nil then
        for _, resistance_type in ipairs(RESISTANCES) do
            resistance:RemoveResistance(resistance_type)
        end
    end
end

local function OnAddResistances(wx)
    local resistance = wx.components.resistance

    if resistance ~= nil then
        for _, resistance_type in ipairs(RESISTANCES) do
            resistance:AddResistance(resistance_type)
        end
    end
end

local function OnPickShield(wx)
    local now = GetTime()
    local flipoffset = math.random() < 0.5 and 3 or 0
    local dt = now - (wx.shadowbot_lastmainshield or 0)

    if dt >= MAIN_SHIELD_CD then
        wx.shadowbot_lastmainshield = now

        return flipoffset + 3
    end

    local rnd = math.random()

    if rnd < dt / MAIN_SHIELD_CD then
        wx.shadowbot_lastmainshield = now

        return flipoffset + 3
    end

    return flipoffset + (rnd < dt / (MAIN_SHIELD_CD * 2) + 0.5 and 2 or 1)
end

local function OnShouldResist(wx)
    if not wx.shadowbot_shield_active or wx.shadowbot_shield_cooldown or not OnHasEnoughSanity(wx) then
        return false
    end

    return wx.components.inventory == nil or not wx.components.inventory:EquipHasTag("forcefield")
end

local function OnResistDamage(wx)
    if not wx.shadowbot_shield_active or wx.shadowbot_shield_cooldown or not OnHasEnoughSanity(wx) then
        return
    end

    -- Pay the cost only when the shield actually activates.
    if wx.components.sanity ~= nil then
        wx.components.sanity:DoDelta(-SANITY_COST)
    end

    local fx = SpawnPrefab("shadow_shield"..tostring(OnPickShield(wx)))

    if fx ~= nil then
        fx.entity:SetParent(wx.entity)
    end

    if wx.components.resistance ~= nil then
        wx.components.resistance:SetOnResistDamageFn(nil)
    end

    if wx.shadowbot_shield_task ~= nil then
        wx.shadowbot_shield_task:Cancel()
    end

    wx.shadowbot_shield_task = wx:DoTaskInTime(SHIELD_DURATION, function(inst)
        inst.shadowbot_shield_task = nil

        if inst.shadowbot_shield_active and inst.components.resistance ~= nil then
            OnRemoveResistances(inst)
            inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
        end
    end)

    wx.shadowbot_shield_cooldown = true

    if wx.shadowbot_shield_cooldown_task ~= nil then
        wx.shadowbot_shield_cooldown_task:Cancel()
    end

    wx.shadowbot_shield_cooldown_task = wx:DoTaskInTime(SHIELD_COOLDOWN, function(inst)
        inst.shadowbot_shield_cooldown_task = nil
        inst.shadowbot_shield_cooldown = nil

        if inst.shadowbot_shield_active and inst.components.resistance ~= nil then
            OnAddResistances(inst)
            inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
        end
    end)
end

local function OnEnableShield(wx)
    if not wx.shadowbot_shield_active then
        wx.shadowbot_shield_active = true
        wx.shadowbot_lastmainshield = 0

        if wx.components.resistance == nil then
            wx:AddComponent("resistance")
            wx.shadowbot_shield_resistance = true
        else
            wx.shadowbot_shield_resistance = false
        end
    end

    if wx.components.resistance ~= nil then
        wx.components.resistance:SetShouldResistFn(OnShouldResist)
        wx.components.resistance:SetOnResistDamageFn(OnResistDamage)

        OnAddResistances(wx)
    end
end

local function OnDisableShield(wx)
    if not wx.shadowbot_shield_active then
        return
    end

    wx.shadowbot_shield_active = nil
    wx.shadowbot_shield_cooldown = nil

    if wx.shadowbot_shield_task ~= nil then
        wx.shadowbot_shield_task:Cancel()
        wx.shadowbot_shield_task = nil
    end

    if wx.shadowbot_shield_cooldown_task ~= nil then
        wx.shadowbot_shield_cooldown_task:Cancel()
        wx.shadowbot_shield_cooldown_task = nil
    end

    if wx.components.resistance ~= nil then
        OnRemoveResistances(wx)

        wx.components.resistance:SetOnResistDamageFn(nil)
        wx.components.resistance:SetShouldResistFn(nil)
    end

    if wx.shadowbot_shield_resistance then
        wx:RemoveComponent("resistance")
        wx.shadowbot_shield_resistance = nil
    end
end

local function OnUpdateShield(wx, enabled)
    if wx ~= nil and wx:IsValid() then
        if enabled then
            OnEnableShield(wx)
        else
            OnDisableShield(wx)
        end
    end
end

return
{
    OnUpdateShield  = OnUpdateShield,
    OnEnableShield  = OnEnableShield,
    OnDisableShield = OnDisableShield,
}