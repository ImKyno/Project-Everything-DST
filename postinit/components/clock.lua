local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

AddComponentPostInit("clock", function(self, inst)
    local OnUpdate = self.OnUpdate

    if OnUpdate == nil then
        return
    end

    local MOON_PHASE_CYCLES = UpvalueHacker.GetUpvalue(OnUpdate, "MOON_PHASE_CYCLES")

    if MOON_PHASE_CYCLES == nil then
        return
    end

    local MOON_CYCLE_LENGTH = #MOON_PHASE_CYCLES

    local NEW_MOON_INDEX  = 1
    local FULL_MOON_INDEX = 11

    local function GetDaysToMoonCycleIndex(targetindex)
        local currentindex = UpvalueHacker.GetUpvalue(OnUpdate, "_mooomphasecycle")

        if currentindex == nil then
            return nil
        end

        local days = 0
        local index = currentindex

        repeat
            index = (index % MOON_CYCLE_LENGTH) + 1
            days = days + 1

            if index == targetindex then
                return days
            end
        until days >= MOON_CYCLE_LENGTH

        return nil
    end

    function self:GetDaysToNextFullMoon()
        return GetDaysToMoonCycleIndex(FULL_MOON_INDEX)
    end

    function self:GetDaysToNextNewMoon()
        return GetDaysToMoonCycleIndex(NEW_MOON_INDEX)
    end
end)