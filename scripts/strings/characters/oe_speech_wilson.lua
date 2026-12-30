local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WILSON  = STRINGS.CHARACTERS.GENERIC

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    GENERIC = "Still not hygienic, but certainly spacious.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    GENERIC = "A helping hand! Just try not to blow anything up.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WILSON.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Witness my great undertaking!",
    "Let the moonlight pass judgment!",
}

WILSON.ANNOUNCE_BLEEDING_START = "That's an awful lot of blood. Mine, specifically!"
WILSON.ANNOUNCE_BLEEDING_STOP = "The bleeding stopped. Good work, platelets!"

WILSON.ANNOUNCE_HEMORRHAGE_START = "This wound isn't closing on its own!"
WILSON.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "I'm losing blood faster than I can make it!",
    "I need to treat this wound, scientifically or otherwise!",
    "Feeling light-headed... need a salve!",
}
WILSON.ANNOUNCE_HEMORRHAGE_STOP = "All patched up! Medicine is a science, after all."

WILSON.ANNOUNCE_CAUTERIZED = "Thank you, Willow! Crude, but scientifically sound!"

WILSON.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WILSON.DESCRIBE.SLINGSHOTAMMO_GOLD
WILSON.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WILSON.DESCRIBE.SLINGSHOTAMMO_GOLD
WILSON.DESCRIBE.SLINGSHOT_BAND_BEARGER = WILSON.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WILSON.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WILSON.DESCRIBE.SLINGSHOT_HANDLE_SILK
WILSON.DESCRIBE.WX78MODULE_MAXSTATS = WILSON.DESCRIBE.WX78MODULE_MAXHEALTH
WILSON.DESCRIBE.WX78MODULE_WATERPROOF = WILSON.DESCRIBE.WX78MODULE_MAXHEALTH
WILSON.DESCRIBE.WX78MODULE_SHADOWBOT = WILSON.DESCRIBE.WX78MODULE_MAXHEALTH
WILSON.DESCRIBE.WX78MODULE_LUNARBOT = WILSON.DESCRIBE.WX78MODULE_MAXHEALTH
WILSON.DESCRIBE.WX78MODULE_THIEF = WILSON.DESCRIBE.WX78MODULE_MAXHEALTH

WILSON.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "It gives me Moosebumps."

WILSON.DESCRIBE.ACCESSORY_CATCUBE = "Meow. Meow, meow, meow."

WILSON.DESCRIBE.ACCESSORY_LUCK_DICE = "It's my lucky day, I can feel it!"

WILSON.DESCRIBE.ACCESSORY_LUCK_CLOVER = "A sign of good luck!"

WILSON.DESCRIBE.ACCESSORY_BLACK_ROSE = "There's something odd about that flower."

WILSON.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "It seems to feed of darkness."

WILSON.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Filled with the blood of that creature."

WILSON.DESCRIBE.ACCESSORY_MINOTAURBOOK = "There's a lot of knowledge in here. Probably too much."

WILSON.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "That looks absolutely delicious! I wonder what the catch is."

WILSON.DESCRIBE.ACCESSORY_BISHOPHEAD = "A Bishop's head, repurposed into a shocking weapon!"

WILSON.DESCRIBE.ACCESSORY_MOON_PENDANT = "A lunar trinket that seems to change with the moon."

WILSON.DESCRIBE.ACCESSORY_REDRING = "It has a curious appetite for vitality."

WILSON.DESCRIBE.ACCESSORY_BLUERING = "It takes the heat for me."

WILSON.DESCRIBE.ACCESSORY_PURPLERING = "I feel like this ring wants me to lose my mind."

WILSON.DESCRIBE.ACCESSORY_ORANGERING = "A little extra speed makes chores much easier."

WILSON.DESCRIBE.ACCESSORY_YELLOWRING = "I feel like I could attack a little faster."

WILSON.DESCRIBE.ACCESSORY_GREENRING = "Maybe I'll get a little more than I paid for."

WILSON.DESCRIBE.ACCESSORY_BLACKRING = "A ring that seems to promise victory over all."

WILSON.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A beautiful opal with a rather timely protective quality."

WILSON.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Good thing that guy won't be needing it anymore."

WILSON.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "There will be blood!"

WILSON.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Still rough around the edges.",
    HALF = "Getting sharper by the day!",
    SHARPENED = "Now that's a cutting-edge discovery!",
}
WILSON.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "A little friction produces a finer edge!"

WILSON.DESCRIBE.BLOWPIPE_RUINS = "Forged from the beast's horn!"
WILSON.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Face the flurry!",
    "Prepare for the storm!",
}

WILSON.DESCRIBE.BLOWPIPEAMMO_COMMON = "Just some ordinary darts for shooting."
WILSON.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Now that's a serious projectile!"
WILSON.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "A formidable aid for overcoming one's defenses."
WILSON.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A small localizated vortex!"
WILSON.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Malbatross feathers make for surprisingly effective projectiles."

WILSON.DESCRIBE.FIRESTAFF_UPGRADED = "Now I really want to set the world on fire."
WILSON.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Witness the end!",
    "You cannot escape this!",
}

WILSON.DESCRIBE.ICESTAFF_UPGRADED = "I'm getting a cold feeling about it. Get it?"
WILSON.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Witness the winter's might!",
    "Feel the wrath of winter!",
}

WILSON.DESCRIBE.FROZENSWORD = "A weapon tempered by true ice."

WILSON.DESCRIBE.ABACUS = "I was really in need of one of these!"

WILSON.DESCRIBE.ROCKYCLAW = "It's very sturdy."

WILSON.DESCRIBE.ROCKYGAUNTLET = "Here I come to save the day... or wreck it."

WILSON.DESCRIBE.DIVINGHAT = "A helmet for exploring beneath the waves."

WILSON.DESCRIBE.BLACKGEM = "A gemstone with a rather violent resonance."

WILSON.DESCRIBE.BLACKMOONEYE = "A marker to help me find my way."

WILSON.DESCRIBE.BLACKAMULET = "It's hungry for blood!"

WILSON.DESCRIBE.MAGIC_CANDLE = "That's... not how candles are supposed to work."

WILSON.DESCRIBE.BOOK_BIRCHNUT = "I didn't know they could be so protective."

WILSON.DESCRIBE.BOOK_LOOTING = "A study of post-combat acquisitions."

WILSON.DESCRIBE.BOOK_LUNARSTRIKE = "Concentrated lunar energy!"

WILSON.DESCRIBE.BIRCHNUTDRAKEALLY = "It's much friendlier than it looks."

WILSON.DESCRIBE.WAGDRONEALLY = "Fly it to win!"

WILSON.DESCRIBE.BISHOPHEAD_BROKEN = "Its electrical components are badly damaged."

WILSON.DESCRIBE.COMPASS_KLAUS = "Its construction is com-passable."

WILSON.DESCRIBE.WAGSTAFF_RADIO = "Hey! I used to own one of these radios, until Maxwell trapped me in here."

WILSON.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "It's some kind of homing device.",
    COLD = "The signal is very faint.",
    HOT = "This thing's going crazy!",
    WARM = "I'm headed in the right direction.",
    WARMER = "Must be getting pretty close.",
}

WILSON.DESCRIBE.VAULT_DAGGER = "I don't think I'm the one controlling it..."
WILSON.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Take this!",
    "Off you go!",
}

WILSON.DESCRIBE.VAULT_SPEAR = "This must have belonged to some important general."
WILSON.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Bear witness!",
    "Taste the might of the ancients!",
}

WILSON.DESCRIBE.MONKEYQUEENCROWNHAT = "A crown fit for a queen. Or a very ambitious monkey."

WILSON.DESCRIBE.BALATRO_DECK = "The odds are scientifically in my favor!"