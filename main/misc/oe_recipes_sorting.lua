local _G = GLOBAL

-- For sorting recipe.
-- From Island Adventures: https://steamcommunity.com/sharedfiles/filedetails/?id=1467214795
local function SortRecipe(a, b, filter_name, offset)
    local filter = _G.CRAFTING_FILTERS[filter_name]

    if filter and filter.recipes then
        for sortvalue, product in ipairs(filter.recipes) do
            if product == a then
                table.remove(filter.recipes, sortvalue)
                break
            end
        end

        local target_position = #filter.recipes + 1

        for sortvalue, product in ipairs(filter.recipes) do
            if product == b then
                target_position = sortvalue + offset
                break
            end
        end

        table.insert(filter.recipes, target_position, a)
    end
end

local function SortBefore(a, b, filter_name)
    SortRecipe(a, b, filter_name, 0)
end

local function SortAfter(a, b, filter_name)
    SortRecipe(a, b, filter_name, 1)
end

SortAfter("oe_blowpipe",                "sleepbomb",                "WEAPONS")
SortAfter("oe_blowpipe_ruins",          "ruins_bat",                "CRAFTING_STATION")

SortAfter("oe_blowpipeammo_common",     "oe_blowpipe_pierce",       "WEAPONS")
SortAfter("oe_blowpipeammo_heavy",      "oe_blowpipeammo_common",   "WEAPONS")
SortAfter("oe_blowpipeammo_fire",       "oe_blowpipeammo_heavy",    "WEAPONS")
SortAfter("oe_blowpipeammo_sleep",      "oe_blowpipeammo_fire",     "WEAPONS")
SortAfter("oe_blowpipeammo_electric",   "oe_blowpipeammo_sleep",    "WEAPONS")
SortAfter("oe_blowpipeammo_moose",      "oe_blowpipeammo_electric", "WEAPONS")
SortAfter("oe_blowpipeammo_malbatross", "oe_blowpipeammo_moose",    "WEAPONS")