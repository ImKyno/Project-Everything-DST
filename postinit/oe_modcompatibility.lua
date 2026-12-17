local _G = GLOBAL

local INIT_POSTINIT_MODS =
{
    "islandadventures",
    "abovetheclouds",
    "apparelsoverload",
    "beneaththeworldbelow",
    "shinyloots",
    "heapoffoods",
}

for _, v in pairs(INIT_POSTINIT_MODS) do
    modimport("postinit/mods/"..v)
end