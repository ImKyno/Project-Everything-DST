local _G              = GLOBAL
local resolvefilepath = _G.resolvefilepath

Assets =
{
    Asset("ANIM", "anim/ui_oe_houndstooth_blowpipe_upgraded_1x2.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("IMAGE", "images/oe_blowpipeammo_slot.tex"),
    Asset("ATLAS", "images/oe_blowpipeammo_slot.xml"),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

-- Mod Icons.
local OE_ICONS =
{
    "oe_blowpipe",
    "oe_blowpipe_pierce",
    "oe_blowpipe_ruins",
    "oe_blowpipeammo_common",
    "oe_blowpipeammo_electric",
    "oe_blowpipeammo_fire",
    "oe_blowpipeammo_heavy",
    "oe_blowpipeammo_malbatross",
    "oe_blowpipeammo_moose",
    "oe_blowpipeammo_sleep",
    "oe_blowpipeammo_sundering",
    "oe_firestaff_upgraded",
    "oe_icestaff_upgraded",

    -- Modded Skins.
    "ms_oe_blowpipe_nature",
    "ms_oe_blowpipe_ruins_lavaarena",
}

for k, v in pairs(OE_ICONS) do
    RegisterInventoryItemAtlas(resolvefilepath("images/inventoryimages/oe_inventoryimages.xml"), v..".tex")
    RegisterInventoryItemAtlas(resolvefilepath("images/inventoryimages/oe_inventoryimages.xml"), _G.hash(v..".tex"))
end