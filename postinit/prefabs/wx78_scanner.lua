local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function WX78ScannerItemPostInit(inst)
    local SCAN_CAN = UpvalueHacker.GetUpvalue(_G.Prefabs.wx78_scanner_item.fn, "proximityscan", "SCAN_CAN")

    if SCAN_CAN ~= nil then
        for k, v in pairs(TUNING.OE_WX78_MODULES.SCANNABLE_TAGS) do
            table.insert(SCAN_CAN, v)
        end
    end
end

AddPrefabPostInit("wx78_scanner_item", WX78ScannerItemPostInit)