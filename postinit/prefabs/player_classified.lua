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

    local function OnRegisterNetListeners(inst)
        if _G.TheWorld.ismastersim then
            inst:ListenForEvent("onsummonshadows", OnSummonShadows, inst.entity:GetParent())
        end

        inst:ListenForEvent("action.onsummonshadows", OnSummonShadowsEvent)
    end

    inst.onsummonshadowsevent = _G.net_event(inst.GUID, "action.onsummonshadows")

    inst:DoStaticTaskInTime(0, OnRegisterNetListeners)
end

AddPrefabPostInit("player_classified", PlayerClassifiedPostInit)