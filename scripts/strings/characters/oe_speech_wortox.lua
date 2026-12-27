local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WORTOX  = STRINGS.CHARACTERS.WORTOX

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WORTOX = "A toothsome little hoard! Hyuyu!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WORTOX = "A little friend to follow along!",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WORTOX.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "A little mischief! Hyuyu!",
    "Dance beneath the moon! Hyuyu!",
}

WORTOX.ANNOUNCE_BLEEDING_START = "My own red drips instead of theirs!"
WORTOX.ANNOUNCE_BLEEDING_STOP = "No more drip, no more drop!"

WORTOX.ANNOUNCE_HEMORRHAGE_START = "Oh my, oh me, it won't stop, you see!"
WORTOX.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "My own soul may slip out at this rate!",
    "This jest has gone on far too long!",
    "A drip, a drop, a dizzy imp!",
}
WORTOX.ANNOUNCE_HEMORRHAGE_STOP = "The imp lives to prank another day! Hyuyu!"

WORTOX.ANNOUNCE_CAUTERIZED = "A toasty trick to stop the drip! Many thanks, fiery friend! Hyuyu!"

WORTOX.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WORTOX.DESCRIBE.SLINGSHOTAMMO_GOLD
WORTOX.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WORTOX.DESCRIBE.SLINGSHOTAMMO_GOLD
WORTOX.DESCRIBE.SLINGSHOT_BAND_BEARGER = WORTOX.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WORTOX.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WORTOX.DESCRIBE.SLINGSHOT_HANDLE_SILK
WORTOX.DESCRIBE.WX78MODULE_MAXSTATS = WORTOX.DESCRIBE.WX78MODULE_MAXHEALTH
WORTOX.DESCRIBE.WX78MODULE_WATERPROOF = WORTOX.DESCRIBE.WX78MODULE_MAXHEALTH
WORTOX.DESCRIBE.WX78MODULE_SHADOWBOT = WORTOX.DESCRIBE.WX78MODULE_MAXHEALTH
WORTOX.DESCRIBE.WX78MODULE_LUNARBOT = WORTOX.DESCRIBE.WX78MODULE_MAXHEALTH
WORTOX.DESCRIBE.WX78MODULE_THIEF = WORTOX.DESCRIBE.WX78MODULE_MAXHEALTH

WORTOX.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Stomp, stomp! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_CATCUBE = "You and me! We got this!"

WORTOX.DESCRIBE.ACCESSORY_LUCK_DICE = "Shall we tempt fate?"

WORTOX.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Fortune favors mischief!"

WORTOX.DESCRIBE.ACCESSORY_BLACK_ROSE = "As dark as the night."

WORTOX.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "A wee flame from the shadowy side!"

WORTOX.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Souls taste better than blood."

WORTOX.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Wisdom for a curious mind."

WORTOX.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "A scrumptious bite, with a curious price! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_BISHOPHEAD = "A little shock never hurts."

WORTOX.DESCRIBE.ACCESSORY_MOON_PENDANT = "Waxing, waning, changing light."

WORTOX.DESCRIBE.ACCESSORY_REDRING = "Warmth from the fallen! What a wicked little ring!"

WORTOX.DESCRIBE.ACCESSORY_BLUERING = "The ring takes the heat, so I don't."

WORTOX.DESCRIBE.ACCESSORY_PURPLERING = "The less sense, the more offense! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_ORANGERING = "A speedy hand for work on demand!"

WORTOX.DESCRIBE.ACCESSORY_YELLOWRING = "A flurry of fury!"

WORTOX.DESCRIBE.ACCESSORY_GREENRING = "One for you and one for me! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_BLACKRING = "One swing for many foes! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "When death draws near, the moon keeps me here! Hyuyu!"

WORTOX.DESCRIBE.ACCESSORY_WAGDRONEALLY = "The flying tin can follows this thing!"

WORTOX.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "A little life for a little strife!"

WORTOX.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "A little dull, don't you think?",
    HALF = "Getting sharper!",
    SHARPENED = "Sharp enough to split a soul! Hyuyu!",
}
WORTOX.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "I'm making progress with this stone! Hyuyu!"

WORTOX.DESCRIBE.BLOWPIPE_RUINS = "A little toot, and then a rather nasty surprise!"
WORTOX.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Run! The end is nigh! Hyuyu!",
    "A rain of misery! Hyuyu!",
}

WORTOX.DESCRIBE.BLOWPIPEAMMO_COMMON = "Pokey darts!"
WORTOX.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Ptoo! This one's got bite!"
WORTOX.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "No shell is tough enough to stop this dart! Hyuyu!"
WORTOX.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Tiny twister, twice the fun!"
WORTOX.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Feathery little darts for poking friends and foes alike!"

WORTOX.DESCRIBE.FIRESTAFF_UPGRADED = "Such a lovely little catastrophe instrument! Hyuyu!"
WORTOX.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "A fiery end for all! Hyuyu!",
    "Your life is mine!",
}

WORTOX.DESCRIBE.ICESTAFF_UPGRADED = "I can already see many souls trapped inside the glacier! Hyuyu!"
WORTOX.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Chill out, mortals!",
    "Let the frosty fun begin!",
}

WORTOX.DESCRIBE.FROZENSWORD = "What a cool sword! Hyuyu!"

WORTOX.DESCRIBE.ABACUS = "I don't know how and why mortals use this."

WORTOX.DESCRIBE.ROCKYCLAW = "A rocky claw from a rocky fellow!"

WORTOX.DESCRIBE.ROCKYGAUNTLET = "Here comes the punchline! Hyuyu!"

WORTOX.DESCRIBE.DIVINGHAT = "A helmet for going underwater? Fishy!"

WORTOX.DESCRIBE.BLACKGEM = "A wicked gem for wicked deeds!"

WORTOX.DESCRIBE.BLACKMOONEYE = "A little eye to show me where to go!"

WORTOX.DESCRIBE.BLACKAMULET = "The closer to death, the stronger the bite!"

WORTOX.DESCRIBE.MAGIC_CANDLE = "A flame with a wicked game!"

WORTOX.DESCRIBE.BOOK_BIRCHNUT = "Barky bodyguards! Hyuyu!"

WORTOX.DESCRIBE.BOOK_LOOTING = "Take their treasures, leave them in tatters! Hyuyu!"

WORTOX.DESCRIBE.BOOK_LUNARSTRIKE = "A beam from the moon to make shadows swoon!"

WORTOX.DESCRIBE.BIRCHNUTDRAKEALLY = "A prickly pal, how delightful!"

WORTOX.DESCRIBE.WAGDRONEALLY = "A friendly model that flies around."

WORTOX.DESCRIBE.BISHOPHEAD_BROKEN = "No more sparks."

WORTOX.DESCRIBE.COMPASS_KLAUS = "Oh! I know to what this is pointing to..."

WORTOX.DESCRIBE.WAGSTAFF_RADIO = "A little box that speaks to the air! Hyuyu!"

WORTOX.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "It will guide me where I wish to go.",
    COLD = "The trail's gone cold, I feel cajoled.",
    HOT = "Red hot! We're near the spot!",
    WARM = "Hey, hey, hey! We're on our way!",
    WARMER = "I have to boast, we're getting close!",
}

WORTOX.DESCRIBE.VAULT_DAGGER = "A stab, a stab, then stabs galore! What fun, what fun, and evermore!"
WORTOX.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "A little stab from afar!",
    "Fly, sharp friend, fly!",
}

WORTOX.DESCRIBE.VAULT_SPEAR = "A relic of forgotten days!"
WORTOX.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Torment!",
    "Dance upon my glaive, mortals!",
}

WORTOX.DESCRIBE.MONKEYQUEENCROWNHAT = "A crown for a queen with quite the peculiar reign!"

WORTOX.DESCRIBE.BALATRO_DECK = "Pick a card, any card! Oh, you won't like that one, hyuyu!"