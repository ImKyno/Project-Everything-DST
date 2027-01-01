local RADIO_MUSIC_TRACKS = require("prefabs/oe_wagstaff_radio_tracks").RADIO_MUSIC_TRACKS

local assets =
{
    Asset("ANIM", "anim/wagstaff_radio.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/oe_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/oe_minimapimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_spellimages.tex"),
    Asset("ATLAS", "images/hudimages/oe_spellimages.xml"),

    Asset("IMAGE", "images/hudimages/oe_npcchatflairimages.tex"),
    Asset("ATLAS", "images/hudimages/oe_npcchatflairimages.xml"),

    Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
    Asset("SOUND", "sound/oe_music.fsb"),
    Asset("SOUND", "sound/oe_sfx.fsb"),
}

local prefabs =
{
    "wagstaff_radio_classified",
}

local FARM_PLANT_TAGS = { "tendable_farmplant" }

local ICON_SCALE = .6
local ICON_RADIUS = 50

local RADIO_RADIUS = 120
local RADIO_FOCUS_RADIUS = RADIO_RADIUS

local function IsRadioWorld(world)
    return TheWorld:HasTag(world)
end

local function OnPlayDialLoop(inst)
    inst.AnimState:SetSymbolMultColour("glow", 1, 0.35, 0.25, 1)
    inst.AnimState:PushAnimation("dial_loop", true)
end

local function OnStopDialLoop(inst)
    inst.AnimState:SetSymbolMultColour("glow", 1, 1, 1, 1)

    inst.AnimState:PlayAnimation("dial")
    inst.AnimState:PushAnimation("idle", true)
end

local function OnCreateMusicLoop()
    local fx = CreateEntity()

    fx.entity:AddTransform()
    fx.entity:AddAnimState()
    fx.entity:AddFollower()

    fx.persists = false

    fx.AnimState:SetBank("wagstaff_radio")
    fx.AnimState:SetBuild("wagstaff_radio")
    fx.AnimState:PlayAnimation("dial_music_loop", true)

    fx:AddTag("FX")
    fx:AddTag("NOCLICK")

    fx.OnLoad = fx.Remove

    return fx
end

local function OnPlayMusicLoop(inst)
    if inst.wagstaff_radio_music_fx == nil then
        inst.wagstaff_radio_music_fx = OnCreateMusicLoop()
        inst.wagstaff_radio_music_fx.entity:SetParent(inst.entity)

        inst.wagstaff_radio_music_fx.Follower:FollowSymbol(inst.GUID, "radio", 0, -200, 0)
    end
end

local function OnStopMusicLoop(inst)
    if inst.wagstaff_radio_music_fx ~= nil then
        inst.wagstaff_radio_music_fx:Remove()
        inst.wagstaff_radio_music_fx = nil
    end
end

local function OnTalk(inst)
    inst.SoundEmitter:KillSound("ping")
    inst.SoundEmitter:PlaySound("dontstarve/common/diviningrod_ping", "ping")
    inst.SoundEmitter:SetParameter("ping", "intensity", 1)
end

local function OnGetRandomQuote(quotes)
    return quotes[math.random(#quotes)]
end

local function OnFormatTime(time)
    local strings = STRINGS.WAGSTAFF_RADIO.TIME

    if time >= TUNING.TOTAL_DAY_TIME then
        local days = math.floor(time / TUNING.TOTAL_DAY_TIME + .5)
        return string.format("%d %s", days, days == 1 and strings.DAY or strings.DAYS)
    elseif time >= 60 then
        local minutes = math.floor(time / 60 + .5)
        return string.format("%d %s", minutes, minutes == 1 and strings.MINUTE or strings.MINUTES)
    else
        local seconds = math.max(1, math.floor(time + .5))
        return string.format("%d %s", seconds, seconds == 1 and strings.SECOND or strings.SECONDS)
    end
end

local function OnFormatMoonPhaseTime(days)
    local strings = STRINGS.WAGSTAFF_RADIO.TIME

    days = math.max(1, math.floor(days + .5))
    return string.format("%d %s", days, days == 1 and strings.DAY or strings.DAYS)
end

local function OnGetComponentValue(component, name)
    if component ~= nil and component[name] ~= nil then
        return component[name](component)
    end

    return nil
end

-- Weather Command
local function OnGetWorldWeather()
    local weathers =
    {
        cave     = "caveweather",
        island   = "shipwreckedweather", -- Island Adventures.
        porkland = "plateauweather", -- Above the Clouds.
    }

    for tag, component in pairs(weathers) do
        if TheWorld:HasTag(tag) then
            return TheWorld.net.components[component]
        end
    end

    return TheWorld.net.components.weather
end

local function OnBroadcastWeather(inst)
    local weather = OnGetWorldWeather()
    local talker = inst.components.talker

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if weather ~= nil then
            local iscave = TheWorld:HasTag("cave")

            if iscave then
                if weather.IsAcidRaining ~= nil and weather:IsAcidRaining() then
                    local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.ACIDRAIN
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.ACIDRAIN",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                elseif weather.IsRaining ~= nil and weather:IsRaining() then
                    local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.RAIN
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.RAIN",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                else
                    local time = OnGetComponentValue(weather, "GetTimeToNextPrecipitation")

                    if time ~= nil and time > 0 then
                        local preciptype = OnGetComponentValue(weather, "GetNextPrecipitationType")
                        local quotes
                        local strtbl

                        if preciptype == "acidrain" then
                            quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.NEXT.ACIDRAIN
                            strtbl = "WAGSTAFF_RADIO.WEATHER.QUOTES.NEXT.ACIDRAIN"
                        else
                            quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.NEXT.RAIN
                            strtbl = "WAGSTAFF_RADIO.WEATHER.QUOTES.NEXT.RAIN"
                        end

                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))
                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL
                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                end
            else
                local iswinter = TheWorld.state.season == "winter"

                if weather.IsSnowing ~= nil and weather:IsSnowing() then
                    local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.SNOW
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.SNOW",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                elseif weather.IsRaining ~= nil and weather:IsRaining() then
                    local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.RAIN
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.HAPPENING.RAIN",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                else
                    local time = OnGetComponentValue(weather, "GetTimeToNextPrecipitation")

                    if time ~= nil and time > 0 then
                        local preciptype = iswinter and "snow" or "rain"
                        local quotes
                        local strtbl

                        if preciptype == "snow" then
                            quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.NEXT.SNOW
                            strtbl = "WAGSTAFF_RADIO.WEATHER.QUOTES.NEXT.SNOW"
                        else
                            quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.NEXT.RAIN
                            strtbl = "WAGSTAFF_RADIO.WEATHER.QUOTES.NEXT.RAIN"
                        end

                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))
                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL
                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                end
            end
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL
            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.WEATHER.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.WEATHER.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Moon Phase Command
local function OnBroadcastMoonPhase(inst)
    local clock = TheWorld.net.components.clock
    local talker = inst.components.talker

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.MOONPHASE.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if clock ~= nil then
            local fullmoon_days = OnGetComponentValue(clock, "GetDaysToNextFullMoon")
            local newmoon_days = OnGetComponentValue(clock, "GetDaysToNextNewMoon")

            if fullmoon_days ~= nil and newmoon_days ~= nil then
                local fullmoon_quotes = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.NEXT.FULL
                table.insert(sequence,
                {
                    formatted          = true,
                    message            = string.format(fullmoon_quotes[math.random(#fullmoon_quotes)], OnFormatMoonPhaseTime(fullmoon_days)),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })

                local newmoon_quotes = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.NEXT.NEW
                table.insert(sequence,
                {
                    formatted          = true,
                    message            = string.format(newmoon_quotes[math.random(#newmoon_quotes)], OnFormatMoonPhaseTime(newmoon_days)),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            else
                local quotes = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.FAIL
                table.insert(sequence,
                {
                    strtbl             = "WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.FAIL",
                    strid              = math.random(#quotes),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            end
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.FAIL
            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.MOONPHASE.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.MOONPHASE.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.MOONPHASE.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Hounded Command (Works for Depths Worms Waves too)
local function OnGetHoundedIcon()
    local icons =
    {
        cave     = "spell_worms.tex",
        island   = "spell_crocodogs.tex",   -- Island Adventures.
        volcano  = "spell_crocodogs.tex",
        porkland = "spell_vampirebats.tex", -- Above the Clouds.
    }

    for tag, icon in pairs(icons) do
        if TheWorld:HasTag(tag) then
            return icon
        end
    end

    return "spell_hounds.tex"
end

local function OnGetWorldHounded()
    if TUNING.OE_IS_ABC_ENABLED then
        return TheWorld.components.batted -- Above the Clouds uses different batted component...
    end

    return TheWorld.components.batted or TheWorld.components.hounded
end

local function OnBroadcastHounded(inst)
    local hounded = OnGetWorldHounded()
    local talker = inst.components.talker

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if hounded ~= nil then
            if TUNING.OE_IS_ABC_ENABLED then
                local time = OnGetComponentValue(hounded, "GetTimeToAttack")

                if time ~= nil and time > 0 then
                    local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.NEXT
                    local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))

                    table.insert(sequence,
                    {
                        formatted          = true,
                        message            = message,
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                else
                    local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                end
            else
                if OnGetComponentValue(hounded, "GetAttacking") then
                    local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.ATTACKING
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.ATTACKING",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                elseif OnGetComponentValue(hounded, "GetWarning") then
                    local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.IMMINENT
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.IMMINENT",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                else
                    local time = OnGetComponentValue(hounded, "GetTimeToAttack")

                    if time ~= nil and time > 0 then
                        local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.NEXT
                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))

                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL
                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                end
            end
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL
            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.HOUNDED.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.HOUNDED.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Antlion Command (This is also the Earthquake Command in Caves)
local function OnGetAntlionIcon()
    return TheWorld:HasTag("cave") and "spell_earthquake.tex" or "spell_antlion.tex"
end

local function OnBroadcastAntlion(inst)
    local talker = inst.components.talker

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if TheWorld:HasTag("cave") then
            local quaker = TheWorld.net.components.quaker

            if quaker ~= nil then
                local status = OnGetComponentValue(quaker, "GetQuakeStatus")

                if status == "happening" then
                    local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.HAPPENING
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.HAPPENING",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                elseif status == "imminent" then
                    local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.IMMINENT
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.IMMINENT",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                elseif status == "next" then
                    local time = OnGetComponentValue(quaker, "GetTimeToNextQuake")

                    if time ~= nil and time > 0 then
                        local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.NEXT
                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))
                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL
                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                else
                    local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext           = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                end
            else
                local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL
                table.insert(sequence,
                {
                    strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL",
                    strid              = math.random(#quotes),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            end
        else
            local antlion = TheSim:FindFirstEntityWithTag("antlion")

            if antlion ~= nil then
                local sinkholespawner = antlion.components.sinkholespawner
                local worldsettingstimer = antlion.components.worldsettingstimer

                if antlion.AnimState:IsCurrentAnimation("cast_loop_active") then
                    local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.HAPPENING
                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.HAPPENING",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                else
                    local warning = false

                    if sinkholespawner ~= nil then
                        for _, targetinfo in ipairs(sinkholespawner.targets) do
                            if targetinfo.next_warning ~= nil then
                                warning = true
                                break
                            end
                        end
                    end

                    if warning then
                        local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.IMMINENT
                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.IMMINENT",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local time = worldsettingstimer ~= nil and worldsettingstimer:GetTimeLeft("rage") or nil

                        if time ~= nil and time > 0 then
                            local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.NEXT
                            local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))
                            table.insert(sequence,
                            {
                                formatted          = true,
                                message            = message,
                                time               = nil,
                                forcetext          = false,
                                echotochatpriority = CHATPRIORITIES.HIGH,
                            })
                        else
                            local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL
                            table.insert(sequence,
                            {
                                strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL",
                                strid              = math.random(#quotes),
                                time               = nil,
                                forcetext          = false,
                                echotochatpriority = CHATPRIORITIES.HIGH,
                            })
                        end
                    end
                end
            else
                local quotes = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL
                table.insert(sequence,
                {
                    strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.STATUS.FAIL",
                    strid              = math.random(#quotes),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            end
        end

        local outro = STRINGS.WAGSTAFF_RADIO.ANTLION.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.ANTLION.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Music Command
local function OnGetRandomRadioTrack(inst)
    local season = TheWorld.state.season

    local iscave = IsRadioWorld("cave")
    local isisland = IsRadioWorld("island")
    local isporkland = IsRadioWorld("porkland")

    local tracks = {}

    local function AddTracks(category)
        if type(category) ~= "table" then
            return
        end

        for _, track in ipairs(category) do
            if type(track) == "table" and track.track ~= nil then
                tracks[#tracks + 1] = track
            end
        end
    end

    AddTracks(RADIO_MUSIC_TRACKS.THEME)
    AddTracks(RADIO_MUSIC_TRACKS.RANDOM)
    AddTracks(RADIO_MUSIC_TRACKS.SEASON[season])

    if iscave then
        AddTracks(RADIO_MUSIC_TRACKS.CAVE)
    end

    if isisland then
        AddTracks(RADIO_MUSIC_TRACKS.SHIPWRECKED)
    end

    if isporkland then
        AddTracks(RADIO_MUSIC_TRACKS.HAMLET)
    end

    if #tracks == 0 then
        return nil
    end

    if inst._radio_track_playlist == nil then
        local restored_tracks = {}

        if inst._radio_saved_track_playlist ~= nil then
            local tracks_by_id = {}

            for _, track in ipairs(tracks) do
                tracks_by_id[track.track] = track
            end

            for _, track_id in ipairs(inst._radio_saved_track_playlist) do
                local track = tracks_by_id[track_id]

                if track ~= nil then
                    restored_tracks[#restored_tracks + 1] = track
                end
            end
        end

        inst._radio_track_playlist = #restored_tracks > 0 and restored_tracks or tracks
        inst._radio_saved_track_playlist = nil
    end

    local playlist_changed = #inst._radio_track_playlist ~= #tracks

    if not playlist_changed then
        for i, track in ipairs(tracks) do
            if inst._radio_track_playlist[i].track ~= track.track then
                playlist_changed = true
                break
            end
        end
    end

    if playlist_changed then
        inst._radio_track_playlist = tracks
        inst._radio_track_index = 0
    end

    inst._radio_track_index = (inst._radio_track_index or 0) % #inst._radio_track_playlist + 1

    local track = inst._radio_track_playlist[inst._radio_track_index]

    inst._radio_current_track = track.track

    return track
end

local function OnUpdateRadioMusic(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local plants = TheSim:FindEntities(x, y, z, TUNING.OE_WAGSTAFF_RADIO.TEND_RANGE, FARM_PLANT_TAGS)

    for _, plant in ipairs(plants) do
        if plant ~= nil and plant.components.farmplanttendable ~= nil then
            plant.components.farmplanttendable:TendTo()
        end
    end
end

local function OnStopRadioMusic(inst)
    if inst.wagstaff_radio_music_task ~= nil then
        inst.wagstaff_radio_music_task:Cancel()
        inst.wagstaff_radio_music_task = nil
    end

    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:KillSound("wagstaff_radio_music")
    end

    inst.wagstaff_radio_music_track = nil
end

local function OnPlayRadioTrack(inst, track)
    if track == nil then
        return
    end

    OnStopRadioMusic(inst)

    inst._radio_current_track = track.track
    inst.wagstaff_radio_music_track = track

    if inst.wagstaff_radio_music_start ~= nil then
        inst.wagstaff_radio_music_start:push()
    end

    inst.SoundEmitter:PlaySound(track.track, "wagstaff_radio_music")

    inst.wagstaff_radio_music_task = inst:DoPeriodicTask(1, OnUpdateRadioMusic)

    local talker = inst.components.talker

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")

        OnPlayDialLoop(inst)

        local quotes = STRINGS.WAGSTAFF_RADIO.MUSIC.QUOTES.INTRO
        local sequence =
        {
            {
                formatted          = true,
                message            = string.format(quotes[math.random(#quotes)], track.name),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            },
        }

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
        end, function()
            OnTalk(inst)
        end)
    end
end

local function OnBroadcastMusic(inst)
    OnPlayRadioTrack(inst, OnGetRandomRadioTrack(inst))
end

-- World Luck Command
local function OnGetWorldLuckStatus(luck)
    if luck >= 0.06 then
        return "VERY_LUCKY"
    elseif luck > 0 then
        return "LUCKY"
    elseif luck <= -0.06 then
        return "VERY_UNLUCKY"
    elseif luck < 0 then
        return "UNLUCKY"
    end

    return "NEUTRAL"
end

local function OnBroadcastWorldLuck(inst)
    local worldluck = TheWorld.net.components.worldluck
    local talker = inst.components.talker

    if worldluck ~= nil and talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.WORLDLUCK.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.WORLDLUCK.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        local luck = worldluck:GetWorldLuck()
        local status = OnGetWorldLuckStatus(luck)

        local quotes = STRINGS.WAGSTAFF_RADIO.WORLDLUCK.QUOTES.STATUS[status]
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.WORLDLUCK.QUOTES.STATUS."..status,
            strid              = math.random(#quotes),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        local outro = STRINGS.WAGSTAFF_RADIO.WORLDLUCK.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.WORLDLUCK.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Rifts Command
local function OnGetRiftIcon()
    return TheWorld:HasTag("cave") and "spell_riftshadow.tex" or "spell_riftlunar.tex"
end

local function OnGetRiftStatus()
    local iscave = IsRadioWorld("cave")
    local riftspawner = TheWorld.components.riftspawner
    local RIFT_IMMINENT_TIME = TUNING.TOTAL_DAY_TIME / 2

    if riftspawner == nil then
        return "FAIL"
    end

    if iscave then
        if riftspawner:IsShadowPortalActive() then
            return "HAPPENING"
        end
    else
        if riftspawner:IsLunarPortalActive() then
            return "HAPPENING"
        end
    end

    local worldsettingstimer = riftspawner._worldsettingstimer

    if worldsettingstimer ~= nil then
        local time = worldsettingstimer:GetTimeLeft("rift_spawn_timer")

        if time ~= nil and time > 0 then
            if time <= RIFT_IMMINENT_TIME then
                return "IMMINENT", time
            end

            return "NEXT", time
        end
    end

    return "FAIL"
end

local function OnBroadcastRift(inst)
    local riftspawner = TheWorld.components.riftspawner
    local talker = inst.components.talker

    if riftspawner ~= nil and talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.RIFT.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        local status, time = OnGetRiftStatus()

        if status == "HAPPENING" then
            local quotes = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.HAPPENING
            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.HAPPENING",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        elseif status == "IMMINENT" then
            local quotes = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.IMMINENT
            table.insert(sequence,
            {
                formatted          = true,
                message            = string.format(quotes[math.random(#quotes)], OnFormatTime(time)),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })

        elseif status == "NEXT" then
            local quotes = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.NEXT
            table.insert(sequence,
            {
                formatted          = true,
                message            = string.format(quotes[math.random(#quotes)], OnFormatTime(time)),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.FAIL
            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.RIFT.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.RIFT.QUOTES.OUTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.RIFT.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Volcano Command
local function OnBroadcastVolcano(inst)
    local talker = inst.components.talker
    local volcano = TheWorld.components.volcanomanager

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if volcano ~= nil then
            if OnGetComponentValue(volcano, "IsErupting") then
                local quotes = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.HAPPENING

                table.insert(sequence,
                {
                    strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.HAPPENING",
                    strid              = math.random(#quotes),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            else
                local time = OnGetComponentValue(volcano, "GetTimeToNextEruption")

                if time ~= nil and time > 0 then
                    local warningtime = OnGetComponentValue(volcano, "GetTimeUntilEruptionWarning")

                    if warningtime ~= nil and time <= warningtime then
                        local quotes = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.IMMINENT

                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.IMMINENT",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.NEXT
                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))

                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                else
                    local quotes = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.FAIL

                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.FAIL",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                end
            end
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.FAIL

            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.VOLCANO.QUOTES.OUTRO

        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.VOLCANO.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

-- Aporkalypse Command (Works for both Above the Clouds and Island Adventures Hamlet)
local function OnBroadcastAporkalypse(inst)
    local talker = inst.components.talker
    local aporkalypse = TheWorld.net.components.aporkalypse

    if talker ~= nil then
        inst:AddTag("wagstaff_radio_talking")
        OnPlayDialLoop(inst)

        local sequence = {}

        local intro = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.INTRO
        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.INTRO",
            strid              = math.random(#intro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        if aporkalypse ~= nil then
            local active = OnGetComponentValue(aporkalypse, "GetAporkalypseActive")

            if active then
                local quotes = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.HAPPENING

                table.insert(sequence,
                {
                    strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.HAPPENING",
                    strid              = math.random(#quotes),
                    time               = nil,
                    forcetext          = false,
                    echotochatpriority = CHATPRIORITIES.HIGH,
                })
            else
                local time = OnGetComponentValue(aporkalypse, "GetTimeToAporkalypse")

                if time ~= nil and time > 0 then
                    if time <= TUNING.APORKALYPSE_NEAR_TIME then
                        local quotes = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.IMMINENT

                        table.insert(sequence,
                        {
                            strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.IMMINENT",
                            strid              = math.random(#quotes),
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    else
                        local quotes = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.NEXT
                        local message = string.format(quotes[math.random(#quotes)], OnFormatTime(time))

                        table.insert(sequence,
                        {
                            formatted          = true,
                            message            = message,
                            time               = nil,
                            forcetext          = false,
                            echotochatpriority = CHATPRIORITIES.HIGH,
                        })
                    end
                else
                    local quotes = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.FAIL

                    table.insert(sequence,
                    {
                        strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.FAIL",
                        strid              = math.random(#quotes),
                        time               = nil,
                        forcetext          = false,
                        echotochatpriority = CHATPRIORITIES.HIGH,
                    })
                end
            end
        else
            local quotes = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.FAIL

            table.insert(sequence,
            {
                strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.STATUS.FAIL",
                strid              = math.random(#quotes),
                time               = nil,
                forcetext          = false,
                echotochatpriority = CHATPRIORITIES.HIGH,
            })
        end

        local outro = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.QUOTES.OUTRO

        table.insert(sequence,
        {
            strtbl             = "WAGSTAFF_RADIO.APORKALYPSE.QUOTES.OUTRO",
            strid              = math.random(#outro),
            time               = nil,
            forcetext          = false,
            echotochatpriority = CHATPRIORITIES.HIGH,
        })

        talker:ChatterSequence(sequence, function()
            inst:RemoveTag("wagstaff_radio_talking")
            OnStopDialLoop(inst)
        end, function()
            OnTalk(inst)
        end)
    end
end

local RADIO_COMMANDS =
{
    {
        label = STRINGS.WAGSTAFF_RADIO.WEATHER.NAME,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.WEATHER.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(1)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_weather.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.MOONPHASE.NAME,

        condition = function(inst)
            return not IsRadioWorld("cave") -- No moon in the Caves!
        end,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.MOONPHASE.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(2)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_moonphase.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.HOUNDED.NAME,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.HOUNDED.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(3)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        getnormal = OnGetHoundedIcon,

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.ANTLION.NAME,

        condition = function(inst)
            return IsRadioWorld("cave") or TheWorld.state.issummer -- Only in the Caves or during Summer.
        end,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.ANTLION.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(4)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        getnormal = OnGetAntlionIcon,

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.MUSIC.NAME,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.MUSIC.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(5)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_music.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.WORLDLUCK.NAME,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.WORLDLUCK.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(6)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_worldluck.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.RIFT.NAME,

        condition = function(inst)
            return inst.wagstaff_radio_classified ~= nil and inst.wagstaff_radio_classified:OnIsRiftEnabled()
        end,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.RIFT.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(7)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        getnormal = OnGetRiftIcon,

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.VOLCANO.NAME,

        condition = function(inst)
            return IsRadioWorld("island") or IsRadioWorld("volcano")
        end,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.VOLCANO.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(20)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_volcano.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
    {
        label = STRINGS.WAGSTAFF_RADIO.APORKALYPSE.NAME,

        condition = function(inst)
            return IsRadioWorld("porkland")
        end,

        onselect = function(inst)
            inst.components.spellbook:SetSpellName(STRINGS.WAGSTAFF_RADIO.APORKALYPSE.NAME)
        end,

        execute = function(inst)
            if inst.wagstaff_radio_classified ~= nil then
                inst.wagstaff_radio_classified:OnExecuteCommand(21)
            end
        end,

        atlas = "images/hudimages/oe_spellimages.xml",
        normal = "spell_aporkalypse.tex",

        widget_scale = ICON_SCALE,
        hit_radius = ICON_RADIUS,
    },
}

local function OnPutInInventory(inst)
    OnStopDialLoop(inst)

    if inst.wagstaff_radio_music_stop ~= nil then
        inst.wagstaff_radio_music_stop:push()
    end
end

local function OnDropped(inst)
    OnStopDialLoop(inst)

    if inst.wagstaff_radio_music_stop ~= nil then
        inst.wagstaff_radio_music_stop:push()
    end
end

local function OnCanUse(inst, user)
    if user == nil or not user:HasTag("player") then
        return false
    end

    if inst:HasTag("wagstaff_radio_talking") then
        return false
    end

    if user.HUD then
        local range = user.HUD:GetCurrentOpenSpellBook() == inst and 4 or 3
        return user:IsNear(inst, range)
    end

    return true
end

local function OnGetRadioOptions(inst)
    local options = {}

    for _, command in ipairs(RADIO_COMMANDS) do
        if command.condition == nil or command.condition(inst) then
            local option = {}

            for k, v in pairs(command) do
                option[k] = v
            end

            if option.getnormal ~= nil then
                option.normal = option.getnormal(inst)
                option.getnormal = nil
            end

            option.condition = nil

            table.insert(options, option)
        end
    end

    return options
end

local function OnRiftEnabled(inst)
    if inst.components.spellbook ~= nil then
        inst.components.spellbook:SetItems(OnGetRadioOptions(inst))
    end
end

local function OnOpenRadio(inst, user)
    if inst.wagstaff_radio_music_track ~= nil then
        inst._radio_resume_track = true
    end

    OnStopRadioMusic(inst)
    OnStopMusicLoop(inst)

    inst.AnimState:PushAnimation("idle", true)

    if inst.components.spellbook ~= nil then
        inst.components.spellbook:SetItems(OnGetRadioOptions(inst))
    end
end

local function OnCloseRadio(inst, user)
    inst.AnimState:PushAnimation("idle", true)
end

local function OnInitRadioClassified(inst)
    if inst.wagstaff_radio_classified ~= nil then
        return
    end

    local classified = SpawnPrefab("wagstaff_radio_classified")
    classified:OnInitializeRadio(inst)

    inst.wagstaff_radio_classified = classified
end

local function OnSave(inst, data)
    data.radio_track_index = inst._radio_track_index
    data.radio_current_track = inst._radio_current_track

    data.radio_resume_track = inst._radio_resume_track == true or inst.wagstaff_radio_music_track ~= nil

    if inst._radio_track_playlist ~= nil then
        data.radio_track_playlist = {}

        for i, track in ipairs(inst._radio_track_playlist) do
            data.radio_track_playlist[i] = track.track
        end
    end
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst._radio_track_index = data.radio_track_index or 0
        inst._radio_current_track = data.radio_current_track
        inst._radio_saved_track_playlist = data.radio_track_playlist

        if data.radio_resume_track then
            inst:DoTaskInTime(0, function()
                if inst.components.inventoryitem ~= nil and inst.components.inventoryitem:IsHeld() then
                    return
                end

                local saved_track = data.radio_current_track

                OnGetRandomRadioTrack(inst)

                for i, track in ipairs(inst._radio_track_playlist or {}) do
                    if track.track == saved_track then
                        inst._radio_track_index = i

                        OnPlayRadioTrack(inst, track)

                        return
                    end
                end

                OnBroadcastMusic(inst)
            end)
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("wagstaff_radio.tex")

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("wagstaff_radio")
    inst.AnimState:SetBuild("wagstaff_radio")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("furnituredecor")
    inst:AddTag("wagstaff_radio")

    inst.pickupsound = "metal"

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 35
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(151/255, 91/255, 61/255)
    inst.components.talker.name_colour = Vector3(119/255, 66/255, 45/255)
    inst.components.talker.offset = Vector3(0, -250, 0)
    inst.components.talker.symbol = "radio"
    inst.components.talker.chaticon = "npcchatflair_wagstaff_radio"
    inst.components.talker:MakeChatter()

    inst:AddComponent("spellbook")
    inst.components.spellbook:SetRequiredTag("player")
    inst.components.spellbook:SetRadius(RADIO_RADIUS)
    inst.components.spellbook:SetFocusRadius(RADIO_FOCUS_RADIUS)
    inst.components.spellbook:SetItems(OnGetRadioOptions(inst))
    inst.components.spellbook:SetCanUseFn(OnCanUse)
    inst.components.spellbook:SetOnOpenFn(OnOpenRadio)
    inst.components.spellbook:SetOnCloseFn(OnCloseRadio)
    inst.components.spellbook.opensound = "oe_sounds/common/wagstaff_radio/turnon"
    inst.components.spellbook.closesound = "oe_sounds/common/wagstaff_radio/turnoff"

    inst.wagstaff_radio_music_start = net_event(inst.GUID, "wagstaff_radio_music_start")
    inst.wagstaff_radio_music_stop = net_event(inst.GUID, "wagstaff_radio_music_stop")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:ListenForEvent("wagstaff_radio_rift_enabled", OnRiftEnabled)
        inst:ListenForEvent("wagstaff_radio_music_start", OnPlayMusicLoop)
        inst:ListenForEvent("wagstaff_radio_music_stop", OnStopMusicLoop)

        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)

    OnInitRadioClassified(inst)

    inst:ListenForEvent("wagstaff_radio_weather", OnBroadcastWeather)
    inst:ListenForEvent("wagstaff_radio_moonphase", OnBroadcastMoonPhase)
    inst:ListenForEvent("wagstaff_radio_hounded", OnBroadcastHounded)
    inst:ListenForEvent("wagstaff_radio_antlion", OnBroadcastAntlion)
    inst:ListenForEvent("wagstaff_radio_music", OnBroadcastMusic)
    inst:ListenForEvent("wagstaff_radio_worldluck", OnBroadcastWorldLuck)
    inst:ListenForEvent("wagstaff_radio_rift", OnBroadcastRift)

    inst:ListenForEvent("wagstaff_radio_volcano", OnBroadcastVolcano)
    inst:ListenForEvent("wagstaff_radio_aporkalypse", OnBroadcastAporkalypse)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("wagstaff_radio", fn, assets, prefabs)