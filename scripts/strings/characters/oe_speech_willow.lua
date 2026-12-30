local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WILLOW  = STRINGS.CHARACTERS.WILLOW

-- Strings unique to this character.
local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WILLOW = "Now that's a lot of teeth to burn.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WILLOW = "You can tag along, just don't touch my fire!",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WILLOW.ANNOUNCE_CAUTERIZE =
{
    SELF =
    {
        "Ow, ow, ow! Totally worth it!",
        "See? Fire fixes everything!",
        "This is gonna leave a really cool scar!",
    },

    OTHER =
    {
        "Hold still! This is the fun part!",
        "It only stings for a second! Probably...",
        "Don't be such a baby, it's just a little fire!",
    },
}

WILLOW.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Let's light things up!",
    "Let the moon burn brighter!",
}

WILLOW.ANNOUNCE_BLEEDING_START = "Ow! I'm leaking!"
WILLOW.ANNOUNCE_BLEEDING_STOP = "Finally, it stopped dripping."

WILLOW.ANNOUNCE_HEMORRHAGE_START = "Ugh, it just won't stop bleeding!"
WILLOW.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Maybe I should burn it shut...",
    "I'm getting woozy here!",
    "Somebody get me a bandage already!",
}
WILLOW.ANNOUNCE_HEMORRHAGE_STOP = "Phew! All better, no fire needed."

WILLOW.ANNOUNCE_CAUTERIZED = "Thanks! Nobody burns it better than me. Well, me!"

WILLOW.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WILLOW.DESCRIBE.SLINGSHOTAMMO_GOLD
WILLOW.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WILLOW.DESCRIBE.SLINGSHOTAMMO_GOLD
WILLOW.DESCRIBE.SLINGSHOT_BAND_BEARGER = WILLOW.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WILLOW.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WILLOW.DESCRIBE.SLINGSHOT_HANDLE_SILK
WILLOW.DESCRIBE.WX78MODULE_MAXSTATS = WILLOW.DESCRIBE.WX78MODULE_MAXHEALTH
WILLOW.DESCRIBE.WX78MODULE_WATERPROOF = WILLOW.DESCRIBE.WX78MODULE_MAXHEALTH
WILLOW.DESCRIBE.WX78MODULE_SHADOWBOT = WILLOW.DESCRIBE.WX78MODULE_MAXHEALTH
WILLOW.DESCRIBE.WX78MODULE_LUNARBOT = WILLOW.DESCRIBE.WX78MODULE_MAXHEALTH
WILLOW.DESCRIBE.WX78MODULE_THIEF = WILLOW.DESCRIBE.WX78MODULE_MAXHEALTH

WILLOW.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "They'd burn nice."

WILLOW.DESCRIBE.ACCESSORY_CATCUBE = "At least this one isn't going to ask for more food."

WILLOW.DESCRIBE.ACCESSORY_LUCK_DICE = "Hope it starts fires."

WILLOW.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Luck is boring. Fire isn't."

WILLOW.DESCRIBE.ACCESSORY_BLACK_ROSE = "I want to burn it!"

WILLOW.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Now that's a candle I can get behind."

WILLOW.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Drinking monster blood? Bleh."

WILLOW.DESCRIBE.ACCESSORY_MINOTAURBOOK = "Old book, old wisdom. Hope it's worth the trouble."

WILLOW.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Mmm! I don't even care what it does to me."

WILLOW.DESCRIBE.ACCESSORY_BISHOPHEAD = "A real headbanger!"

WILLOW.DESCRIBE.ACCESSORY_MOON_PENDANT = "I wonder if it can make things burn brighter."

WILLOW.DESCRIBE.ACCESSORY_REDRING = "Finally, something that keeps me warm and rewards me for burning things."

WILLOW.DESCRIBE.ACCESSORY_BLUERING = "What a boring ring."

WILLOW.DESCRIBE.ACCESSORY_PURPLERING = "The crazier I get, the harder I hit!"

WILLOW.DESCRIBE.ACCESSORY_ORANGERING = "Faster work means more time for burning!"

WILLOW.DESCRIBE.ACCESSORY_YELLOWRING = "Burning frenzy!"

WILLOW.DESCRIBE.ACCESSORY_GREENRING = "Why settle for one when I can have two?"

WILLOW.DESCRIBE.ACCESSORY_BLACKRING = "A ring with some destructive potential."

WILLOW.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "Glittering, like a burning star!"

WILLOW.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Don't worry! I'm a professional, kinda."

WILLOW.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "A little blood keeps me going!"

WILLOW.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "This thing couldn't even cut butter.",
    HALF = "Ooh, getting nice and pointy!",
    SHARPENED = "Now THIS could start a fire!",
}
WILLOW.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Hehe! I love a little friction!"

WILLOW.DESCRIBE.BLOWPIPE_RUINS = "A blowpipe that spits something much hotter than fire."
WILLOW.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Let the flames guide my aim!",
    "Burning wind, carry my shot!",
}

WILLOW.DESCRIBE.BLOWPIPEAMMO_COMMON = "Normal darts for shooting things."
WILLOW.DESCRIBE.BLOWPIPEAMMO_HEAVY = "This one looks like it could really hurt."
WILLOW.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Nothing and no one gonna stop me now."
WILLOW.DESCRIBE.BLOWPIPEAMMO_MOOSE = "Fire would be much more fun, but I suppose a tornado will do."
WILLOW.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "A feathered dart that hits everyone like spreading fire? Nice."

WILLOW.DESCRIBE.FIRESTAFF_UPGRADED = "OH MY GOD! My dreams come true!"
WILLOW.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Let the world burn!",
    "Embrace the flames!",
}

WILLOW.DESCRIBE.ICESTAFF_UPGRADED = "That is BOOORING."
WILLOW.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Freeze, you jerks!",
    "Let's put this place on ice to burn later!",
}

WILLOW.DESCRIBE.FROZENSWORD = "Cold... but kinda cool."

WILLOW.DESCRIBE.ABACUS = "UGH. I hate mathematics."

WILLOW.DESCRIBE.ROCKYCLAW = "I bet this could crack some things open."

WILLOW.DESCRIBE.ROCKYGAUNTLET = "I'm doing this MY way."

WILLOW.DESCRIBE.DIVINGHAT = "Finally, a helmet that won't drown me."

WILLOW.DESCRIBE.BLACKGEM = "Now that's a gem with some bite."

WILLOW.DESCRIBE.BLACKMOONEYE = "Creepy little landmark."

WILLOW.DESCRIBE.BLACKAMULET = "The more it hurts, the harder I hit."

WILLOW.DESCRIBE.MAGIC_CANDLE = "It's floating! That's so cool and menacing!"

WILLOW.DESCRIBE.BOOK_BIRCHNUT = "A book about trees that fight for you? I'm listening."

WILLOW.DESCRIBE.BOOK_LOOTING = "More loot means more things to burn!"

WILLOW.DESCRIBE.BOOK_LUNARSTRIKE = "Finally, a book that knows how to make things explode!"

WILLOW.DESCRIBE.BIRCHNUTDRAKEALLY = "At least this one won't try to bite me."

WILLOW.DESCRIBE.WAGDRONEALLY = "Remember when these guys tried to shoot at us?"

WILLOW.DESCRIBE.BISHOPHEAD_BROKEN = "Looks like this one's been through a few explosions."

WILLOW.DESCRIBE.COMPASS_KLAUS = "Alright, find me a greater foe to burn."

WILLOW.DESCRIBE.WAGSTAFF_RADIO = "Listen and learn, the radio is on!"

WILLOW.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "It's full of electrical junk.",
    COLD = "It's making some kind of noise.",
    HOT = "Gah! Enough with the beeping!",
    WARM = "This thing is getting noisier.",
    WARMER = "Must be close!",
}

WILLOW.DESCRIBE.VAULT_DAGGER = "A dagger that fights back? That's pretty neat."
WILLOW.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Catch this!",
    "Time to get stabbed!",
}

WILLOW.DESCRIBE.VAULT_SPEAR = "This glaive is tremendous!"
WILLOW.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Burn in my wrath!",
    "I'll drive you into the ground!",
}

WILLOW.DESCRIBE.MONKEYQUEENCROWNHAT = "Great! This will teach those stupid creatures how to behave!"

WILLOW.DESCRIBE.BALATRO_DECK = "Paper burns real nice. Just saying."