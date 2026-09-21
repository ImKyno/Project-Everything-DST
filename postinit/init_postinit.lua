local _G = GLOBAL

local INIT_POSTINIT_MISC =
{
    "sim",
}

local INIT_POSTINIT_COMPONENTS =
{
    "aoespell",
    "burnable",
    "combat",
    "finiteuses",
    "inventoryitem_replica",
    "projectile",
    "weapon",
    "wisecracker",
}

local INIT_POSTINIT_PREFABS =
{
    "blowdart",
    "boomerang",
    "firestaff",
    "gems",
    "houndstooth",
    "houndstooth_blowpipe",
    "inventoryitem_classified",
    "moonbase",
    "walrus",
}

local INIT_POSTINIT_STATEGRAPHS =
{
    "wilson",
}

local INIT_POSTINIT_WIDGETS =
{
    "itemtile",
}

for _, v in pairs(INIT_POSTINIT_MISC) do
    modimport("postinit/oe_"..v)
end

for _, v in pairs(INIT_POSTINIT_COMPONENTS) do
    modimport("postinit/components/"..v)
end

for _, v in pairs(INIT_POSTINIT_PREFABS) do
    modimport("postinit/prefabs/"..v)
end

for _, v in pairs(INIT_POSTINIT_STATEGRAPHS) do
    modimport("postinit/stategraphs/SG"..v)
end

for _, v in pairs(INIT_POSTINIT_WIDGETS) do
    modimport("postinit/widgets/"..v)
end