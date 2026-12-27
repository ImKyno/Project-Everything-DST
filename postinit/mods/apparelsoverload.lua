if not TUNING.OE_IS_APO_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Apparels Overload is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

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
    { item = "accessory_blackring"   },
    { item = "accessory_black_rose"  },
})

BuriedTreasureChestLoot.AddChest("chest_darts",
{
    { item = "goldnugget",             count = 5                   },
    { item = "blowpipeammo_common",    count = math.random(10, 20) },
    { item = "blowpipeammo_heavy",     count = math.random(10, 20) },
    { item = "blowpipeammo_fire",      count = math.random(10, 15) },
    { item = "blowpipeammo_sleep",     count = math.random(10, 15) },
    { item = "blowpipeammo_electric",  count = math.random(5,  10) },
    { item = "blowpipeammo_sundering", count = math.random(5,  10) },
    { item = "blowpipe"                                            },
})

BuriedTreasureChestLoot.AddItemToChest("chest_red",    "accessory_redring",    1)
BuriedTreasureChestLoot.AddItemToChest("chest_blue",   "accessory_bluering",   1)
BuriedTreasureChestLoot.AddItemToChest("chest_purple", "accessory_purplering", 1)
BuriedTreasureChestLoot.AddItemToChest("chest_ruins4", "accessory_orangering", 1)
BuriedTreasureChestLoot.AddItemToChest("chest_ruins5", "accessory_yellowring", 1)
BuriedTreasureChestLoot.AddItemToChest("chest_ruins6", "accessory_greenring",  1) 

BuriedTreasureChestLoot.AddItemToChest("chest_ruins3", "blackgem", math.random(1, 3))
BuriedTreasureChestLoot.AddItemToChest("chest_gems2",  "blackgem", math.random(1, 3))
BuriedTreasureChestLoot.AddItemToChest("chest_gems3",  "blackgem", math.random(1, 3))

BuriedTreasureChestLoot.AddItemToChest("chest_darkness", "accessory_magic_candle", 1)

local PIRATEPACK_LOOT_ULTRA_RATE = TUNING.PIRATEPACK.LOOT.ULTRA_RARE or {}
table.insert(PIRATEPACK_LOOT_ULTRA_RATE, "blackgem")

local BLEEDPROTECTION =
{
    "armor_limestone",
    "armor_metalplate",
    "armor_obsidian",
}

local function BleedProtectionPostInit(inst)
    inst:AddTag("bleedprotection")
end

for _, prefab in ipairs(BLEEDPROTECTION) do
    AddPrefabPostInit(prefab, BleedProtectionPostInit)
end