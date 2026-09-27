local function MakeBookFX(name, bankandbuild, anim, failanim, tint, ismount)
    local assets =
    {
        Asset("ANIM", "anim/"..bankandbuild..".zip"),
    }

    local OnFail = failanim ~= nil and function(inst, doer)
        inst.AnimState:PlayAnimation(failanim)

        if doer ~= nil and doer.SoundEmitter ~= nil then
            doer.SoundEmitter:PlaySound("wickerbottom_rework/book_spells/fail")
        end
    end or nil

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        if ismount then
            inst.Transform:SetSixFaced()
        else
            inst.Transform:SetFourFaced()
        end

        inst.AnimState:SetBank(bankandbuild)
        inst.AnimState:SetBuild(bankandbuild)
        inst.AnimState:PlayAnimation(anim)

        inst.AnimState:SetFinalOffset(3)

        if tint ~= nil then
            inst.AnimState:SetMultColour(unpack(tint))
        end

        inst:AddTag("FX")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        if failanim ~= nil then
            inst:ListenForEvent("fail_fx", OnFail)
        end

        inst:ListenForEvent("animover", inst.Remove)

        return inst
    end

    return Prefab(name, fn, assets)
end

return MakeBookFX("fx_book_birchnut", "fx_book_birchnut", "play_fx", "book_fx_fail_wicker", nil, false),
MakeBookFX("fx_book_birchnut_mount", "fx_book_birchnut", "play_fx_mount", "book_fx_fail_wicker_mount", nil, true)
