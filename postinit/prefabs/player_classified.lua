local _G = GLOBAL

-- Sound listeners for clients.
local function PlayerClassifiedPostInit(inst)
    local function OnSummonShadowsEvent(inst)
        if inst._parent ~= nil and _G.TheFocalPoint.entity:GetParent() == inst._parent then
            _G.TheFocalPoint.SoundEmitter:PlaySound("oe_sounds/common/shadowlunger/summon", nil, 0.3)
        end
    end

    local function OnSummonShadows(parent)
        parent.player_classified.onsummonshadowsevent:push()
    end

    -- Balatro music while holding the Killing Deck.
    local function OnBalatroDeckMusic(inst)
        local parent = inst._parent

        if parent == nil or parent ~= _G.ThePlayer or _G.TheFocalPoint == nil then
            return
        end

        local soundemitter = _G.TheFocalPoint.SoundEmitter

        if inst.balatrodeckmusic:value() then
            if not soundemitter:PlayingSound("balatro_deck_music") then
                _G.TheWorld:PushEvent("enabledynamicmusic", false)

                soundemitter:PlaySound("dontstarve/music/music_balatro", "balatro_deck_music")
                soundemitter:SetParameter("balatro_deck_music", "intensity", 1)
            end
        elseif soundemitter:PlayingSound("balatro_deck_music") then
            soundemitter:KillSound("balatro_deck_music")

            -- Ghosts and Wereforms have their own music.
            if not parent:HasAnyTag("playerghost", "wereplayer") then
                _G.TheWorld:PushEvent("enabledynamicmusic", true)
            end
        end
    end

    local function OnRegisterNetListeners(inst)
        if _G.TheWorld.ismastersim then
            inst:ListenForEvent("onsummonshadows", OnSummonShadows, inst.entity:GetParent())
        end

        inst:ListenForEvent("action.onsummonshadows", OnSummonShadowsEvent)
        inst:ListenForEvent("balatrodeckmusicdirty", OnBalatroDeckMusic)

        inst:ListenForEvent("playeractivated", function(world, player)
            if player == inst._parent then
                OnBalatroDeckMusic(inst)
            end
        end, _G.TheWorld)

        OnBalatroDeckMusic(inst)
    end

    inst.onsummonshadowsevent = _G.net_event(inst.GUID, "action.onsummonshadows")
    inst.balatrodeckmusic = _G.net_bool(inst.GUID, "balatrodeckmusic", "balatrodeckmusicdirty")

    inst:DoStaticTaskInTime(0, OnRegisterNetListeners)
end

AddPrefabPostInit("player_classified", PlayerClassifiedPostInit)