if not TUNING.OE_IS_HOF_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - Heap of Foods is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G = GLOBAL

TUNING.OE_WAGSTAFF_TRACKER = TUNING.OE_WAGSTAFF_TRACKER or {}

TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_kyno_coffeebush"]    = { kyno_coffeebush    = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_kyno_pineapplebush"] = { kyno_pineapplebush = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_kyno_spotbush"]      = { kyno_spotbush      = true }
TUNING.OE_WAGSTAFF_TRACKER.SPECIAL_PREFAB_LIST["dug_kyno_wildwheat"]     = { kyno_wildwheat     = true }