local _G           = GLOBAL
local STRINGS      = _G.STRINGS
local WICKERBOTTOM = STRINGS.CHARACTERS.WICKERBOTTOM

-- Strings unique to this character.
WICKERBOTTOM.ACTIONFAIL.READ.TOOMANYDRAKES = "That would be a rather excessive amount of birchnutters, dear."
WICKERBOTTOM.ACTIONFAIL.READ.LOOTINGNOTARGETS = "There are no suitable creatures nearby to plunder."
WICKERBOTTOM.ACTIONFAIL.READ.LUNARSTRIKENOMOON = "The moon's energy rays can't reach this subterranean location."
WICKERBOTTOM.ACTIONFAIL.READ.LUNARSTRIKENOTARGETS = "There are no suitable targets for a lunar strike."

local HOUNDSTOOTH_BLOWPIPE_UPGRADED =
{
    WICKERBOTTOM = "Its ammunition capacity has been considerably increased.",
}

_G.OESetItemsDescribeMultiStrings("HOUNDSTOOTH_BLOWPIPE", { key = "UPGRADED", strings = HOUNDSTOOTH_BLOWPIPE_UPGRADED })

local POWDER_MONKEY_FRIENDLY =
{
    WICKERBOTTOM = "An agreeable companion, provided it does not disturb my work.",
}

_G.OESetItemsDescribeMultiStrings("POWDER_MONKEY", { key = "FRIENDLY", strings = POWDER_MONKEY_FRIENDLY })

WICKERBOTTOM.ANNOUNCE_HOUNDSTOOTH_BLOWPIPE_ULTIMATE =
{
    "Let's see how you fare against this.",
    "Observe the apex of my arsenal.",
}

WICKERBOTTOM.ANNOUNCE_BLEEDING_START = "Oh dear, I've been lacerated."
WICKERBOTTOM.ANNOUNCE_BLEEDING_STOP = "The blood has clotted nicely."

WICKERBOTTOM.ANNOUNCE_HEMORRHAGE_START = "This is a hemorrhage! It requires immediate treatment!"
WICKERBOTTOM.ANNOUNCE_HEMORRHAGE_LOOP =
{
    "Blood loss leads to dizziness, and I am rather dizzy.",
    "I must apply a salve or a poultice at once.",
    "This wound will not clot by itself, dear.",
}
WICKERBOTTOM.ANNOUNCE_HEMORRHAGE_STOP = "There. Proper treatment makes all the difference."

WICKERBOTTOM.ANNOUNCE_CAUTERIZED = "Cauterization! Thank you, dear."

WICKERBOTTOM.DESCRIBE.SLINGSHOTAMMO_EXECUTE = WICKERBOTTOM.DESCRIBE.SLINGSHOTAMMO_GOLD
WICKERBOTTOM.DESCRIBE.SLINGSHOTAMMO_OPALPRECIOUS = WICKERBOTTOM.DESCRIBE.SLINGSHOTAMMO_GOLD
WICKERBOTTOM.DESCRIBE.SLINGSHOT_BAND_BEARGER = WICKERBOTTOM.DESCRIBE.SLINGSHOT_BAND_PIGSKIN
WICKERBOTTOM.DESCRIBE.SLINGSHOT_HANDLE_DRAGONFLY = WICKERBOTTOM.DESCRIBE.SLINGSHOT_HANDLE_SILK
WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXSTATS = WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXHEALTH
WICKERBOTTOM.DESCRIBE.WX78MODULE_WATERPROOF = WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXHEALTH
WICKERBOTTOM.DESCRIBE.WX78MODULE_SHADOWBOT = WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXHEALTH
WICKERBOTTOM.DESCRIBE.WX78MODULE_LUNARBOT = WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXHEALTH
WICKERBOTTOM.DESCRIBE.WX78MODULE_THIEF = WICKERBOTTOM.DESCRIBE.WX78MODULE_MAXHEALTH

WICKERBOTTOM.DESCRIBE.ACCESSORY_BOOTS_MOOSE = "A durable footwear for rain."

WICKERBOTTOM.DESCRIBE.ACCESSORY_CATCUBE = "You're a cute little one!"

WICKERBOTTOM.DESCRIBE.ACCESSORY_LUCK_DICE = "A study in probability."

WICKERBOTTOM.DESCRIBE.ACCESSORY_LUCK_CLOVER = "A symbol of fortune."

WICKERBOTTOM.DESCRIBE.ACCESSORY_BLACK_ROSE = "A symbol of misfortune."

WICKERBOTTOM.DESCRIBE.ACCESSORY_MAGIC_CANDLE = "An unusually sinister application of candle-making."

WICKERBOTTOM.DESCRIBE.ACCESSORY_MINOTAURBLOOD = "A chalice containing the remarkably potent blood of an ancient beast."

WICKERBOTTOM.DESCRIBE.ACCESSORY_MINOTAURBOOK = "An extraordinary compendium of ancient knowledge!"

WICKERBOTTOM.DESCRIBE.ACCESSORY_MINOTAURFRUIT = "An exceptionally delectable ancient fruit."

WICKERBOTTOM.DESCRIBE.ACCESSORY_BISHOPHEAD = "A salvaged clockwork piece, repurposed to discharge electrical blasts."

WICKERBOTTOM.DESCRIBE.ACCESSORY_MOON_PENDANT = "An intriguing lunar artifact whose properties fluctuate with the moon's phases."

WICKERBOTTOM.DESCRIBE.ACCESSORY_REDRING = "A curious artifact that appears to siphon vitality from defeated creatures."

WICKERBOTTOM.DESCRIBE.ACCESSORY_BLUERING = "It's capable of absorbing the thermal damage normally inflicted upon its wearer."

WICKERBOTTOM.DESCRIBE.ACCESSORY_PURPLERING = "Its potency appears inversely proportional to one's mental stability."

WICKERBOTTOM.DESCRIBE.ACCESSORY_ORANGERING = "An ingenious artifact for increasing manual efficiency and reducing wasted time."

WICKERBOTTOM.DESCRIBE.ACCESSORY_YELLOWRING = "A fascinating artifact that appears to induce a state of heightened physical activity."

WICKERBOTTOM.DESCRIBE.ACCESSORY_GREENRING = "An apparent tendency to produce additional material gains."

WICKERBOTTOM.DESCRIBE.ACCESSORY_BLACKRING = "An ominous accessory seemingly designed to maximize one's martial prowess."

WICKERBOTTOM.DESCRIBE.ACCESSORY_OPALPRECIOUSRING = "A lunar trinket that appears to confer temporary invulnerability under extreme duress."

WICKERBOTTOM.DESCRIBE.ACCESSORY_WAGDRONEALLY = "An unauthorized control device. Its original function appears to have been commandeering machinery."

WICKERBOTTOM.DESCRIBE.ACCESSORY_GLOVES_LIFESTEAL = "Converts the vitality of fallen creatures into restorative energy."

WICKERBOTTOM.DESCRIBE.ACCESSORY_CRIT_STONE =
{
    DULL = "It requires further refinement.",
    HALF = "A satisfactory improvement in sharpness.",
    SHARPENED = "A most exemplary cutting edge!",
}
WICKERBOTTOM.ANNOUNCE_ACCESSORY_CRIT_STONE_STACK = "Abrasive action produces a sharper edge."

WICKERBOTTOM.DESCRIBE.BLOWPIPE_RUINS = "An unusual blowpipe fashioned from an ancient beast's horn."
WICKERBOTTOM.ANNOUNCE_BLOWPIPE_RUINS_ULTIMATE =
{
    "Witness the full extent of my power!",
    "A most thorough demonstration.",
}

WICKERBOTTOM.DESCRIBE.BLOWPIPEAMMO_COMMON = "Darts designed for ranged use."
WICKERBOTTOM.DESCRIBE.BLOWPIPEAMMO_HEAVY = "An improvised high-impact missile device."
WICKERBOTTOM.DESCRIBE.BLOWPIPEAMMO_SUNDERING = "Remarkably effective at circumventing physical defenses."
WICKERBOTTOM.DESCRIBE.BLOWPIPEAMMO_MOOSE = "A projectile capable of generating a localized cyclonic vortex."
WICKERBOTTOM.DESCRIBE.BLOWPIPEAMMO_MALBATROSS = "Feathers fashioned into remarkably effective area projectiles."

WICKERBOTTOM.DESCRIBE.FIRESTAFF_UPGRADED = "Its magical output is beyond imagination."
WICKERBOTTOM.ANNOUNCE_FIRESTAFF_UPGRADED_ULTIMATE =
{
    "They cannot go unpunished.",
    "They are past redemption.",
}

WICKERBOTTOM.DESCRIBE.ICESTAFF_UPGRADED = "It appears this magic instrument has the power to control the temperature." 
WICKERBOTTOM.ANNOUNCE_ICESTAFF_UPGRADED_ULTIMATE =
{
    "Let us see how these specimens fare at absolute zero.",
    "Let the forces of frost obey my command!",
}

WICKERBOTTOM.DESCRIBE.FROZENSWORD = "A blade preserved in frost."

WICKERBOTTOM.DESCRIBE.ABACUS = "Its positional bead system allows for surprisingly complex calculations."

WICKERBOTTOM.DESCRIBE.ROCKYCLAW = "The remarkably durable chela of a lobster."

WICKERBOTTOM.DESCRIBE.ROCKYGAUNTLET = "A gauntlet made from the sturdy claws of a mighty underground crustacean."

WICKERBOTTOM.DESCRIBE.DIVINGHAT = "A rudimentary apparatus for prolonged underwater exploration."

WICKERBOTTOM.DESCRIBE.BLACKGEM = "Its composition suggests considerable destructive potential."

WICKERBOTTOM.DESCRIBE.BLACKMOONEYE = "A marker for navigation and orientation."

WICKERBOTTOM.DESCRIBE.BLACKAMULET = "An artifact that converts vitality into destructive force."

WICKERBOTTOM.DESCRIBE.MAGIC_CANDLE = "A levitating candle. It's defying gravity, I wonder how it works."

WICKERBOTTOM.DESCRIBE.BOOK_BIRCHNUT = "A practical application of nature's wrath."

WICKERBOTTOM.DESCRIBE.BOOK_LOOTING = "An informative treatise on the acquisition of spoils from one's adversaries."

WICKERBOTTOM.DESCRIBE.BOOK_LUNARSTRIKE = "An extraordinary, concentrated lunar energy and its destructive applications."

WICKERBOTTOM.DESCRIBE.BIRCHNUTDRAKEALLY = "A surprisingly docile specimen."

WICKERBOTTOM.DESCRIBE.WAGDRONEALLY = "This version is rather useful for combat."

WICKERBOTTOM.DESCRIBE.BISHOPHEAD_BROKEN = "A severely damaged clockwork head. Its electrical systems are no longer operational."

WICKERBOTTOM.DESCRIBE.COMPASS_KLAUS = "Almost as good as the Dewey Decimal System for finding things."

WICKERBOTTOM.DESCRIBE.WAGSTAFF_RADIO = "A Voxola PR-76 radio. A revolutionary piece of communications technology."

WICKERBOTTOM.DESCRIBE.WAGSTAFF_TRACKER =
{
    GENERIC = "It is a magitechnical homing device.",
    COLD = "The dial is moving faintly.",
    HOT = "Here we are!",
    WARM = "This is definitely the right track.",
    WARMER = "Must be getting close.",
}

WICKERBOTTOM.DESCRIBE.VAULT_DAGGER = "An enchanted blade exhibiting seemingly independent offensive behavior."
WICKERBOTTOM.ANNOUNCE_VAULT_DAGGER_ULTIMATE =
{
    "Let's test its aerodynamic properties!",
    "A rather forceful delivery method.",
}

WICKERBOTTOM.DESCRIBE.VAULT_SPEAR = "Its design suggests a weapon of considerable ceremonial and military significance."
WICKERBOTTOM.ANNOUNCE_VAULT_SPEAR_ULTIMATE =
{
    "Behold the pinnacle of weapon craftsmanship!",
    "Allow me to demonstrate its destructive potential!",
}

WICKERBOTTOM.DESCRIBE.MONKEYQUEENCROWNHAT = "A rather extravagant symbol of simian royalty."

WICKERBOTTOM.DESCRIBE.BALATRO_DECK = "A standard deck of fifty-two, albeit considerably more lethal."