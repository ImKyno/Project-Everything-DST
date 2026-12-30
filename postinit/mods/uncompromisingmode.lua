if not TUNING.OE_IS_UCM_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Uncompromising Mode is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

TUNING.OE_DEBUFFS.BLEEDING = TUNING.OE_DEBUFFS.BLEEDING or {}

TUNING.OE_DEBUFFS.BLEEDING.MOBS["hoodedwidow"]                    = { hemorrhage = true, states = { "attack" } }
TUNING.OE_DEBUFFS.BLEEDING.MOBS["shockworm"]                      = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["vampirebat"]                     = {}
TUNING.OE_DEBUFFS.BLEEDING.MOBS["viperworm"]                      = {}

TUNING.OE_DEBUFFS.BLEEDING.WEAPONS["beargerclaw_boulder"]         = { projectile = true } -- The rocks from the Bearger Claw.
TUNING.OE_DEBUFFS.BLEEDING.WEAPONS["rat_whip"]                    = {}

TUNING.OE_DEBUFFS.BLEEDING.TRAPS["um_bear_trap_equippable_gold"]  = { mine = true }
TUNING.OE_DEBUFFS.BLEEDING.TRAPS["um_bear_trap_equippable_tooth"] = { mine = true }

table.insert(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, "brine_balm")
table.insert(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, "floral_bandage")
table.insert(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, "um_eyebalm")
table.insert(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, "um_firecream")
table.insert(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, "um_rimeweed_icepack")