local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

AddComponentPostInit("caveweather", function(self, inst)
    local OnUpdate = self.OnUpdate

    if OnUpdate == nil then
        return
    end

    local _preciptype       = UpvalueHacker.GetUpvalue(OnUpdate, "_preciptype")
    local _moisture         = UpvalueHacker.GetUpvalue(OnUpdate, "_moisture")
    local _moistureceil     = UpvalueHacker.GetUpvalue(OnUpdate, "_moistureceil")
    local _moisturerate     = UpvalueHacker.GetUpvalue(OnUpdate, "_moisturerate")
    local PRECIP_TYPES      = UpvalueHacker.GetUpvalue(OnUpdate, "PRECIP_TYPES")
    local PRECIP_TYPE_NAMES = UpvalueHacker.GetUpvalue(OnUpdate, "PRECIP_TYPE_NAMES")

    if _preciptype == nil or _moisture == nil or _moistureceil == nil or _moisturerate == nil or PRECIP_TYPES == nil then
        return
    end

    function self:IsRaining()
        return _preciptype:value() == PRECIP_TYPES.rain
    end

    function self:IsAcidRaining()
        return _preciptype:value() == PRECIP_TYPES.acidrain
    end

    function self:GetTimeToNextPrecipitation()
        if _preciptype:value() ~= PRECIP_TYPES.none then
            return 0
        end

        local moisture     = _moisture:value()
        local moistureceil = _moistureceil:value()
        local moisturerate = _moisturerate:value()

        if moistureceil <= moisture or moisturerate <= 0 then
            return nil
        end

        local time = (moistureceil - moisture) / moisturerate

        if time > TUNING.VOX_WAGSTAFF_RADIO.MAX_FORECAST_TIME then
            return nil
        end

        return time
    end

    function self:GetNextPrecipitationType()
        if _preciptype:value() ~= PRECIP_TYPES.none then
            return PRECIP_TYPE_NAMES[_preciptype:value()]
        end

        local riftspawner = _G.TheWorld.components.riftspawner

        if TUNING.ACIDRAIN_ENABLED and riftspawner ~= nil and riftspawner:IsShadowPortalActive() then
            return "acidrain"
        end

        return "rain"
    end
end)