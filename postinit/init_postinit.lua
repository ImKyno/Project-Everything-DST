local _G = GLOBAL

local INIT_POSTINIT_MISC =
{
    -- "entityscript",
    "sim",
    "modcompatibility",
    "messagebottletreasures",
    "wx78moduledefs",
}

local INIT_POSTINIT_BRAINS =
{
    "powdermonkey",
}

local INIT_POSTINIT_COMPONENTS =
{
    "aoespell",
    "burnable",
    "caveweather",
    "clock",
    "combat",
    "cursable",
    "drownable",
    "fertilizable",
    "finiteuses",
    "freezable",
    "health",
    "inventory",
    "inventoryitem_replica",
    "lootdropper",
    "piratespawner",
    "planardefense",
    "planarentity",
    "playercontroller",
    "playervision",
    "projectile",
    "quaker",
    "rideable",
    "riftspawner",
    "shadowparasitemanager",
    "skinner",
    "slipperyfeet",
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
    "bat",
    "bishop",
    "bleeding",
    "blowdart",
    "boomerang",
    "catcoon",
    "cave_hole",
    "characters",
    "chessjunk",
    "crabking",
    "daywalker2",
    "deck_of_cards",
    "deerclops",
    "dragonfly",
    "firestaff",
    "flowers",
    "fused_shadeling",
    "gears",
    "gems",
    "houndstooth",
    "houndstooth_blowpipe",
    "icestaff",
    "inventoryitem_classified",
    "klaus",
    "klaus_sack",
    "lunarthralls",
    "minotaur",
    "minotaurchestspawner",
    "monkeyqueen",
    "moonbase",
    "moose",
    "panflute",
    "player",
    "player_classified",
    "powder_monkey",
    "prime_mate",
    "rocky",
    "rubble",
    "shadowthralls",
    "slingshot",
    "statueruins",
    "tentacle_pillar",
    "tree_rock_data",
    "tumbleweed",
    "wagpunk_bits",
    "walrus",
    "wanderingtrader",
    "winona_battery_high",
    "winter_tree",
    "worm_boss_segment",
    "wx78_modules",
    "wx78_scanner",
}

local INIT_POSTINIT_SCENARIOS =
{
    "chestfunctions",
}

local INIT_POSTINIT_STATEGRAPHS =
{
    "bearger",
    "monkeyqueen",
    "wilson",
}

local INIT_POSTINIT_SCREENS =
{
    "mapscreen",
    "playerhud",
}

local INIT_POSTINIT_WIDGETS =
{
    "bloodover",
    "chatline",
    "gogglesover",
    "healthbadge",
    "inventorybar",
    "itemtile",
    "sandover",
    "upgrademodulesdisplay",
}

for _, v in pairs(INIT_POSTINIT_MISC) do
    modimport("postinit/oe_"..v)
end

for _, v in pairs(INIT_POSTINIT_BRAINS) do
    modimport("postinit/brains/"..v.."brain")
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