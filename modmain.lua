local _G      = GLOBAL
local require = _G.require

require("oe_util")
require("oe_rpc")

PreloadAssets =
{
    Asset("IMAGE", "images/hudimages/oe_loadingtips_icon.tex"),
    Asset("ATLAS", "images/hudimages/oe_loadingtips_icon.xml"),
}

ReloadPreloadAssets()

local INIT_STRINGS =
{
    "strings",
    "strings_loadingtips",
    "strings_scrapbook",
    "strings_skins",
    "strings_modcompatibility",
}

for _, v in pairs(INIT_STRINGS) do
    modimport("scripts/strings/oe_"..v)
end

local INIT_STRINGS_CHARACTERS =
{
    "npc", -- Non playable characters and other stuff.

    "wilson",
    "willow",
    "wolfgang",
    "wendy",
    "wx78",
    "wickerbottom",
    "woodie",
    "waxwell",
    "wathgrithr",
    "webber",
    "winona",
    "wortox",
    "wormwood",
    "warly",
    "wurt",
    "walter",
    "wanda",
}

for _, v in pairs(INIT_STRINGS_CHARACTERS) do
    modimport("scripts/strings/characters/oe_speech_"..v)
end

local OE_LANGUAGE = GetModConfigData("LANGUAGE")

if OE_LANGUAGE then
    for _, v in pairs(INIT_STRINGS) do
        modimport("scripts/strings/localization_"..OE_LANGUAGE.."/oe_"..v)
    end

    for _, v in pairs(INIT_STRINGS_CHARACTERS) do
        modimportrequire("scripts/strings/localization_"..OE_LANGUAGE.."/characters/oe_speech_"..v)
    end

    -- modimport("scripts/strings/localization_"..OE_LANGUAGE.."/oe_strings_loadingtips")
end

modimport("main/init_main")
modimport("postinit/init_postinit")

require("oe_debugcommands")