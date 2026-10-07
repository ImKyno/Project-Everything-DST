local _G = GLOBAL

local INIT_POSTINIT_MISC =
{
    -- "entityscript",
    "modcompatibility",
    "messagebottletreasures",
    "wx78moduledefs",
}

local INIT_POSTINIT_BRAINS =
{
    "beebrain",
    "butterflybrain",
}

local INIT_POSTINIT_COMPONENTS =
{
    "aoespell",
    "burnable",
    "caveweather",
    "clock",
    "combat",
    "drownable",
    "finiteuses",
    "health",
    "inventoryitem_replica",
    "lootdropper",
    "playercontroller",
    "projectile",
    "quaker",
    "riftspawner",
    "talker",
    "temperature",
    "wagpunk_arena_manager",
    "weapon",
    "weather",
    "wisecracker",
}

local INIT_POSTINIT_PREFABS =
{
    "any", -- Applied to all prefabs.

    "altar_prototyper",
    "alterguardian_phase3dead",
    "ancienttree_fruits",
    "balatro_machine",
    "bee",
    "bishop",
    "blowdart",
    "boomerang",
    "catcoon",
    "cave_hole",
    "chessjunk",
    "crabking",
    "daywalker2",
    "deerclops",
    "dragonfly",
    "firestaff",
    "flowers",
    "gears",
    "gems",
    "houndstooth",
    "houndstooth_blowpipe",
    "icestaff",
    "inventoryitem_classified",
    "klaus",
    "klaus_sack",
    "minotaur",
    "minotaurchestspawner",
    "moonbase",
    "moose",
    "mosquito",
    "player",
    "rocky",
    "rubble",
    "statueruins",
    "tentacle_pillar",
    "tree_rock_data",
    "tumbleweed",
    "wagdrone_parts",
    "wagpunk_bits",
    "walrus",
    "winona_battery_high",
    "winter_tree",
    "worm_boss_segment",
    "wx78_scanner",
}

local INIT_POSTINIT_SCENARIOS =
{
    "chestfunctions",
}

local INIT_POSTINIT_STATEGRAPHS =
{
    "wilson",
}

local INIT_POSTINIT_SCREENS =
{
    "mapscreen",
    "playerhud",
}

local INIT_POSTINIT_WIDGETS =
{
    "chatline",
    "healthbadge",
    "inventorybar",
    "itemtile",
    "upgrademodulesdisplay",
}

for _, v in pairs(INIT_POSTINIT_MISC) do
    modimport("postinit/oe_"..v)
end

for _, v in pairs(INIT_POSTINIT_BRAINS) do
    modimport("postinit/brains/"..v)
end

for _, v in pairs(INIT_POSTINIT_COMPONENTS) do
    modimport("postinit/components/"..v)
end

for _, v in pairs(INIT_POSTINIT_PREFABS) do
    modimport("postinit/prefabs/"..v)
end

for _, v in pairs(INIT_POSTINIT_SCENARIOS) do
    modimport("postinit/scenarios/"..v)
end

for _, v in pairs(INIT_POSTINIT_STATEGRAPHS) do
    modimport("postinit/stategraphs/SG"..v)
end

for _, v in pairs(INIT_POSTINIT_SCREENS) do
    modimport("postinit/screens/"..v)
end

for _, v in pairs(INIT_POSTINIT_WIDGETS) do
    modimport("postinit/widgets/"..v)
end