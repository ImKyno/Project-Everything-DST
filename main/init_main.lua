local _G = GLOBAL

local INIT_MAIN_MISC =
{
    "tuning",
    "assets",
    "constants",
    "prefabs",
    "actions",
    "containers",
    "recipes",
    "recipes_sorting",
    "skins",
}

local INIT_MAIN_STATEGRAPHS =
{
    "catcoon",
    "wilson",
    "wilson_client",
}

for _, v in pairs(INIT_MAIN_MISC) do
    modimport("main/misc/oe_"..v)
end

for _, v in pairs(INIT_MAIN_STATEGRAPHS) do
    modimport("main/stategraphs/SG"..v)
end

if TUNING.OE_SCRAPBOOK then
    modimport("main/misc/oe_scrapbook")
end