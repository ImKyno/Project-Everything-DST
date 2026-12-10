local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local SOUNDPROOF_TAGS =
{
    "soundproof",
    "lunarbot"
}

AddStategraphPostInit("bearger", function(sg)
    local _yawn_timeline = sg.states["yawn"].timeline[2].fn

    local YAWNTARGET_CANT_TAGS = UpvalueHacker.GetUpvalue(_yawn_timeline, "YAWNTARGET_CANT_TAGS")

    for k, v in pairs(SOUNDPROOF_TAGS) do
        if not table.contains(YAWNTARGET_CANT_TAGS, v) then
            table.insert(YAWNTARGET_CANT_TAGS, v)
        end
    end
end)