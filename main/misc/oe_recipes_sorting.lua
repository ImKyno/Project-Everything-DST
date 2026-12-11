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

SortAfter("compass_klaus",              "compass",                  "TOOLS")
SortAfter("wagstaff_radio",             "wagpunkbits_kit",          "TOOLS")
SortAfter("wagstaff_tracker",           "wagstaff_radio",           "TOOLS")

SortAfter("accessory_magic_candle",     "nightstick",               "LIGHT")

SortAfter("accessory_magic_candle",     "onemanband",               "MAGIC")
SortAfter("accessory_redring",          "telestaff",                "MAGIC")
SortAfter("accessory_bluering",         "accessory_redring",        "MAGIC")
SortAfter("accessory_purplering",       "accessory_bluering",       "MAGIC")

SortAfter("wx78module_waterproof",      "raincoat",                 "RAIN")

SortAfter("accessory_redring",          "amulet",                   "RESTORATION")
SortAfter("wx78module_maxstats",        "wx78module_bee",           "RESTORATION")

SortAfter("accessory_bluering",         "blueamulet",               "SUMMER")

SortAfter("blowpipe",                   "sleepbomb",                "WEAPONS")
SortAfter("blowpipeammo_common",        "blowpipe",                 "WEAPONS")
SortAfter("blowpipeammo_heavy",         "blowpipeammo_common",      "WEAPONS")
SortAfter("blowpipeammo_fire",          "blowpipeammo_heavy",       "WEAPONS")
SortAfter("blowpipeammo_sleep",         "blowpipeammo_fire",        "WEAPONS")
SortAfter("blowpipeammo_electric",      "blowpipeammo_sleep",       "WEAPONS")
SortAfter("blowpipeammo_moose",         "blowpipeammo_electric",    "WEAPONS")
SortAfter("blowpipeammo_malbatross",    "blowpipeammo_moose",       "WEAPONS")
SortAfter("abacus",                     "glasscutter",              "WEAPONS")
SortAfter("rockygauntlet",              "abacus",                   "WEAPONS")

SortAfter("wagstaff_radio",             "succulent_potted",         "DECOR")

SortAfter("blowpipe_ruins",             "ruins_bat",                "CRAFTING_STATION")
SortAfter("blackamulet",                "greenamulet",              "CRAFTING_STATION")
SortAfter("accessory_orangering",       "greenstaff",               "CRAFTING_STATION")
SortAfter("accessory_yellowring",       "accessory_orangering",     "CRAFTING_STATION")
SortAfter("accessory_greenring",        "accessory_yellowring",     "CRAFTING_STATION")
SortAfter("accessory_blackring",        "accessory_greenring",      "CRAFTING_STATION")

SortAfter("transmute_blackgem",         "transmute_greengem",       "CHARACTER")
SortAfter("book_birchnut",              "book_moon",                "CHARACTER")
SortAfter("book_looting",               "book_fire",                "CHARACTER")
SortAfter("slingshotammo_execute",      "slingshotammo_gunpowder",  "CHARACTER")
SortAfter("slingshotammo_opalprecious", "slingshotammo_dreadstone", "CHARACTER")
SortAfter("slingshot_band_bearger",     "slingshot_band_tentacle",  "CHARACTER")
SortAfter("slingshot_handle_dragonfly", "slingshot_handle_jelly",   "CHARACTER")
SortAfter("wx78module_maxstats",        "wx78module_bee",           "CHARACTER")
SortAfter("wx78module_waterproof",      "wx78module_nightvision",   "CHARACTER")
SortAfter("wx78module_thief",           "wx78module_cold",          "CHARACTER")
SortAfter("wx78module_lunarbot",        "wx78module_stacksize",     "CHARACTER")
SortAfter("wx78module_shadowbot",       "wx78module_lunarbot",      "CHARACTER")