local _G = GLOBAL

PrefabFiles =
{
    "oe_abacus",
    "oe_accessory_bishophead",
    "oe_accessory_black_rose",
    "oe_accessory_boots_moose",
    "oe_accessory_catcube",
    "oe_accessory_crit_stone",
    "oe_accessory_honeybottle",
    "oe_accessory_gloves_lifesteal",
    "oe_accessory_luck_dice",
    "oe_accessory_magic_candle",
    "oe_accessory_minotaurblood",
    "oe_accessory_minotaurbook",
    "oe_accessory_minotaurfruit",
    "oe_accessory_moon_pendant",
    "oe_accessory_ring_gems",
    "oe_accessory_wagdroneally",
    "oe_amulet",
    "oe_balatro_deck",
    "oe_balatro_deck_buff",
    "oe_birchnutdrakeally",
    "oe_bishophead_broken",
    "oe_bishophead_charge",
    "oe_books",
    "oe_books_fx",
    "oe_compass_klaus",
    "oe_firestaff_projectile",
    "oe_firestaff_projectile_meteor",
    "oe_frozensword",
    "oe_fx_balatro_deck",
    "oe_fx_bleeding",
    "oe_fx_chilled",
    "oe_fx_critdamage",
    "oe_fx_godmode",
    "oe_fx_lifesteal",
    "oe_fx_misc",
    "oe_fx_slingshotammo",
    "oe_fx_sunder",
    "oe_gem",
    "oe_hats",
    "oe_icestaff_projectile",
    "oe_icestaff_projectile_geyser",
    "oe_lunarbeam",
    "oe_magic_candle",
    "oe_magic_candle_flame",
    "oe_mooneye",
    "oe_rockyclaw",
    "oe_rockygauntlet",
    "oe_slingshotammo",
    "oe_slingshotparts",
    "oe_staff_upgraded",
    "oe_staff_upgraded_fx",
    "oe_vault_dagger",
    "oe_vault_dagger_classified",
    "oe_vault_spear",
    "oe_vault_spear_fx",
    "oe_wagdroneally",
    "oe_wagdroneally_projectile",
    "oe_wagstaff_radio",
    "oe_wagstaff_radio_classified",
    "oe_wagstaff_tracker",
}

if TUNING.OE_BLOWPIPE.ENABLED then
    table.insert(PrefabFiles, "oe_blowpipe")
    table.insert(PrefabFiles, "oe_blowpipeammo")
    table.insert(PrefabFiles, "oe_blowpipeammo_extras")
    table.insert(PrefabFiles, "oe_blowpipe_ruins_projectile")
end

if TUNING.OE_HOWLITZER.ENABLED then
    table.insert(PrefabFiles, "oe_houndstooth_blowpipe_projectile")
end