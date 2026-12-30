local _G      = GLOBAL
local STRINGS = _G.STRINGS

STRINGS.OE_LOADINGTIPS =
{
    -- Mechanics.
    ACCESSORY             = "Accessories are new category of equippable items introduced by the mod. They provide the survivor with various benefits. They primarily grant passive effects, although some may also have active abilities that can be triggered under certain conditions or through survivor's interaction.",
    CRITICAL_STRIKES      = "Critical Strikes is a new mechanic introduced by the mod. Critical Strikes deal increased damage compared to regular attacks. They are determined by two main attributes: Critical Strike Chance and Critical Strike Damage. These attributes determine how frequently critical strikes can occur and how much additional damage they deal.",
    WORLDLUCK             = "Daily Luck also known as World Luck is a mechanic introduced by the mod. It affects the survivor's overall Luck. At the beginning of each day, the world receives a random Luck value based on the current day number. This value is shared among all survivors and can stack with other sources of luck.",
    DEBUFF_BLEEDING       = "Bleeding is a Major Debuff introduced by the mod. Targets affected by it lose Health every second. Each stack increases the damage dealt over time. The effect can stack up to three times.",
    DEBUFF_HEMORRHAGE     = "Hemorrhage is a stronger variant of Bleeding introduced by the mod. It never ends on its own, targets affected by it lose Health every five seconds until they are healed. Only Healing Items such as Healing Salves, Honey Poultices, Compost Wraps, etc. can stop it.",
    DEBUFF_CHILLED        = "Chilled also known as Frosted is a Major Debuff introduced by the mod. It weakens affected targets by reducing their Movement Speed and the Damage they deal. Each stack reduces both attributes by an additional, with the effect stacking up to three times.",
    DEBUFF_RANSACKED      = "Ransacked also known as Pillaged or Looting is a Major Debuff introduced by the mod. Targets affected by it have increased chances of dropping loot when killed. Each stack multiplies the target's loot drop chances. The effect can stack up to three times.",
    DEBUFF_SUNDERED       = "Sundered also known as Armor Sunder or Broken Armor is a Major Debuff introduced by the mod. It weakens affected targets by reducing their defenses. Each stack reduces the target's defense, allowing it to take more damage from all incoming attacks (excluding damage over time). The effect can stack up to three times.",

    -- Tooltips.
    CATCUBE               = "Carameow Cube can be obtained very early in the game by giving a Taffy to a Catcoon. This makes it a useful accessory to acquire for the first Hound waves.",
    LUCK_DICE             = "Are you feeling lucky today? Why not give a try and play with JIMBO? You might get some interesting stuff there...",
    GLOVES_LIFESTEAL      = "Crimson Reaver is particularly useful for Wormwood, who cannot restore health by eating food.",
    CRIT_STONE            = "Sharpening Stone is one of the most powerful sources of Critical Strike Chance in the mod bestowing 25% at maximum stacks.",
    BISHOPHEAD            = "Salvaged Bishop Head can be used as a crowd control weapon against enemies that tend to swarm together and are susceptible to electric damage, such as Hounds, Frogs and Spiders.",
    WAGDRONEALLY          = "The Friendly Warbler cannot be attacked or destroyed, making it an immortal combat ally as long as the Hijacked Controller's durability does not reach zero.",
    BOOTS_MOOSE           = "Moose Waders are an excellent accessory to use during rain, as their 25% movement speed bonus stacks with other similar effects, such as walking on Cobblestones and the Walking Cane.",
    MOON_PENDANT          = "Moon Pendant grows stronger on each Moon Phase closer to Full Moon.",
    REDRING               = "Thermic Ring is a great option for survivors struggling with Freezing Damage, as it completely negates it, redirecting the damage to the ring's durability instead of the survivor's Health.",
    BLUERING              = "Chilled Ring is a great option for survivors struggling with Overheat Damage, as it completely negates it, redirecting the damage to the ring's durability instead of the survivor's Health.",
    PURPLERING            = "Nightmare Ring is an excellent choice for experienced survivors who are comfortable maintaining low or even zero Sanity, granting up to a 40% Critical Strike Chance and significantly increasing their damage output.",
    ORANGERING            = "The Lazy Hand is an excellent choice for performing everyday actions such as Picking, Harvesting and Collecting items much faster.",
    YELLOWRING            = "Frenescence increases the survivor's Attack Speed by allowing them to attack more frequently.",
    GREENRING             = "Greedy Ring is useful when crafting items that require a lot of materials or rare ingredients, even with the low chance of 10% it's still useful if one is lucky enough to duplicate the desired item.",
    BLACKRING             = "The Vanquisher allows the survivor to deal Area Damage, but halves their total damage by 50%.",
    OPALPRECIOUSRING      = "Starseer's Ring is an excellent emergency tool during boss fights. If the survivor's Health gets extremely low, its 10 seconds of invincibility can provide enough time to finish the fight or escape to safety.",
    MINOTAURBLOOD         = "Blood of the Ancients provides extra Maximum Health but reduces Maximum Sanity.",
    MINOTAURFRUIT         = "Fruit of the Ancients provides extra Maximum Hunger but redueces Maximum Health and Sanity for a little amount.",
    MINOTAURBOOK          = "Wisdom of the Ancients provides extra Maximum Sanity but reduces Maximum Health.",
    DIVINGHAT             = "Diving Helmet is a viable item to wear when fighting during the Rain since it provides 100% protection to Wetness while also protecting against damage.",
    DIVINGHAT2            = "If the survivor drowns while wearing the Diving Helmet, it will prevent them from losing any items inside their inventory, this also includes items the survivor is currently holding. Additionally, after washing ashore the survivor will not suffer penalties.",
    MONKEYQUEENCROWNHAT   = "Moon Quay Diadem is especially useful when exploring the Ocean, as it provides protection against Pirate Raids.",
    MONKEYQUEENCROWNHAT2  = "Moon Quay Diadem prevents Accursed Trinkets from being automatically slipped into the survivor's inventory.",
    BLACKAMULET           = "The damage bonus provided by The Usurper increases as the wearer's Health decreases, reaching its maximum 200% bonus damage at 10% Health or below.",
    BLACKAMULET2          = "Survivors must be careful when using The Usurper, as it increases all incoming damage by 20%, making the wearer more vulnerable to enemies.",
    ABACUS                = "Abacus damage is based on how smart the survivor is. Are you a good student?",
    BLOWPIPE              = "Blow Darts have been reworked to work in similar fashion to Walter's Trusty Slingshot. It is used to shoot Darts with various damages and effects. When equipped, it opens a special slot for ammo.",
    BLOWPIPE_RUINS        = "Thulecite Splitter's Special Ability only consumes one Dart per use and can hit the same target multiple times.",
    FROZENSWORD           = "Frostbane is capable of instantly freezing most enemies and has increased Damage, Critical Strike Chance and Critical Strike Damage during Winter.",
    FIRESTAFF_UPGRADED    = "Scorched Staff's Special Ability summons a Meteor from the sky that deals Area Damage and leaves a magma pool behind for a few seconds causing Fire Damage.",
    ICESTAFF_UPGRADED     = "Chilled Staff's Special Ability summons an Ice Geyser that freezes everything within its range and can covert regular boulders into mini glaciers, and even create ice sheets in the ocean!",
    ROCKYGAUNTLET         = "Punches from the Rocky Gauntlet are heavy and inflicts targets with Sundered Debuff, reducing their defenses!",
    BALATRO_DECK          = "Killing Deck throws one card at a time and every card has its own effect: the suit decides the element and the rank decides the trick. The next three cards are always visible above the hand slot.",
    BALATRO_DECK2         = "Every survivor has a unique Joker inside the Killing Deck. Whose Joker shows up depends on who is holding it.",
    BALATRO_DECK3         = "JIMBO collects cards, but nobody ever brings them a full deck. Put fifty-two of them together and they might have something special for you...",
    VAULT_DAGGER          = "Possessed Dagger can be used both as a Ranged or Melee Weapon, it can be thrown every two seconds and automatically returns to its wielder, or go close and perform a multithrust stabbing attack!",
    VAULT_SPEAR           = "Thulecite Impaler's Special Ability applies lifesteal to every target hit within its radius. The more targets hit, the more Health the survivor recovers.",
    WX78MODULE_MAXSTATS   = "Juggernaut Circuit is a combination of three circuits in one! Long live the Soulless Automation!",
    WX78MODULE_WATERPROOF = "With two Impervious Circuit and the Beta Circuits Tinkering II Skill, WX-78 becomes immune against Wetness.",
    WX78MODULE_THIEF      = "Kleptomaniac Circuit provides a 10% chance to drop additional loot.",
    WX78MODULE_LUNARBOT   = "Lunar-Revenant Circuit provides immunity against the majority Crowd Control effects, alongside a permanent Night Vision and Enlightenment.",
    WX78MODULE_SHADOWBOT  = "Shadow-Harbinger Circuit allows WX-78 to perform Shadow Lunge, an attack that summons Shadow Clones to strike the target and Shadowstep, a short distance dash.",
    BOOK_BIRCHNUT         = "Tales from the Woodland summons up to eight Friendly Birchnutters to protect its reader. Protect me, squire!",
    BOOK_LOOTING          = "Spoils of the War inflicts all creatures within its range with Ransacked Debuff, which increase their chance of dropping rare loot.",
    BOOK_LUNARSTRIKE      = "Celestial Hex summons Lunar Beams from the sky that causes a large amount of damage and Lunar Burning Damage over time.",
    SLINGSHOTAMMO_EXECUTE = "Walter's Lethality Rounds have a small chance of executing targets whenever he lands a Critical Strike.",
    SLINGSHOTAMMO_OPAL    = "Walter's Iridescent Rounds grants him one second of Invincibility whenever he lands a Critical Strike.",
    SLINGSHOT_B_BEARGER   = "Thick Fur Slingshot Band increases Trusty Slingshot's range and projectile speed by 30% and also increases Critical Strike Damage by 30%.",
    SLINGSHOT_H_DRAGONFLY = "Slingshot Scaled Grip increases Critical Strike Chance by 30% and prevents the Trusty Slingshot from catching on fire.",
    COMPASS_KLAUS         = "After defeating Klaus, survivors can learn how to craft the Naughty Compass, which always points towards the Loot Stash, while also revealing its position on the map!",
    WAGSTAFF_TRACKER      = "Divining Rod can locate items, placing a thing inside its container will track the nearest item or thing that can give a copy of it, the drones become higher-pitched and more frequent, and the rings change colour from dull blue to bright red.",
    WAGSTAFF_TRACKER2     = "Placing a Bootleg Getaway inside the Divining Rod will point towards the Giant Whirlpool!",
    WAGSTAFF_RADIO        = "Survivors can tune in the Voxola PR-76 to hear their broadcasts. These broadcasts provide useful information about ongoing and upcoming world events.",
    WAGSTAFF_RADIO2       = "Did you know that Voxola PR-76 has a music station? Well, know you do. It plays melodies on a loop with different tracks throughout the seasons!",

    -- Trivia, quotes, etc.
    BLACK_ROSE            = "The Black Rose shall bloom once more.",
    CATCUBE2              = "Carameow Cube originated from an inside joke involving the \"obrigato\" emoji, depicting a cat holding a heart-shaped lollipop, and Kyno's favorite food, the Caramel Cube.",
    CATCUBE3              = "Carameow Cube makes meowing sounds. Meow, meow, meow!",
    CRIT_STONE2           = "Sharpening Stone was the first accessory to be added with a Stacking mechanic.",
    BISHOPHEAD2           = "\"One of those Clockworks dropped a strange piece of metal when I was fighting it. Perhaps I should give it a more precise look.\" -W.",
    WAGDRONEALLY2         = "\"Ah! These flying drones are so nice to have by! Who have tought they were trying to kill me some days ago...\" -W.",
    BOOTS_MOOSE2          = "Moose Waders makes a faint honk sound when equipped and when the survivor walks.",
    MAGIC_CANDLE          = "Nightmare Candle's name is Geist. He was once a Pig who feared no Darkness, but eventually met his demise. Now, his spirit haunts his favorite candle for eternity.",
    REDRING2              = "\"Brrr! It's so cold outside! I should wear that red ring... heard it can absorb my coldness...\" -W.",
    BLUERING2             = "\"Blast this heat! Luckily I have this blue gem ring that takes the heat for me instead! How nice and useful!\" -W.",
    PURPLERING2           = "\"I can sense my power growing stronger the closer I am to madness, thanks to this menacing purple ring!\" -W.",
    ORANGERING2           = "\"Little orange ring makes me do boring chores much faster!\" -W.",
    YELLOWRING2           = "\"Interesting. This yellow ring is making my attacks go way more fast than I've thought.\" -W.",
    GREENRING2            = "\"My greed knows no bounds! I want more items and I want them NOW! This green ring will do it for me!\" -W.",
    BLACKRING2            = "\"HAHAHA! BOW BEFORE MY NEWEST HARDWARE, FLESHLINGS! THIS BLACK RING IS USEFUL FOR CLEARING A CROWD\" -W.", -- I wonder who said this.
    OPALPRECIOUSRING2     = "\"Ouch! That was a close fight, luckily I had this iridescent ring, it saved us from certain death! I must be careful next time.\" -W.",
    MONKEYQUEENCROWNHAT3  = "\"I gave all those items and food to that stupid monkey queen, and what did she give me for all that? A stupid banana hat! At least her followers are not disturbing me anymore.\" -W.",
    BLACKAMULET3          = "\"This black amulet is insane! It keeps hurting me but I feel my strength increasing the closer I am to death!\" -W.",
    ABACUS2               = "Abacus' damage mechanic is inspired by it being an ancient calculating tool that required knowledge and skill to use effectively.",
    VAULT_DAGGER2         = "Possessed Dagger always capitalize the word \"YOU\".",
    VAULT_SPEAR2          = "Thulecite Impaler was the pinnacle of Ancient craftsmanship, bestowed upon their most powerful warriors.",
    WX78MODULE_THIEF      = "Kleptomaniac Circuit has a very small chance of being named \"Kleiptomaniac Circuit\".",
    WX78MODULE_LUNARBOT2  = "The Moon has chosen its champion. Its celestial radiance now flows through WX-78 circuits, illuminating the path to absolute power.",
    WX78MODULE_SHADOWBOT2 = "The Shadows have claimed WX-78 as their own. Their boundless darkness now courses through its circuits, awakening an ancient power.",
    COMPASS_KLAUS2        = "\"This strange compass seems to always point in the same direction no matter what. And it is not the north. I must follow and find what it is pointing to.\" -W.",
    WAGSTAFF_RADIO3       = "No one knows how the Voxola PR-76 ended up in the Constant. Not even Robert Wagstaff, its creator.",
}

STRINGS.ACTIONS.CAUTERIZE = "Cauterize"
STRINGS.ACTIONS.COMPASS_SWITCH = "Switch Target"
STRINGS.ACTIONS.SHADOWBOTDASH = "Shadowstep"
STRINGS.ACTIONS.USESPELLBOOK.WAGSTAFF_RADIO = "Tune In"
STRINGS.ACTIONS.CLOSESPELLBOOK.WAGSTAFF_RADIO = "Tune Out"

STRINGS.NAMES.DEBUFF_ARMOR_SUNDER = "Sundered"
STRINGS.NAMES.DEBUFF_DAMAGE_SUNDER = "Weakness"
STRINGS.NAMES.DEBUFF_BLEEDING = "Bleeding"
STRINGS.NAMES.DEBUFF_HEMORRHAGE = "Hemorrhage"

STRINGS.NAMES.MALBATROSS_SPAWNER = "Deep Bass Shoal"

STRINGS.NAMES.HOUNDSTOOTH_PROJ_ULT = "Darts Barrage"
STRINGS.NAMES.BLOWPIPE_RUINS_PROJ_ULT = "Lunar Strike"
STRINGS.NAMES.FIRESTAFF_PROJECTILE_METEOR = "Ignis Ardere"
STRINGS.NAMES.ICESTAFF_PROJECTILE_GEYSER = "Glacies Claudere"

STRINGS.NAMES.CAST_ULTIMATE = "Cast"
STRINGS.NAMES.BLOWPIPE_RUINS_ULTIMATE = "Darts Barrage"
STRINGS.NAMES.HOUNDSTOOTH_BLOWPIPE_ULTIMATE = "Lunar Strike"
STRINGS.NAMES.FIRESTAFF_UPGRADED_ULTIMATE = "Ignis Ardere"
STRINGS.NAMES.ICESTAFF_UPGRADED_ULTIMATE = "Glacies Claudere"
STRINGS.NAMES.VAULT_DAGGER_ULTIMATE = "Shadow Hurl"
STRINGS.NAMES.VAULT_SPEAR_ULTIMATE = "Grim Deliverance"

STRINGS.NAMES.WX78MODULE_MAXSTATS = "Juggernaut Circuit"
STRINGS.RECIPE_DESC.WX78MODULE_MAXSTATS = "Unmatched chassis performance to reign over the weak."

STRINGS.NAMES.WX78MODULE_WATERPROOF = "Impervious Circuit"
STRINGS.RECIPE_DESC.WX78MODULE_WATERPROOF = "Make your robotic body a little resistant against moisture."

STRINGS.NAMES.WX78MODULE_SHADOWBOT = "Shadow-Harbinger Circuit"
STRINGS.RECIPE_DESC.WX78MODULE_SHADOWBOT = "Harness the Shadows to transcend your mechanical limits."

STRINGS.NAMES.WX78MODULE_LUNARBOT = "Lunar-Revenant Circuit"
STRINGS.RECIPE_DESC.WX78MODULE_LUNARBOT = "Harness the power of the Moon to transcend your mechanical limits."

STRINGS.NAMES.WX78MODULE_THIEF = "Kleptomaniac Circuit"
STRINGS.NAMES.WX78MODULE_THIEF_RANDOM = { "Kleiptomaniac Circuit" } -- ffs bombbobit
STRINGS.RECIPE_DESC.WX78MODULE_THIEF = "Wealth through superior robotic opportunism."

STRINGS.NAMES.ACCESSORY_BOOTS_MOOSE = "Moose Waders"
STRINGS.NAMES.ACCESSORY_BOOTS_MOOSE_RANDOM = { "Moose Waders", "Goose Waders", "Moose Goose Waders" }

STRINGS.NAMES.ACCESSORY_CATCUBE = "Carameow Cube"
STRINGS.NAMES.ACCESSORY_CATCUBE_RANDOM = { "Carameow Cube", "Catmelo Cube", "Gatomelo Cube", "Obrigato Cube" }

STRINGS.NAMES.ACCESSORY_LUCK_DICE = "Loaded Dice"

STRINGS.NAMES.ACCESSORY_LUCK_CLOVER = "Four-Leaf Clover"

STRINGS.NAMES.ACCESSORY_BLACK_ROSE = "Black Rose"

STRINGS.NAMES.ACCESSORY_MAGIC_CANDLE = "Nightmare Candle"
STRINGS.RECIPE_DESC.ACCESSORY_MAGIC_CANDLE = "Light up your way with a magical flame of darkness."

STRINGS.NAMES.ACCESSORY_MINOTAURBLOOD = "Blood of the Ancients"

STRINGS.NAMES.ACCESSORY_MINOTAURBOOK = "Wisdom of the Ancients"

STRINGS.NAMES.ACCESSORY_MINOTAURFRUIT = "Fruit of the Ancients"

STRINGS.NAMES.ACCESSORY_BISHOPHEAD = "Salvaged Bishop Head"
STRINGS.RECIPE_DESC.ACCESSORY_BISHOPHEAD = "Unleash your inner electricity."

STRINGS.NAMES.ACCESSORY_MOON_PENDANT = "Moon Pendant"

STRINGS.NAMES.ACCESSORY_REDRING = "Thermic Ring"
STRINGS.RECIPE_DESC.ACCESSORY_REDRING = "Draw warmth from the fallen."

STRINGS.NAMES.ACCESSORY_BLUERING = "Chilled Ring"
STRINGS.RECIPE_DESC.ACCESSORY_BLUERING = "A cold touch in a world full of heat."

STRINGS.NAMES.ACCESSORY_PURPLERING = "Nightmare Ring"
STRINGS.RECIPE_DESC.ACCESSORY_PURPLERING = "Let madness sharpen your strikes."

STRINGS.NAMES.ACCESSORY_ORANGERING = "The Lazy Hand"
STRINGS.RECIPE_DESC.ACCESSORY_ORANGERING = "Work smarter, not harder."

STRINGS.NAMES.ACCESSORY_YELLOWRING = "Frenescence"
STRINGS.RECIPE_DESC.ACCESSORY_YELLOWRING = "Strike faster than thought."

STRINGS.NAMES.ACCESSORY_GREENRING = "Greedy Ring"
STRINGS.RECIPE_DESC.ACCESSORY_GREENRING = "Sometimes, one is simply not enough."

STRINGS.NAMES.ACCESSORY_BLACKRING = "The Vanquisher"
STRINGS.RECIPE_DESC.ACCESSORY_BLACKRING = "Cleave and conquer the lands."

STRINGS.NAMES.ACCESSORY_OPALPRECIOUSRING = "Starseer's Ring"

STRINGS.NAMES.ACCESSORY_WAGDRONEALLY = "Hijacked Controller"
STRINGS.RECIPE_DESC.ACCESSORY_WAGDRONEALLY = "Ready to fly by your side!"

STRINGS.NAMES.ACCESSORY_GLOVES_LIFESTEAL = "Crimson Reaver"

STRINGS.NAMES.ACCESSORY_CRIT_STONE = "Sharpening Stone"
STRINGS.RECIPE_DESC.ACCESSORY_CRIT_STONE_WT = "No dull moments!"

STRINGS.NAMES.BLOWPIPE = "Blowpipe"
STRINGS.RECIPE_DESC.BLOWPIPE = "Spit darts from a distance."

STRINGS.NAMES.BLOWPIPE_RUINS = "Thulecite Splitter"
STRINGS.RECIPE_DESC.BLOWPIPE_RUINS = "Spit and split things the ancient way."

STRINGS.NAMES.BLOWPIPEAMMO_COMMON = "Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_COMMON = STRINGS.RECIPE_DESC.BLOWDART_PIPE

STRINGS.NAMES.BLOWPIPEAMMO_FIRE = "Fire Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_FIRE = STRINGS.RECIPE_DESC.BLOWDART_FIRE

STRINGS.NAMES.BLOWPIPEAMMO_SLEEP = "Sleep Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_SLEEP = STRINGS.RECIPE_DESC.BLOWDART_SLEEP
STRINGS.RECIPE_DESC.WALRUSTRADE_BLOWPIPEAMMO_SLEEP = "(Bwoorp noises)"

STRINGS.NAMES.BLOWPIPEAMMO_ELECTRIC = "Electric Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_ELECTRIC = STRINGS.RECIPE_DESC.BLOWDART_YELLOW

STRINGS.NAMES.BLOWPIPEAMMO_SUNDERING = "Sundering Darts"
STRINGS.RECIPE_DESC.WALRUSTRADE_BLOWPIPEAMMO_SUNDERING = "(Sharp squeak)"

STRINGS.NAMES.BLOWPIPEAMMO_HEAVY = "Heavy Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_HEAVY = "Spit heavy teeth at your enemies."

STRINGS.NAMES.BLOWPIPEAMMO_MOOSE = "Twister Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_MOOSE = "Spit tornados at your enemies."

STRINGS.NAMES.BLOWPIPEAMMO_MALBATROSS = "Winged Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_MALBATROSS = "Spit flocks of feathers at your enemies."

STRINGS.NAMES.BLOWPIPEAMMO_THULECITE = "Cursed Darts"
STRINGS.RECIPE_DESC.BLOWPIPEAMMO_THULECITE = "Spit the stuff of nightmares at your enemies."

STRINGS.NAMES.FIRESTAFF_UPGRADED = "Scorched Staff"
STRINGS.NAMES.ICESTAFF_UPGRADED = "Chilled Staff"

STRINGS.NAMES.FROZENSWORD = "Frostbane"

STRINGS.NAMES.ABACUS = "Abacus"
STRINGS.RECIPE_DESC.ABACUS = "Math is a complicated thing."

STRINGS.NAMES.ROCKYCLAW = "Rocky Claw"

STRINGS.NAMES.ROCKYGAUNTLET = "Rocky Gauntlet"
STRINGS.RECIPE_DESC.ROCKYGAUNTLET = "Punch first. Ask questions while punching."

STRINGS.NAMES.DIVINGHAT = "Diving Helmet"

STRINGS.NAMES.BLACKGEM = "Black Gem"
STRINGS.RECIPE_DESC.TRANSMUTE_BLACKGEM = "Transmute Green Gems into Black Gems."

STRINGS.NAMES.BLACKMOONEYE = "Black Moonlens"

STRINGS.NAMES.BLACKAMULET = "The Usurper"
STRINGS.RECIPE_DESC.BLACKAMULET = "Grows stronger as its wearer weakens."

STRINGS.NAMES.MAGIC_CANDLE = "Magic Candle"

STRINGS.NAMES.LUNARBEAM_FX = "Lunar Beam"

STRINGS.NAMES.BOOK_BIRCHNUT = "Tales from the Woodland"
STRINGS.RECIPE_DESC.BOOK_BIRCHNUT = "A collection of tales about the denizens of the forest."

STRINGS.NAMES.BOOK_LOOTING = "Spoils of the War"
STRINGS.RECIPE_DESC.BOOK_LOOTING = "Learn how to exploit your enemies for extra rewards."

STRINGS.NAMES.BOOK_LUNARSTRIKE = "Celestial Hex"
STRINGS.RECIPE_DESC.BOOK_LUNARSTRIKE = "Atomize the shadows with a focused high-energy beam."

STRINGS.NAMES.BIRCHNUTDRAKEALLY = "Friendly Birchnutter"

STRINGS.NAMES.WAGDRONEALLY = "Friendly Warbler"

STRINGS.NAMES.BISHOPHEAD_BROKEN = "Damaged Bishop Head"

STRINGS.NAMES.COMPASS_TRACKING = "Tracking: %s"

STRINGS.NAMES.COMPASS_KLAUS = "Naughty Compass"
STRINGS.RECIPE_DESC.COMPASS_KLAUS = "Points the way to your doom."

STRINGS.NAMES.WAGSTAFF_RADIO = "Voxola PR-76"
STRINGS.RECIPE_DESC.WAGSTAFF_RADIO = "Tune in and listen to the broadcast of the day."

STRINGS.NAMES.WAGSTAFF_TRACKER = "Divining Rod"
STRINGS.RECIPE_DESC.WAGSTAFF_TRACKER = "It must be somewhere around here..."

STRINGS.NAMES.VAULT_DAGGER = "Possessed Dagger"
STRINGS.RECIPE_DESC.VAULT_DAGGER = "A blade that strikes with a will of its own."

STRINGS.NAMES.VAULT_SPEAR = "Thulecite Impaler"
STRINGS.RECIPE_DESC.VAULT_SPEAR = "Wield the might of a long forgotten army."

STRINGS.NAMES.SLINGSHOTAMMO_EXECUTE = "Lethality Rounds"
STRINGS.RECIPE_DESC.SLINGSHOTAMMO_EXECUTE = "Every shot could be your last."

STRINGS.NAMES.SLINGSHOTAMMO_OPALPRECIOUS = "Iridescent Rounds"
STRINGS.RECIPE_DESC.SLINGSHOTAMMO_OPALPRECIOUS = "Let danger pass through you."

STRINGS.NAMES.SLINGSHOT_BAND_BEARGER = "Thick Fur Slingshot Band"
STRINGS.RECIPE_DESC.SLINGSHOT_BAND_BEARGER = "Sling even farther and harder!"

STRINGS.NAMES.SLINGSHOT_HANDLE_DRAGONFLY = "Slingshot Scaled Grip"
STRINGS.RECIPE_DESC.SLINGSHOT_HANDLE_DRAGONFLY = "Sling critically!"

STRINGS.NAMES.MONKEYQUEENCROWNHAT = "Moon Quay Diadem"

STRINGS.NAMES.BALATRO_DECK = "Killing Deck"
STRINGS.NAMES.BALATRO_DECK_CARD = "Killing Deck"

STRINGS.BALATRO_DECK =
{
    JOKER = "Joker",

    SUITS =
    {
        SPADES   = "Spades: Inflicts targets with Sundered Debuff.",
        DIAMONDS = "Diamonds: Inflicts targets with Chilled Debuff.",
        CLUBS    = "Clubs: Knockback and inflicts targets with Bleeding Debuff.",
        HEARTS   = "Hearts: Applies Lifesteal over time.",
    },

    RANKS =
    {
        [2]  = "Pair: Strikes again for half the damage.",
        [3]  = "Three of a Kind: Jumps to two more targets.",
        [4]  = "Wires Don't Talk: Deals Electric Damage.",
        [5]  = "Reaper's Toll: Always a Critical Strike.",
        [6]  = "Fleet Footwork: Increases Movement Speed for a while.",
        [7]  = "Lucky 38: 1% chance to hit the Jackpot for 777 damage.",
        [8]  = "Salt the Wound: Double damage against wounded targets.",
        [9]  = "Cloud Nine: Bursts dealing Area Damage and knockbacks nearby targets.",
        [10] = "Forbearance: The target can't perform any attacks for a while.",
        [11] = "Jack of All Trades: Inflicts the target with Ransacked Debuff.",
        [12] = "Queen's Court: Spreads the Suit effect to nearby targets.",
        [13] = "King's Decree: Applies the Suit effect at its maximum stacks.",
    },

    ACES =
    {
        SPADES   = "Death Mark: Executes wounded targets, Giants take extra damage instead.",
        DIAMONDS = "Wintertide: Freezes the target and nearby targets.",
        CLUBS    = "Thoughtlock: Puts the target and nearby targets to sleep.",
        HEARTS   = "Bleeding Heart: Applies Lifesteal to you and nearby survivors.",
    },

    JOKERS =
    {
        WILSON       = { NAME = "Transmutagen",            DESC = "Transmute the target's essence into something useful." },
        WILLOW       = { NAME = "Backdraft",               DESC = "Sets the target and all nearby targets ablaze." },
        WOLFGANG     = { NAME = "Groundpounder",           DESC = "Ground Slam that inflicts Sundered Debuff and knockback everyone. Hits harder the mightier Wolfgang is." },
        WENDY        = { NAME = "Sisterhood of Vengeance", DESC = "Vexes nearby targets, making them take more damage from everyone. Heals Abigail." },
        WX78         = { NAME = "Stormfront",              DESC = "Chain lightning that electrocutes up to fifteen targets. Restores three charges." },
        WICKERBOTTOM = { NAME = "Lost Chapter",            DESC = "Two random books manifest above the target, casting their spells upon them." },
        WOODIE       = { NAME = "Silence the Voices",      DESC = "Lucy slashes the target three times inflicting different Debuffs. Increased damage against Treeguards." },
        WES          = { NAME = "Unforeseen",              DESC = "Traps nearby targets inside an Invisible Box, preventing them from moving or attacking. It may backfire." },
        WAXWELL      = { NAME = "Umbral Onslaught",        DESC = "Summons six Shadow Clones of Maxwell that lunges at the target." },
        WATHGRITHR   = { NAME = "Winnehild's Battle Cry",  DESC = "Calls down a Lightning Strike. For a while, Wigfrid and nearby survivors restore Health and Sanity by attacking." },
        WEBBER       = { NAME = "Arachnid Alliance",       DESC = "Summons five random Spiders to fight by your side for a while." },
        WINONA       = { NAME = "Call of the Night",       DESC = "Charlie snaps her fingers, calling upon the Darkness to strike the target." },
        WARLY        = { NAME = "Culinary Delight",        DESC = "Restores half of the Hunger of Warly and nearby survivors. Warly forgets the food he ate." },
        WORTOX       = { NAME = "Soul Snatcher",           DESC = "Steals half of the target's souls and the next Soul Hop is free." },
        WORMWOOD     = { NAME = "Death Blossom",           DESC = "Bramble Spikes erupt from the target and spread to nearby targets." },
        WURT         = { NAME = "Tidecaller",              DESC = "Increases Wetness and Summons Merm Guards to fight by your side for a while." },
        WALTER       = { NAME = "Pinetree Resolve",        DESC = "For a while, Walter and nearby survivors deal more damage and take less damage. Woby cannot buck Walter off." },
        WANDA        = { NAME = "Timewinder",              DESC = "Plays the last three cards again and the next card is always an Ace." },
    },
}