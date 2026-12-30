local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WOODIE  = STRINGS.CHARACTERS.WOODIE

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WOODIE = "That's enough teeth to fill a whole hockey team.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WOODIE = "Welcome aboard, bud. Just stay outta trouble.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WOODIE.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Bring 'em down!",
    "The moon is rising!",
}

WOODIE.ANNOUNCE_BLEEDING_START = "That's a nasty cut, eh?"
WOODIE.ANNOUNCE_BLEEDING_STOP = "Bleeding's stopped. Just a scratch."

WOODIE.ANNOUNCE_HEMORRHAGE_START = "That one's deep. It ain't gonna close by itself!"
WOODIE.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "I'm dripping like a maple in spring!",
    "Lucy, I'm not feeling so good...",
    "Gotta get this wrapped up, eh?",
}
WOODIE.ANNOUNCE_HEMORRHAGE_STOP = "Good as new! Sorry for the mess."

WOODIE.ANNOUNCE_CAUTERIZED = "Yowch! Thanks, Willow. Just keep that away from my beard, eh?"

WOODIE.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WOODIE.DESCRIBE.SLINGSHOTAMMO_GOLD
WOODIE.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WOODIE.DESCRIBE.SLINGSHOTAMMO_GOLD
WOODIE.DESCRIBE.SLINGSHOT_BAND_BEARGER = WOODIE.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WOODIE.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WOODIE.DESCRIBE.SLINGSHOT_HANDLE_SILK
WOODIE.DESCRIBE.WX78MODULE_MAXSTATS = WOODIE.DESCRIBE.WX78MODULE_MAXHEALTH
WOODIE.DESCRIBE.WX78MODULE_WATERPROOF = WOODIE.DESCRIBE.WX78MODULE_MAXHEALTH
WOODIE.DESCRIBE.WX78MODULE_SHADOWBOT = WOODIE.DESCRIBE.WX78MODULE_MAXHEALTH
WOODIE.DESCRIBE.WX78MODULE_LUNARBOT = WOODIE.DESCRIBE.WX78MODULE_MAXHEALTH
WOODIE.DESCRIBE.WX78MODULE_THIEF = WOODIE.DESCRIBE.WX78MODULE_MAXHEALTH

WOODIE.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Now those are proper boots, eh?"

WOODIE.DESCRIBE.ACCESSORY_CATCUBE = "Look Lucy! It's a cat made of caramel."

WOODIE.DESCRIBE.ACCESSORY_LUCK_DICE = "Roll the dice, eh?"

WOODIE.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Could use a bit of luck."

WOODIE.DESCRIBE.ACCESSORY_BLACK_ROSE = "Not the kind of flower I would give to Lucile."

WOODIE.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "That candle is sinister."

WOODIE.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "That's a lot of blood for such a little cup."

WOODIE.DESCRIBE.ACCESSORY_MINOTAURBOOK = "That's a lotta old knowledge in one book."

WOODIE.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Tasty fruit, eh?"

WOODIE.DESCRIBE.ACCESSORY_BISHOPHEAD = "That's one shocking piece of scrap."

WOODIE.DESCRIBE.ACCESSORY_MOON_PENDANT = "The moon's got a few tricks up its sleeve, eh?"

WOODIE.DESCRIBE.ACCESSORY_REDRING = "A little warmth goes a long way out here."

WOODIE.DESCRIBE.ACCESSORY_BLUERING = "Gets colder every time you take somethin' down."

WOODIE.DESCRIBE.ACCESSORY_PURPLERING = "Don't reckon this thing's good for your head."

WOODIE.DESCRIBE.ACCESSORY_ORANGERING = "Now I can get more trees down before supper."

WOODIE.DESCRIBE.ACCESSORY_YELLOWRING = "Things are getting a little frantic."

WOODIE.DESCRIBE.ACCESSORY_GREENRING = "Can't say no to a little extra."

WOODIE.DESCRIBE.ACCESSORY_BLACKRING = "That's a pretty ominous piece of jewelry."

WOODIE.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "That little gem sure knows when to lend a hand."

WOODIE.DESCRIBE.ACCESSORY_WAGDRONEALLY = "That could be useful for air support."

WOODIE.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "That's one way to get your strength back."

WOODIE.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Could use a little more elbow grease.",
    HALF = "Now we're getting somewhere, eh?",
    SHARPENED = "Sharp enough to make Lucy jealous!",
}
WOODIE.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "There we go! Just needs a little elbow grease."

WOODIE.DESCRIBE.BLOWPIPE_RUINS = "Made from a horn. That's one way to put it to good use."
WOODIE.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Let's finish this!",
    "Let's give 'em the axe!",
}

WOODIE.DESCRIBE.BLOWPIPEAMMO_COMMON = "Just regular darts for shooting."
WOODIE.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Now that's gonna take a lotta lung!"
WOODIE.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "That oughta cut through the tough stuff."
WOODIE.DESCRIBE.BLOWPIPEAMMO_MOOSE = "That's one heck of a way to make the wind angry."
WOODIE.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "That's a lot of damage for something made outta nasty bird feathers."

WOODIE.DESCRIBE.FIRESTAFF_UPGRADED = "That's more fire than anyone needs."
WOODIE.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "You're gonna burn for this!",
    "Crumble apart!",
}

WOODIE.DESCRIBE.ICESTAFF_UPGRADED = "That's some powerful frost magic."
WOODIE.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Take a chill, eh?",
    "Winter's comin' down hard!",
}

WOODIE.DESCRIBE.FROZENSWORD = "Wouldn't mind using that in winter."

WOODIE.DESCRIBE.ABACUS = "Suppose it's handy if you're good with numbers."

WOODIE.DESCRIBE.ROCKYCLAW = "That's one hefty claw."

WOODIE.DESCRIBE.ROCKYGAUNTLET = "Let's get crackin'."

WOODIE.DESCRIBE.DIVINGHAT = "Hope it keeps the water out. And the fish in."

WOODIE.DESCRIBE.BLACKGEM = "That's one mean-looking rock."

WOODIE.DESCRIBE.BLACKMOONEYE = "Handy thing to mark where I've been."

WOODIE.DESCRIBE.BLACKAMULET = "Don't much like what this thing does to me."

WOODIE.DESCRIBE.MAGIC_CANDLE = "How does it floats?"

WOODIE.DESCRIBE.BOOK_BIRCHNUT = "I reckon the trees are finally fighting back!"

WOODIE.DESCRIBE.BOOK_LOOTING = "There's more to a fight than just winnin'."

WOODIE.DESCRIBE.BOOK_LUNARSTRIKE = "That's one way to bring down the moon."

WOODIE.DESCRIBE.BIRCHNUTDRAKEALLY = "Well, aren't you a friendly little tree?"

WOODIE.DESCRIBE.WAGDRONEALLY = "Let's keep an eye on it, Luce."

WOODIE.DESCRIBE.BISHOPHEAD_BROKEN = "Looks like it took one too many hits."

WOODIE.DESCRIBE.COMPASS_KLAUS = "Could help me find something."

WOODIE.DESCRIBE.WAGSTAFF_RADIO = "Luce, isn't that the radio we used to have at the cabin?"

WOODIE.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "I wonder if it gets the hockey game.",
    COLD = "It's really fuzzy from here.",
    HOT = "Loud and clear! Something's near!",
    WARM = "I think I'm getting closer.",
    WARMER = "Woah, careful there, bud.",
}

WOODIE.DESCRIBE.VAULT_DAGGER = "That thing's got a mind of its own, eh?"
WOODIE.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Heads up!",
    "Take a little poke!",
}

WOODIE.DESCRIBE.VAULT_SPEAR = "There's a lot of history behind this thing."
WOODIE.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Take this, you lumbering brute!",
    "I'll put you six feet under!",
}

WOODIE.DESCRIBE.MONKEYQUEENCROWNHAT = "Well, ain't that a fancy bit of headwear."

WOODIE.DESCRIBE.BALATRO_DECK = "Never thought I'd see trees get even like this, eh?"