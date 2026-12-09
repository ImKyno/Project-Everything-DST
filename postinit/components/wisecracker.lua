local _G      = GLOBAL
local STRINGS = _G.STRINGS

local function OnCastUltimate(inst, data)
    if inst._ultimate_task ~= nil then
        return
    end

    local prefab = data ~= nil and data.item.prefab or nil
    local cooldown = data ~= nil and data.cooldown or 0

    if prefab ~= nil then
        local string = _G.GetString(inst, "ANNOUNCE_"..string.upper(prefab).."_ULTIMATE")

        if inst.components.talker ~= nil then
            inst.components.talker:Say(string)

            if cooldown > 0 then
                inst._ultimate_task = inst:DoTaskInTime(cooldown, function()
                    inst._ultimate_task = nil
                end)
            end
        end
    end
end

local function OnWX78StartRain(inst, data)
    if inst.components.talker ~= nil and inst.prefab == "wx78" then
        inst.components.talker:Say(_G.GetString(inst, "ANNOUNCE_MOISTURE_IMMUNE"))
    end
end

local function OnWX78SummonShadows(inst, data)
    if inst._shadows_task ~= nil then
        return
    end

    local cooldown = data ~= nil and data.cooldown or 0

    if inst.components.talker ~= nil and inst.prefab == "wx78" then
        inst.components.talker:Say(_G.GetString(inst, "ANNOUNCE_SUMMON_SHADOWS"))

        if cooldown > 0 then
            inst._shadows_task = inst:DoTaskInTime(cooldown, function()
                inst._shadows_task = nil
            end)
        end
    end
end

local function OnGainStack(inst, data)
    local prefab = data ~= nil and data.item.prefab or nil

    if prefab ~= nil then
        local string = _G.GetString(inst, "ANNOUNCE_"..string.upper(prefab).."_STACK")

        if inst.components.talker ~= nil then
            inst.components.talker:Say(string)
        end
    end
end

AddComponentPostInit("wisecracker", function(self)
    self.inst:ListenForEvent("oncastultimate",      OnCastUltimate)
    self.inst:ListenForEvent("onwx78startrain",     OnWX78StartRain)
    self.inst:ListenForEvent("onwx78summonshadows", OnWX78SummonShadows)
    self.inst:ListenForEvent("ongainstack",         OnGainStack)
end)