--[[
local _G = GLOBAL
local EntityScript = _G.EntityScript

local _GetDisplayName = EntityScript.GetDisplayName

function EntityScript:GetDisplayName(...)
    if self:HasTag("compass_klaus") and self._hastarget ~= nil and self._hastarget:value() and self._targetmode ~= nil then
        local targetdata = TUNING.OE_COMPASS_KLAUS.TARGETS[self._targetmode:value()]

        if targetdata ~= nil then
            return self:GetAdjectivedName().."\n"..string.format(_G.STRINGS.NAMES.COMPASS_TRACKING, targetdata.name)
        end
    end

    return _GetDisplayName(self, ...)
end
]]--