local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WEBBER  = STRINGS.CHARACTERS.WEBBER

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WEBBER = "We can fit so many dog teeth in it now!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WEBBER = "Just don't get us into trouble, okay?",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WEBBER.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Let's give them something to remember!",
    "Moonlight strike!",
}

WEBBER.ANNOUNCE_BLEEDING_START = "Ouch! We're bleeding!"
WEBBER.ANNOUNCE_BLEEDING_STOP = "It stopped! We were very brave."

WEBBER.ANNOUNCE_HEMORRHAGE_START = "It won't stop! We don't like this!"
WEBBER.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "We feel all dizzy...",
    "Our fur is getting all sticky...",
    "Can somebody help us, please?",
}
WEBBER.ANNOUNCE_HEMORRHAGE_STOP = "All better! Thank you, medicine!"

WEBBER.ANNOUNCE_CAUTERIZED = "Ouch, hot! But thank you for helping us, Willow!"

WEBBER.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WEBBER.DESCRIBE.SLINGSHOTAMMO_GOLD
WEBBER.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WEBBER.DESCRIBE.SLINGSHOTAMMO_GOLD
WEBBER.DESCRIBE.SLINGSHOT_BAND_BEARGER = WEBBER.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WEBBER.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WEBBER.DESCRIBE.SLINGSHOT_HANDLE_SILK
WEBBER.DESCRIBE.WX78MODULE_MAXSTATS = WEBBER.DESCRIBE.WX78MODULE_MAXHEALTH
WEBBER.DESCRIBE.WX78MODULE_WATERPROOF = WEBBER.DESCRIBE.WX78MODULE_MAXHEALTH
WEBBER.DESCRIBE.WX78MODULE_SHADOWBOT = WEBBER.DESCRIBE.WX78MODULE_MAXHEALTH
WEBBER.DESCRIBE.WX78MODULE_LUNARBOT = WEBBER.DESCRIBE.WX78MODULE_MAXHEALTH
WEBBER.DESCRIBE.WX78MODULE_THIEF = WEBBER.DESCRIBE.WX78MODULE_MAXHEALTH

WEBBER.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "They're big! We like them!"

WEBBER.DESCRIBE.ACCESSORY_CATCUBE = "Obri... obrigato!"

WEBBER.DESCRIBE.ACCESSORY_LUCK_DICE = "Rolling is fun!"

WEBBER.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Lucky leaf for us!"

WEBBER.DESCRIBE.ACCESSORY_BLACK_ROSE = "Bad omen!"

WEBBER.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Oooh! Spooky!"

WEBBER.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "Ew! It's kinda scary."

WEBBER.DESCRIBE.ACCESSORY_MINOTAURBOOK = "We don't understand what's written."

WEBBER.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "It's so yummy! We want more!"

WEBBER.DESCRIBE.ACCESSORY_BISHOPHEAD = "It still works!"

WEBBER.DESCRIBE.ACCESSORY_MOON_PENDANT = "The moon gives it different powers! That's so cool!"

WEBBER.DESCRIBE.ACCESSORY_REDRING = "It gets warmer when we win!"

WEBBER.DESCRIBE.ACCESSORY_BLUERING = "It takes the hot ouchies for us!"

WEBBER.DESCRIBE.ACCESSORY_PURPLERING = "It gets stronger as we fall."

WEBBER.DESCRIBE.ACCESSORY_ORANGERING = "We can finish our chores faster and go play!"

WEBBER.DESCRIBE.ACCESSORY_YELLOWRING = "It feels so fast!"

WEBBER.DESCRIBE.ACCESSORY_GREENRING = "Sometimes we get extra stuff! That's lucky!"

WEBBER.DESCRIBE.ACCESSORY_BLACKRING = "It's kinda scary... but very powerful!"

WEBBER.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "It glows all pretty when we're in danger!"

WEBBER.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Wonder if we can control the flying machine with this controller."

WEBBER.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Eww... it's all soaked up!"

WEBBER.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "It needs more sharpening!",
    HALF = "Ooh! It's getting really sharp!",
    SHARPENED = "All sharpened!",
}
WEBBER.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Scritch scratch! That's how you make it sharp!"

WEBBER.DESCRIBE.BLOWPIPE_RUINS = "A spooky old pipe that shoots darts!" 
WEBBER.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "You'll never escape us!",
    "Let's swarm them!",
}

WEBBER.DESCRIBE.BLOWPIPEAMMO_COMMON = "They're little darts you shoot!"
WEBBER.DESCRIBE.BLOWPIPEAMMO_HEAVY = "This one hurts even more."
WEBBER.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Whoa! Such power in such tiny dart!"
WEBBER.DESCRIBE.BLOWPIPEAMMO_MOOSE = "The little tornado goes around and around..."
WEBBER.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "They're like little flying feathers! And they hurt!"

WEBBER.DESCRIBE.FIRESTAFF_UPGRADED = "This fire is way too big!"
WEBBER.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "There's no other way!",
    "We are beyond mercy!",
}

WEBBER.DESCRIBE.ICESTAFF_UPGRADED = "Brrr! It's super cold!"
WEBBER.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Freeze them all!",
    "Let's make a snow day!",
}

WEBBER.DESCRIBE.FROZENSWORD = "A super cold sword!"

WEBBER.DESCRIBE.ABACUS = "We were never good at math..."

WEBBER.DESCRIBE.ROCKYCLAW = "It's really heavy!"

WEBBER.DESCRIBE.ROCKYGAUNTLET = "They are heavy!"

WEBBER.DESCRIBE.DIVINGHAT = "We can go underwater with this!"

WEBBER.DESCRIBE.BLACKGEM = "It's a little scary, but kinda cool!"

WEBBER.DESCRIBE.BLACKMOONEYE = "Now we can find our way back!"

WEBBER.DESCRIBE.BLACKAMULET = "It gets scarier when we're hurt!"

WEBBER.DESCRIBE.MAGIC_CANDLE = "Umm... candles are not supposed to fly, right?"

WEBBER.DESCRIBE.BOOK_BIRCHNUT = "We think the trees like having something to do!"

WEBBER.DESCRIBE.BOOK_LOOTING = "We can get even more goodies from monsters!"

WEBBER.DESCRIBE.BOOK_LUNARSTRIKE = "Wow! It can make the moon shoot lasers!"

WEBBER.DESCRIBE.BIRCHNUTDRAKEALLY = "We have a new friend! Can we keep it?"

WEBBER.DESCRIBE.WAGDRONEALLY = "We love how it flies around us!"

WEBBER.DESCRIBE.BISHOPHEAD_BROKEN = "Oh no! It's all busted up!"

WEBBER.DESCRIBE.COMPASS_KLAUS = "We're gonna be great in a hunt!"

WEBBER.DESCRIBE.WAGSTAFF_RADIO = "We wonder who's talking."

WEBBER.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "Lead and we shall follow.",
    COLD = "Nothing nearby.",
    HOT = "We are close!",
    WARM = "Going the right way.",
    WARMER = "Something must be near.",
}

WEBBER.DESCRIBE.VAULT_DAGGER = "It keeps moving even when we let go!"
WEBBER.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Incoming!",
    "Let's see you dodge this!",
}

WEBBER.DESCRIBE.VAULT_SPEAR = "It must have belonged to a very powerful warrior a long, long time ago."
WEBBER.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "This one's for all of us!",
    "Get ready for a world of hurt!"
}

WEBBER.DESCRIBE.MONKEYQUEENCROWNHAT = "We think the queen would like us to wear this!"

WEBBER.DESCRIBE.BALATRO_DECK = "Do we have any eights? Go fish! ...Ouch!"