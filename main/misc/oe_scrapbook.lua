-- Scrapbook code done by LeWasp: https://steamcommunity.com/id/mpinheiro19
local _G               = GLOBAL
local require          = _G.require
local ScrapbookPrefabs = require("scrapbook_prefabs")
local ScrapbookData    = require("screens/redux/scrapbookdata")

-- Perishable References.
--[[
    TUNING.PERISH_SUPERFAST  = 1440  - 3  DAYS
    TUNING.PERISH_FAST       = 2880  - 6  DAYS
    TUNING.PERISH_FASTISH    = 3840  - 8  DAYS
    TUNING.PERISH_MED        = 4800  - 10 DAYS
    TUNING.PERISH_SLOW       = 7200  - 15 DAYS
    TUNING.PERISH_PRESERVED  = 9600  - 20 DAYS
    TUNING.PERISH_SUPERSLOW  = 19200 - 40 DAYS
    TUNING.RABBIT_PERISHTIME = 2400  - 5  DAYS
]]--

-- Fuel References.
--[[
    TUNING.TINY_FUEL      = 7.5
    TUNING.SMALL_FUEL     = 15
    TUNING.MED_FUEL       = 45
    TUNING.MED_LARGE_FUEL = 90
    TUNING.LARGE_FUEL     = 180
    TUNING.HUGE_FUEL      = 270
]]--

local function AddScrapbookDeps(data, prefabs, deps)
    for _, prefab in ipairs(prefabs) do
        if data[prefab] ~= nil then
            data[prefab].deps = data[prefab].deps or {}

            for _, dep in ipairs(deps) do
                table.insert(data[prefab].deps, dep)
            end
        end
    end
end

local function RemoveScrapbookDeps(data, prefabs, deps)
    for _, prefab in ipairs(prefabs) do
        if data[prefab] ~= nil and data[prefab].deps ~= nil then
            for i = #data[prefab].deps, 1, -1 do
                for _, dep in ipairs(deps) do
                    if data[prefab].deps[i] == dep then
                        table.remove(data[prefab].deps, i)
                        break
                    end
                end
            end
        end
    end
end

-- Tweaks for vanilla content.
AddScrapbookDeps(ScrapbookData, { "klaus", "daywalker2" }, { "blueprint" })

if TUNING.OE_BLOWPIPE.ENABLED then
    for prefab in pairs(TUNING.OE_RECIPES_TO_REMOVE) do
        ScrapbookData[prefab] = nil
        ScrapbookPrefabs[prefab] = nil
    end

    AddScrapbookDeps(ScrapbookData, { "walrus" }, { "blowpipeammo_sundering" })

    RemoveScrapbookDeps(ScrapbookData, { "walrus" }, { "blowdart_pipe" })
end

if TUNING.OE_BOOMERANG.ENABLED then
    ScrapbookData.boomerang.weaponrange = TUNING.OE_BOOMERANG.RANGE.MIN
    ScrapbookData.boomerang.specialinfo = "BOOMERANG_REWORK"
end

if TUNING.OE_HOWLITZER.ENABLED then
    ScrapbookData.houndstooth_blowpipe.specialinfo = "HOWLITZER_REWORK"
end

-- They are not in the Scrapbook?
--[[
if TUNING.OE_ICESTAFF.ENABLED then
    ScrapbookData.icestaff2.specialinfo = "ICESTAFF2_REWORK"
    ScrapbookData.icestaff3.specialinfo = "ICESTAFF3_REWORK"
end
]]--

if TUNING.OE_FIRESTAFF.ENABLED then
    ScrapbookData.firestaff.weapondamage = TUNING.OE_FIRESTAFF.PROJECTILE.DAMAGE
    ScrapbookData.firestaff.finiteuses = TUNING.OE_FIRESTAFF.USES
    ScrapbookData.firestaff.specialinfo = "FIRESTAFF_REWORK"
end

local OE_SCRAPBOOK_ITEMS =
{
    abacus =
    {
        name           = "abacus",
        prefab         = "abacus",
        tex            = "abacus.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = string.format("%d-%d", TUNING.OE_ABACUS.DAMAGE.MIN, TUNING.OE_ABACUS.DAMAGE.MAX),
        finiteuses     = 50,
        bank           = "abacus",
        build          = "abacus",
        anim           = "idle",
        deps           = { "boards", "twigs", "goldnugget", "researchlab2" },
        specialinfo    = "ABACUS",
    },

    balatro_deck =
    {
        name           = "balatro_deck",
        prefab         = "balatro_deck",
        tex            = "balatro_deck.tex",
        type           = "item",
        subcat         = "weapon",
        repairitems    = { "deckofcards3", "playingcardstandback" },
        weapondamage   = string.format("%d-%d", TUNING.OE_BALATRO_DECK.DAMAGE.MIN, TUNING.OE_BALATRO_DECK.DAMAGE.MAX),
        weaponrange    = TUNING.OE_BALATRO_DECK.RANGE.MIN,
        finiteuses     = TUNING.OE_BALATRO_DECK.USES,
        dapperness     = TUNING.CRAZINESS_SMALL,
        bank           = "balatro_deck",
        build          = "balatro_deck",
        anim           = "idle",
        deps           = { "balatro_machine", "deck_of_cards", "playing_card" },
        specialinfo    = "BALATRO_DECK",
    },

    bishophead_broken =
    {
        name           = "bishophead_broken",
        prefab         = "bishophead_broken",
        tex            = "bishophead_broken.tex",
        type           = "item",
        bank           = "bishophead_broken",
        build          = "bishophead_broken",
        anim           = "idle",
        deps           = { "bishop", "bishop_nightmare" },
    },

    blackamulet =
    {
        name           = "blackamulet",
        prefab         = "blackamulet",
        tex            = "blackamulet.tex",
        type           = "item",
        subcat         = "clothing",
        dapperness     = TUNING.CRAZINESS_MED,
        fueledmax      = TUNING.OE_AMULETS.BLACK.FUEL,
        fueledrate     = 1,
        fueledtype1    = "NIGHTMARE",
        bank           = "amulets_upgraded",
        build          = "amulets_upgraded",
        anim           = "blackamulet",
        deps           = { "blackgem", "nightmarefuel", "thulecite", "ancient_altar" },
        specialinfo    = "BLACKAMULET",
    },

    blackgem =
    {
        name           = "blackgem",
        prefab         = "blackgem",
        tex            = "blackgem.tex",
        type           = "item",
        subcat         = "element",
        stacksize      = TUNING.STACK_SIZE_SMALLITEM,
        healthvalue    = TUNING.OE_MISC.GEMS.HEALTH,
        hungervalue    = TUNING.OE_MISC.GEMS.HUNGER,
        sanityvalue    = TUNING.OE_MISC.GEMS.SANITY,
        foodtype       = "ELEMENTAL",
        bank           = "gems_upgraded",
        build          = "gems_upgraded",
        anim           = "blackgem_idle",
        deps           = { "dragonfly", "ancient_altar", "ancient_altar_broken", "minotaurchest", "sunkenchest", "ruins_statue_head",
        "ruins_statue_mage", "tumbleweed", "ancientfruit_gem", "chessjunk", "ruins_chair" },
    },

    blackmooneye =
    {
        name           = "blackmooneye",
        prefab         = "blackmooneye",
        tex            = "blackmooneye.tex",
        type           = "item",
        build          = "mooneyes_upgraded",
        bank           = "mooneyes_upgraded",
        anim           = "blackgem_idle",
        deps           = { "blackgem", "moonrockcrater" },
        animoffsetbgy  = -55,
        specialinfo    = "MOONEYE",
    },

    blowpipe =
    {
        name           = "blowpipe",
        speechname     = "blowdart_pipe",
        prefab         = "blowpipe",
        tex            = "blowpipe.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = TUNING.UNARMED_DAMAGE,
        weaponrange    = TUNING.OE_BLOWPIPE.RANGE.MAX,
        bank           = "blowpipe",
        build          = "blowpipe",
        anim           = "idle_pipe",
        deps           = { "log", "papyrus", "rope", "researchlab2" },
        specialinfo    = "BLOWPIPE",
    },

    blowpipe_ruins =
    {
        name           = "blowpipe_ruins",
        prefab         = "blowpipe_ruins",
        tex            = "blowpipe_ruins.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = TUNING.UNARMED_DAMAGE,
        weaponrange    = TUNING.OE_BLOWPIPE_RUINS.RANGE.MAX,
        bank           = "blowpipe",
        build          = "blowpipe",
        anim           = "idle_ruins",
        deps           = { "blowpipe", "minotaurhorn", "thulecite", "ancient_altar" },
        specialinfo    = "BLOWPIPE_RUINS",
    },

    blowpipeammo_common =
    {
        name           = "blowpipeammo_common",
        prefab         = "blowpipeammo_common",
        tex            = "blowpipeammo_common.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        weapondamage   = TUNING.OE_BLOWPIPEAMMO.COMMON.DAMAGE,
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "houndstooth", "researchlab2" },
        animoffsetbgy  = -25,
    },

    blowpipeammo_electric =
    {
        name           = "blowpipeammo_electric",
        speechname     = "blowdart_yellow",
        prefab         = "blowpipeammo_electric",
        tex            = "blowpipeammo_electric.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        weapondamage   = TUNING.OE_BLOWPIPEAMMO.ELECTRIC.DAMAGE,
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "electric" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "goldnugget", "feather_canary", "researchlab2" },
        animoffsetbgy  = -25,
        specialinfo    = "BLOWPIPEAMMO_ELECTRIC",
    },

    blowpipeammo_fire =
    {
        name           = "blowpipeammo_fire",
        speechname     = "blowdart_fire",
        prefab         = "blowpipeammo_fire",
        tex            = "blowpipeammo_fire.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "fire" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "charcoal", "feather_robin", "researchlab2" },
        animoffsetbgy  = -25,
        specialinfo    = "BLOWPIPEAMMO_FIRE",
    },

    blowpipeammo_heavy =
    {
        name           = "blowpipeammo_heavy",
        prefab         = "blowpipeammo_heavy",
        tex            = "blowpipeammo_heavy.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        weapondamage   = TUNING.OE_BLOWPIPEAMMO.HEAVY.DAMAGE,
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "heavy" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "houndstooth", "feather_robin_winter", "researchlab2" },
        animoffsetbgy  = -25,
    },

    blowpipeammo_malbatross =
    {
        name           = "blowpipeammo_malbatross",
        prefab         = "blowpipeammo_malbatross",
        tex            = "blowpipeammo_malbatross.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        weapondamage   = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.DAMAGE,
        areadamage     = TUNING.OE_BLOWPIPEAMMO.MALBATROSS.AOE.DAMAGE,
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "malbatross" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "cookiecuttershell", "malbatross_feather", "researchlab2" },
        animoffsetbgy  = -25,
        specialinfo    = "BLOWPIPEAMMO_MALBATROSS",
    },

    blowpipeammo_moose =
    {
        name           = "blowpipeammo_moose",
        prefab         = "blowpipeammo_moose",
        tex            = "blowpipeammo_moose.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        weapondamage   = TUNING.OE_BLOWPIPEAMMO.MOOSE.DAMAGE,
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "moose" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "stinger", "goose_feather", "researchlab2" },
        animoffsetbgy  = -25,
        specialinfo    = "BLOWPIPEAMMO_MOOSE",
    },

    blowpipeammo_sleep =
    {
        name           = "blowpipeammo_sleep",
        speechname     = "blowdart_sleep",
        prefab         = "blowpipeammo_sleep",
        tex            = "blowpipeammo_sleep.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        overridesymbol = { "common", "blowpipeammo", "sleep" },
        anim           = "idle",
        deps           = { "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe", "cutreeds", "stinger", "feather_crow", "researchlab2" },
        animoffsetbgy  = -25,
        specialinfo    = "BLOWPIPEAMMO_SLEEP",
    },

    blowpipeammo_sundering =
    {
        name           = "blowpipeammo_sundering",
        prefab         = "blowpipeammo_sundering",
        tex            = "blowpipeammo_sundering.tex",
        type           = "item",
        subcat         = "blowpipeammo",
        stacksize      = TUNING.STACK_SIZE_PELLET,
        bank           = "blowpipeammo",
        build          = "blowpipeammo",
        anim           = "idle",
        overridesymbol = { "common", "blowpipeammo", "sundering" },
        deps           = { "walrus", "blowpipe", "blowpipe_ruins", "houndstooth_blowpipe" },
        animoffsetbgy  = -25,
        specialinfo    = "DEBUFF_SUNDER",
    },

    book_birchnut =
    {
        name           = "book_birchnut",
        prefab         = "book_birchnut",
        tex            = "book_birchnut.tex",
        type           = "item",
        subcat         = "book",
        craftingprefab = "wickerbottom",
        finiteuses     = TUNING.OE_BOOKS.BIRCHNUT.USES,
        fueledtype     = "BURNABLE",
        fuelvalue      = TUNING.MED_FUEL,
        burnable       = true,
        bank           = "books_upgraded",
        build          = "books_upgraded",
        anim           = "book_birchnut",
        deps           = { "papyrus", "acorn", "livinglog" },
        specialinfo    = "BOOK_BIRCHNUT",
    },

    book_looting =
    {
        name           = "book_looting",
        prefab         = "book_looting",
        tex            = "book_looting.tex",
        type           = "item",
        subcat         = "book",
        craftingprefab = "wickerbottom",
        finiteuses     = TUNING.OE_BOOKS.LOOTING.USES,
        fueledtype     = "BURNABLE",
        fuelvalue      = TUNING.MED_FUEL,
        burnable       = true,
        bank           = "books_upgraded",
        build          = "books_upgraded",
        anim           = "book_looting",
        deps           = { "papyrus", "nightmarefuel", "blackgem" },
        specialinfo    = "BOOK_LOOTING",
    },

    book_lunarstrike =
    {
        name           = "book_lunarstrike",
        prefab         = "book_lunarstrike",
        tex            = "book_lunarstrike.tex",
        type           = "item",
        subcat         = "book",
        craftingprefab = "wickerbottom",
        finiteuses     = TUNING.OE_BOOKS.LUNARSTRIKE.USES,
        fueledtype     = "BURNABLE",
        fuelvalue      = TUNING.MED_FUEL,
        burnable       = true,
        bank           = "books_upgraded",
        build          = "books_upgraded",
        anim           = "book_lunarstrike",
        deps           = { "papyrus", "purebrilliance", "lunar_seed" },
        specialinfo    = "BOOK_LUNARSTRIKE",
    },

    compass_klaus =
    {
        name           = "compass_klaus",
        prefab         = "compass_klaus",
        tex            = "compass_klaus.tex",
        type           = "item",
        subcat         = "tool",
        weapondamage   = TUNING.UNARMED_DAMAGE,
        bank           = "compass_klaus",
        build          = "compass_klaus",
        anim           = "idle",
        deps           = { "klaus", "charcoal", "klaussackkey", "klaus_sack" },
        specialinfo    = "COMPASS_KLAUS",
    },

    divinghat =
    {
        name           = "divinghat",
        prefab         = "divinghat",
        tex            = "divinghat.tex",
        type           = "item",
        subcat         = "armor",
        armor          = TUNING.OE_HATS.DIVING.CONDITION,
        absorb_percent = TUNING.OE_HATS.DIVING.ABSORPTION,
        waterproofer   = TUNING.WATERPROOFNESS_ABSOLUTE,
        snowmandecor   = true,
        bank           = "divinghat",
        build          = "hat_diving",
        anim           = "anim",
        deps           = { "sunkenchest" },
        specialinfo    = "DIVINGHAT",
    },

    firestaff_upgraded =
    {
        name           = "firestaff_upgraded",
        prefab         = "firestaff_upgraded",
        tex            = "firestaff_upgraded.tex",
        type           = "item",
        subcat         = "weapon",
        repairitems    = { "redgem" },
        weapondamage   = TUNING.OE_FIRESTAFF_UPGRADED.PROJECTILE.DAMAGE,
        weaponrange    = TUNING.OE_FIRESTAFF_UPGRADED.RANGE.MIN,
        areadamage     = TUNING.OE_FIRESTAFF_UPGRADED.ULT.DAMAGE,
        finiteuses     = TUNING.OE_FIRESTAFF_UPGRADED.USES,
        bank           = "staffs_upgraded",
        build          = "staffs_upgraded",
        anim           = "redstaff",
        animoffsetx    = 15,
        animoffsety    = 30,
        animoffsetbgx  = 25,
        animoffsetbgy  = -80,
        deps           = { "dragonfly", "redgem", "nightmarefuel", "livinglog" },
        specialinfo    = "FIRESTAFF_UPGRADED",
    },

    frozensword =
    {
        name           = "frozensword",
        prefab         = "frozensword",
        tex            = "frozensword.tex",
        type           = "item",
        subcat         = "weapon",
        repairitems    = { "bluegem" },
        weapondamage   = string.format("%d-%d", TUNING.OE_FROZENSWORD.DAMAGE.NORMAL, TUNING.OE_FROZENSWORD.DAMAGE.WINTER),
        finiteuses     = TUNING.OE_FROZENSWORD.USES,
        bank           = "frozensword",
        build          = "frozensword",
        anim           = "idle",
        animoffsety    = 35,
        animoffsetbgx  = 15,
        animoffsetbgy  = -70,
        deps           = { "deerclops" },
        specialinfo    = "FROZENSWORD",
    },

    icestaff_upgraded =
    {
        name           = "icestaff_upgraded",
        prefab         = "icestaff_upgraded",
        tex            = "icestaff_upgraded.tex",
        type           = "item",
        subcat         = "weapon",
        repairitems    = { "bluegem" },
        weapondamage   = TUNING.OE_ICESTAFF_UPGRADED.PROJECTILE.DAMAGE,
        weaponrange    = TUNING.OE_ICESTAFF_UPGRADED.RANGE.MIN,
        finiteuses     = TUNING.OE_ICESTAFF_UPGRADED.USES,
        bank           = "staffs_upgraded",
        build          = "staffs_upgraded",
        anim           = "bluestaff",
        animoffsetx    = -10,
        animoffsety    = 30,
        animoffsetbgx  = 25,
        animoffsetbgy  = -80,
        deps           = { "klaus", "bluegem", "nightmarefuel", "livinglog" },
        specialinfo    = "ICESTAFF_UPGRADED",
    },

    monkeyqueencrownhat =
    {
        name           = "monkeyqueencrownhat",
        prefab         = "monkeyqueencrownhat",
        tex            = "monkeyqueencrownhat.tex",
        type           = "item",
        subcat         = "clothing",
        waterproofer   = TUNING.WATERPROOFNESS_SMALL,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        snowmandecor   = true,
        bank           = "monkeyqueencrownhat",
        build          = "hat_monkeyqueencrown",
        anim           = "anim",
        animoffsetx    = 5,
        animoffsety    = 10,
        animoffsetbgx  = -10,
        animoffsetbgy  = -15,
        deps           = { "monkeyqueen" },
        specialinfo    = "MONKEYQUEENCROWNHAT",
    },

    rockyclaw =
    {
        name           = "rockyclaw",
        prefab         = "rockyclaw",
        tex            = "rockyclaw.tex",
        type           = "item",
        bank           = "rockyclaw",
        build          = "rockyclaw",
        anim           = "r2",
        deps           = { "rocky", "rockygauntlet" },
    },

    rockygauntlet =
    {
        name           = "rockygauntlet",
        prefab         = "rockygauntlet",
        tex            = "rockygauntlet.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = TUNING.OE_ROCKYGAUNTLET.DAMAGE,
        finiteuses     = TUNING.OE_ROCKYGAUNTLET.USES,
        toolactions    = { "HAMMER" },
        bank           = "rockygauntlet",
        build          = "rockygauntlet",
        anim           = "idle",
        deps           = { "rockyclaw", "rope", "researchlab2" },
        specialinfo    = "ROCKYGAUNTLET",
    },

    slingshot_band_bearger =
    {
        name           = "slingshot_band_bearger",
        prefab         = "slingshot_band_bearger",
        tex            = "slingshot_band_bearger.tex",
        type           = "item",
        subcat         = "slingshotpart",
        craftingprefab = "walter",
        bank           = "slingshot_bands_upgraded",
        build          = "slingshot_bands_upgraded",
        anim           = "idle_bearger",
        animoffsety    = 10,
        animoffsetbgy  = -25,
        deps           = { "bearger_fur", "slingshotmodkit", "slingshot" },
        specialinfo    = "SLINGSHOT_BAND_BEARGER",
    },

    slingshot_handle_dragonfly =
    {
        name           = "slingshot_handle_dragonfly",
        prefab         = "slingshot_handle_dragonfly",
        tex            = "slingshot_handle_dragonfly.tex",
        type           = "item",
        subcat         = "slingshotpart",
        craftingprefab = "walter",
        bank           = "slingshot_handles_upgraded",
        build          = "slingshot_handles_upgraded",
        anim           = "idle_dragonfly",
        animoffsety    = 10,
        animoffsetbgy  = -35,
        deps           = { "dragon_scales", "slingshotmodkit", "slingshot" },
        specialinfo    = "SLINGSHOT_HANDLE_DRAGONFLY",
    },

    slingshotammo_execute =
    {
        name           = "slingshotammo_execute",
        prefab         = "slingshotammo_execute",
        tex            = "slingshotammo_execute.tex",
        type           = "item",
        subcat         = "slingshotammo",
        craftingprefab = "walter",
        healthvalue    = 10,
        hungervalue    = 1,
        sanityvalue    = 0,
        foodtype       = "ELEMENTAL",
        weapondamage   = 51,
        dapperness     = TUNING.CRAZINESS_SMALL,
        bank           = "slingshotammo_upgraded",
        build          = "slingshotammo_upgraded",
        overridesymbol = { "rock", "slingshotammo_upgraded", "execute" },
        anim           = "idle",
        deps           = { "blackgem", "horrorfuel" },
        specialinfo    = "SLINGSHOTAMMO_EXECUTE",
    },

    slingshotammo_opalprecious =
    {
        name           = "slingshotammo_opalprecious",
        prefab         = "slingshotammo_opalprecious",
        tex            = "slingshotammo_opalprecious.tex",
        type           = "item",
        subcat         = "slingshotammo",
        craftingprefab = "walter",
        healthvalue    = 10,
        hungervalue    = 1,
        sanityvalue    = 0,
        foodtype       = "ELEMENTAL",
        weapondamage   = 51,
        dapperness     = TUNING.DAPPERNESS_MED_LARGE,
        bank           = "slingshotammo_upgraded",
        build          = "slingshotammo_upgraded",
        overridesymbol = { "rock", "slingshotammo_upgraded", "opalprecious" },
        anim           = "idle",
        deps           = { "opalpreciousgem", "moonstorm_spark" },
        specialinfo    = "SLINGSHOTAMMO_OPALPRECIOUS",
    },

    vault_dagger       =
    {
        name           = "vault_dagger",
        prefab         = "vault_dagger",
        tex            = "vault_dagger.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = TUNING.OE_VAULT_DAGGER.DAMAGE,
        finiteuses     = TUNING.OE_VAULT_DAGGER.USES,
        dapperness     = TUNING.CRAZINESS_MED,
        bank           = "vault_dagger",
        build          = "vault_dagger",
        anim           = "idle",
        animoffsetx    = 10,
        animoffsety    = 25,
        animoffsetbgy  = -70,
        deps           = { "thulecite", "nightmarefuel", "vault_orb_refined", "blackgem" },
        specialinfo    = "VAULT_DAGGER",
    },

    vault_spear        =
    {
        name           = "vault_spear",
        prefab         = "vault_spear",
        tex            = "vault_spear.tex",
        type           = "item",
        subcat         = "weapon",
        weapondamage   = TUNING.OE_VAULT_SPEAR.DAMAGE,
        finiteuses     = TUNING.OE_VAULT_SPEAR.USES,
        dapperness     = TUNING.CRAZINESS_MED,
        bank           = "vault_spear",
        build          = "vault_spear",
        anim           = "idle",
        animoffsetx    = 10,
        animoffsety    = 20,
        animoffsetbgx  = 15,
        animoffsetbgy  = -35,
        deps           = { "thulecite", "nightmarefuel", "vault_orb_refined", "blackgem" },
        specialinfo    = "VAULT_SPEAR",
    },

    wagstaff_radio =
    {
        name           = "wagstaff_radio",
        prefab         = "wagstaff_radio",
        tex            = "wagstaff_radio.tex",
        type           = "item",
        subcat         = "tool",
        bank           = "wagstaff_radio",
        build          = "wagstaff_radio",
        anim           = "idle",
        deps           = { "wagpunk_bits", "trinket_6", "gears", "transistor" },
        specialinfo    = "WAGSTAFF_RADIO",
    },

    wagstaff_tracker =
    {
        name           = "wagstaff_tracker",
        prefab         = "wagstaff_tracker",
        tex            = "wagstaff_tracker.tex",
        type           = "item",
        subcat         = "tool",
        bank           = "wagstaff_tracker",
        build          = "wagstaff_tracker",
        anim           = "idle",
        deps           = { "wagstaff_radio", "nightmarefuel", "twigs", "researchlab2" },
        specialinfo    = "WAGSTAFF_TRACKER",
    },

    wx78module_lunarbot =
    {
        name           = "wx78module_lunarbot",
        prefab         = "wx78module_lunarbot",
        tex            = "wx78module_lunarbot.tex",
        type           = "item",
        subcat         = "upgrademodule",
        craftingprefab = "wx78",
        finiteuses     = TUNING.OE_WX78_MODULES.LUNARBOT.USES,
        bank           = "wx78_chips_upgraded",
        build          = "wx78_chips_upgraded",
        anim           = "lunarbot",
        deps           = { "scandata", "lunar_seed", "wx78module_nightvision" },
        specialinfo    = "WX78MODULE_LUNARBOT",
    },

    wx78module_maxstats =
    {
        name           = "wx78module_maxstats",
        prefab         = "wx78module_maxstats",
        tex            = "wx78module_maxstats.tex",
        type           = "item",
        subcat         = "upgrademodule",
        craftingprefab = "wx78",
        finiteuses     = TUNING.OE_WX78_MODULES.MAXSTATS.USES,
        bank           = "wx78_chips_upgraded",
        build          = "wx78_chips_upgraded",
        anim           = "maxstats",
        deps           = { "scandata", "wx78module_maxhealth2", "wx78module_maxhunger", "wx78module_maxsanity" },
        specialinfo    = "WX78MODULE_MAXSTATS",
    },

    wx78module_shadowbot =
    {
        name           = "wx78module_shadowbot",
        prefab         = "wx78module_shadowbot",
        tex            = "wx78module_shadowbot.tex",
        type           = "item",
        subcat         = "upgrademodule",
        craftingprefab = "wx78",
        finiteuses     = TUNING.OE_WX78_MODULES.SHADOWBOT.USES,
        bank           = "wx78_chips_upgraded",
        build          = "wx78_chips_upgraded",
        anim           = "shadowbot",
        deps           = { "scandata", "mask_charlie_bosshat", "blackgem" },
        specialinfo    = "WX78MODULE_SHADOWBOT",
    },

    wx78module_thief =
    {
        name           = "wx78module_thief",
        prefab         = "wx78module_thief",
        tex            = "wx78module_thief.tex",
        type           = "item",
        subcat         = "upgrademodule",
        craftingprefab = "wx78",
        finiteuses     = TUNING.OE_WX78_MODULES.THIEF.USES,
        bank           = "wx78_chips_upgraded",
        build          = "wx78_chips_upgraded",
        anim           = "thief",
        animoffsetx    = -5,
        deps           = { "scandata", "goldnugget", "blackflag" },
        specialinfo    = "WX78MODULE_THIEF",
    },

    wx78module_waterproof =
    {
        name           = "wx78module_waterproof",
        prefab         = "wx78module_waterproof",
        tex            = "wx78module_waterproof.tex",
        type           = "item",
        subcat         = "upgrademodule",
        craftingprefab = "wx78",
        finiteuses     = TUNING.OE_WX78_MODULES.WATERPROOF.USES,
        bank           = "wx78_chips_upgraded",
        build          = "wx78_chips_upgraded",
        anim           = "waterproof",
        animoffsetx    = -20,
        deps           = { "scandata", "tentaclespots" },
        specialinfo    = "WX78MODULE_WATERPROOF",
    },
}

local OE_SCRAPBOOK_ACCESSORIES =
{
    accessory_bishophead =
    {
        name           = "accessory_bishophead",
        prefab         = "accessory_bishophead",
        tex            = "accessory_bishophead.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "gears", "wagpunk_bits" },
        weapondamage   = TUNING.OE_ACCESSORIES.BISHOPHEAD.DAMAGE,
        finiteuses     = TUNING.OE_ACCESSORIES.BISHOPHEAD.USES,
        bank           = "accessory_bishophead",
        build          = "accessory_bishophead",
        anim           = "idle",
        deps           = { "bishophead_broken", "purplegem", "gears", "wagpunk_bits", "researchlab2" },
        specialinfo    = "ACCESSORY_BISHOPHEAD",
    },

    accessory_black_rose =
    {
        name           = "accessory_black_rose",
        prefab         = "accessory_black_rose",
        tex            = "accessory_black_rose.tex",
        type           = "item",
        subcat         = "playeraccessory",
        perishable     = TUNING.OE_ACCESSORIES.BLACK_ROSE.PERISHTIME,
        burnable       = true,
        bank           = "accessory_black_rose",
        build          = "accessory_black_rose",
        anim           = "idle",
        deps           = { "flower_rose" },
        specialinfo    = "ACCESSORY_BLACK_ROSE",
    },

    accessory_blackring =
    {
        name           = "accessory_blackring",
        prefab         = "accessory_blackring",
        tex            = "accessory_blackring.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "blackgem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.BLACK.USES,
        dapperness     = TUNING.CRAZINESS_MED,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "blackring",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "thulecite", "nightmarefuel", "blackgem", "ancient_altar" },
        specialinfo    = "ACCESSORY_BLACKRING",
    },

    accessory_bluering =
    {
        name           = "accessory_bluering",
        prefab         = "accessory_bluering",
        tex            = "accessory_bluering.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "bluegem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.BLUE.USES,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        insulator      = TUNING.INSULATION_SMALL,
        insulator_type = "summer",
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "bluering",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "goldnugget", "nightmarefuel", "bluegem", "researchlab3" },
        specialinfo    = "ACCESSORY_BLUERING",
    },

    accessory_boots_moose =
    {
        name           = "accessory_boots_moose",
        prefab         = "accessory_boots_moose",
        tex            = "accessory_boots_moose.tex",
        type           = "item",
        subcat         = "playeraccessory",
        waterproofer   = TUNING.WATERPROOFNESS_SMALLMED,
        fueledmax      = TUNING.OE_ACCESSORIES.BOOTS_MOOSE.PERISHTIME,
        fueledrate     = 1,
        fueledtype1    = "USAGE",
        bank           = "accessory_boots_moose",
        build          = "accessory_boots_moose",
        anim           = "idle",
        deps           = { "moose" },
        animoffsety    = 15,
        animoffsetbgy  = -20,
        specialinfo    = "ACCESSORY_BOOTS_MOOSE",
    },

    accessory_catcube =
    {
        name           = "accessory_catcube",
        prefab         = "accessory_catcube",
        tex            = "accessory_catcube.tex",
        type           = "item",
        subcat         = "playeraccessory",
        perishable     = TUNING.OE_ACCESSORIES.CATCUBE.PERISHTIME,
        bank           = "accessory_catcube",
        build          = "accessory_catcube",
        anim           = "idle",
        deps           = { "catcoon", "taffy" },
        specialinfo    = "ACCESSORY_CATCUBE",
    },

    accessory_crit_stone =
    {
        name           = "accessory_crit_stone",
        speechstatus   = "SHARPENED",
        prefab         = "accessory_crit_stone",
        tex            = "accessory_crit_stone.tex",
        type           = "item",
        subcat         = "playeraccessory",
        bank           = "accessory_crit_stone",
        build          = "accessory_crit_stone",
        anim           = "idle",
        deps           = { "wanderingtrader" },
        specialinfo    = "ACCESSORY_CRIT_STONE",
    },

    accessory_gloves_lifesteal =
    {
        name           = "accessory_gloves_lifesteal",
        prefab         = "accessory_gloves_lifesteal",
        tex            = "accessory_gloves_lifesteal.tex",
        type           = "item",
        subcat         = "playeraccessory",
        fueledmax      = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.PERISHTIME,
        fueledrate     = 1,
        fueledtype1    = "USAGE",
        dapperness     = TUNING.CRAZINESS_SMALL,
        bank           = "accessory_gloves_lifesteal",
        build          = "accessory_gloves_lifesteal",
        anim           = "idle",
        animoffsety    = -10,
        deps           = { "bat", "bat_boss", "bat_boss_shadow" },
        specialinfo    = "ACCESSORY_GLOVES_LIFESTEAL",
    },

    accessory_greenring =
    {
        name           = "accessory_greenring",
        prefab         = "accessory_greenring",
        tex            = "accessory_greenring.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "greengem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.GREEN.USES,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "greenring",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "thulecite", "nightmarefuel", "greengem", "ancient_altar" },
        specialinfo    = "ACCESSORY_GREENRING",
    },

    accessory_luck_dice =
    {
        name           = "accessory_luck_dice",
        prefab         = "accessory_luck_dice",
        tex            = "accessory_luck_dice.tex",
        type           = "item",
        subcat         = "playeraccessory",
        bank           = "accessory_luck_dice",
        build          = "accessory_luck_dice",
        anim           = "idle",
        deps           = { "balatro_machine" },
        specialinfo    = "ACCESSORY_LUCK_DICE",
    },

    accessory_magic_candle =
    {
        name           = "accessory_magic_candle",
        prefab         = "accessory_magic_candle",
        tex            = "accessory_magic_candle.tex",
        type           = "item",
        subcat         = "playeraccessory",
        fueledmax      = TUNING.OE_ACCESSORIES.MAGIC_CANDLE.FUEL,
        fueledrate     = 1,
        fueledtype1    = "NIGHTMARE",
        dapperness     = TUNING.CRAZINESS_MED,
        bank           = "accessory_magic_candle",
        build          = "accessory_magic_candle",
        anim           = "idle",
        animoffsetx    = -15,
        animoffsetbgy  = -40,
        deps           = { "livinglog", "nightmarefuel", "purplegem", "beeswax", "researchlab3" },
        specialinfo    = "ACCESSORY_MAGIC_CANDLE",
    },

    accessory_minotaurblood =
    {
        name           = "accessory_minotaurblood",
        prefab         = "accessory_minotaurblood",
        tex            = "accessory_minotaurblood.tex",
        type           = "item",
        subcat         = "playeraccessory",
        dapperness     = -TUNING.DAPPERNESS_MED_LARGE,
        bank           = "accessory_minotaurblood",
        build          = "accessory_minotaurblood",
        anim           = "idle",
        animoffsety    = 30,
        animoffsetbgy  = -70,
        deps           = { "minotaur" },
        specialinfo    = "ACCESSORY_MINOTAURBLOOD",
    },

    accessory_minotaurbook =
    {
        name           = "accessory_minotaurbook",
        prefab         = "accessory_minotaurbook",
        tex            = "accessory_minotaurbook.tex",
        type           = "item",
        subcat         = "playeraccessory",
        dapperness     = -TUNING.DAPPERNESS_MED_LARGE,
        bank           = "accessory_minotaurbook",
        build          = "accessory_minotaurbook",
        anim           = "idle",
        deps           = { "minotaur" },
        specialinfo    = "ACCESSORY_MINOTAURBOOK",
    },

    accessory_minotaurfruit =
    {
        name           = "accessory_minotaurfruit",
        prefab         = "accessory_minotaurfruit",
        tex            = "accessory_minotaurfruit.tex",
        type           = "item",
        subcat         = "playeraccessory",
        dapperness     = -TUNING.DAPPERNESS_MED_LARGE,
        bank           = "accessory_minotaurfruit",
        build          = "accessory_minotaurfruit",
        anim           = "idle",
        animoffsety    = 20,
        animoffsetbgy  = -50,
        deps           = { "minotaur" },
        specialinfo    = "ACCESSORY_MINOTAURFRUIT",
    },

    accessory_moon_pendant =
    {
        name           = "accessory_moon_pendant",
        prefab         = "accessory_moon_pendant",
        tex            = "accessory_moon_pendant.tex",
        type           = "item",
        subcat         = "playeraccessory",
        fueledmax      = TUNING.OE_ACCESSORIES.MOON_PENDANT.FUEL,
        fueledrate     = 1,
        fueledtype1    = "MAGIC",
        bank           = "accessory_moon_pendant",
        build          = "accessory_moon_pendant",
        anim           = "idle",
        deps           = { "alterguardian_phase1" },
        specialinfo    = "ACCESSORY_MOON_PENDANT",
    },

    accessory_opalpreciousring =
    {
        name           = "accessory_opalpreciousring",
        prefab         = "accessory_opalpreciousring",
        tex            = "accessory_opalpreciousring.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "opalpreciousgem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.OPALPRECIOUS.USES,
        dapperness     = TUNING.DAPPERNESS_MED_LARGE,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "opalpreciousring",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "alterguardian_phase1", "moonstorm_spark", "purebrilliance", "opalpreciousgem" },
        specialinfo    = "ACCESSORY_OPALPRECIOUSRING",
    },

    accessory_orangering =
    {
        name           = "accessory_orangering",
        prefab         = "accessory_orangering",
        tex            = "accessory_orangering.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "orangegem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.ORANGE.USES,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "orangering",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "thulecite", "nightmarefuel", "orangegem", "ancient_altar" },
        specialinfo    = "ACCESSORY_ORANGERING",
    },

    accessory_purplering =
    {
        name           = "accessory_purplering",
        prefab         = "accessory_purplering",
        tex            = "accessory_purplering.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "purplegem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.PURPLE.USES,
        dapperness     = TUNING.CRAZINESS_MED,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "purplering",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "goldnugget", "nightmarefuel", "purplegem", "researchlab3" },
        specialinfo    = "ACCESSORY_PURPLERING",
    },

    accessory_redring =
    {
        name           = "accessory_redring",
        prefab         = "accessory_redring",
        tex            = "accessory_redring.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "redgem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.RED.USES,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        insulator      = TUNING.INSULATION_SMALL,
        insulator_type = "winter",
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "redring",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "goldnugget", "nightmarefuel", "redgem", "researchlab3" },
        specialinfo    = "ACCESSORY_REDRING",
    },

    accessory_wagdroneally =
    {
        name           = "accessory_wagdroneally",
        prefab         = "accessory_wagdroneally",
        tex            = "accessory_wagdroneally.tex",
        type           = "item",
        subcat         = "playeraccessory",
        finiteuses     = TUNING.OE_ACCESSORIES.WAGDRONEALLY.USES,
        weapondamage   = TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.DAMAGE,
        bank           = "accessory_wagdroneally",
        build          = "accessory_wagdroneally",
        anim           = "idle",
        animoffsety    = 10,
        animoffsetbgx  = -15,
        animoffsetbgy  = -50,
        deps           = { "wagdrone_parts", "wagpunk_bits", "gears", "transistor", "wagpunk_workstation" },
        specialinfo    = "ACCESSORY_WAGDRONEALLY", 
    },

    accessory_yellowring =
    {
        name           = "accessory_yellowring",
        prefab         = "accessory_yellowring",
        tex            = "accessory_yellowring.tex",
        type           = "item",
        subcat         = "playeraccessory",
        repairitems    = { "yellowgem" },
        finiteuses     = TUNING.OE_ACCESSORIES.RING_GEMS.YELLOW.USES,
        dapperness     = TUNING.DAPPERNESS_SMALL,
        bank           = "accessory_ring_gems",
        build          = "accessory_ring_gems",
        anim           = "yellowring",
        animoffsetbgx  = -20,
        animoffsetbgy  = -30,
        deps           = { "thulecite", "nightmarefuel", "yellowgem", "ancient_altar" },
        specialinfo    = "ACCESSORY_YELLOWRING",
    },
}

-- Register the entries in the Scrapbook.
local function AddExtraScrapBookItem(sbdata, sbprefab, sbtable)
    for k, v in pairs(sbtable) do
        sbprefab[k] = true
        sbdata[k] = v
    end
end

-- Add our entries to the Scrapbook.
AddExtraScrapBookItem(ScrapbookData, ScrapbookPrefabs, OE_SCRAPBOOK_ITEMS)
AddExtraScrapBookItem(ScrapbookData, ScrapbookPrefabs, OE_SCRAPBOOK_ACCESSORIES)