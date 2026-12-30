local _G      = GLOBAL
local STRINGS = _G.STRINGS
local WENDY   = STRINGS.CHARACTERS.WENDY

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WENDY = "It seems death has no shortage of teeth.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WENDY = "Don't expect me to keep you safe.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WENDY.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Your fate is sealed!",
    "Decided by destiny.",
}

WENDY.ANNOUNCE_BLEEDING_START = "How red it is against the grey."
WENDY.ANNOUNCE_BLEEDING_STOP = "It stopped... for now."

WENDY.ANNOUNCE_HEMORRHAGE_START = "My life trickles away, drop by drop."
WENDY.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Soon I will be as pale as you, Abigail.",
    "The cold is creeping in...",
    "Is this how it felt for you, sister?",
}
WENDY.ANNOUNCE_HEMORRHAGE_STOP = "I suppose I'm to linger a little longer."

WENDY.ANNOUNCE_CAUTERIZED = "The flame hurt less than the wound. Thank you, Willow."

WENDY.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WENDY.DESCRIBE.SLINGSHOTAMMO_GOLD
WENDY.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WENDY.DESCRIBE.SLINGSHOTAMMO_GOLD
WENDY.DESCRIBE.SLINGSHOT_BAND_BEARGER = WENDY.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WENDY.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WENDY.DESCRIBE.SLINGSHOT_HANDLE_SILK
WENDY.DESCRIBE.WX78MODULE_MAXSTATS = WENDY.DESCRIBE.WX78MODULE_MAXHEALTH
WENDY.DESCRIBE.WX78MODULE_WATERPROOF = WENDY.DESCRIBE.WX78MODULE_MAXHEALTH
WENDY.DESCRIBE.WX78MODULE_SHADOWBOT = WENDY.DESCRIBE.WX78MODULE_MAXHEALTH
WENDY.DESCRIBE.WX78MODULE_LUNARBOT = WENDY.DESCRIBE.WX78MODULE_MAXHEALTH
WENDY.DESCRIBE.WX78MODULE_THIEF = WENDY.DESCRIBE.WX78MODULE_MAXHEALTH

WENDY.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Wetness will make these shiny, unlike my soul."

WENDY.DESCRIBE.ACCESSORY_CATCUBE = "I admit... it is a bit cute."

WENDY.DESCRIBE.ACCESSORY_LUCK_DICE = "Luck is just delayed tragedy."

WENDY.DESCRIBE.ACCESSORY_LUCK_CLOVER = "Hope in fragile form."

WENDY.DESCRIBE.ACCESSORY_BLACK_ROSE = "This is such a nice flower."

WENDY.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "It carries a little piece of darkness with it."

WENDY.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "The blood of a fallen guardian, still granting strength."

WENDY.DESCRIBE.ACCESSORY_MINOTAURBOOK = "The wisdom of the dead often comes at the expense of the living."

WENDY.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Such a delightful taste, for such a dreadful price."

WENDY.DESCRIBE.ACCESSORY_BISHOPHEAD = "A severed head that still has a spark of life."

WENDY.DESCRIBE.ACCESSORY_MOON_PENDANT = "The moon waxes and wanes, as does all life."

WENDY.DESCRIBE.ACCESSORY_REDRING = "It draws warmth from the life of others."

WENDY.DESCRIBE.ACCESSORY_BLUERING = "The ring bears the pain of the heat."

WENDY.DESCRIBE.ACCESSORY_PURPLERING = "Perhaps madness is simply another kind of strength."

WENDY.DESCRIBE.ACCESSORY_ORANGERING = "Even the dullest tasks can be finished in a flash."

WENDY.DESCRIBE.ACCESSORY_YELLOWRING = "A frenzy of violence, neatly contained in a ring."

WENDY.DESCRIBE.ACCESSORY_GREENRING = "Greed has a way of rewarding itself."

WENDY.DESCRIBE.ACCESSORY_BLACKRING = "A symbol of power over those who stand in your way."

WENDY.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "Even when death draws near, the moon grants a reprieve."

WENDY.DESCRIBE.ACCESSORY_WAGDRONEALLY = "To take control of something is to make it yours."

WENDY.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "It feeds on the lives of others."

WENDY.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "A dull edge for a dull existence.",
    HALF = "It is almost ready to meet its purpose.",
    SHARPENED = "Even death shall find this edge sharp.",
}
WENDY.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Even the sharpest things must endure suffering."

WENDY.DESCRIBE.BLOWPIPE_RUINS = "It carries the breath of something long dead."
WENDY.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "There is nowhere left to hide.",
    "Death will find you!",
}

WENDY.DESCRIBE.BLOWPIPEAMMO_COMMON = "Ordinary darts, meant to be shot at someone."
WENDY.DESCRIBE.BLOWPIPEAMMO_HEAVY = "A little more pain never hurt anyone."
WENDY.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Even the strongest defenses will fall."
WENDY.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A storm trapped inside a prison."
WENDY.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Feathers from a creature of death. How fitting."

WENDY.DESCRIBE.FIRESTAFF_UPGRADED = "A weapon of mass destruction."
WENDY.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Written in the stars!",
    "Fate is upon you!",
}

WENDY.DESCRIBE.ICESTAFF_UPGRADED = "Perhaps I should lock myself inside the cold ice."
WENDY.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Let the cold embrace you.",
    "Sleep beneath the frozen veil.",
}

WENDY.DESCRIBE.FROZENSWORD = "A blade as cold as the grave."

WENDY.DESCRIBE.ABACUS = "A quaint tool for quiet calculations."

WENDY.DESCRIBE.ROCKYCLAW = "A claw torn from its former owner."

WENDY.DESCRIBE.ROCKYGAUNTLET = "It's so heavy..."

WENDY.DESCRIBE.DIVINGHAT = "A veil between the living and the drowned."

WENDY.DESCRIBE.BLACKGEM = "There is something angry trapped inside."

WENDY.DESCRIBE.BLACKMOONEYE = "A mark to guide my way home."

WENDY.DESCRIBE.BLACKAMULET = "It seems to thrive on suffering."

WENDY.DESCRIBE.MAGIC_CANDLE = "Even the dead don't float so quietly."

WENDY.DESCRIBE.BOOK_BIRCHNUT = "Even trees have something worth protecting."

WENDY.DESCRIBE.BOOK_LOOTING = "Even death has its rewards, it seems."

WENDY.DESCRIBE.BOOK_LUNARSTRIKE = "A celestial light to deliver a most terrible fate."

WENDY.DESCRIBE.BISHOPHEAD_BROKEN = "A lifeless head, stripped of its former power."

WENDY.DESCRIBE.BIRCHNUTDRAKEALLY = "Even something so dreadful can find companionship."

WENDY.DESCRIBE.WAGDRONEALLY = "It kind of lost its spark."

WENDY.DESCRIBE.COMPASS_KLAUS = "Can it find happiness?"

WENDY.DESCRIBE.WAGSTAFF_RADIO = "A broadcast from somewhere far, far away."

WENDY.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "It is forever seeking its lost half.",
    COLD = "The source is distant.",
    HOT = "Something wicked is here!",
    WARM = "The wickedness draws closer.",
    WARMER = "It is very close now.",
}

WENDY.DESCRIBE.VAULT_DAGGER = "A blade possessed by something that knows only violence."
WENDY.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Go forth and bring despair.",
    "A little more death for the world.",
}

WENDY.DESCRIBE.VAULT_SPEAR = "A war relic from an age long buried."
WENDY.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Tremble!",
    "Let death claim you!",
}

WENDY.DESCRIBE.MONKEYQUEENCROWNHAT = "Royal attire."

WENDY.DESCRIBE.BALATRO_DECK = "Every hand I'm dealt ends the same way."