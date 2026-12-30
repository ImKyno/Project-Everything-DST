local _G              = GLOBAL
local resolvefilepath = _G.resolvefilepath

Assets =
{
    Asset("ANIM", "anim/wx78_chips_upgraded.zip"),
    Asset("ANIM", "anim/wx78_status_upgraded.zip"),
    Asset("ANIM", "anim/wx78_status_chest_upgraded.zip"),
    Asset("ANIM", "anim/ui_houndstooth_blowpipe_upgraded_1x2.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/oe_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/oe_minimapimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_hudimages.tex"),
    Asset("ATLAS", "images/hudimages/oe_hudimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_spellimages.tex"),
    Asset("ATLAS", "images/hudimages/oe_spellimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_npcchatflairimages.tex"),
    Asset("ATLAS", "images/hudimages/oe_npcchatflairimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_loadingtips_icon.tex"),
    Asset("ATLAS", "images/hudimages/oe_loadingtips_icon.xml"),

    Asset("IMAGE", "images/hudimages/oe_balatrodeck_cards.tex"),
    Asset("ATLAS", "images/hudimages/oe_balatrodeck_cards.xml"),

    Asset("IMAGE", "images/hudimages/oe_balatrodeck_aura.tex"),
    Asset("ATLAS", "images/hudimages/oe_balatrodeck_aura.xml"),

    Asset("IMAGE", "images/hudimages/oe_bleedicon.tex"),
    Asset("ATLAS", "images/hudimages/oe_bleedicon.xml"),

    Asset("IMAGE", "images/hudimages/oe_hemorrhageicon.tex"),
    Asset("ATLAS", "images/hudimages/oe_hemorrhageicon.xml"),

    Asset("IMAGE", "images/colour_cubes/oe_lunarbot_cc.tex"),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_music.fsb"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

AddMinimapAtlas("images/minimapimages/oe_minimapimages.xml")

-- Mod Icons.
local OE_ICONS =
{
    "abacus",
    "accessory_bishophead",
    "accessory_black_rose",
    "accessory_blackring",
    "accessory_bluering",
    "accessory_boots_moose",
    "accessory_catcube",
    "accessory_crit_stone",
    "accessory_greenring",
    "accessory_gloves_lifesteal",
    "accessory_honeybottle",
    "accessory_luck_dice",
    "accessory_magic_candle",
    "accessory_minotaurblood",
    "accessory_minotaurbook",
    "accessory_minotaurfruit",
    "accessory_moon_pendant",
    "accessory_opalpreciousring",
    "accessory_orangering",
    "accessory_purplering",
    "accessory_redring",
    "accessory_yellowring",
    "accessory_wagdroneally",
    "balatro_deck",
    "bishophead_broken",
    "blackamulet",
    "blackgem",
    "blackmooneye",
    "blowpipe",
    "blowpipe_ruins",
    "blowpipeammo_common",
    "blowpipeammo_electric",
    "blowpipeammo_fire",
    "blowpipeammo_heavy",
    "blowpipeammo_malbatross",
    "blowpipeammo_moose",
    "blowpipeammo_sleep",
    "blowpipeammo_sundering",
    "book_birchnut",
    "book_looting",
    "book_lunarstrike",
    "compass_klaus",
    "divinghat",
    "firestaff_upgraded",
    "frozensword",
    "heatrock_infinite_ice",
    "icestaff_upgraded",
    "monkeyqueencrownhat",
    "rockyclaw",
    "rockygauntlet",
    "slingshot_band_bearger",
    "slingshot_band_bearger_back",
    "slingshot_band_bearger_front",
    "slingshot_handle_dragonfly",
    "slingshot_handle_dragonfly_ol",
    "slingshotammo_execute",
    "slingshotammo_opalprecious",
    "vault_dagger",
    "vault_spear",
    "wagstaff_radio",
    "wagstaff_tracker",
    "wx78module_lunarbot",
    "wx78module_maxstats",
    "wx78module_shadowbot",
    "wx78module_thief",
    "wx78module_waterproof",

    -- Modded Skins.
    "ms_blowpipe_nature",
    "ms_blowpipe_ruins_lavaarena",
}

for k, v in pairs(OE_ICONS) do
    RegisterInventoryItemAtlas(resolvefilepath("images/inventoryimages/oe_inventoryimages.xml"), v..".tex")
    RegisterInventoryItemAtlas(resolvefilepath("images/inventoryimages/oe_inventoryimages.xml"), _G.hash(v..".tex"))
end