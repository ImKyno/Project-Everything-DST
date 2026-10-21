local _G                      = GLOBAL
local require                 = _G.require
local BuriedTreasureChestLoot = require("apo_buriedtreasurechestloot")

BuriedTreasureChestLoot.AddChest("chest_diver",
{
    { item = "goldnugget",          count = 3                 },
    { item = "divinghat"                                      },
    { item = "slurtle_shellpieces", count = math.random(1, 5) },
})

BuriedTreasureChestLoot.AddChest("chest_junk",
{
    { item = "goldnugget",   count = 5                 },
    { item = "gears",        count = math.random(1, 4) },
    { item = "wagpunk_bits", count = math.random(1, 4) },
    { item = "bishophead_broken"                       },
})

BuriedTreasureChestLoot.AddChest("chest_black",
{
    { item = "goldnugget", count = 2 },
    { item = "blackamulet"           },
})

local PIRATEPACK_LOOT_ULTRA_RATE = TUNING.PIRATEPACK.LOOT.ULTRA_RARE or {}
table.insert(PIRATEPACK_LOOT_ULTRA_RATE, "blackgem")