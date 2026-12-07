local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local SLINGSHOTPARTS_DEFS = require("prefabs/oe_slingshotparts_defs")

local function SlingshotPostInit(inst)
    local PART_NAMES = UpvalueHacker.GetUpvalue(_G.Prefabs.slingshot.fn, "OnIconDirty", "PART_NAMES")
    local PART_IDS   = UpvalueHacker.GetUpvalue(_G.Prefabs.slingshot.fn, "OnEquip", "RefreshHandle", "SetHandleIcon", "PART_IDS")

    if PART_NAMES ~= nil and PART_IDS ~= nil then
        for name, data in pairs(SLINGSHOTPARTS_DEFS) do
            local slot = data.slot
            local parts = PART_NAMES[slot]

            if parts ~= nil and not table.contains(parts, name) then
                table.insert(parts, name)
            end
        end

        for slot, parts in pairs(PART_NAMES) do
            PART_IDS[slot] = table.invert(parts)
        end
    end
end

AddPrefabPostInit("slingshot", SlingshotPostInit)