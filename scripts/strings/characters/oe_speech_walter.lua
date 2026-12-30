local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WALTER  = STRINGS.CHARACTERS.WALTER

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WALTER = "That's enough teeth for ages!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WALTER = "A new scout! Just remember to follow orders, got it?",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WALTER.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Let's make this one count!",
    "Let's see if you can dodge this!",
}

WALTER.ANNOUNCE_BLEEDING_START = "I'm bleeding! Don't panic, I know first aid!"
WALTER.ANNOUNCE_BLEEDING_STOP = "The bleeding stopped, just like in the handbook!"

WALTER.ANNOUNCE_HEMORRHAGE_START = "This is serious! I need a real treatment!"
WALTER.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Don't worry, Woby... I'll be fine... I think.",
    "Page twelve: apply a bandage. I need a bandage!",
    "I'm starting to feel dizzy...",
}
WALTER.ANNOUNCE_HEMORRHAGE_STOP = "First aid badge, here I come!"

WALTER.ANNOUNCE_CAUTERIZED = "Ow! That's not in the handbook, but thanks, Willow!"

WALTER.DESCRIBE.SLINGSHOTAMMO_EXECUTE = "There's no coming back from this one."
WALTER.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = "It's like having a guardian angel!"
WALTER.DESCRIBE.SLINGSHOT_BAND_BEARGER = "Fluffy and comfortable!"
WALTER.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = "A grip of scorching precision!"
WALTER.DESCRIBE.WX78MODULE_MAXSTATS = WALTER.DESCRIBE.WX78MODULE_MAXHEALTH
WALTER.DESCRIBE.WX78MODULE_WATERPROOF = WALTER.DESCRIBE.WX78MODULE_MAXHEALTH
WALTER.DESCRIBE.WX78MODULE_SHADOWBOT = WALTER.DESCRIBE.WX78MODULE_MAXHEALTH
WALTER.DESCRIBE.WX78MODULE_LUNARBOT = WALTER.DESCRIBE.WX78MODULE_MAXHEALTH
WALTER.DESCRIBE.WX78MODULE_THIEF = WALTER.DESCRIBE.WX78MODULE_MAXHEALTH

WALTER.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Perfect for a rugged adventure!"

WALTER.DESCRIBE.ACCESSORY_CATCUBE = "Don't worry, Woby! You're still the best!"

WALTER.DESCRIBE.ACCESSORY_LUCK_DICE = "Every scout needs a bit of luck!"

WALTER.DESCRIBE.ACCESSORY_LUCK_CLOVER = "A good luck charm!"

WALTER.DESCRIBE.ACCESSORY_BLACK_ROSE = "I've never seen that kind of rose before!"

WALTER.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "This candle is definitely not normal."

WALTER.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "That's a pretty unusual canteen."

WALTER.DESCRIBE.ACCESSORY_MINOTAURBOOK = "There's gotta be some incredible stories in a book this old!"

WALTER.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "That looks like the tastiest fruit I've ever seen!"

WALTER.DESCRIBE.ACCESSORY_BISHOPHEAD = "A Bishop's head that packs quite a punch!"

WALTER.DESCRIBE.ACCESSORY_MOON_PENDANT = "I wonder what happens when the moon changes shape!"

WALTER.DESCRIBE.ACCESSORY_REDRING = "A little extra warmth is always handy in winter."

WALTER.DESCRIBE.ACCESSORY_BLUERING = "It keeps the heat from hurting! That's pretty neat."

WALTER.DESCRIBE.ACCESSORY_PURPLERING = "I'll go insane if I keep using that ring."

WALTER.DESCRIBE.ACCESSORY_ORANGERING = "With this, I can finish my tasks in record time!"

WALTER.DESCRIBE.ACCESSORY_YELLOWRING = "It really gets me moving!"

WALTER.DESCRIBE.ACCESSORY_GREENRING = "You never know when a little extra might come in handy!"

WALTER.DESCRIBE.ACCESSORY_BLACKRING = "That looks like it could clear out a whole crowd!"

WALTER.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A lifesaver that only shines when you're in real trouble!"

WALTER.DESCRIBE.ACCESSORY_WAGDRONEALLY = "Impressive engineering!"

WALTER.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Those gauntlets are menacing!"

WALTER.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "Needs a little more sharpening!",
    HALF = "Looking good! Almost ready for action!",
    SHARPENED = "Now that's a real survival tool!",
}
WALTER.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "A good edge can make all the difference out here!"

WALTER.DESCRIBE.BLOWPIPE_RUINS = "Hey, my slingshot can do that too!"
WALTER.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Try to dodge these!",
    "Bullseye!",
}

WALTER.DESCRIBE.BLOWPIPEAMMO_COMMON = "I still prefer my slingshot and pebbles."
WALTER.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Still not as good as my slingshot, but it packs a punch!"
WALTER.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "It punches right through their defenses!"
WALTER.DESCRIBE.BLOWPIPEAMMO_MOOSE = "I like having my very own tornado."
WALTER.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Malbatross feathers make great projectiles! Just don't ask me how I know."

WALTER.DESCRIBE.FIRESTAFF_UPGRADED = "That's one hot piece of gear!"
WALTER.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Brace yourself, this is going to hurt!",
    "Think you can get away?",
}

WALTER.DESCRIBE.ICESTAFF_UPGRADED = "Are you feeling the cold too, Woby?"
WALTER.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Let's give them a real cold snap!",
    "Let's see how far this freezing blast reaches!",
}

WALTER.DESCRIBE.FROZENSWORD = "Its blade is covered in thin sharp ice spikes!"

WALTER.DESCRIBE.ABACUS = "I'll stay with paper and pencil..."

WALTER.DESCRIBE.ROCKYCLAW = "That thing could really give you a pinch!"

WALTER.DESCRIBE.ROCKYGAUNTLET = "If you hit a wall, hit it hard!"

WALTER.DESCRIBE.DIVINGHAT = "I bet there are all kinds of things hiding down there!"

WALTER.DESCRIBE.BLACKGEM = "Looks like this one is made for fighting!"

WALTER.DESCRIBE.BLACKMOONEYE = "A good scout always marks the trail!"

WALTER.DESCRIBE.BLACKAMULET = "The worse you're doing, the better it works!"

WALTER.DESCRIBE.MAGIC_CANDLE = "A magic floating candle! The legends are true!"

WALTER.DESCRIBE.BOOK_BIRCHNUT = "The forest's patrol is on duty!"

WALTER.DESCRIBE.BOOK_LOOTING = "A good scout never leaves useful supplies behind!"

WALTER.DESCRIBE.BOOK_LUNARSTRIKE = "A lunar laser!"

WALTER.DESCRIBE.BIRCHNUTDRAKEALLY = "Hey, Woby! Look! A friendly tree monster!"

WALTER.DESCRIBE.WAGDRONEALLY = "Looks safe enough."

WALTER.DESCRIBE.BISHOPHEAD_BROKEN = "Looks like this old thing needs a little fixing."

WALTER.DESCRIBE.COMPASS_KLAUS = "It appears to be pointing to something ominous."

WALTER.DESCRIBE.WAGSTAFF_RADIO = "I've seen this radio before! Can't remember where exactly..."

WALTER.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "I hope the radio helps me find something cool!",
    COLD = "Getting colder... must've taken a wrong turn.",
    HOT = "We're hot on the trail, Woby!",
    WARM = "Getting warm...",
    WARMER = "Warmer...",
}

WALTER.DESCRIBE.VAULT_DAGGER = "I wonder if it can hit a target from all the way over there!"
WALTER.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Bullseye!",
    "Coming through!",
}

WALTER.DESCRIBE.VAULT_SPEAR = "Imagine the battles this thing must have witnessed throughout the ages!"
WALTER.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "I won't back off!",
    "This one's gonna hurt!",
}

WALTER.DESCRIBE.MONKEYQUEENCROWNHAT = "I wonder if there's a royal monkey scout troop."

WALTER.DESCRIBE.BALATRO_DECK = "Woby always knows when I'm bluffing."