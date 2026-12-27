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

local function OnAnnounce(inst, string)
    if inst.components.talker ~= nil and inst.components.health ~= nil and not inst.components.health:IsDead() then
        inst.components.talker:Say(_G.GetString(inst, string))
    end
end

-- Hemorrhage has its own strings, so Bleeding stays quiet while both are active.
local function OnStartBleeding(inst)
    if inst._hemorrhage_data == nil then
        OnAnnounce(inst, "ANNOUNCE_BLEEDING_START")
    end
end

local function OnStopBleeding(inst)
    if inst._hemorrhage_data == nil then
        OnAnnounce(inst, "ANNOUNCE_BLEEDING_STOP")
    end
end

local function OnStartHemorrhage(inst)
    OnAnnounce(inst, "ANNOUNCE_HEMORRHAGE_START")

    if inst._hemorrhage_talktask ~= nil then
        inst._hemorrhage_talktask:Cancel()
    end

    inst._hemorrhage_talktask = inst:DoPeriodicTask(TUNING.OE_DEBUFFS.HEMORRHAGE.TALK_INTERVAL, OnAnnounce, nil, "ANNOUNCE_HEMORRHAGE_LOOP")
end

local function OnStopHemorrhage(inst)
    if inst._hemorrhage_talktask ~= nil then
        inst._hemorrhage_talktask:Cancel()
        inst._hemorrhage_talktask = nil
    end

    OnAnnounce(inst, "ANNOUNCE_HEMORRHAGE_STOP")
end

AddComponentPostInit("wisecracker", function(self)
    self.inst:ListenForEvent("oncastultimate",      OnCastUltimate)
    self.inst:ListenForEvent("onwx78startrain",     OnWX78StartRain)
    self.inst:ListenForEvent("onwx78summonshadows", OnWX78SummonShadows)
    self.inst:ListenForEvent("ongainstack",         OnGainStack)
    self.inst:ListenForEvent("onstartbleeding",     OnStartBleeding)
    self.inst:ListenForEvent("onstopbleeding",      OnStopBleeding)
    self.inst:ListenForEvent("onstarthemorrhage",   OnStartHemorrhage)
    self.inst:ListenForEvent("onstophemorrhage",    OnStopHemorrhage)
end)