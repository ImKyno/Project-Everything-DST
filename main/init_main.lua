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

for _, v in pairs(INIT_MAIN_MISC) do
    modimport("main/misc/oe_"..v)
end