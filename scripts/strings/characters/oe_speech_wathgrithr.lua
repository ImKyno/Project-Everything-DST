local _G         = GLOBAL
local STRINGS    = _G.STRINGS
local WATHGRITHR = STRINGS.CHARACTERS.WATHGRITHR

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WATHGRITHR = "A mighty hoard of teeth for a mighty weapon!",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WATHGRITHR = "A worthy companion! Just do not hinder my deeds!",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WATHGRITHR.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Valhalla shines eternal!",
    "By the light of the moon, you shall perish!",
}

WATHGRITHR.ANNOUNCE_BLEEDING_START = "A warrior's blood is spilled!"
WATHGRITHR.ANNOUNCE_BLEEDING_STOP = "The wound closes! Back to battle!"

WATHGRITHR.ANNOUNCE_HEMORRHAGE_START = "The wound runs deep! Valhalla calls to me!"
WATHGRITHR.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "I shall not fall to a mere wound!",
    "My blood feeds the battlefield!",
    "Bring me a healer, not a funeral pyre!",
}
WATHGRITHR.ANNOUNCE_HEMORRHAGE_STOP = "Valhalla must wait! I am mended!"

WATHGRITHR.ANNOUNCE_CAUTERIZED = "Healed by fire! You have my thanks, flame maiden!"

WATHGRITHR.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WATHGRITHR.DESCRIBE.SLINGSHOTAMMO_GOLD
WATHGRITHR.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WATHGRITHR.DESCRIBE.SLINGSHOTAMMO_GOLD
WATHGRITHR.DESCRIBE.SLINGSHOT_BAND_BEARGER = WATHGRITHR.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WATHGRITHR.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WATHGRITHR.DESCRIBE.SLINGSHOT_HANDLE_SILK
WATHGRITHR.DESCRIBE.WX78MODULE_MAXSTATS = WATHGRITHR.DESCRIBE.WX78MODULE_MAXHEALTH
WATHGRITHR.DESCRIBE.WX78MODULE_WATERPROOF = WATHGRITHR.DESCRIBE.WX78MODULE_MAXHEALTH
WATHGRITHR.DESCRIBE.WX78MODULE_SHADOWBOT = WATHGRITHR.DESCRIBE.WX78MODULE_MAXHEALTH
WATHGRITHR.DESCRIBE.WX78MODULE_LUNARBOT = WATHGRITHR.DESCRIBE.WX78MODULE_MAXHEALTH
WATHGRITHR.DESCRIBE.WX78MODULE_THIEF = WATHGRITHR.DESCRIBE.WX78MODULE_MAXHEALTH

WATHGRITHR.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "Boots worthy of a mighty hunt!"

WATHGRITHR.DESCRIBE.ACCESSORY_CATCUBE = "A noble cat!"

WATHGRITHR.DESCRIBE.ACCESSORY_LUCK_DICE = "Fate is decided in combat, not chance!"

WATHGRITHR.DESCRIBE.ACCESSORY_LUCK_CLOVER = "I trust steel, not leaves!"

WATHGRITHR.DESCRIBE.ACCESSORY_BLACK_ROSE = "Prickly and fury!"

WATHGRITHR.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "Forged in the fires of darkness!"

WATHGRITHR.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "I shall honor thy death by consuming it!"

WATHGRITHR.DESCRIBE.ACCESSORY_MINOTAURBOOK = "How can I learn from them if I can't read it?"

WATHGRITHR.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "Where are the ancient meat feasts?"

WATHGRITHR.DESCRIBE.ACCESSORY_BISHOPHEAD = "A thunderous weapon forged from a fallen foe!"

WATHGRITHR.DESCRIBE.ACCESSORY_MOON_PENDANT = "The moon's power shall guide me through battle!"

WATHGRITHR.DESCRIBE.ACCESSORY_REDRING = "The warmth of victory shall sustain me!"

WATHGRITHR.DESCRIBE.ACCESSORY_BLUERING = "The ring shall bear the burning wrath of the sun!"

WATHGRITHR.DESCRIBE.ACCESSORY_PURPLERING = "Let madness fuel my most devastating blows!"

WATHGRITHR.DESCRIBE.ACCESSORY_ORANGERING = "Let my hands work with the speed of a warrior!"

WATHGRITHR.DESCRIBE.ACCESSORY_YELLOWRING = "Frenesi!"

WATHGRITHR.DESCRIBE.ACCESSORY_GREENRING = "More spoils for the victorious!"

WATHGRITHR.DESCRIBE.ACCESSORY_BLACKRING = "A ring worthy of a conqueror!"

WATHGRITHR.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "The moon's grace shall shield me from death's embrace!"

WATHGRITHR.DESCRIBE.ACCESSORY_WAGDRONEALLY = "A device for commanding one's mechanical allies!"

WATHGRITHR.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "The blood of my foes shall sustain me!"

WATHGRITHR.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "This lacks the song of battle!",
    HALF = "Its edge sings of glorious combat!",
    SHARPENED = "An edge worthy of Valhalla!",
}
WATHGRITHR.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Let the stone sing with the edge of battle!"

WATHGRITHR.DESCRIBE.BLOWPIPE_RUINS = "A weapon forged from the horn of an ancient foe!"
WATHGRITHR.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "A thousand needles!",
    "Meet your glorious end!",
}

WATHGRITHR.DESCRIBE.BLOWPIPEAMMO_COMMON = "Darts for ranged combat!"
WATHGRITHR.DESCRIBE.BLOWPIPEAMMO_HEAVY = "Mighty projectile weaponry!"
WATHGRITHR.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "No armor shall withstand my wrath!"
WATHGRITHR.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A weapon capable of summoning a galeforce!"
WATHGRITHR.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Darts bearing the feathers of a mighty beast! They shall strike many foes!"

WATHGRITHR.DESCRIBE.FIRESTAFF_UPGRADED = "A flame fit to scorch the heavens!"
WATHGRITHR.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "Thorn to oblivion!",
    "Burn in the flames of Ragnarok!",
}

WATHGRITHR.DESCRIBE.ICESTAFF_UPGRADED = "Absolute zero!"
WATHGRITHR.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Frost and fury!",
    "Behold the fury of the frozen north!",
}

WATHGRITHR.DESCRIBE.FROZENSWORD = "A blade of glorious frost!"

WATHGRITHR.DESCRIBE.ABACUS = "'Tis not a weapon fit for a warrior!"

WATHGRITHR.DESCRIBE.ROCKYCLAW = "A claw from a powerful foe!"

WATHGRITHR.DESCRIBE.ROCKYGAUNTLET = "They'll never know what hit them!"

WATHGRITHR.DESCRIBE.DIVINGHAT = "A helm fit for battle beneath the waves!"

WATHGRITHR.DESCRIBE.BLACKGEM = "The Ragnarok's gem!"

WATHGRITHR.DESCRIBE.BLACKMOONEYE = "A dark eye to guide my journey!"

WATHGRITHR.DESCRIBE.BLACKAMULET = "It draws strength from the pain!"

WATHGRITHR.DESCRIBE.MAGIC_CANDLE = "The flame of darkness takes to the skies!"

WATHGRITHR.DESCRIBE.BOOK_BIRCHNUT = "A tome of powerful tree guardians!"

WATHGRITHR.DESCRIBE.BOOK_LOOTING = "The spoils of battle shall be mine!"

WATHGRITHR.DESCRIBE.BOOK_LUNARSTRIKE = "A divine beam to smite mine foes!"

WATHGRITHR.DESCRIBE.BIRCHNUTDRAKEALLY = "A little woodland warrior!"

WATHGRITHR.DESCRIBE.WAGDRONEALLY = "'Tis friend, no longer foe."

WATHGRITHR.DESCRIBE.BISHOPHEAD_BROKEN = "The fallen warrior's power has faded."

WATHGRITHR.DESCRIBE.COMPASS_KLAUS = "Will it find me another battle?"

WATHGRITHR.DESCRIBE.WAGSTAFF_RADIO = "The newsbringer!"

WATHGRITHR.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "A mechanical hunting hound. For the hunt.",
    COLD = "All is quiet.",
    HOT = "Sound the horns! We've arrived!",
    WARM = "We've got the scent!",
    WARMER = "The hound is excited. We're getting close.",
}

WATHGRITHR.DESCRIBE.VAULT_DAGGER = "A blade possessed by a warrior's fury!"
WATHGRITHR.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Fly, blade of battle!",
    "Pierce them with fury!",
}

WATHGRITHR.DESCRIBE.VAULT_SPEAR = "A weapon worthy of the greatest warriors!"
WATHGRITHR.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "I am the spear that pierces the heavens!",
    "Harness conviction!",
}

WATHGRITHR.DESCRIBE.MONKEYQUEENCROWNHAT = "A crown for a beastly queen."

WATHGRITHR.DESCRIBE.BALATRO_DECK = "Fate itself is mine to hurl!"