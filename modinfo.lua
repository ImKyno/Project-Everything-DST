local function ChooseTranslationTable(tbl)
    return tbl[locale] or tbl[1]
end

local STRINGS =
{
    NAME =
    {
        "Odds and Ends (Alpha)",
        pt  = "Tudo um Pouco (Odds and Ends) (Alpha)",
    },

    DESCRIPTION =
    {
[[
󰀂 Odds and Ends also known as Project E aims to add tons of new content, such as unique items, structures, mechanics and other things to the game. It's really about everything!

󰀏 Featuring the Public Alpha:
Everything is subject to change and many things are placeholders and will be added later. Some stuff may not be finished yet.

Always make sure to do backups of your world when playing an unstable version of the mod!

󰀔 Found a bug? Got a suggestion? Head to our Discord!

󰀌 Mod Version: 1.1-A (Alpha)
󰀧 Update: Public Alpha
]],
        pt  =
[[
󰀂 Tudo um Pouco também conhecido como Projeto E visa adicionar um monte de conteúdos, items unicos novos, estruturas, mecânicas e outras coisas para o jogo. É realmente sobre tudo!

󰀏 Aprensentando o Alpha Público:
Tudo é sujeito a mudança e algumas coisas são placeholders que serão adicionados mais tarde. Algumas coisas podem estar incompletas.

Sempre faça Backups do seu mundo ao jogar uma versão instável do mod!

󰀔 Encontrou um Bug? Tem uma sugestão? Entre em nosso Discord!

󰀌 Versão do Mod: 1.1-A (Alpha)
󰀧 Update: Alpha Público
]],
    },

    SETTINGS =
    {
        DISABLED =
        {
            "Disabled",
            pt  = "Desativado",
        },

        ENABLED =
        {
            "Enabled",
            pt  = "Ativado",
        },

        GENERAL =
        {
            NAME =
            {
                "General Options",
                pt  = "Opções Gerais",
            },

            HOVER =
            {
                "General Options for the entire Mod.",
                pt  = "Opções Gerais para o Mod inteiro.",
            },
        },

        LANGUAGE =
        {
            NAME =
            {
                "Language",
                pt  = "Idioma",
            },

            HOVER =
            {
                "Choose the language for the mod.\nYou can submit your translation in our Discord.",
                pt  = "Escolha o idioma do Mod.\nVocê pode enviar sua tradução em nosso Discord.",
            },

            HOVER_OPTIONS =
            {
                en  = "English",
                pt  = "Português",

                DESCRIPTION =
                {
                    en  = "Default Localization",
                    pt  = "Autor: Eventide",
                },
            },
        },

        SCRAPBOOK =
        {
            NAME =
            {
                "Mod Scrapbook",
                pt  = "Scrapbook do Mod",
            },

            HOVER =
            {
                "Should the Mod's contents be added to the Scrapbook?",
                pt  = "Permitir que os conteúdos do Mod sejam adicionados ao Scrapbook?",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Scrapbook.",
                    pt  = "Scrapbook Padrão.",
                },

                ENABLED =
                {
                    "Mod's contents will be added to the Scrapbook.",
                    pt  = "Os conteúdos do Mod serão adicionados ao Scrapbook.",
                },
            },
        },

        VANILLA =
        {
            NAME =
            {
                "Vanilla Options",
                pt  = "Opções do Vanilla",
            },

            HOVER =
            {
                "Options for the Vanilla Content.",
                pt  = "Opções para o Conteúdo do Vanilla.",
            },
        },

        BLOWPIPE =
        {
            NAME =
            {
                "Blow Darts Changes",
                pt  = "Mudanças para os Dardos",
            },

            HOVER =
            {
                "Should the Blow Darts Changes be applied?",
                pt  = "Permitir que as mudanças dos Dardos sejam aplicadas?",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Blow Darts.",
                    pt  = "Dardos Padrão.",
                },

                ENABLED =
                {
                    "Blow Darts changes will be applied.",
                    pt  = "As mudanças dos Dardos serão aplicadas.",
                },
            },
        },

        BOOMERANG =
        {
            NAME =
            {
                "Boomerang Changes",
                pt  = "Mudanças para o Bumerangue",
            },

            HOVER =
            {
                "Should the Boomerang Changes be applied?",
                pt  = "Permitir que as mudanças do Bumerangue sejam aplicadas?",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Boomerang.",
                    pt  = "Bumerangue Padrão.",
                },

                ENABLED =
                {
                    "Boomerang changes will be applied.",
                    pt  = "As mudanças do Bumerangue serão aplicadas.",
                },
            },
        },

        FIRESTAFF =
        {
            NAME =
            {
                "Fire Staff Changes",
                pt  = "Mudanças para o Cajado de Fogo",
            },

            HOVER =
            {
                "Should the Fire Staff Changes be applied?",
                pt  = "Permitir que as mudanças do Cajado de Fogo sejam aplicadas?",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Fire Staff.",
                    pt  = "Cajado de Fogo Padrão.",
                },

                ENABLED =
                {
                    "Fire Staff changes will be applied.",
                    pt  = "As mudanças do Cajado de Fogo serão aplicadas.",
                },
            },
        },

        ICESTAFF =
        {
            NAME =
            {
                "Ice Staff Changes",
                pt  = "Mudanças para o Cajado de Gelo",
            },

            HOVER =
            {
                "Should the Ice Staff Changes be applied?\nThis also includes the Flash Freeze Staff and Deep Freeze Staff.",
                pt  = "Permitir que as mudanças do Cajado de Gelo sejam aplicadas?\nIsso também inclui o Cajado de Gelo Rápido e Cajado de Gelo Profundo.",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Ice Staff.",
                    pt  = "Cajado de Gelo Padrão.",
                },

                ENABLED =
                {
                    "Ice Staff changes will be applied.",
                    pt  = "As mudanças do Cajado de Gelo serão aplicadas.",
                },
            },
        },

        HOWLITZER =
        {
            NAME =
            {
                "Howlitzer Changes",
                pt  = "Mudanças para o Howlitzer",
            },

            HOVER =
            {
                "Should the Howlitzer Changes be applied?",
                pt  = "Permitir que as mudanças do Howlitzer sejam aplicadas?",
            },

            HOVER_OPTIONS =
            {
                DISABLED =
                {
                    "Default Howlitzer.",
                    pt  = "Howlitzer Padrão.",
                },

                ENABLED =
                {
                    "Howlitzer changes will be applied.",
                    pt  = "As mudanças do Howlitzer serão aplicadas.",
                },
            },
        },
    },
}

name                         = ChooseTranslationTable(STRINGS.NAME)
version                      = "1.1-A (Alpha)"

description                  = ChooseTranslationTable(STRINGS.DESCRIPTION)

author                       = "Kyno 󰀃"
api_version                  = 10
priority                     = -50 -- Above 0 = Override other mods. | Below 0 = Overriden by other mods.

dst_compatible               = true
all_clients_require_mod      = true
client_only_mod              = false

server_filter_tags           = { "Odds and Ends", "OE", "Entertainment", "Kyno" }

icon                         = "ModiconOEA.tex"
icon_atlas                   = "ModiconOEA.xml"

-- What the fuck ipairs is not available in here (?)
local function AddConfigurationOptions(target, options)
    local i = 1
    local count = #target

    while options[i] ~= nil do
        count = count + 1
        target[count] = options[i]
        i = i + 1
    end
end

local function GetNoneOptions()
    return
    {
        {
            description = "",
            data        = false,
        }
    }
end

local function GetYesNoOptions()
    return
    {
        {
            description = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            data        = false,
        },
        {
            description = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            data        = true,
        },
    }
end

local function GetGeneralOptions()
    local NONE_OPTIONS          = GetNoneOptions()

    local GENERAL_LABEL         = ChooseTranslationTable(STRINGS.SETTINGS.GENERAL.NAME)
    local GENERAL_HOVER         = ChooseTranslationTable(STRINGS.SETTINGS.GENERAL.HOVER)

    local MOD_SCRAPBOOK_LABEL   = ChooseTranslationTable(STRINGS.SETTINGS.SCRAPBOOK.NAME)
    local MOD_SCRAPBOOK_HOVER   = ChooseTranslationTable(STRINGS.SETTINGS.SCRAPBOOK.HOVER)

    local MOD_SCRAPBOOK_OPTIONS =
    {
        {
            description         = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover               = ChooseTranslationTable(STRINGS.SETTINGS.SCRAPBOOK.HOVER_OPTIONS.DISABLED),
            data                = false
        },
        {
            description         = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover               = ChooseTranslationTable(STRINGS.SETTINGS.SCRAPBOOK.HOVER_OPTIONS.ENABLED),
            data                = true
        }
    }

    return
    {
        {
            name                = "GENERAL",
            label               = GENERAL_LABEL,
            hover               = GENERAL_HOVER,
            options             = NONE_OPTIONS,
            default             = false
        },
        {
            name                = "MOD_SCRAPBOOK",
            label               = MOD_SCRAPBOOK_LABEL,
            hover               = MOD_SCRAPBOOK_HOVER,
            options             = MOD_SCRAPBOOK_OPTIONS,
            default             = true
        },
    }
end

local function GetVanillaOptions()
    local NONE_OPTIONS                     = GetNoneOptions()

    local VANILLA_LABEL                    = ChooseTranslationTable(STRINGS.SETTINGS.VANILLA.NAME)
    local VANILLA_HOVER                    = ChooseTranslationTable(STRINGS.SETTINGS.VANILLA.HOVER)

    local BLOWPIPE_CHANGES_LABEL           = ChooseTranslationTable(STRINGS.SETTINGS.BLOWPIPE.NAME)
    local BLOWPIPE_CHANGES_HOVER           = ChooseTranslationTable(STRINGS.SETTINGS.BLOWPIPE.HOVER)
    local BLOWPIPE_CHANGES_OPTIONS         =
    {
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.BLOWPIPE.HOVER_OPTIONS.DISABLED),
            data                           = false
        },
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.BLOWPIPE.HOVER_OPTIONS.ENABLED),
            data                           = true
        }
    }

    local BOOMERANG_CHANGES_LABEL          = ChooseTranslationTable(STRINGS.SETTINGS.BOOMERANG.NAME)
    local BOOMERANG_CHANGES_HOVER          = ChooseTranslationTable(STRINGS.SETTINGS.BOOMERANG.HOVER)
    local BOOMERANG_CHANGES_OPTIONS        =
    {
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.BOOMERANG.HOVER_OPTIONS.DISABLED),
            data                           = false
        },
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.BOOMERANG.HOVER_OPTIONS.ENABLED),
            data                           = true
        }
    }

    local FIRESTAFF_CHANGES_LABEL          = ChooseTranslationTable(STRINGS.SETTINGS.FIRESTAFF.NAME)
    local FIRESTAFF_CHANGES_HOVER          = ChooseTranslationTable(STRINGS.SETTINGS.FIRESTAFF.HOVER)
    local FIRESTAFF_CHANGES_OPTIONS        =
    {
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.FIRESTAFF.HOVER_OPTIONS.DISABLED),
            data                           = false
        },
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.FIRESTAFF.HOVER_OPTIONS.ENABLED),
            data                           = true
        }
    }

    local ICESTAFF_CHANGES_LABEL           = ChooseTranslationTable(STRINGS.SETTINGS.ICESTAFF.NAME)
    local ICESTAFF_CHANGES_HOVER           = ChooseTranslationTable(STRINGS.SETTINGS.ICESTAFF.HOVER)
    local ICESTAFF_CHANGES_OPTIONS         =
    {
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.ICESTAFF.HOVER_OPTIONS.DISABLED),
            data                           = false
        },
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.ICESTAFF.HOVER_OPTIONS.ENABLED),
            data                           = true
        }
    }

    local HOWLITZER_CHANGES_LABEL          = ChooseTranslationTable(STRINGS.SETTINGS.HOWLITZER.NAME)
    local HOWLITZER_CHANGES_HOVER          = ChooseTranslationTable(STRINGS.SETTINGS.HOWLITZER.HOVER)
    local HOWLITZER_CHANGES_OPTIONS        =
    {
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.DISABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.HOWLITZER.HOVER_OPTIONS.DISABLED),
            data                           = false
        },
        {
            description                    = ChooseTranslationTable(STRINGS.SETTINGS.ENABLED),
            hover                          = ChooseTranslationTable(STRINGS.SETTINGS.HOWLITZER.HOVER_OPTIONS.ENABLED),
            data                           = true
        }
    }

    return
    {
        {
            name                           = "VANILLA",
            label                          = VANILLA_LABEL,
            hover                          = VANILLA_HOVER,
            options                        = NONE_OPTIONS,
            default                        = false
        },
        {
            name                           = "BLOWPIPE_CHANGES",
            label                          = BLOWPIPE_CHANGES_LABEL,
            hover                          = BLOWPIPE_CHANGES_HOVER,
            options                        = BLOWPIPE_CHANGES_OPTIONS,
            default                        = true,
        },
        {
            name                           = "BOOMERANG_CHANGES",
            label                          = BOOMERANG_CHANGES_LABEL,
            hover                          = BOOMERANG_CHANGES_HOVER,
            options                        = BOOMERANG_CHANGES_OPTIONS,
            default                        = true,
        },
        {
            name                           = "FIRESTAFF_CHANGES",
            label                          = FIRESTAFF_CHANGES_LABEL,
            hover                          = FIRESTAFF_CHANGES_HOVER,
            options                        = FIRESTAFF_CHANGES_OPTIONS,
            default                        = true,
        },
        {
            name                           = "ICESTAFF_CHANGES",
            label                          = ICESTAFF_CHANGES_LABEL,
            hover                          = ICESTAFF_CHANGES_HOVER,
            options                        = ICESTAFF_CHANGES_OPTIONS,
            default                        = true,
        },
        {
            name                           = "HOWLITZER_CHANGES",
            label                          = HOWLITZER_CHANGES_LABEL,
            hover                          = HOWLITZER_CHANGES_HOVER,
            options                        = HOWLITZER_CHANGES_OPTIONS,
            default                        = true,
        },
    }
end

local function GetWikiOptions()
    local NONE_OPTIONS          = GetNoneOptions()

    local WIKI_LABEL            = "Mod Wiki coming soon!"
    local WIKI_HOVER            = "The mod's wiki is under construction, come back later!"

    return
    {
        {
            name                = "WIKI",
            label               = WIKI_LABEL,
            hover               = WIKI_HOVER,
            options             = NONE_OPTIONS,
            default             = false
        },
    }
end

configuration_options = {}

AddConfigurationOptions(configuration_options, GetGeneralOptions())
AddConfigurationOptions(configuration_options, GetVanillaOptions())
AddConfigurationOptions(configuration_options, GetWikiOptions())