local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function PrimeMatePostInit(inst)
    local RETARGET_CANT_TAGS = UpvalueHacker.GetUpvalue(_G.Prefabs.prime_mate.fn, "retargetfn", "RETARGET_CANT_TAGS")

    if RETARGET_CANT_TAGS ~= nil then
        table.insert(RETARGET_CANT_TAGS, "monkeyregal")
    end
end

AddPrefabPostInit("prime_mate", PrimeMatePostInit)