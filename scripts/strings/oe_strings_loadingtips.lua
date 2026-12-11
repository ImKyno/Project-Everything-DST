local _G      = GLOBAL
local require = _G.require

function OEMakeLoadingTips()
    for id, tip in pairs(_G.STRINGS.OE_LOADINGTIPS) do
        AddLoadingTip(_G.STRINGS.UI.LOADING_SCREEN_OTHER_TIPS, "TIPS_OE_"..id, tip)
    end

    local TIPS_WEIGHT_START = { CONTROLS = 1.0, SURVIVAL = 1.0, LORE = 1.0, LOADING_SCREEN = 1.0, OTHER = 4.0 }
    local TIPS_WEIGHT_END   = { CONTROLS = 1.0, SURVIVAL = 1.0, LORE = 1.0, LOADING_SCREEN = 1.0, OTHER = 4.0 }

    SetLoadingTipCategoryWeights(_G.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_START, TIPS_WEIGHT_START)
    SetLoadingTipCategoryWeights(_G.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_END,   TIPS_WEIGHT_END)

    SetLoadingTipCategoryIcon("OTHER", "images/hudimages/oe_loadingtips_icon.xml", "oe_loadingtips_icon.tex")

    _G.TheLoadingTips = require("loadingtipsdata")()

    local TheLoadingTips = _G.TheLoadingTips

    TheLoadingTips.loadingtipweights = TheLoadingTips:CalculateLoadingTipWeights()
    TheLoadingTips.categoryweights   = TheLoadingTips:CalculateCategoryWeights()

    _G.TheLoadingTips:Load()
end

OEMakeLoadingTips()