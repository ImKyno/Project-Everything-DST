local _G       = GLOBAL
local STRINGS  = _G.STRINGS
local WOLFGANG = STRINGS.CHARACTERS.WOLFGANG

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WOLFGANG = "Is many, many doggy teeth!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WOLFGANG = "Tiny monkey friend! Do not get under Wolfgang's feet!",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WOLFGANG.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Wolfgang brings the moon down!",
    "You will fall!",
}

WOLFGANG.ANNOUNCE_BLEEDING_START = "Aaahh! Blood coming out!"
WOLFGANG.ANNOUNCE_BLEEDING_STOP = "Wolfgang is not leaking anymore!"

WOLFGANG.ANNOUNCE_HEMORRHAGE_START = "Is too much blood! Wolfgang is scared!"
WOLFGANG.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Wolfgang feel weak and wobbly...",
    "Please, someone fix Wolfgang!",
    "Mighty muscles are running out of blood!",
}
WOLFGANG.ANNOUNCE_HEMORRHAGE_STOP = "Hah! Wolfgang is all fixed and mighty!"

WOLFGANG.ANNOUNCE_CAUTERIZED = "Hot! Hot! But Wolfgang thanks fire lady!"

WOLFGANG.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WOLFGANG.DESCRIBE.SLINGSHOTAMMO_GOLD
WOLFGANG.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WOLFGANG.DESCRIBE.SLINGSHOTAMMO_GOLD
WOLFGANG.DESCRIBE.SLINGSHOT_BAND_BEARGER = WOLFGANG.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WOLFGANG.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WOLFGANG.DESCRIBE.SLINGSHOT_HANDLE_SILK
WOLFGANG.DESCRIBE.WX78MODULE_MAXSTATS = WOLFGANG.DESCRIBE.WX78MODULE_MAXHEALTH
WOLFGANG.DESCRIBE.WX78MODULE_WATERPROOF = WOLFGANG.DESCRIBE.WX78MODULE_MAXHEALTH
WOLFGANG.DESCRIBE.WX78MODULE_SHADOWBOT = WOLFGANG.DESCRIBE.WX78MODULE_MAXHEALTH
WOLFGANG.DESCRIBE.WX78MODULE_LUNARBOT = WOLFGANG.DESCRIBE.WX78MODULE_MAXHEALTH
WOLFGANG.DESCRIBE.WX78MODULE_THIEF = WOLFGANG.DESCRIBE.WX78MODULE_MAXHEALTH

WOLFGANG.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Boots make Wolfgang feel mighty!"

WOLFGANG.DESCRIBE.ACCESSORY_CATCUBE = "Is cute little cat of caramel."

WOLFGANG.DESCRIBE.ACCESSORY_LUCK_DICE = "Wolfgang prefers strength over luck."

WOLFGANG.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Tiny leaf bring big luck?"

WOLFGANG.DESCRIBE.ACCESSORY_BLACK_ROSE = "Scary flower!"

WOLFGANG.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Spooky little candle."

WOLFGANG.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Monster blood! Makes Wolfgang stronger!"

WOLFGANG.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Too many weird symbols!"

WOLFGANG.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Wolfgang could eat a whole bunch!"

WOLFGANG.DESCRIBE.ACCESSORY_BISHOPHEAD = "Little metal head makes big boom!"

WOLFGANG.DESCRIBE.ACCESSORY_MOON_PENDANT = "Pretty moon makes Wolfgang stronger!"

WOLFGANG.DESCRIBE.ACCESSORY_REDRING = "Red ring keeps Wolfgang warm and strong!"

WOLFGANG.DESCRIBE.ACCESSORY_BLUERING = "Cold ring makes Wolfgang cooler."

WOLFGANG.DESCRIBE.ACCESSORY_PURPLERING = "Purple ring makes Wolfgang hit very hard when head gets funny."

WOLFGANG.DESCRIBE.ACCESSORY_ORANGERING = "Wolfgang works faster! More time for muscles!"

WOLFGANG.DESCRIBE.ACCESSORY_YELLOWRING = "Fists go very fast!"

WOLFGANG.DESCRIBE.ACCESSORY_GREENRING = "Gives Wolfgang extra goodies! Very nice!"

WOLFGANG.DESCRIBE.ACCESSORY_BLACKRING = "Little ring makes Wolfgang MIGHTIER!"

WOLFGANG.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "Shiny ring protects Wolfgang when things get scary!"

WOLFGANG.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Tiny box tells flying machine what to do."

WOLFGANG.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Gloves make Wolfgang stronger with every victory!"

WOLFGANG.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Tiny stone makes tiny sharp!",
    HALF = "Wolfgang is getting stronger!",
    SHARPENED = "HA! Wolfgang can cut the world in half!",
}
WOLFGANG.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Scrape, scrape! Make stone very sharp!"

WOLFGANG.DESCRIBE.BLOWPIPE_RUINS = "A tiny pipe for throwing very big pain!"
WOLFGANG.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Wolfgang will not miss!",
    "Wolfgang will strike them all!",
}

WOLFGANG.DESCRIBE.BLOWPIPEAMMO_COMMON = "Little darts for shooting enemies!"
WOLFGANG.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Big dart do BIG pain!"
WOLFGANG.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Mighty dart just like Wolfgang!"
WOLFGANG.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Tiny darts make big whirlwind!"
WOLFGANG.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Little bird darts hit many things!"

WOLFGANG.DESCRIBE.FIRESTAFF_UPGRADED = "This fire could melt Wolfgang's enemies!"
WOLFGANG.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Wolfgang brings the apocalypse!",
    "You're toast!",
}

WOLFGANG.DESCRIBE.ICESTAFF_UPGRADED = "Brrr! Tiny staff is very cold."
WOLFGANG.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Wolfgang summons the great frost!",
    "Freeze before might of Wolfgang!",
}

WOLFGANG.DESCRIBE.FROZENSWORD = "Mighty ice sword makes Wolfgang mightier!"

WOLFGANG.DESCRIBE.ABACUS = "Wolfgang does not need puny weapon!"

WOLFGANG.DESCRIBE.ROCKYCLAW = "Big rocky claw! Very strong!"

WOLFGANG.DESCRIBE.ROCKYGAUNTLET = "Wolfgang will SMASH!"

WOLFGANG.DESCRIBE.DIVINGHAT = "Makes Wolfgang look like handsome underwater man!"

WOLFGANG.DESCRIBE.BLACKGEM = "Mighty gem!"

WOLFGANG.DESCRIBE.BLACKMOONEYE = "Little eye helps Wolfgang find way!"

WOLFGANG.DESCRIBE.BLACKAMULET = "Wolfgang must endure the pain!"

WOLFGANG.DESCRIBE.MAGIC_CANDLE = "Why is little candle floating?!"

WOLFGANG.DESCRIBE.BOOK_BIRCHNUT = "Don't need to protect Wolfgang tiny friends, I protect you instead!"

WOLFGANG.DESCRIBE.BOOK_LOOTING = "Book lady teaches Wolfgang how to get more stuff from bad guys!"

WOLFGANG.DESCRIBE.BOOK_LUNARSTRIKE = "Mighty book calls down giant moon beam!"

WOLFGANG.DESCRIBE.BIRCHNUTDRAKEALLY = "Tiny tree monster is Wolfgang's friend!"

WOLFGANG.DESCRIBE.WAGDRONEALLY = "We are friends now."

WOLFGANG.DESCRIBE.BISHOPHEAD_BROKEN = "Broken metal head."

WOLFGANG.DESCRIBE.COMPASS_KLAUS = "Wolfgang will follow tiny arrow."

WOLFGANG.DESCRIBE.WAGSTAFF_RADIO = "Tiny radio gives nice tips!"

WOLFGANG.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "Tiny radio in a stick.",
    COLD = "The radio is talking.",
    HOT = "Tiny radio is scaring me!",
    WARM = "Ha! That is good one, tiny radio!",
    WARMER = "Tiny radio is getting angry..."
}

WOLFGANG.DESCRIBE.VAULT_DAGGER = "Tiny knife has many, many stabs!"
WOLFGANG.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Fly, little knife!",
    "Wolfgang sends you flying!",
}

WOLFGANG.DESCRIBE.VAULT_SPEAR = "IS MIGHTY!"
WOLFGANG.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "FEEL THE MIGHT OF WOLFGANG!",
    "THE GROUND SHALL TREMBLE!",
}

WOLFGANG.DESCRIBE.MONKEYQUEENCROWNHAT = "Wolfgang prefer other hats."

WOLFGANG.DESCRIBE.BALATRO_DECK = "Tiny papers hit like mighty fist!"