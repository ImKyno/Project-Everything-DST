local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

AddComponentPostInit("quaker", function(self, inst)
    local SetQuakeData = self.SetQuakeData

    if SetQuakeData == nil then
        return
    end

    local SetNextQuake = UpvalueHacker.GetUpvalue(SetQuakeData, "SetNextQuake")

    if SetNextQuake == nil then
        return
    end

    local UpdateTask = UpvalueHacker.GetUpvalue(SetNextQuake, "UpdateTask")

    if UpdateTask == nil then
        return
    end

    local QUAKESTATE_WAITING  = 0
    local QUAKESTATE_WARNING  = 1
    local QUAKESTATE_QUAKING  = 2

    local function GetQuakeTask()
        return UpvalueHacker.GetUpvalue(UpdateTask, "_task")
    end

    local function GetQuakeStateValue()
        return UpvalueHacker.GetUpvalue(SetNextQuake, "_state")
    end

    local function GetQuakeDataValue()
        return UpvalueHacker.GetUpvalue(SetQuakeData, "_quakedata")
    end

    function self:GetQuakeState()
        local state = GetQuakeStateValue()

        if state == QUAKESTATE_WAITING then
            return "waiting"
        elseif state == QUAKESTATE_WARNING then
            return "warning"
        elseif state == QUAKESTATE_QUAKING then
            return "quaking"
        end

        return nil
    end

    function self:IsQuakeWaiting()
        return GetQuakeStateValue() == QUAKESTATE_WAITING
    end

    function self:IsQuakeWarning()
        return GetQuakeStateValue() == QUAKESTATE_WARNING
    end

    function self:IsQuakeHappening()
        return GetQuakeStateValue() == QUAKESTATE_QUAKING
    end

    function self:GetQuakeTimeRemaining()
        local task = GetQuakeTask()

        if task ~= nil then
            return _G.GetTaskRemaining(task)
        end

        return nil
    end

    -- Time until the next earthquake enters the WARNING state.
    -- WAITING: returns the time until warning begins.
    -- WARNING / QUAKING: returns nil because there is no "next" quake anymore,
    -- the current quake is already imminent or happening.
    function self:GetTimeToNextQuake()
        if not self:IsQuakeWaiting() then
            return nil
        end

        return self:GetQuakeTimeRemaining()
    end

    -- Time until the earthquake actually starts.
    -- WAITING: time until WARNING + warning duration.
    -- WARNING: remaining warning time.
    -- QUAKING: returns 0.
    function self:GetTimeToQuake()
        local state = GetQuakeStateValue()
        local task = GetQuakeTask()

        if task == nil then
            return nil
        end

        local remaining = _G.GetTaskRemaining(task)

        if state == QUAKESTATE_WARNING then
            return remaining
        elseif state == QUAKESTATE_QUAKING then
            return 0
        elseif state == QUAKESTATE_WAITING then
            local data = GetQuakeDataValue()

            if data ~= nil then
                local warningtime = data.warningtime

                if type(warningtime) == "function" then
                    warningtime = _G.FunctionOrValue(warningtime)
                end

                if warningtime ~= nil then
                    return remaining + warningtime
                end
            end

            return remaining
        end

        return nil
    end

    function self:GetQuakeData()
        return GetQuakeDataValue()
    end

    function self:HasScheduledQuake()
        return GetQuakeDataValue() ~= nil and GetQuakeTask() ~= nil and GetQuakeStateValue() ~= nil
    end

    function self:GetQuakeStatus()
        local state = GetQuakeStateValue()

        if state == QUAKESTATE_QUAKING then
            return "happening"
        elseif state == QUAKESTATE_WARNING then
            return "imminent"
        elseif state == QUAKESTATE_WAITING then
            return "next"
        end

        return "fail"
    end
end)