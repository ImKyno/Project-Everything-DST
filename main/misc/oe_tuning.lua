local _G       = GLOBAL
local require  = _G.require
local ACTIONS  = _G.ACTIONS

-- Mod Tunings.
TUNING.OE_DEBUG_MODE = false -- Turn off on releases.
TUNING.OE_DEFAULT_FLOATER = { "med", nil, 0.65 }

TUNING.OE_SCRAPBOOK = GetModConfigData("MOD_SCRAPBOOK")

-- Other Mods.
TUNING.OE_IS_ABC_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-3322803908") -- Above the Clouds.
TUNING.OE_IS_IAS_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-1467214795") or _G.KnownModIndex:IsModEnabledAny("workshop-3435352667") -- Island Adventures.
TUNING.OE_IS_APO_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-2174681153") or _G.KnownModIndex:IsModEnabledAny("The-Apparels-Overload") -- Apparels Overload.
TUNING.OE_IS_HOF_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-2334209327") or _G.KnownModIndex:IsModEnabledAny("Heap-of-Foods-Workshop-Main") -- Heap of Foods.
TUNING.OE_IS_BWB_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-3360553731") -- Beneath the World Below.
TUNING.OE_IS_CLT_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-2456874720") -- Celestial Tools.
TUNING.OE_IS_TWL_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-3383047161") -- The Winterlands.
TUNING.OE_IS_UCM_ENABLED = _G.KnownModIndex:IsModEnabledAny("workshop-2039181790") -- Uncompromising Mode.

TUNING.OE_EQUIPSLOTS_RESCALE = (TUNING.OE_IS_ABC_ENABLED or TUNING.OE_IS_IAS_ENABLED) and 0.02 or 0.07

TUNING.OE_RECIPES_TO_REMOVE =
{
    ["blowdart_pipe"]   = true,
    ["blowdart_fire"]   = true,
    ["blowdart_sleep"]  = true,
    ["blowdart_yellow"] = true,
}

TUNING.OE_GEMS_LIST =
{
    ["blackgem"] = true,
}

TUNING.OE_GREENGEM_TIER =
{
    ["yellowgem"] = true,
    ["orangegem"] = true,
    ["greengem"]  = true,
}

TUNING.OE_STATEGRAPH_ACTIONS_BLACKLIST = -- This blocks the Haste Buff.
{
    give                   = true,
    carvewood              = true,
    carvewood_boards       = true,
    form_log               = true,
    form_moon              = true,
    form_bush              = true,
    form_bush2             = true,
    form_juicy             = true,
    form_monkey            = true,
    form_bulb              = true,
    spawn_mutated_creature = true,
}

TUNING.OE_STATEGRAPH_ATTACKS_WHITELIST = -- States that can be speedup by attack speed modifiers.
{
    "attack",
    "slingshot_shoot",
    "wx_spin",
    "wx_spin_start",
    "blowdart",
    "throw",
    "attack_pillow_pre",
    "attack_prop_pre",
    "multithrust_pre",
    "helmsplitter_pre",
}

TUNING.OE_MISC =
{
    ULT_ANNOUNCEMENT_COOLDOWN = 10,

    WORLDLUCK =
    {
        MIN = -0.15,
        MAX = 0.15,
    },

    GEMS =
    {
        HEALTH = 10,
        HUNGER = 5,
        SANITY = 0,
    },

    BLUEGEM =
    {
        REPAIR_VALUE = 20, -- 20 Uses.
    },

    REDGEM =
    {
        REPAIR_VALUE = 20,
    },

    BLACKGEM =
    {
        REPAIR_VALUE = 20,

        CRABKING =
        {
            DEFENSE = 0.067,
            MAX_DEFENSE = 0.75,
        },

        WORM_BOSS =
        {
            CHANCE = 1 / 84,
        },

        -- Same weight as the green gem in both of their loot tables.
        WORM_MEGABOSS =
        {
            CHANCE_SEGMENT = 1.5 / 15.5,
            CHANCE_DEATH = 1.5 / 7.5,
        },
    },

    GEARS =
    {
        REPAIR_VALUE = 10 / 2,
    },

    PLAYING_CARD =
    {
        REPAIR_VALUE = 4, -- Per card, 27 cards for a full repair.
    },

    WAGPUNK_BITS =
    {
        REPAIR_VALUE = 10 / 2,
    },

    MINOTAUR =
    {
        CHEST_CHANCE = 0.77,
        ACCESSORY_CHANCE = 1.00,

        ACCESSORIES =
        {
            "accessory_minotaurfruit",
            "accessory_minotaurblood",
            "accessory_minotaurbook",
        },
    },

    CATCOON =
    {
        ACCESSORY_REWARDS =
        {
            ["taffy"] = "accessory_catcube",
            ["gorge_caramel_cube"] = "accessory_catcube",
        },
    },

    LUNARBOTVISION =
    {
        CC_TABLE =
        {
            day       = _G.resolvefilepath("images/colour_cubes/oe_lunarbot_cc.tex"),
            dusk      = _G.resolvefilepath("images/colour_cubes/oe_lunarbot_cc.tex"),
            night     = _G.resolvefilepath("images/colour_cubes/oe_lunarbot_cc.tex"),
            full_moon = _G.resolvefilepath("images/colour_cubes/oe_lunarbot_cc.tex"),
        },
    },

    THIEFLOOTDROPPER =
    {
        TAGS_BLACKLIST =
        {
            "noextraloot",
            "irreplaceable",
            "sketch", -- Uh, I don't think people would want extra sketches...?
        },

        PREFABS_BLACKLIST =
        {
            "klaussackkey",
            "security_pulse_cage",
            "security_pulse_cage_full",
        },
    },
}

TUNING.OE_DEBUFFS = -- There's other items that apply the same debuff with custom data...
{
    SUNDER =
    {
        MODIFIER = -0.10,
        DURATION = 10,
        MAX_STACKS = 3,
    },

    CHILLED =
    {
        MODIFIER =
        {
            SPEED = 0.9,
            DAMAGE = 0.9,
        },

        DURATION = 10,
        MAX_STACKS = 3,
    },

    LOOTING =
    {
        MODIFIER = 2.5,
        DURATION = 60 * 5,
        RADIUS = 20,
        MAX_STACKS = 3,
    },

    CRITDAMAGE =
    {
        MODIFIER = 50,

        CHANCE =
        {
            MIN = 0.05,
            MAX = 1.00,
        },

        CHARACTERS =
        {
            WOLFGANG =
            {
                CHANCE = 0.20,
                MODIFIER = 20,
            },

            WES =
            {
                CHANCE = -0.10,
                MODIFIER = -10,
            },

            WATHGRITHR =
            {
                CHANCE = 0.10,
                MODIFIER = 10,
            },

            WANDA =
            {
                CHANCE = 0.25,
                MODIFIER = 25,
            },
        },
    },

    GODMODE =
    {
        THRESHOLD = 0.25,
        DURATION = 10,
    },

    BLEEDING =
    {
        MODIFIER = 2, -- Damage per stack.
        INTERVAL = 1,
        DURATION = 10,
        MAX_STACKS = 3,
        HUD_INTERVAL = 5,

        CHANCE =
        {
            MOBS = 1,
            WEAPONS = 1,
            TRAPS = 1,
        },

        -- Mobs, weapons, traps and cures from other mods are added in postinit/mods.
        -- states          - Only these attacks cause Bleeding, otherwise all of their melee attacks do.
        -- devoured        - Only while chewing someone that was eaten.
        -- ranged          - Only their ranged attacks, without this flag ranged attacks never cause Bleeding.
        -- hemorrhage      - Causes Hemorrhage instead of Bleeding, also works for weapons and traps.
        -- onland          - Only while they are out of the water.
        -- aporkalypse     - Only during the Aporkalypse.
        -- hemorrhagelevel - For weapons that level up, causes Hemorrhage from this level onwards.
        -- projectile      - For weapons that throw something else, use the prefab of what is thrown.
        -- mine            - For traps that blame their damage on someone else, applied when they snap.
        -- data            - Custom data for the stacks, like { duration = 5, damage = 4 }.
        MOBS =
        {
            bat_boss            = {},
            bat_boss_shadow     = { hemorrhage = true },
            claywarg            = {},
            gingerbreadwarg     = {},
            klaus               = {},
            minotaur            = { states = { "attack", "bite" } },
            monkey              = {},
            mutatedhound        = {},
            mutatedwarg         = { hemorrhage = true },
            rocky_boss          = { states = { "snip_attack" } },
            rocky_boss_shadow   = { hemorrhage = true, states = { "snip_attack" } },
            shadow_rook         = { hemorrhage = true },
            shadowthrall_horns  = { hemorrhage = true, devoured = true },
            shadowthrall_mouth  = { states = { "bite_loop", "bite_final", "shrouden_bite", "shrouden_bite_loop", "shrouden_bite_final", "stealth_bite" } },
            shark               = {},
            slurtle             = {},
            spider_dropper      = {},
            spider_hider        = {},
            spider_spitter      = {},
            spider_water        = {},
            spiderqueen         = {},
            tentacle            = {},
            walrus              = { ranged = true },
            warg                = {},
            warglet             = {},
            worm                = {},
            worm_boss           = { hemorrhage = true, devoured = true },
            worm_boss_shadow    = { hemorrhage = true, devoured = true },
            yots_worm           = {},
        },

        WEAPONS =
        {
            glasscutter         = {},
            ruins_bat           = {},
            shadow_battleaxe    = { hemorrhagelevel = 4 },
            shieldofterror      = {},
            sword_lunarplant    = {},
            tentaclespike       = {},
            whip                = {},
        },

        TRAPS =
        {
            bramblefx_trap      = {}, -- The spikes from the Bramble Trap.
            trap_teeth          = {},
            trap_teeth_maxwell  = {}, -- This is unused but who knows.
        },

        ALLOWED_PREFABS = {},

        TAGS_BLACKLIST =
        {
            "mech",
            "leif",
            "tree",
            "chess",
            "rocky",
            "ghost",
            "insect",
            "shadow",
            "shadowminion",
            "shadowchesspiece",
            "stalker",
            "stalkerminion",
            "shadowthrall",
            "shadowboss",
            "soulless",
            "birchnutdrake",
            "birchnutdrakeally",
            "plantcreature",
        },

        PREFABS_BLACKLIST =
        {
            "crabking",
            "eyeturret",
            "alterguardian_phase1",
            "alterguardian_phase2",
            "alterguardian_phase3",
            "alterguardian_phase1_lunarrift",
            "alterguardian_phase4_lunarrift",
            "wagboss_robot",
            "vault_pillar_guard",
            "vault_crawler",
            "worm_boss",
            "worm_boss_dirt", -- This is what actually gets hit when attacking.
        },
    },

    HEMORRHAGE =
    {
        MODIFIER = 3, -- Damage per stack, never ends.
        INTERVAL = 5,
        MAX_STACKS = 3,
        TALK_INTERVAL = 15,
        CAUTERIZE_DAMAGE = 10,
        CAUTERIZE_FUEL_COST = 0.20,

        -- These items remove all stacks of Bleeding and Hemorrhage. Hemorrhage never ends without them.
        CURES =
        {
            "bandage",
            "compostwrap",
            "ghostlyelixir_fastregen",
            "healingsalve",
            "healingsalve_acid",
            "healingsalve_fumarole",
            "mosquitomermsalve",
            "pocketwatch_heal",
            "spider_healer_item",
            "tillweedsalve",
        },

        -- Same as above if who is using it has the skill, otherwise they only remove Bleeding.
        SKILL_CURES =
        {
            bandage_butterflywings = "walter_camp_firstaid",
        },

        -- Immune only to Hemorrhage, they can still have Bleeding if nothing else blocks it.
        PREFABS_BLACKLIST =
        {
            "bat_boss_shadow",
            "mutatedbearger",
            "mutateddeerclops",
            "sharkboi",
            "toadstool_dark",
            "worm_boss_shadow",
            "worm_boss_shadow_dirt",
        },

        -- Same as above but only while they are enraged.
        ENRAGED_BLACKLIST =
        {
            "klaus",
            "dragonfly",
        },
    },
}

TUNING.OE_ACCESSORIES =
{
    BLACK_ROSE =
    {
        PERISHTIME = 480 * 20,
        DAMAGE_REFLECT = 0.50,
        CHANCE = 0.01, -- This is not chance to reflect, it's chance to spawn a black rose.
    },

    BOOTS_MOOSE =
    {
        ANNOYANCE = true, -- Make a config later.
        PERISHTIME = 480 * 10,
        SPEEDMULT = 1.25,
        MOISTURE_THRESHOLD = 50,
    },

    CATCUBE =
    {
        PERISHTIME = 480 * 20,
        DAMAGE_MULT = 1.25,
        DEFENSE_MULT = 0.10,

        SANITY =
        {
            MIN = 1,
            MAX = 3,
        },
    },

    CRIT_STONE =
    {
        MAX_STACKS = 15,
        STACK = 0.25 / 15, -- 25% on total.

        CRITDAMAGE =
        {
            MODIFIER = 10,
        },

        VALID_TARGET_TAGS = {},

        INVALID_TARGET_PREFABS =
        {
            alterguardian_phase1 = true,
            alterguardian_phase2 = true,
        },
    },

    GLOVES_LIFESTEAL =
    {
        PERISHTIME = 480 * 2,

        AMOUNT = 0.10,
        DURATION = 5,
        INTERVAL = 0.5,
    },

    HONEYBOTTLE =
    {
        PERISHTIME = 480 * 40,
    },

    LUCK_DICE =
    {
        MIN = 0,
        MAX = 2,
        SCORE = 1400,
    },

    MAGIC_CANDLE =
    {
        FUEL = 480,
        SHADOWLEVEL = 1,
        SANITY_RADIUS = 200,

        FOLLOWER =
        {
            WALKSPEED = 7,
            RUNSPEED = 7,
        },
    },

    MINOTAURBLOOD =
    {
        BONUS = 50,
        BONUS_WANDA = 1.5,
        SHADOWLEVEL = 1,
    },

    MINOTAURBOOK =
    {
        BONUS = 50,
        SHADOWLEVEL = 1,
    },

    MINOTAURFRUIT =
    {
        BONUS = 50,
        PENALTY = 25,
        SHADOWLEVEL = 1,
    },

    BISHOPHEAD =
    {
        USES = 20,
        SLOW = 0.9,
        DAMAGE = 40,
        COOLDOWN = 10,
    },

    MOON_PENDANT =
    {
        FUEL = 480 * 1.5,
        FUEL_REGEN_TICK = 20,
        FUEL_REGEN_PERCENT = 0.02,
        CHANCE = 0.02, -- Chance from dropping.

        DAMAGE =
        {
            FULL = 1.20,
            GLASSED = 1.20,
        },

        SPEED =
        {
            QUARTER = 1.05,
            HALF = 1.10,
            THREEQUARTER = 1.15,
            FULL = 1.20,
            GLASSED = 1.20,
        },

        HEALTH =
        {
            FULL = 1,
            GLASSED = 1,
        },

        PREFABS_BLACKLIST =
        {
            "alterguardian_phase1",
            "alterguardian_phase2",
            "alterguardian_phase3",
            "alterguardian_phase3dead",
            "alterguardian_phase1_lunarrift",
        },
    },

    RING_GEMS =
    {
        SHADOWLEVEL = 1,

        RED =
        {
            USES = 100,
            FREEZING_DAMAGE = 1,

            TEMPERATURE =
            {
                MIN = 2,
                MAX = 3,
            },
        },

        BLUE =
        {
            USES = 100,
            OVERHEAT_DAMAGE = 1,

            TEMPERATURE =
            {
                MIN = -3,
                MAX = -2,
            },
        },

        PURPLE =
        {
            USES = 100,

            CRITDAMAGE =
            {
                MODIFIER = 10, -- +10% Damage.

                CHANCE =
                {
                    MIN = 0.01,
                    MAX = 0.40,
                },
            },
        },

        ORANGE =
        {
            USES = 100,
            WORKEFFICIENCY_MULT = 2,

            ALLOWED_ACTIONS =
            {
                [ACTIONS.PICK] = true,
                [ACTIONS.HARVEST] = true,
                [ACTIONS.BUILD] = true,
                [ACTIONS.DISMANTLE] = true,
                [ACTIONS.TAKEITEM] = true,
                [ACTIONS.TAKESINGLEITEM] = true,
            },
        },

        YELLOW =
        {
            USES = 100,
            MIN_ATTACK_PERIOD_MULT = 0.75,

            SANITY =
            {
                MIN = 1,
                MAX = 3,
            },

            ALLOWED_ACTIONS =
            {
                [ACTIONS.ATTACK] = true,
            },
        },

        GREEN =
        {
            USES = 25,
            DUPLICATE_CHANCE = 0.10,

            RECIPE_BLACKLIST = -- You can't duplicate these!
            {
                "greenamulet",
                "greenstaff",
                "accessory_greenring",
            },
        },

        BLACK =
        {
            USES = 100,

            AOE =
            {
                RANGE = 2.5,
                DAMAGE_MULT = 0.6,
                DAMAGE_PERCENT = 0.5,
            },
        },

        OPALPRECIOUS =
        {
            USES = 15,

            DEBUFF =
            {
                THRESHOLD =
                {
                    NORMAL = 0.25,
                    WANDA = 0.10,
                },

                DURATION = 10,
                COOLDOWN = 30,
            },
        },
    },

    WAGDRONEALLY =
    {
        USES = 100,

        FOLLOWER =
        {
            WALKSPEED = 7,
            RUNSPEED = 7,

            DAMAGE = 60,
            ATTACK_PERIOD = 6,
        },
    },
}

TUNING.OE_AMULETS =
{
    BLACK =
    {
        FUEL = 480,
        
        DEBUFF =
        {
            MULT = 0.05,
            HEALTH = -5,
            PERIOD = 10,
            MODIFIER = -0.20,
        },
    },
}

TUNING.OE_BOOKS =
{
    BIRCHNUT =
    {
        USES = 4,
        EXIT_TIME = 5 * 60,

        AMOUNT = -- Amount of birchnutters spawned.
        {
            MIN = 4,
            MAX = 8,
        },
    },

    LOOTING =
    {
        USES = 3,

        DEBUFF =
        {
            MODIFIER = 2.5,
            DURATION = 60 * 5,
            RADIUS = 20,
            MAX_STACKS = 3,
        },
    },

    LUNARSTRIKE =
    {
        USES = 3,
        RADIUS = 20,

        MAX_TARGETS = 10,
        INTERVAL = 0.50,

        BEAM =
        {
            DAMAGE = 150,
            DAMAGE_TICK = 30,
            PLANAR_DAMAGE = 150,
            PLANAR_DAMAGE_TICK = 30,
            DOT_INTERVAL = 12,
            RADIUS = 4.1,
        },
    }
}

TUNING.OE_WX78_MODULES =
{
    SCANNABLE_TAGS =
    {
        "tentacle_pillar_alive",
    },

    MAXSTATS =
    {
        USES = 4,

        HEALTH = 40,
        HEALTH_MULT = 2.5,

        HUNGER = 100,
        HUNGER_MULT = 0.80,

        SANITY = 100,
        SANITY_MULT = 100 / (300 * 10),

        ARMOR_MULT = 2,
    },

    WATERPROOF =
    {
        USES = 4,

        WATERPROOFNESS = 0.25,
        WATERPROOFNESS_MULT = 2,
    },

    SHADOWBOT =
    {
        USES = 4,

        RETALIATION_TIME = 4,

        SHADOWDASH =
        {
            HUNGER = 15,

            COOLDOWN =
            {
                NORMAL = 15,
                BETA_CIRCUITS_2 = 10,
            },
        },

        SHADOWSHIELD =
        {
            SANITY = 15,
            COOLDOWN = 5,
        },

        CRITDAMAGE =
        {
            MODIFIER =
            {
                BETA_CIRCUITS_2 = 10,
            },

            CHANCE =
            {
                BETA_CIRCUITS_2 = 0.10,
            },
        },

        SHADOWLUNGER =
        {
            HITS = 6,

            COOLDOWN =
            {
                NORMAL = 20,
                BETA_CIRCUITS_2 = 15,
            },

            DAMAGE = 15,

            DAMAGE_MULT =
            {
                NORMAL = 1,
                BETA_CIRCUITS_2 = 1.10,
            },
        },
    },

    LUNARBOT =
    {
        USES = 4,

        RETALIATION_TIME = 4,

        DAMAGE_MODIFIER = 1.10,
        MIN_ATTACK_PERIOD_MULT = 0.90,

        CRITDAMAGE =
        {
            MODIFIER =
            {
                BETA_CIRCUITS_2 = 10,
            },

            CHANCE =
            {
                BETA_CIRCUITS_2 = 0.10,
            },
        },

        GODMODE =
        {
            DURATION =
            {
                NORMAL = 1,
                BETA_CIRCUITS_2 = 2,
            },

            COOLDOWN =
            {
                NORMAL = 3,
                BETA_CIRCUITS_2 = 2,
            },
        },
    },

    THIEF =
    {
        USES = 4,

        LOOT =
        {
            CHANCE = 0.10,
            MODIFIER = 2.5,
        },
    },
}

TUNING.OE_BLOWPIPE =
{
    ENABLED = GetModConfigData("BLOWPIPE_CHANGES"),

    RANGE =
    {
        MIN = 8,
        MAX = 10,
    },
}

TUNING.OE_BLOWPIPE_RUINS =
{
    RANGE =
    {
        MIN = 10,
        MAX = 14,
    },

    ULT =
    {
        CAN_ULT = true,
        DAMAGE = 17,
        RANGE = 16,
        SPEED = 25,
        RETICULE = 6.5,
        COOLDOWN = 15,
        DELAY = 2 * _G.FRAMES,
        PROJ_COUNT = 5,
        PROJ_DELAY = 0.08,
    },
}

TUNING.OE_BLOWPIPEAMMO =
{
    CLEAN_UP = true,

    OVERRIDES =
    {
        bee = "blowpipeammo_bee_proj",
        killerbee = "blowpipeammo_killerbee_proj",
        mosquito = "blowpipeammo_mosquito_proj",
        houndstooth = "houndstooth_proj",
    },

    COMMON =
    {
        DAMAGE = 22.5,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 10,
    },

    HEAVY =
    {
        DAMAGE = 51,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 2,
    },

    SUNDERING =
    {
        DAMAGE = 0,
        RANGE = 30,
        SPEED = 50,
        CHANCE = 1.00,

        STACKSIZE = 
        {
            MIN = 3,
            MAX = 5,
        },

        DEBUFF =
        {
            MODIFIER = -0.10,
            DURATION = 10,
            MAX_STACKS = 3,
        },
    },

    FIRE =
    {
        DAMAGE = 0,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 2,
        BURN_TYPE = false,
    },

    SLEEP =
    {
        DAMAGE = 0,
        SLEEPINESS = 1,
        SLEEP_TIME = 15,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 2,
    },

    ELECTRIC =
    {
        DAMAGE = 60,
        DRY_MULT = 1.5,
        WET_MULT = 2.5,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 2,
    },

    MOOSE =
    {
        DAMAGE = 34,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 3,

        TORNADO =
        {
            DAMAGE = 5,
            CHANCE = 0.30,
            DURATION = 5,
            WALKSPEED = 25 * 0.33,
            RUNSPEED = 25,
        },
    },

    MALBATROSS =
    {
        DAMAGE = 51,
        RANGE = 30,
        SPEED = 50,
        AMOUNT = 3,

        AOE =
        {
            DAMAGE = 22.5,
            RADIUS = 2,
        },
    },

    BEE =
    {
        DAMAGE = 10,
        RANGE = 30,
        SPEED = 50,
        AGGRO_RADIUS = 10,
    },

    MOSQUITO =
    {
        DAMAGE = 3,
        RANGE = 30,
        SPEED = 50,
        AGGRO_RADIUS = 10,
    },
}

TUNING.OE_BOOMERANG =
{
    ENABLED = GetModConfigData("BOOMERANG_CHANGES"),

    USES = 10,
    DAMAGE = 27.2,
    CAN_AUTO_CATCH = true,

    RANGE =
    {
        MIN = 12,
        MAX = 16,
    },

    RICOCHET =
    {
        CAN_RICOCHET = true,
        MAX_TARGETS = 3,
        DAMAGE_LOSS = 0.10,
        DAMAGE_MIN = 10,
        DISTANCE = 10,
    },
}

TUNING.OE_FIRESTAFF =
{
    ENABLED = GetModConfigData("FIRESTAFF_CHANGES"),

    USES = 100,
    DAMAGE = 0, -- The actual staff deals no damage, projectile handles it instead.
    SANITY = -2,
    BURN_TYPE = true,
    SHADOWLEVEL = 1,

    RANGE =
    {
        MIN = 10, 
        MAX = 15,
    },

    PROJECTILE =
    {
        DELAY = 4 * _G.FRAMES,
        SPEED = 30,
        DAMAGE = 34,
    },
}

TUNING.OE_FIRESTAFF_UPGRADED =
{
    ENABLED = true,

    USES = 200,
    DAMAGE = 0,
    SANITY = -3,
    BURN_TYPE = true,
    SHADOWLEVEL = 2,
    CAN_REPAIR = true,

    RANGE =
    {
        MIN = 10, 
        MAX = 20,
    },

    PROJECTILE =
    {
        DELAY = 4 * _G.FRAMES,
        SPEED = 30,
        DAMAGE = 68,
    },

    ULT =
    {
        CAN_ULT = true,
        RANGE = 12,
        RETICULE = 7,
        USES = 15,
        COOLDOWN = 25,
        DAMAGE = 250,
        RADIUS = 4.1, -- Tied to the reticule, don't change.
        SANITY = -100,

        COMBAT_IGNORE_PREFABS =
        {

        },

        COMBAT_IGNORE_TAGS =
        {
            "meteor_immune",
        },

        WORKABLE_IGNORE_PREFABS =
        {
            "punchingbag", -- Ignore dummy targets because of DPS testing, yay.
            "punchingbag_lunar",
            "punchingbag_shadow",
        },

        WORKABLE_IGNORE_TAGS =
        {
            "meteor_immune",
        },
    },
}

TUNING.OE_ICESTAFF =
{
    ENABLED = true,

    USES = 20,
    DAMAGE = 0,
    SANITY = -1,
    SHADOWLEVEL = 1,

    RANGE =
    {
        MIN = 10, 
        MAX = 15,
    },

    PROJECTILE =
    {
        DELAY = 4 * _G.FRAMES,
        SPEED = 30,
        DAMAGE = 0,
    },
}

TUNING.OE_ICESTAFF_UPGRADED =
{
    ENABLED = true,

    USES = 200,
    DAMAGE = 0,
    SANITY = -3,
    SHADOWLEVEL = 2,
    CAN_REPAIR = true,

    RANGE =
    {
        MIN = 10, 
        MAX = 20,
    },

    PROJECTILE =
    {
        DELAY = 4 * _G.FRAMES,
        SPEED = 30,
        DAMAGE = 51,
    },

    ULT =
    {
        CAN_ULT = true,
        RANGE = 12,
        RETICULE = 7,
        USES = 15,
        COOLDOWN = 25,
        RADIUS = 4.1, -- Tied to the reticule, don't change.
        SANITY = -100,

        ICE_TILE =
        {
            DURATION = 30,
        },

        PREFABS_TO_CONVERT = -- Any prefab inserted in here will be converted by the ice geyser.
        {
            rock1 =
            {
                prefab = "rock_ice_temperature",
                chance = 1.00,
            },

            rock2 =
            {
                prefab = "rock_ice_temperature",
                chance = 1.00,
            },

            rock_flintless =
            {
                prefab = "rock_ice_temperature",
                chance = 1.00,
            },

            rock_moon =
            {
                prefab = "rock_ice_temperature",
                chance = 1.00,
            },

            rocks =
            {
                prefab = "ice",
                chance = 1.00,
            },
        },
    },

    DEBUFF =
    {
        MODIFIER =
        {
            SPEED = 0.9,
            DAMAGE = 0.9,
        },

        DURATION = 10,
        MAX_STACKS = 3,
    },
}

TUNING.OE_HOWLITZER =
{
    ENABLED = GetModConfigData("HOWLITZER_CHANGES"),

    STACKSIZE = true,
    CAN_USE_DARTS = true,

    RANGE =
    {
        MIN = 12,
        MAX = 16,
    },

    ULT =
    {
        CAN_ULT = true,
        MULT = 1,
        RANGE = 16,
        SPEED = 25,
        RETICULE = 6.5,
        EXPLOSION_RADIUS = 3,
        COOLDOWN = 15,
        DELAY = 4 * _G.FRAMES,
    },
}

TUNING.OE_FROZENSWORD =
{
    USES = 120,
    HEAT = -10,
    COOLDOWN = 6,

    CRITDAMAGE =
    {
        CHANCE =
        {
            NORMAL = 0.05,
            WINTER = 0.15,
        },

        DAMAGE =
        {
            NORMAL = 5,
            WINTER = 15,
        },
    },

    DAMAGE =
    {
        NORMAL = 51,
        WINTER = 75,
    },

    COLDNESS =
    {
        MIN = 1,
        MAX = 100,
    },
}

TUNING.OE_ABACUS =
{
    USES = 50,
    EXPONENT = 6,

    DAMAGE =
    {
        MIN = 13.6,
        MAX = 115.3,
    },

    SMART_CHARACTERS = -- Characters in here deals extra damage.
    {
        "wilson",
        "wx78",
        "wickerbottom",
        "wanda",
    },

    DUMB_CHARACTERS = -- Characters in here deals less damage.
    {
        "willow",
        "wolfgang",
        "wathgrithr",
        "webber",
        "wortox",
        "wormwood",
        "wurt",
        "wonkey",
    },
}

TUNING.OE_ROCKYGAUNTLET =
{
    DAMAGE = 68,
    USES = 120,
    ROCK_TRIBUTE = 12,
    SLOW = 0.8,
    MIN_ATTACK_PERIOD_MULT = 0.75,

    EFFICIENCY =
    {
        HAMMER = 5,
    },
}

TUNING.OE_HATS =
{
    DIVING =
    {
        CONDITION = 850,
        ABSORPTION = 0.90,
        SLOW = 0.85,

        DROWNING =
        {
            DAMAGE = 100,
        },
    },

    MONKEYQUEENCROWN =
    {
        GOLDVALUE = 20,
        
        -- Stuff you need to give to Monkey Queen.
        BANANA_REQUIREMENTS =
        {
            stash_map = 1,
            blackflag = 1,
            cave_banana = 3,
            cave_banana_cooked = 3,
            bananapop = 5,
            bananajuice = 5,
            frozenbananadaiquiri = 5,
        },
    },
}

TUNING.OE_POWDERMONKEYALLY =
{
    ALLY_FOOD_PREFABS =
    {
        "cave_banana",
        "cave_banana_cooked",
        "bananapop",
        "bananajuice",
        "frozenbananadaiquiri",
    },

    ALLY_FOOD_TAGS = {},

    LOYALTY =
    {
        PER_HUNGER = 480 / 25,
        MAX_TIME = 2.5 * 480,
        MAX_TIME_POLITENESS = 0.50 * 480,
    },
}

TUNING.OE_BIRCHNUTDRAKEALLY =
{
    HEALTH = 100,

    REGEN =
    {
        AMOUNT = 10,
        PERIOD = 5,
    },

    DAMAGE = 10,
    PERIOD = 2,

    RANGE =
    {
        MIN = 2.5,
        MAX = 3,
    },

    WALKSPEED = 3.5,
    RUNSPEED = 3.5,
}

TUNING.OE_COMPASS_KLAUS =
{
    FUEL = 480 * 4,
    UPDATE_PERIOD = 0.5,

    TARGETS =
    {
        {
            tag = "klaus_sack",
            prefab = "klaus_sack",
            name = _G.STRINGS.NAMES.KLAUS_SACK, -- For GetDisplayName.
        },
    },
}

TUNING.OE_WAGSTAFF_RADIO =
{
    TEND_RANGE = 12,
    MAX_FORECAST_TIME = 480 * 30,
}

TUNING.OE_WAGSTAFF_TRACKER =
{
    DISTANCES =
    {
        { maxdist = 50,  describe = "hot",    pingtime = 1 },
        { maxdist = 100, describe = "warmer", pingtime = 2 },
        { maxdist = 200, describe = "warm",   pingtime = 4 },
        { maxdist = 400, describe = "cold",   pingtime = 8 },
    },

    MAX_DISTANCE = 300,
    DEFAULT_PING = 8,

    SPECIAL_PREFAB_LIST =
    {
        ["dug_grass"] =
        {
            grass = true,
        },

        ["dug_sapling"] =
        {
            sapling = true,
        },

        ["dug_berrybush"] =
        {
            berrybush = true,
        },

        ["dug_berrybush2"] =
        {
            berrybush2 = true,
        },

        ["dug_berrybush_juicy"] =
        {
            berrybush_juicy = true,
        },

        ["dug_marsh_bush"] =
        {
            marsh_bush = true,
        },

        ["dug_sapling_moon"] =
        {
            sapling_moon = true,
        },

        ["dug_rock_avocado_bush"] =
        {
            rock_avocado_bush = true,
        },

        ["dug_bananabush"] =
        {
            bananabush = true,
        },

        ["dug_monkeytail"] =
        {
            monkeytail = true,
        },

        ["bootleg"] =
        {
            oceanwhirlbigportal = true,
        },
    },
}

TUNING.OE_VAULT_DAGGER =
{
    USES = 250,

    DAMAGE = 51,
    COOLDOWN = 2,
    SHADOWLEVEL = 2,

    COMBO_AMOUNT = 5,
    COMBO_TIMEOUT = 3,

    TALK_CHANCE = 0.35,

    CRITDAMAGE =
    {
        CHANCE = 0.20,
    },

    ULT =
    {
        CAN_ULT = true,
        RANGE = 10,
    },
}

TUNING.OE_VAULT_SPEAR =
{
    USES = 200,

    DAMAGE = 68,
    HULL_DAMAGE = 75,

    COOLDOWN = 30,
    SHADOWLEVEL = 2,

    CRITDAMAGE =
    {
        MODIFIER = 20,
    },

    LIFESTEAL =
    {
        AMOUNT = 0.01, -- I tried 0.05, 0.10 and they were waaaay to high.
        DURATION = 1.5,
    },

    ULT =
    {
        CAN_ULT = true,
        USES = 3, -- Per target hit.
        RANGE = 20,
        RADIUS = 6.5, -- Radius is the AOE, not cast range.
        CRIT_RADIUS = 3,
    },
}

TUNING.OE_SLINGSHOTPARTS =
{
    BANDS =
    {
        BEARGER =
        {
            RANGE_MULT = 3,
            SPEED_MULT = 1.3,

            CRITDAMAGE =
            {
                MODIFIER = 30,
            },
        },
    },

    HANDLES =
    {
        DRAGONFLY =
        {
            SPEEDUP = 3,

            TIMEOUT =
            {
                SHOOT = 7,
                SPECIAL = 11,
            },

            CRITDAMAGE =
            {
                CHANCE = 0.30,
            },
        },
    },
}

TUNING.OE_SLINGSHOTAMMO =
{
    EXECUTE =
    {
        DAMAGE = 51,
        KILL_CHANCE = 0.10,

        TAGS_BLACKLIST =
        {
            "player", -- Imagine getting oneshot in PVP lololol.
            "epic",
            "smallepic",
            "domesticated",
        },

        PREFABS_BLACKLIST = {},
    },

    OPALPRECIOUS =
    {
        DAMAGE = 51,
        DURATION = 2,
    },
}

TUNING.OE_SHADOWLUNGER =
{
    MAX_ACTIVE = 6,
    AGGRO_RADIUS = 24,

    HITS = 3,
    COOLDOWN = 20,
    GRACE_PERIOD = 3,

    COUNT = 6,
    INTERVAL = 0.10,
    SPAWN_DIST = 4,

    DAMAGE = 10,
    DAMAGE_MULT = 1,
}

TUNING.OE_BALATRO_DECK =
{
    CAN_REPAIR = true,

    USES = 108, -- One per card, two full decks with their jokers.
    SPEED = 25,
    JOKERS_PER_DECK = 2,

    TRADE =
    {
        CARDS = 52, -- Size of the deck that JIMBO wants.
        LINE_DURATION = 3,
        CAMERA_DISTANCE = 18,
        CAMERA_RANGE_MIN = 8,
        CAMERA_RANGE_MAX = 15,
    },

    RANGE =
    {
        MIN = 10,
        MAX = 12,
    },

    DAMAGE =
    {
        MIN = 34, -- Two.
        MAX = 51, -- Aces and Jokers.
    },

    DIAMONDS =
    {
        COLDNESS = 0.15,
    },

    KNOCKBACK =
    {
        STRENGTH = 0.6,
        STRENGTH_PER_POWER = 0.05,
        SHOVE_SPEED = 12, -- Creatures without a knockback animation.
        SHOVE_DURATION = 0.25,
        COLLISION_RADIUS = 1.5,
        COLLISION_DAMAGE = 17,
    },

    HEARTS =
    {
        HEAL = 1,
        HEAL_PER_POWER = 0.5,
        DURATION = 3,
        INTERVAL = 0.5,
    },

    RANKS =
    {
        PAIR_MULT = 0.5,

        JUMP_RADIUS = 6,
        JUMP_MULT = 0.5,

        SHOCK_DAMAGE = 20,

        SPEED_MULT = 1.25,
        SPEED_DURATION = 20,

        JACKPOT_CHANCE = 0.01, -- Not affected by Luck.
        JACKPOT_DAMAGE = 777, -- Not affected by damage multipliers.

        WOUNDED_PERCENT = 0.35,
        WOUNDED_MULT = 1,

        BURST_RADIUS = 3,
        BURST_MULT = 0.6,

        SILENCE_DURATION = 5,

        COURT_RADIUS = 4,

        DECREE_HEAL_MULT = 2, -- Lifesteal doesn't have stacks.
    },

    ACES =
    {
        EXECUTE_PERCENT = 0.40,
        EXECUTE_DAMAGE = 75,

        FREEZE_RADIUS = 4,
        FREEZE_COLDNESS = 10,

        SLEEP_RADIUS = 4,
        SLEEPINESS = 10,
        SLEEP_DURATION = 15,

        HEAL = 40,
        HEAL_RADIUS = 12,
        HEAL_DURATION = 5,
        HEAL_INTERVAL = 0.5,
    },

    JOKERS =
    {
        WILSON =
        {
            RADIUS = 4,
            DAMAGE = 51,
            CHANCE = 0.60,

            LOOT =
            {
                goldnugget      = 3,
                nightmarefuel   = 1,
                gears           = 0.8,
                bluegem         = 0.8,
                redgem          = 0.8,
                moonrocknugget  = 0.6,
                honeycomb       = 0.6,
                houndstooth     = 0.6,
                purplegem       = 0.2,
                livinglog       = 0.2,
                tentaclespots   = 0.2,
            },
        },

        WILLOW =
        {
            RADIUS = 4.5,
            DAMAGE = 51,
        },

        WOLFGANG =
        {
            RADIUS = 4.5,
            DAMAGE = 75,
            DAMAGE_MIGHTY = 150, -- At 100% Mightiness.
            MIGHTINESS = 30,
        },

        WENDY =
        {
            RADIUS = 6,
            DAMAGE = 34,
            DURATION = 15,
            VEX_MULT = 1.30,
            ABIGAIL_HEAL = 200,
        },

        WX78 =
        {
            RADIUS = 8,
            DAMAGE = 30,
            JUMPS = 15,
            INTERVAL = 0.1,
        },

        WICKERBOTTOM =
        {
            BOOKS = 2,
            RADIUS = 5,

            LIGHTNINGS = 4,
            LIGHTNING_DAMAGE = 30,

            TENTACLES = 4,

            SLEEPINESS = 10,
            SLEEP_DURATION = 15,

            BEES = 4,
            BEES_DURATION = 30,

            COLDNESS = 10,

            WEB_DURATION = 15,
        },

        WOODIE =
        {
            DAMAGE = { 34, 34, 51 },
            LEIF_MULT = 2,
        },

        WES =
        {
            RADIUS = 6,
            DURATION = 5,
            SANITY = -20,
            BOX_SCALE = 1.6,
            BACKFIRE_CHANCE = 0.25,
        },

        WAXWELL =
        {
            SHADOWS = 6,
            DAMAGE = 20,
            RADIUS = 6, -- Looks for another target if the card already killed the first one.
        },

        WATHGRITHR =
        {
            RADIUS = 4,
            DAMAGE = 60,
            INSPIRATION = 25,
            BUFF_RADIUS = 16,
            BUFF_DURATION = 15,
            BUFF_HEALTH = 1, -- Per hit.
            BUFF_SANITY = 1,
        },

        WEBBER =
        {
            SPIDERS = 5,
            DURATION = 30,

            PREFABS =
            {
                "spider",
                "spider_warrior",
                "spider_hider",
                "spider_spitter",
                "spider_dropper",
                "spider_moon",
                "spider_healer",
            },
        },

        WINONA =
        {
            SNAP_HEIGHT = 3, -- Lower for small creatures and higher for large ones.
            RADIUS = 4,
            DAMAGE = 68,
            DAMAGE_AREA = 34,
        },

        WARLY =
        {
            RADIUS = 12,
            HUNGER_PERCENT = 0.50,

            -- DURATION = 25,
            -- HEAL = 15,
            -- DAMAGE_MULT = 1.25,
            -- DAMAGE_TAKEN_MULT = 0.75,
        },

        WORTOX =
        {
            SOULS_PERCENT = 0.50,
        },

        WORMWOOD =
        {
            RADIUS = 7,
            DAMAGE = 51, -- Only once for each target.
            JUMPS = 4,
            INTERVAL = 0.25,
        },

        WURT =
        {
            MOISTURE_PERCENT = 0.50,
            MERMS = 2,
            DURATION = 30,
        },

        WALTER =
        {
            RADIUS = 12,
            DURATION = 15,
            DAMAGE_MULT = 1.15,
            DAMAGE_TAKEN_MULT = 0.85,
        },

        WANDA =
        {
            MULT = 0.75,
        },
    },
}