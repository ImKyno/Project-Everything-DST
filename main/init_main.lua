local _G = GLOBAL

local INIT_MAIN_MISC =
{
    "tuning",
    "assets",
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
}

for _, v in pairs(INIT_MAIN_MISC) do
    modimport("main/misc/oe_"..v)
end

for _, v in pairs(INIT_MAIN_STATEGRAPHS) do
    modimport("main/stategraphs/SG"..v)
end

-- Accessories Equipslot.
_G.EQUIPSLOTS.PLAYERACCESSORY = "playeraccessory"