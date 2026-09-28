local function MakeBookFX(data)
    local assets =
    {
        Asset("ANIM", "anim/"..data.build..".zip"),
    }

    local function OnFail(inst, doer)
        inst.AnimState:PlayAnimation(data.failanim)

        if doer ~= nil and doer.SoundEmitter ~= nil then
            doer.SoundEmitter:PlaySound("wickerbottom_rework/book_spells/fail")
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        if data.ismount then
            inst.Transform:SetSixFaced()
        else
            inst.Transform:SetFourFaced()
        end

        inst.AnimState:SetBank(data.bank)
        inst.AnimState:SetBuild(data.build)
        inst.AnimState:PlayAnimation(data.anim)

        inst.AnimState:SetFinalOffset(3)

        if data.tint ~= nil then
            inst.AnimState:SetMultColour(unpack(data.tint))
        end

        inst:AddTag("FX")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        if data.sound ~= nil then
            inst.SoundEmitter:PlaySound(data.sound)
        end

        if data.failanim ~= nil then
            inst:ListenForEvent("fail_fx", OnFail)
        end

        inst:ListenForEvent("animover", inst.Remove)

        return inst
    end

    return Prefab(data.name, fn, assets)
end

local fxs =
{
    {
        name     = "fx_book_birchnut",
        bank     = "fx_book_birchnut",
        build    = "fx_book_birchnut",
        anim     = "play_fx",
        failanim = "book_fx_fail_wicker",
        sound    = "wickerbottom_rework/book_spells/bees",
        ismount  = false,
    },
    {
        name     = "fx_book_birchnut_mount",
        bank     = "fx_book_birchnut",
        build    = "fx_book_birchnut",
        anim     = "play_fx_mount",
        failanim = "book_fx_fail_wicker_mount",
        sound    = "wickerbottom_rework/book_spells/bees",
        ismount  = true,
    },

    {
        name     = "fx_book_looting",
        bank     = "fx_book_looting",
        build    = "fx_book_looting",
        anim     = "play_fx",
        failanim = "book_fx_fail_wicker",
        sound    = "wickerbottom_rework/book_spells/researchstation",
        ismount  = false,
    },
    {
        name     = "fx_book_looting_mount",
        bank     = "fx_book_looting",
        build    = "fx_book_looting",
        anim     = "play_fx_mount",
        failanim = "book_fx_fail_wicker_mount",
        sound    = "wickerbottom_rework/book_spells/researchstation",
        ismount  = true,
    },

    {
        name     = "fx_book_lunarstrike",
        bank     = "fx_book_lunarstrike",
        build    = "fx_book_lunarstrike",
        anim     = "play_fx",
        failanim = "book_fx_fail_wicker",
        sound    = "wickerbottom_rework/book_spells/moon",
        ismount  = false,
    },
    {
        name     = "fx_book_lunarstrike_mount",
        bank     = "fx_book_lunarstrike",
        build    = "fx_book_lunarstrike",
        anim     = "play_fx_mount",
        failanim = "book_fx_fail_wicker_mount",
        sound    = "wickerbottom_rework/book_spells/moon",
        ismount  = true,
    },
}

local fx_prefabs = {}

for _, data in ipairs(fxs) do
    table.insert(fx_prefabs, MakeBookFX(data))
end

return unpack(fx_prefabs)