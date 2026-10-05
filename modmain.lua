local _G      = GLOBAL
local require = _G.require

require("oe_util")
require("oe_rpc")

local INIT_STRINGS =
{
    "strings",
    -- "strings_scrapbook",
    "strings_skins",
}

for _, v in pairs(INIT_STRINGS) do
    require("strings/oe_"..v)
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
    require("strings/characters/oe_speech_"..v)
end

local OE_LANGUAGE = GetModConfigData("LANGUAGE")

if OE_LANGUAGE then
    -- modimport("scripts/strings/localization_"..OE_LANGUAGE.."/oe_strings_loadingtips")

    for _, v in pairs(INIT_STRINGS) do
        require("strings/localization_"..OE_LANGUAGE.."/oe_"..v)
    end

    for _, v in pairs(INIT_STRINGS_CHARACTERS) do
        require("strings/localization_"..OE_LANGUAGE.."/characters/oe_speech_"..v)
    end
end

modimport("main/init_main")
modimport("postinit/init_postinit")

require("oe_debugcommands")