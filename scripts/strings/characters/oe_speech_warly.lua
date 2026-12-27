local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WARLY   = STRINGS.CHARACTERS.WARLY

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WARLY = "A generous serving of dents, non?",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WARLY = "Ah, a charming little companion! Just don't meddle in my kitchen.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WARLY.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Bon appétit!",
    "Revenge is a dish best served cold.",
}

WARLY.ANNOUNCE_BLEEDING_START = "Sacrebleu! I've cut myself!"
WARLY.ANNOUNCE_BLEEDING_STOP = "Ah, the bleeding has stopped."

WARLY.ANNOUNCE_HEMORRHAGE_START = "Mon dieu! It simply will not stop!"
WARLY.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "I am reducing faster than a sauce...",
    "I need a remedy, tout de suite!",
    "My head is spinning like a whisk...",
}
WARLY.ANNOUNCE_HEMORRHAGE_STOP = "Magnifique! I am restored!"

WARLY.ANNOUNCE_CAUTERIZED = "Ah! Seared to perfection! Merci, Willow!"

WARLY.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WARLY.DESCRIBE.SLINGSHOTAMMO_GOLD
WARLY.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WARLY.DESCRIBE.SLINGSHOTAMMO_GOLD
WARLY.DESCRIBE.SLINGSHOT_BAND_BEARGER = WARLY.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WARLY.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WARLY.DESCRIBE.SLINGSHOT_HANDLE_SILK
WARLY.DESCRIBE.WX78MODULE_MAXSTATS = WARLY.DESCRIBE.WX78MODULE_MAXHEALTH
WARLY.DESCRIBE.WX78MODULE_WATERPROOF = WARLY.DESCRIBE.WX78MODULE_MAXHEALTH
WARLY.DESCRIBE.WX78MODULE_SHADOWBOT = WARLY.DESCRIBE.WX78MODULE_MAXHEALTH
WARLY.DESCRIBE.WX78MODULE_LUNARBOT = WARLY.DESCRIBE.WX78MODULE_MAXHEALTH
WARLY.DESCRIBE.WX78MODULE_THIEF = WARLY.DESCRIBE.WX78MODULE_MAXHEALTH

WARLY.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Not exactly culinary."

WARLY.DESCRIBE.ACCESSORY_CATCUBE = "This caramel cube has an unusual shape."

WARLY.DESCRIBE.ACCESSORY_LUCK_DICE = "A risky ingredient."

WARLY.DESCRIBE.ACCESSORY_LUCK_CLOVER = "A garnish of fortune."

WARLY.DESCRIBE.ACCESSORY_BLACK_ROSE = "I wouldn't make any confections with that kind of rose."

WARLY.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Something's wrong with that candle's illumination."

WARLY.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "A rather ominous vintage."

WARLY.DESCRIBE.ACCESSORY_MINOTAURBOOK = "A venerable collection of knowledge."

WARLY.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Magnifique! Such a delectable fruit, worthy of the finest cuisine!"

WARLY.DESCRIBE.ACCESSORY_BISHOPHEAD = "A rather shocking culinary... er, mechanical contraption."

WARLY.DESCRIBE.ACCESSORY_MOON_PENDANT = "A celestial accessory with a rather fickle nature."

WARLY.DESCRIBE.ACCESSORY_REDRING = "A warm little reminder that every victory has its rewards."

WARLY.DESCRIBE.ACCESSORY_BLUERING = "A charming solution to an otherwise scorching problem."

WARLY.DESCRIBE.ACCESSORY_PURPLERING = "A ring with a taste for instability."

WARLY.DESCRIBE.ACCESSORY_ORANGERING = "Faster preparation means more time to perfect my recipes."

WARLY.DESCRIBE.ACCESSORY_YELLOWRING = "A rather energetic accessory."

WARLY.DESCRIBE.ACCESSORY_GREENRING = "A little extra never goes to waste."

WARLY.DESCRIBE.ACCESSORY_BLACKRING = "A rather brutal approach to personal defense."

WARLY.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A safeguard for life's most perilous moments."

WARLY.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Looks like a controller for machinery."

WARLY.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "A rather bloody way to replenish one's reserves."

WARLY.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "A dull blade is a chef's worst nightmare.",
    HALF = "Ah! Much better. Très bien!",
    SHARPENED = "Magnifique! A truly exquisite edge!",
}
WARLY.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Ahh, the sound of a blade being properly honed!"

WARLY.DESCRIBE.BLOWPIPE_RUINS = "An ancient horn, thulecite, and a pinch of ingenuity."
WARLY.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Allow me to serve you something special!",
    "A deadly course, coming right up!",
}

WARLY.DESCRIBE.BLOWPIPEAMMO_COMMON = "Plain darts, ready to be fired."
WARLY.DESCRIBE.BLOWPIPEAMMO_HEAVY = "They certainly won't know what hit them."
WARLY.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "A rather potent ingredient for destruction."
WARLY.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A violent little vortex."
WARLY.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Such magnificent feathers..."

WARLY.DESCRIBE.FIRESTAFF_UPGRADED = "Such magnificent destructive potential!"
WARLY.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Your grand finale!",
    "A sight to behold.",
}

WARLY.DESCRIBE.ICESTAFF_UPGRADED = "This has potential to preserve ingredients."
WARLY.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Let me weave you a cold verse!",
    "A taste of winter!",
}

WARLY.DESCRIBE.FROZENSWORD = "Sharp as ice."

WARLY.DESCRIBE.ABACUS = "I could use it to do some simple calculations."

WARLY.DESCRIBE.ROCKYCLAW = "A rather intimidating crustacean accessory."

WARLY.DESCRIBE.ROCKYGAUNTLET = "A little smash and grab."

WARLY.DESCRIBE.DIVINGHAT = "A little cumbersome, but excellent for keeping one's head dry."

WARLY.DESCRIBE.BLACKGEM = "A garnish with a rather aggressive aftertaste."

WARLY.DESCRIBE.BLACKMOONEYE = "A charming landmark for my travels."

WARLY.DESCRIBE.BLACKAMULET = "A dangerous recipe!"

WARLY.DESCRIBE.MAGIC_CANDLE = "This is mildly unsettling."

WARLY.DESCRIBE.BOOK_BIRCHNUT = "A rather woody approach to personal protection."

WARLY.DESCRIBE.BOOK_LOOTING = "A guide to extracting every last morsel of value."

WARLY.DESCRIBE.BOOK_LUNARSTRIKE = "A rather explosive way to bring a little light to the table."

WARLY.DESCRIBE.BIRCHNUTDRAKEALLY = "A rather charming woodland companion."

WARLY.DESCRIBE.WAGDRONEALLY = "A portable bomber."

WARLY.DESCRIBE.BISHOPHEAD_BROKEN = "A rather unappetizing piece of mechanical wreckage."

WARLY.DESCRIBE.COMPASS_KLAUS = "Point the way to ingredients!"

WARLY.DESCRIBE.WAGSTAFF_RADIO = "An old radio that can provide useful information!"

WARLY.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "A finely tuned radar stick.",
    COLD = "Hmm, keep looking.",
    HOT = "I can almost smell it!",
    WARM = "I've caught onto something!",
    WARMER = "Warmer, warmer...!",
}

WARLY.DESCRIBE.VAULT_DAGGER = "A rather aggressive little utensil."
WARLY.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "A little taste of doom!",
    "Bon appétit!",
}

WARLY.DESCRIBE.VAULT_SPEAR = "It carries the legacy of a lost civilization."
WARLY.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "A most exquisite execution!",
    "Your final course!",
}

WARLY.DESCRIBE.MONKEYQUEENCROWNHAT = "A royal accessory with an exotic flair!"

WARLY.DESCRIBE.BALATRO_DECK = "I do enjoy serving a full house."