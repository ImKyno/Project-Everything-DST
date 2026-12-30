local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WURT    = STRINGS.CHARACTERS.WURT

-- Strings unique to this character.
WURT.ANNOUNCE_READ_BOOK =
{
    BOOK_BIRCHNUT = "Glurgh... forest is boring, no adventures there!",
    BOOK_LOOTING = "Ooo! Many treasures!",
    BOOK_LUNARSTRIKE = "Flurrghh... no nice stories about moon!",
}

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WURT = "So many teeth in there, florp!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WURT = "You can come with, florp!",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WURT.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Ka-boom!!",
    "Boooom!",
}

WURT.ANNOUNCE_BLEEDING_START = "GLORP!! Scales got cut!"
WURT.ANNOUNCE_BLEEDING_STOP = "No more bleeding, florp!"

WURT.ANNOUNCE_HEMORRHAGE_START = "Won't stop bleeding, glurgh..."
WURT.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Feel all dizzy, florp...",
    "Me need help! Now!",
    "Leaking more than swamp, florp...",
}
WURT.ANNOUNCE_HEMORRHAGE_STOP = "All better, florp!"

WURT.ANNOUNCE_CAUTERIZED = "Hot, hot, florp! Thank you, fire lady!"

WURT.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WURT.DESCRIBE.SLINGSHOTAMMO_GOLD
WURT.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WURT.DESCRIBE.SLINGSHOTAMMO_GOLD
WURT.DESCRIBE.SLINGSHOT_BAND_BEARGER = WURT.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WURT.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WURT.DESCRIBE.SLINGSHOT_HANDLE_SILK
WURT.DESCRIBE.WX78MODULE_MAXSTATS = WURT.DESCRIBE.WX78MODULE_MAXHEALTH
WURT.DESCRIBE.WX78MODULE_WATERPROOF = WURT.DESCRIBE.WX78MODULE_MAXHEALTH
WURT.DESCRIBE.WX78MODULE_SHADOWBOT = WURT.DESCRIBE.WX78MODULE_MAXHEALTH
WURT.DESCRIBE.WX78MODULE_LUNARBOT = WURT.DESCRIBE.WX78MODULE_MAXHEALTH
WURT.DESCRIBE.WX78MODULE_THIEF = WURT.DESCRIBE.WX78MODULE_MAXHEALTH

WURT.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Boot for rain, yay!"

WURT.DESCRIBE.ACCESSORY_CATCUBE = "Looks tasty, but won't eat it, florp."

WURT.DESCRIBE.ACCESSORY_LUCK_DICE = "Roll, roll!"

WURT.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Lucky plant, flort."

WURT.DESCRIBE.ACCESSORY_BLACK_ROSE = "Scary, florp."

WURT.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Is scary little lamp, florp."

WURT.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Glurrgh..."

WURT.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Flurghh... wanna know how is the story!"

WURT.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Yum! Want more of it!"

WURT.DESCRIBE.ACCESSORY_BISHOPHEAD = "Metalfolk head goes boom, glorp!"

WURT.DESCRIBE.ACCESSORY_MOON_PENDANT = "Glowy and magical, florp!"

WURT.DESCRIBE.ACCESSORY_REDRING = "Ring make me warm. Good!"

WURT.DESCRIBE.ACCESSORY_BLUERING = "It cold to touch, florp."

WURT.DESCRIBE.ACCESSORY_PURPLERING = "It make me crazy!!"

WURT.DESCRIBE.ACCESSORY_ORANGERING = "Finish work quick, glorp."

WURT.DESCRIBE.ACCESSORY_YELLOWRING = "Attack fast! Very fast!"

WURT.DESCRIBE.ACCESSORY_GREENRING = "Gives more goodies!"

WURT.DESCRIBE.ACCESSORY_BLACKRING = "Ring make big bonk!"

WURT.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "Pretty rock protects me, florp."

WURT.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Weird metal thing, florp."

WURT.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Yuck!"

WURT.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Not pointy enough, florp.",
    HALF = "Getting sharp!",
    SHARPENED = "Sharpest rock in swamp!!",
}
WURT.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "*Scrape* Make it sharp, florp!"

WURT.DESCRIBE.BLOWPIPE_RUINS = "Shoots many pokey things at once, florp!"
WURT.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Gonna get poked!!",
    "Take this!!",
}

WURT.DESCRIBE.BLOWPIPEAMMO_COMMON = "Is sharp, florp."
WURT.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Big ptooey, florp."
WURT.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Hits harder than other darts, flort."
WURT.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Tiny storm dart! Me no like being sucked up."
WURT.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Poke lots of bad guys!"

WURT.DESCRIBE.FIRESTAFF_UPGRADED = "Scorchy stick, florp."
WURT.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Burn everything!",
    "Biiig fire coming!!",
}

WURT.DESCRIBE.ICESTAFF_UPGRADED = "Frosty stick, florp."
WURT.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Me freezes everything!!",
    "Ice blast, GO!!",
}

WURT.DESCRIBE.FROZENSWORD = "Shiny cold stab, glorp."

WURT.DESCRIBE.ABACUS = "Glurgh... me not know how bead thing works!"

WURT.DESCRIBE.ROCKYCLAW = "Big claw!"

WURT.DESCRIBE.ROCKYGAUNTLET = "Is big hands of hurt, florp."

WURT.DESCRIBE.DIVINGHAT = "Water head thing, florp."

WURT.DESCRIBE.BLACKGEM = "It scary but also pretty."

WURT.DESCRIBE.BLACKMOONEYE = "Eye shows the way, florp."

WURT.DESCRIBE.BLACKAMULET = "It hurts! GLORP!!"

WURT.DESCRIBE.MAGIC_CANDLE = "GLORP! It flying!!!"

WURT.DESCRIBE.BOOK_BIRCHNUT = "Not very strong like Mermfolk, florp."

WURT.DESCRIBE.BOOK_LOOTING = "Take goodies from piggies? Gimme!"

WURT.DESCRIBE.BOOK_LUNARSTRIKE = "Zap the bad things, florp!"

WURT.DESCRIBE.BIRCHNUTDRAKEALLY = "Tree friend! Not scary anymore, florp!"

WURT.DESCRIBE.WAGDRONEALLY = "Be nice! Glurgh."

WURT.DESCRIBE.BISHOPHEAD_BROKEN = "Piece from metalfolk."

WURT.DESCRIBE.COMPASS_KLAUS = "Find things faster, florp."

WURT.DESCRIBE.WAGSTAFF_RADIO = "Hello?? Someone there? I swear it was talking, florp!"

WURT.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "What this weird box thingy?",
    COLD = "Not making much noise now, florp.",
    HOT = "It yelling at me!!",
    WARM = "Noises getting louder.",
    WARMER = "More louder!",
}

WURT.DESCRIBE.VAULT_DAGGER = "Scary! It keeps poking, florp!"
WURT.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Take this, florp!",
    "Will not miss!",
}

WURT.DESCRIBE.VAULT_SPEAR = "Ooo! Mermfolk warriors would like it!"
WURT.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Get smashed!!",
    "Sorry!!",
}

WURT.DESCRIBE.MONKEYQUEENCROWNHAT = "Ooo! Very shiny crown!"

WURT.DESCRIBE.BALATRO_DECK = "Pointy picture papers, florp!"