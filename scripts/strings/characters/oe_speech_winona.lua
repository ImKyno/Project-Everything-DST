local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WINONA  = STRINGS.CHARACTERS.WINONA

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WINONA = "Now that's what I call an upgrade.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WINONA = "Glad to have another pair of hands.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WINONA.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Let's end this!",
    "Light up the sky!",
}

WINONA.ANNOUNCE_BLEEDING_START = "Tsc, sprung a leak."
WINONA.ANNOUNCE_BLEEDING_STOP = "Leak's plugged. Back to work!"

WINONA.ANNOUNCE_HEMORRHAGE_START = "This ain't a leak, it's a busted pipe!"
WINONA.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Can't finish the shift like this!",
    "I need a patch job, and fast!",
    "I'm runnin' on empty here...",
}
WINONA.ANNOUNCE_HEMORRHAGE_STOP = "There! Patched up and ready for work."

WINONA.ANNOUNCE_CAUTERIZED = "Welded shut! Thanks, Willow, I owe ya one!"

WINONA.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WINONA.DESCRIBE.SLINGSHOTAMMO_GOLD
WINONA.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WINONA.DESCRIBE.SLINGSHOTAMMO_GOLD
WINONA.DESCRIBE.SLINGSHOT_BAND_BEARGER = WINONA.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WINONA.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WINONA.DESCRIBE.SLINGSHOT_HANDLE_SILK
WINONA.DESCRIBE.WX78MODULE_MAXSTATS = WINONA.DESCRIBE.WX78MODULE_MAXHEALTH
WINONA.DESCRIBE.WX78MODULE_WATERPROOF = WINONA.DESCRIBE.WX78MODULE_MAXHEALTH
WINONA.DESCRIBE.WX78MODULE_SHADOWBOT = WINONA.DESCRIBE.WX78MODULE_MAXHEALTH
WINONA.DESCRIBE.WX78MODULE_LUNARBOT = WINONA.DESCRIBE.WX78MODULE_MAXHEALTH
WINONA.DESCRIBE.WX78MODULE_THIEF = WINONA.DESCRIBE.WX78MODULE_MAXHEALTH

WINONA.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Boots for when it's raining."

WINONA.DESCRIBE.ACCESSORY_CATCUBE = "Cute lil' fella."

WINONA.DESCRIBE.ACCESSORY_LUCK_DICE = "I prefer reliable odds."

WINONA.DESCRIBE.ACCESSORY_LUCK_CLOVER = "I'll take skill over luck."

WINONA.DESCRIBE.ACCESSORY_BLACK_ROSE = "Okay, that's a bit scary."

WINONA.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Messing with this kind of thing doesn't end well, usually."

WINONA.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "A cup full of monster blood. That's certainly one way to get stronger."

WINONA.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Old-school knowledge."

WINONA.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "There's something off with that fruit. I can tell."

WINONA.DESCRIBE.ACCESSORY_BISHOPHEAD = "Impressive electrical engineering."

WINONA.DESCRIBE.ACCESSORY_MOON_PENDANT = "A clever little gadget powered by the moon."

WINONA.DESCRIBE.ACCESSORY_REDRING = "Now that's a useful little piece of hardware."

WINONA.DESCRIBE.ACCESSORY_BLUERING = "A handy little heat sink."

WINONA.DESCRIBE.ACCESSORY_PURPLERING = "Looks like losing your mind has its perks."

WINONA.DESCRIBE.ACCESSORY_ORANGERING = "Now that's a useful boost to productivity!"

WINONA.DESCRIBE.ACCESSORY_YELLOWRING = "I need to pick up the pace."

WINONA.DESCRIBE.ACCESSORY_GREENRING = "Getting more out of the same amount of work? I'll take it."

WINONA.DESCRIBE.ACCESSORY_BLACKRING = "Looks like someone's planning to take on the whole neighborhood."

WINONA.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "An impressive emergency protection."

WINONA.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Just some tinkering here and there, and it's ready to use."

WINONA.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Now that's what I call a self-sustaining tool!"

WINONA.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Needs a little more work.",
    HALF = "Coming together nicely!",
    SHARPENED = "Now that's a job well done!",
}
WINONA.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "A little grinding never hurt anybody!"

WINONA.DESCRIBE.BLOWPIPE_RUINS = "Now that's what I call repurposing old parts."
WINONA.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Pin them down!",
    "Time to bring them down!",
}

WINONA.DESCRIBE.BLOWPIPEAMMO_COMMON = "Point, aim and shoot!"
WINONA.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Ptoo! With extra oomph!"
WINONA.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Who needs bigger darts when you can just punch through things."
WINONA.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Who needs a weather machine when you've got one of these?"
WINONA.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Now that's what I call efficient engineering."

WINONA.DESCRIBE.FIRESTAFF_UPGRADED = "Now that's some serious firepower!"
WINONA.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Let's tear this place apart!",
    "There's no escaping the inferno!",
}

WINONA.DESCRIBE.ICESTAFF_UPGRADED = "I gonna need some protective gloves to handle that."
WINONA.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Time for a hard freeze!",
    "Shut it all down!",
}

WINONA.DESCRIBE.FROZENSWORD = "Efficient and intimidating."

WINONA.DESCRIBE.ABACUS = "Tool for clever people."

WINONA.DESCRIBE.ROCKYCLAW = "Now that's a sturdy piece of hardware."

WINONA.DESCRIBE.ROCKYGAUNTLET = "One girl wrecking crew!"

WINONA.DESCRIBE.DIVINGHAT = "Now that's some proper safety equipment."

WINONA.DESCRIBE.BLACKGEM = "A power core!"

WINONA.DESCRIBE.BLACKMOONEYE = "Better mark the way before getting lost."

WINONA.DESCRIBE.BLACKAMULET = "Looks like pain is its power source."

WINONA.DESCRIBE.MAGIC_CANDLE = "Who needs a grip when you can just float?"

WINONA.DESCRIBE.BOOK_BIRCHNUT = "That's a pretty solid security team."

WINONA.DESCRIBE.BOOK_LOOTING = "Now that's what I call making the most of a tough job."

WINONA.DESCRIBE.BOOK_LUNARSTRIKE = "That old lady knows how to handle things."

WINONA.DESCRIBE.BIRCHNUTDRAKEALLY = "Someone's done a good job taming this little fella."

WINONA.DESCRIBE.WAGDRONEALLY = "One of boss' creations, turned friendly."

WINONA.DESCRIBE.BISHOPHEAD_BROKEN = "The wiring's shot. This'll need some serious repairs."

WINONA.DESCRIBE.COMPASS_KLAUS = "Point the way to adventure!"

WINONA.DESCRIBE.WAGSTAFF_RADIO = "I know that radio. Boss projected it!"

WINONA.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "I'm probably one of the few left that knows how to use these.",
    COLD = "It's not picking anything up.",
    HOT = "I'm sitting right on top of... something.",
    WARM = "It's getting something.",
    WARMER = "Gonna hit paydirt any second now.",
}

WINONA.DESCRIBE.VAULT_DAGGER = "That's one way to get a tool to do the work for you."
WINONA.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Fast and sharp!",
    "Let's get this show on the road!",
}

WINONA.DESCRIBE.VAULT_SPEAR = "Whoever forged this knew exactly what they were doing."
WINONA.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Surrender now!",
    "Let's put a dent in you!",
}

WINONA.DESCRIBE.MONKEYQUEENCROWNHAT = "Not my type of headwear."

WINONA.DESCRIBE.BALATRO_DECK = "House always wins. Today, I'm the house."