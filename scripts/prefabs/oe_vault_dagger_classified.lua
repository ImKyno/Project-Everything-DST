local STRING_LISTS = {}

for _, list in pairs(STRINGS.VAULT_DAGGER) do
    table.insert(STRING_LISTS, list)
end

local STRING_LIST_IDS = table.invert(STRING_LISTS)

local TALK_SOUNDS =
{
    "rifts4/nightmare_axe/lvl2_talk_LP",
    "oe_sounds/common/vault_dagger/thrown",
}

local TALK_SOUND_IDS = table.invert(TALK_SOUNDS)

local function IsStringDirty(inst)
    return inst.sound_override:value() > 0
end

local function OnSayDirty(inst)
    if inst._parent ~= nil and inst._parent.components.talker ~= nil then
        local talker = inst._parent.components.talker

        if IsStringDirty(inst) then
            local list = STRING_LISTS[inst.string_list:value()]
            local line = list ~= nil and list[inst.string_id:value()] or nil

            if line ~= nil then
                talker:ShutUp()
                talker:Say(line, nil, nil, nil, true)
            end
        else
            talker:ShutUp()
        end
    end
end

local function OnGetTalkSound(inst)
    return TALK_SOUNDS[inst.sound_override:value()]
end

local function OnClearString(inst)
    inst.sound_override:set_local(0)
end

local function OnSayTimeout(inst)
    inst.timeouttask = nil

    OnClearString(inst)
end

local function OnSay(inst, string_list, string_id, sound_override)
    OnClearString(inst)

    inst.string_list:set(STRING_LIST_IDS[string_list])
    inst.string_id:set(string_id)

    inst.sound_override:set(TALK_SOUND_IDS[sound_override] or #TALK_SOUNDS + 1)

    if inst.timeouttask ~= nil then
        inst.timeouttask:Cancel()
    end

    inst.timeouttask = inst:DoTaskInTime(1, OnSayTimeout)
end

local function OnStopTalking(inst)
    inst.sound_override:set(0)
end

local function OnSetTarget(inst, target)
    inst.Network:SetClassifiedTarget(target)

    local istarget = target == nil or target == ThePlayer

    if istarget ~= inst.istarget then
        inst.istarget = istarget

        if istarget then
            inst:ListenForEvent("saydirty", OnSayDirty)
        else
            inst:RemoveEventCallback("saydirty", OnSayDirty)
        end
    end
end

local function OnEntityReplicated(inst)
    inst._parent = inst.entity:GetParent()

    if inst._parent == nil then
        print("Unable to initialize classified data for Vault Dagger.")
    else
        inst._parent:OnAttachClassified(inst)
    end
end

local function OnRegisterNetListeners(inst)
    inst:ListenForEvent("saydirty", OnSayDirty)

    OnSayDirty(inst)
end

local function fn()
    local inst = CreateEntity()

    if TheWorld.ismastersim then
        inst.entity:AddTransform()
    end

    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst:AddTag("CLASSIFIED")

    inst.entity:Hide()

    inst.string_list = net_smallbyte(inst.GUID, "vault_dagger_classified.string_list")
    inst.string_id = net_smallbyte(inst.GUID, "vault_dagger_classified.string_id")
    inst.sound_override = net_tinybyte(inst.GUID, "vault_dagger_classified.sound_override", "saydirty")

    inst.enabled = false

    inst.entity:SetPristine()

    inst.OnGetTalkSound = OnGetTalkSound

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = OnEntityReplicated
        inst:DoStaticTaskInTime(0, OnRegisterNetListeners)

        return inst
    end

    inst.OnSay = OnSay
    inst.OnStopTalking = OnStopTalking
    inst.OnSetTarget = OnSetTarget

    inst.timeouttask = nil
    inst.istarget = nil

    inst.persists = false

    return inst
end

return Prefab("vault_dagger_classified", fn)