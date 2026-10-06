local prefabs = {}

local COMMANDS =
{
    WEATHER   = 1,
    MOONPHASE = 2,
    HOUNDED   = 3,
    ANTLION   = 4,
    TRIVIA    = 5,
    WORLDLUCK = 6,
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
    elseif cmd == COMMANDS.TRIVIA then
        radio:PushEvent("wagstaff_radio_trivia")
    elseif cmd == COMMANDS.WORLDLUCK then
        radio:PushEvent("wagstaff_radio_worldluck")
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

local function OnGetRadio(inst)
    return inst.radio:value()
end

local function OnInitializeRadio(inst, radio)
    inst._radio = radio
    inst.radio:set(radio)

    inst.entity:SetParent(radio.entity)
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

    inst._radio = nil
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddNetwork()
    inst.entity:Hide()

    inst:AddTag("CLASSIFIED")

    inst.radio = net_entity(inst.GUID, "wagstaff_radio_classified.radio", "radiodirty")

    inst.OnGetRadio = OnGetRadio
    inst.OnInitializeRadio = OnInitializeRadio
    inst.OnRemoveEntity = OnRemoveEntity

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = OnEntityReplicated
        inst.OnExecuteCommand = OnExecuteCommand_Client

        return inst
    end

    inst.OnExecuteCommand = OnExecuteCommand_Server

    inst.persists = false

    return inst
end

return Prefab("wagstaff_radio_classified", fn, nil, prefabs)