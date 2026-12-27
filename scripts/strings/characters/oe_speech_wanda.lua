local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WANDA   = STRINGS.CHARACTERS.WANDA

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WANDA = "Now it has room for a lifetime of ammunition.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WANDA = "Fine, you can come along. Just don't waste my time.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WANDA.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Time for reckoning!",
    "Your time has come!",
}

WANDA.ANNOUNCE_BLEEDING_START = "Oh, I don't have time to bleed!"
WANDA.ANNOUNCE_BLEEDING_STOP = "Good, that's stopped. Now, where was I?"

WANDA.ANNOUNCE_HEMORRHAGE_START = "It won't stop! I'm running out of time!"
WANDA.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Tick, tock, drip, drop...",
    "I've seen how this one ends. I must treat it!",
    "Every drop is a second lost!",
}
WANDA.ANNOUNCE_HEMORRHAGE_STOP = "That was much too close. Moving on!"

WANDA.ANNOUNCE_CAUTERIZED = "Ow! Quick and effective, just how I like it. Thank you!"

WANDA.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WANDA.DESCRIBE.SLINGSHOTAMMO_GOLD
WANDA.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WANDA.DESCRIBE.SLINGSHOTAMMO_GOLD
WANDA.DESCRIBE.SLINGSHOT_BAND_BEARGER = WANDA.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WANDA.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WANDA.DESCRIBE.SLINGSHOT_HANDLE_SILK
WANDA.DESCRIBE.WX78MODULE_MAXSTATS = WANDA.DESCRIBE.WX78MODULE_MAXHEALTH
WANDA.DESCRIBE.WX78MODULE_WATERPROOF = WANDA.DESCRIBE.WX78MODULE_MAXHEALTH
WANDA.DESCRIBE.WX78MODULE_SHADOWBOT = WANDA.DESCRIBE.WX78MODULE_MAXHEALTH
WANDA.DESCRIBE.WX78MODULE_LUNARBOT = WANDA.DESCRIBE.WX78MODULE_MAXHEALTH
WANDA.DESCRIBE.WX78MODULE_THIEF = WANDA.DESCRIBE.WX78MODULE_MAXHEALTH

WANDA.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Sturdy, but time will wear them down."

WANDA.DESCRIBE.ACCESSORY_CATCUBE = "Ohhh! You're so cute!"

WANDA.DESCRIBE.ACCESSORY_LUCK_DICE = "Chance is just poorly understood timing."

WANDA.DESCRIBE.ACCESSORY_LUCK_CLOVER = "A fleeting bit of luck."

WANDA.DESCRIBE.ACCESSORY_BLACK_ROSE = "A sign of the end of times."

WANDA.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "It seems to have a taste for the dark."

WANDA.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "A rather expensive way to borrow a monster's vitality."

WANDA.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Knowledge survives long after the bodies that held it are gone."

WANDA.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "An irresistible treat!"

WANDA.DESCRIBE.ACCESSORY_BISHOPHEAD = "A shocking way to make an old head useful again."

WANDA.DESCRIBE.ACCESSORY_MOON_PENDANT = "The moon's influence is never quite the same twice."

WANDA.DESCRIBE.ACCESSORY_REDRING = "A small warmth for every life taken."

WANDA.DESCRIBE.ACCESSORY_BLUERING = "A useful way to turn unbearable heat into someone else's problem."

WANDA.DESCRIBE.ACCESSORY_PURPLERING = "A dangerous bargain between sanity and strength."

WANDA.DESCRIBE.ACCESSORY_ORANGERING = "A marvelous way to save precious time."

WANDA.DESCRIBE.ACCESSORY_YELLOWRING = "A small boost to one's fury."

WANDA.DESCRIBE.ACCESSORY_GREENRING = "A fortunate little accessory for those who always want more."

WANDA.DESCRIBE.ACCESSORY_BLACKRING = "A rather efficient way to deal with a crowd."

WANDA.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A timely reprieve from an otherwise rather inconvenient end."

WANDA.DESCRIBE.ACCESSORY_WAGDRONEALLY = "I don't have time to read the guide, let's skip to the fun part instead!"

WANDA.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Stealing a little life to buy more time."

WANDA.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "No time to waste on a dull edge.",
    HALF = "It's about time this got sharper.",
    SHARPENED = "Never a dull moment!",
}
WANDA.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "No shortcuts. A sharp edge takes time."

WANDA.DESCRIBE.BLOWPIPE_RUINS = "An ancient weapon with a surprisingly simple mechanism."
WANDA.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Your time is up!",
    "Your fate arrives all at once!",
}

WANDA.DESCRIBE.BLOWPIPEAMMO_COMMON = "Darts for shooting from a distance."
WANDA.DESCRIBE.BLOWPIPEAMMO_HEAVY = "This will end fights sooner than I can expect."
WANDA.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Time won't help them hide behind their defenses."
WANDA.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A storm in a dart. Rather efficient, wouldn't you say?"
WANDA.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "A single throw, several targets."

WANDA.DESCRIBE.FIRESTAFF_UPGRADED = "Power like this comes at a price, always."
WANDA.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "This is long overdue!",
    "Time for a clean up!",
}

WANDA.DESCRIBE.ICESTAFF_UPGRADED = "A magic tool with the power to stop time for brief moment."
WANDA.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Freeze this moment in time.",
    "Let everything stand still.",
}

WANDA.DESCRIBE.FROZENSWORD = "A blade caught in a frozen moment."

WANDA.DESCRIBE.ABACUS = "Simple arithmetic made tangible."

WANDA.DESCRIBE.ROCKYCLAW = "A rather heavy reminder of a rocky encounter."

WANDA.DESCRIBE.ROCKYGAUNTLET = "Sometimes you gotta make a door."

WANDA.DESCRIBE.DIVINGHAT = "The deeper we go, the less time matters."

WANDA.DESCRIBE.BLACKGEM = "It carries the weight of many battles."

WANDA.DESCRIBE.BLACKMOONEYE = "A point of reference. One can never have too many."

WANDA.DESCRIBE.BLACKAMULET = "It rewards those who have little time left."

WANDA.DESCRIBE.MAGIC_CANDLE = "I've seen stranger things. Not many, though."

WANDA.DESCRIBE.BOOK_BIRCHNUT = "I'd rather have four guards than one, thank you."

WANDA.DESCRIBE.BOOK_LOOTING = "A little extra reward makes every battle worthwhile."

WANDA.DESCRIBE.BOOK_LUNARSTRIKE = "Harnessing the moon's power? What could possibly go wrong?"

WANDA.DESCRIBE.BIRCHNUTDRAKEALLY = "A friendly face, despite its rather unsettling appearance."

WANDA.DESCRIBE.WAGDRONEALLY = "I wonder if it remembers."

WANDA.DESCRIBE.BISHOPHEAD_BROKEN = "Time has not been kind to this machine."

WANDA.DESCRIBE.COMPASS_KLAUS = "No time to waste, show me the way!"

WANDA.DESCRIBE.WAGSTAFF_RADIO = "How? This old radio is not supposed to be here."

WANDA.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "A rudimentar tracker.",
    COLD = "There's nothing nearby.",
    HOT = "It's very close! Should be somewhere around here.",
    WARM = "Looks like it has picked up something.",
    WARMER = "I'm getting close to it...",
}

WANDA.DESCRIBE.VAULT_DAGGER = "A weapon that wastes no time between strikes."
WANDA.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Time to make a point.",
    "Let's not waste a second.",
}

WANDA.DESCRIBE.VAULT_SPEAR = "What were they fighting against to need one of those?"
WANDA.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Atone for your sins!",
    "Repent!",
}

WANDA.DESCRIBE.MONKEYQUEENCROWNHAT = "Royalty is just a matter of timing."

WANDA.DESCRIBE.BALATRO_DECK = "I already know which card comes next. Mostly."