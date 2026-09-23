local _G            = GLOBAL
local require       = _G.require
local LootTables    = _G.LootTables
local UpvalueHacker = require("tools/oe_upvaluehacker")

local MIN = TUNING.OE_BLOWPIPEAMMO.SUNDERING.STACKSIZE.MIN
local MAX = TUNING.OE_BLOWPIPEAMMO.SUNDERING.STACKSIZE.MAX

local function WalrusLootTablePostInit()
    local WalrusLootTable = LootTables ~= nil and LootTables.walrus

    if WalrusLootTable ~= nil then
        local prefab = nil

        for i, loot in ipairs(WalrusLootTable) do
            if loot[1] == "blowdart_pipe" then
                prefab = i
                break
            end
        end

        if prefab ~= nil then
            table.remove(WalrusLootTable, prefab)
        end

        table.insert(WalrusLootTable, { "blowpipeammo_sundering", TUNING.OE_BLOWPIPEAMMO.SUNDERING.CHANCE })
    end
end

local function WalrusPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if data ~= nil and data.loot ~= nil then
            local loot = data.loot

            if loot.prefab == "blowpipeammo_sundering" and loot.components.stackable ~= nil then
                loot.components.stackable:SetStackSize(math.random(MIN, MAX))
            end
        end
    end)
end

if TUNING.OE_BLOWPIPE.ENABLED then
    AddSimPostInit(WalrusLootTablePostInit)
    AddPrefabPostInit("walrus", WalrusPostInit)
end