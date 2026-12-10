local _G = GLOBAL

local function IsEntityGestaltProtectedPostInit()
    local _IsEntityGestaltProtected = _G.IsEntityGestaltProtected

    _G.IsEntityGestaltProtected = function(inst, ...)
        if inst ~= nil then
            if inst:HasTag("lunarbot") then
                return true
            end
        end

        return _IsEntityGestaltProtected(inst, ...)
    end
end

AddSimPostInit(IsEntityGestaltProtectedPostInit)