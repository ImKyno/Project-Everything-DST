local prefabs = {}

local COMMANDS =
{
    WEATHER     = 1,
    MOONPHASE   = 2,
    HOUNDED     = 3,
    ANTLION     = 4,
    MUSIC       = 5,
    WORLDLUCK   = 6,
    RIFT        = 7,

    -- Commands above 20 are reserved to other mods...
    VOLCANO     = 20, -- Island Adventures.
    APORKALYPSE = 21, -- Above the Clouds.
}

local function OnExecuteCommand_Server(inst, cmd)
    local radio = inst._radio

    if radio == nil then
        return false
    end

    if cmd == COMMANDS.WEATHER then
        radio:PushEvent("wagstaff_radio_weather")
    elseif cmd == COMMANDS.MOONPHASE then
        radio:PushEvent("wagstaff_radio_moonphase")
    elseif cmd == COMMANDS.HOUNDED then
        radio:PushEvent("wagstaff_radio_hounded")
    elseif cmd == COMMANDS.ANTLION then
        radio:PushEvent("wagstaff_radio_antlion")
    elseif cmd == COMMANDS.MUSIC then
        radio:PushEvent("wagstaff_radio_music")
    elseif cmd == COMMANDS.WORLDLUCK then
        radio:PushEvent("wagstaff_radio_worldluck")
    elseif cmd == COMMANDS.RIFT then
        radio:PushEvent("wagstaff_radio_rift")
    elseif cmd == COMMANDS.VOLCANO then
        radio:PushEvent("wagstaff_radio_volcano")
    elseif cmd == COMMANDS.APORKALYPSE then
        radio:PushEvent("wagstaff_radio_aporkalypse")
    else
        return false
    end

    return true
end

local function OnExecuteCommand_Client(inst, cmd)
    if inst._radio == nil then
        return false
    end

    SendModRPCToServer(GetModRPC("WagstaffRadio", "ExecuteCommand"), inst._radio, cmd)

    return true
end

local function OnIsRiftEnabled(inst)
    return inst.riftenabled:value()
end

local function OnRiftEnabled_Client(inst)
    if inst._radio ~= nil then
        inst._radio:PushEvent("wagstaff_radio_rift_enabled")
    end
end

local function OnGetRadio(inst)
    return inst.radio:value()
end

local function OnInitializeRadio(inst, radio)
    inst._radio = radio
    inst.radio:set(radio)

    inst.entity:SetParent(radio.entity)

    if TheWorld.ismastersim then
        local riftspawner = TheWorld.components.riftspawner

        if riftspawner ~= nil then
            if TheWorld:HasTag("cave") then
                inst.riftenabled:set(riftspawner:GetShadowRiftsEnabled())
            else
                inst.riftenabled:set(riftspawner:GetLunarRiftsEnabled())
            end
        end

        inst._onriftenabled = function(world, data)
            inst.riftenabled:set(true)

            if inst._radio ~= nil then
                inst._radio:PushEvent("wagstaff_radio_rift_enabled")
            end
        end

        TheWorld:ListenForEvent("wagstaff_radio_rift_enabled", inst._onriftenabled)
    end
end

local function OnEntityReplicated(inst)
    inst._radio = inst.entity:GetParent()

    if inst._radio == nil then
        return
    end

    assert(inst._radio.wagstaff_radio_classified == nil)

    inst._radio.wagstaff_radio_classified = inst
end

local function OnRemoveEntity(inst)
    local radio = inst._radio

    if radio ~= nil and radio.wagstaff_radio_classified == inst then
        radio.wagstaff_radio_classified = nil
    end

    if TheWorld.ismastersim and inst._onriftenabled ~= nil then
        TheWorld:RemoveEventCallback("wagstaff_radio_rift_enabled", inst._onriftenabled)

        inst._onriftenabled = nil
    end

    inst._radio = nil
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddNetwork()
    inst.entity:Hide()

    inst:AddTag("CLASSIFIED")

    inst.radio = net_entity(inst.GUID, "wagstaff_radio_classified.radio", "radiodirty")
    inst.riftenabled = net_bool(inst.GUID, "wagstaff_radio_classified.riftenabled", "riftenabledirty")

    inst.OnIsRiftEnabled = OnIsRiftEnabled
    inst.OnGetRadio = OnGetRadio
    inst.OnInitializeRadio = OnInitializeRadio
    inst.OnRemoveEntity = OnRemoveEntity

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = OnEntityReplicated
        inst.OnExecuteCommand = OnExecuteCommand_Client

        inst:ListenForEvent("riftenabledirty", OnRiftEnabled_Client)

        return inst
    end

    inst.OnExecuteCommand = OnExecuteCommand_Server

    inst.persists = false

    return inst
end

return Prefab("wagstaff_radio_classified", fn, nil, prefabs)