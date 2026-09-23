-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G             = GLOBAL
local require        = _G.require
local UpvalueHacker  = require("tools/oe_upvaluehacker")
local chestfunctions = require("scenarios/chestfunctions")

local GREENTOBLACK =
{
    ["yellowamulet"] = "blackamulet",
    -- ["yellowstaff"]  = "blackstaff",

    ["orangeamulet"] = "blackamulet",
    -- ["orangestaff"]  = "blackstaff",

    ["greenamulet"]  = "blackamulet",
    -- ["greenstaff"]   = "blackstaff",
}

local function ItemEntryHasGreenGemTier(entry)
    local item = entry.item

    if type(item) ~= "table" then
        return false
    end

    for _, v in pairs(item) do
        if TUNING.OE_GREENGEM_TIER[v] then
            return true
        end
    end

    return false
end

local _AddChestItems = chestfunctions.AddChestItems
chestfunctions.AddChestItems = function(chest, loot, num)
    for _, entry in pairs(loot) do
        if ItemEntryHasGreenGemTier(entry) and not entry._gems_scaled then
            entry._gems_scaled = true

            local item_arr = entry.item

            if not item_arr._gems_scale then
                local original_total = #item_arr

                for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
                    if not table.contains(item_arr, gem) then
                        table.insert(item_arr, gem)
                    end
                end

                if #item_arr > original_total then
                    item_arr._gems_scale = #item_arr / original_total
                end
            end

            local scale = item_arr._gems_scale

            if scale and scale > 1 then
                if type(entry.count) == "function" then
                    local _count = entry.count

                    entry.count = function()
                        return math.floor(_count() * scale + 0.5)
                    end
                elseif type(entry.count) == "number" then
                    entry.count = math.floor(entry.count * scale + 0.5)
                end
            end
        end

        if type(entry.item) == "table" then
            for _, v in pairs(entry.item) do
                local black = GREENTOBLACK[v]

                if black and not table.contains(entry.item, black) then
                    table.insert(entry.item, black)
                end
            end
        end
    end

    return _AddChestItems(chest, loot, num)
end