local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function OnAttacked(inst, data)
    local attacker = data ~= nil and data.attacker or nil

    if attacker ~= nil and _G.OEWX78IsShadowbot(attacker) then
        inst.shadowbot_target = attacker
        inst.shadowbot_time = _G.GetTime()
    end
end

local function OnShouldAggro(inst, target)
    if not _G.OEWX78IsShadowbot(target) then
        return true
    end

    return inst.shadowbot_target == target and inst.shadowbot_time ~= nil
    and _G.GetTime() - inst.shadowbot_time < TUNING.OE_WX78_MODULES.SHADOWBOT.RETALIATION_TIME
end

AddComponentPostInit("shadowparasitemanager", function(self)
    local _SuggestTarget = UpvalueHacker.GetUpvalue(self.SpawnParasiteWaveForPlayer, "SuggestTarget")

    if _SuggestTarget ~= nil then
        local function SuggestTarget(inst, target, ...)
            if target ~= nil and _G.OEWX78IsShadowbot(target) then
                return
            end

            return _SuggestTarget(inst, target, ...)
        end

        UpvalueHacker.SetUpvalue(self.SpawnParasiteWaveForPlayer, SuggestTarget, "SuggestTarget")
    end
end)