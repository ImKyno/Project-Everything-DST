local _G            = GLOBAL
local require       = _G.require
local LootTables    = _G.LootTables
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function LootTableSimPostInit()
    local WalrusLootTable = LootTables ~= nil and LootTables.walrus

    if WalrusLootTable ~= nil then
        local prefab = nil

        for i, loot in ipairs(WalrusLootTable) do
            if loot[1] == "oe_blowdart_pipe" then
                prefab = i
                break
            end
        end

        if prefab ~= nil then
            table.remove(WalrusLootTable, prefab)
        end

        table.insert(WalrusLootTable, { "oe_blowpipeammo_sundering", TUNING.OE_BLOWPIPEAMMO.SUNDERING.CHANCE })
    end
end

if TUNING.OE_BLOWPIPE.ENABLED then
    AddSimPostInit(LootTableSimPostInit)
end