local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WAXWELL = STRINGS.CHARACTERS.WAXWELL

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WAXWELL = "An excessive number of teeth. How delightfully practical.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WAXWELL = "You may accompany me, but do try to remain useful.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WAXWELL.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Witness the wrath of The Moon!",
    "Kneel beneath the lunar light.",
}

WAXWELL.ANNOUNCE_BLEEDING_START = "My suit! Do you know how hard blood is to clean?"
WAXWELL.ANNOUNCE_BLEEDING_STOP = "At last. The stain, however, remains."

WAXWELL.ANNOUNCE_HEMORRHAGE_START = "This wound refuses to close. How troublesome."
WAXWELL.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "I refuse to perish from something so undignified.",
    "My strength is ebbing away...",
    "A remedy, quickly! I haven't got all day. Literally.",
}
WAXWELL.ANNOUNCE_HEMORRHAGE_STOP = "Hmph. I've survived far worse."

WAXWELL.ANNOUNCE_CAUTERIZED = "You singed my suit! But I suppose I owe you my thanks."

WAXWELL.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WAXWELL.DESCRIBE.SLINGSHOTAMMO_GOLD
WAXWELL.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WAXWELL.DESCRIBE.SLINGSHOTAMMO_GOLD
WAXWELL.DESCRIBE.SLINGSHOT_BAND_BEARGER = WAXWELL.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WAXWELL.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WAXWELL.DESCRIBE.SLINGSHOT_HANDLE_SILK
WAXWELL.DESCRIBE.WX78MODULE_MAXSTATS = WAXWELL.DESCRIBE.WX78MODULE_MAXHEALTH
WAXWELL.DESCRIBE.WX78MODULE_WATERPROOF = WAXWELL.DESCRIBE.WX78MODULE_MAXHEALTH
WAXWELL.DESCRIBE.WX78MODULE_SHADOWBOT = WAXWELL.DESCRIBE.WX78MODULE_MAXHEALTH
WAXWELL.DESCRIBE.WX78MODULE_LUNARBOT = WAXWELL.DESCRIBE.WX78MODULE_MAXHEALTH
WAXWELL.DESCRIBE.WX78MODULE_THIEF = WAXWELL.DESCRIBE.WX78MODULE_MAXHEALTH

WAXWELL.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "At least it has some dignity."

WAXWELL.DESCRIBE.ACCESSORY_CATCUBE = "I prefer black cats."

WAXWELL.DESCRIBE.ACCESSORY_LUCK_DICE = "Luck favors the prepared mind."

WAXWELL.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Superstition has its uses."

WAXWELL.DESCRIBE.ACCESSORY_BLACK_ROSE = "She's always watching over me."

WAXWELL.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "An ominous fleeting light."

WAXWELL.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Power at the cost of one's peace of mind. How familiar."

WAXWELL.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Hmph. There's always a price for it."

WAXWELL.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Exquisite flavor. A shame about the consequences."

WAXWELL.DESCRIBE.ACCESSORY_BISHOPHEAD = "It's a shame to see them go, but they're still useful."

WAXWELL.DESCRIBE.ACCESSORY_MOON_PENDANT = "A little lunar influence can go a long way."

WAXWELL.DESCRIBE.ACCESSORY_REDRING = "A little warmth, courtesy of one's unfortunate adversaries."

WAXWELL.DESCRIBE.ACCESSORY_BLUERING = "A convenient little solution to an otherwise rather unpleasant heat problem."

WAXWELL.DESCRIBE.ACCESSORY_PURPLERING = "I have done this before. I crave such power."

WAXWELL.DESCRIBE.ACCESSORY_ORANGERING = "At last, a way to make tedious labor more tolerable."

WAXWELL.DESCRIBE.ACCESSORY_YELLOWRING = "A little frenzy can be quite useful."

WAXWELL.DESCRIBE.ACCESSORY_GREENRING = "A little greed never hurt anyone. Usually."

WAXWELL.DESCRIBE.ACCESSORY_BLACKRING = "A fitting accessory for those who prefer to rule by force."

WAXWELL.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A rather exquisite reprieve from an untimely demise."

WAXWELL.DESCRIBE.ACCESSORY_WAGDRONEALLY = "They won't be needing this anytime soon. It's better with me."

WAXWELL.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "A rather gruesome way to heal."

WAXWELL.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Rather disappointing.",
    HALF = "Acceptable. For now.",
    SHARPENED = "Now that is a proper instrument.",
}
WAXWELL.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "A tedious task, but the results speak for themselves."

WAXWELL.DESCRIBE.BLOWPIPE_RUINS = "A crude weapon made from an ancient creature's remains."
WAXWELL.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "You should have run while you could!",
    "You have nowhere left to flee.",
}

WAXWELL.DESCRIBE.BLOWPIPEAMMO_COMMON = "Simple darts for shooting."
WAXWELL.DESCRIBE.BLOWPIPEAMMO_HEAVY = "An even more glorious tool of pain."
WAXWELL.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "A little overkill, perhaps."
WAXWELL.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Pocket-sized storm. Highly destructive."
WAXWELL.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Feathered darts. How unnecessarily dramatic."

WAXWELL.DESCRIBE.FIRESTAFF_UPGRADED = "Now this is the kind of magic I was looking for."
WAXWELL.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "I'll have order!",
    "Behold the power of true magic!",
}

WAXWELL.DESCRIBE.ICESTAFF_UPGRADED = "It's overflowing with the winter's might and magic."
WAXWELL.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Feel my wrath!",
    "Be entombed in ice.",
}

WAXWELL.DESCRIBE.FROZENSWORD = "At least it has some flair."

WAXWELL.DESCRIBE.ABACUS = "A rather primitive calculating device."

WAXWELL.DESCRIBE.ROCKYCLAW = "Quite the formidable souvenir."

WAXWELL.DESCRIBE.ROCKYGAUNTLET = "I let my hands do the talking."

WAXWELL.DESCRIBE.DIVINGHAT = "An appropriate accessory for an aquatic excursion."

WAXWELL.DESCRIBE.BLACKGEM = "This must be her work... It has a little malice on it."

WAXWELL.DESCRIBE.BLACKMOONEYE = "Even darkness can serve as a guide."

WAXWELL.DESCRIBE.BLACKAMULET = "Power at the price of one's own flesh."

WAXWELL.DESCRIBE.MAGIC_CANDLE = "I don't recall teaching candles on how to fly."

WAXWELL.DESCRIBE.BOOK_BIRCHNUT = "I suppose even them can be useful minions."

WAXWELL.DESCRIBE.BOOK_LOOTING = "One should always profit from a little conflict."

WAXWELL.DESCRIBE.BOOK_LUNARSTRIKE = "Divine intervention."

WAXWELL.DESCRIBE.BIRCHNUTDRAKEALLY = "A tree creature that knows its place."

WAXWELL.DESCRIBE.WAGDRONEALLY = "I still don't like them."

WAXWELL.DESCRIBE.BISHOPHEAD_BROKEN = "A once formidable machine, now little more than scrap."

WAXWELL.DESCRIBE.COMPASS_KLAUS = "They can't hide from me now."

WAXWELL.DESCRIBE.WAGSTAFF_RADIO = "Ah, this old thing. I once used one to con someone rather badly."

WAXWELL.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "I can use this to find what I need.",
    COLD = "Mostly just background noise.",
    HOT = "It must be right under my nose!",
    WARM = "This is the right direction.",
    WARMER = "I should keep my eyes peeled.",
}

WAXWELL.DESCRIBE.VAULT_DAGGER = "A weapon with a will of its own. How troublesome."
WAXWELL.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Do try to make yourself useful.",
    "A most unpleasant surprise.",
}

WAXWELL.DESCRIBE.VAULT_SPEAR = "A magnificent relic of a civilization that clearly understood the art of warfare."
WAXWELL.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Bow before the power of the ancients!",
    "Your end has been written!",
}

WAXWELL.DESCRIBE.MONKEYQUEENCROWNHAT = "A crown befitting a rather peculiar monarch."

WAXWELL.DESCRIBE.BALATRO_DECK = "At last, a deck stacked in my favor. As it should be."