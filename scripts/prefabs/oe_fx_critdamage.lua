local assets =
{
    Asset("ANIM", "anim/fx_dock_crackleandpop.zip"),
    Asset("ANIM", "anim/lavaarena_beetletaur_fx.zip"),
}

local function targetfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("fx_dock_crackleandpop")
    inst.AnimState:SetBuild("fx_dock_crackleandpop")
    inst.AnimState:PlayAnimation("pop")

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", function()
        local target = inst.entity:GetParent()

        if target ~= nil and target._critdamage_target_fx == inst then
            target._critdamage_target_fx = nil
        end

        inst:Remove()
    end)

    return inst
end

local function playerfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetScale(.7, .7, .7)

    inst.AnimState:SetBank("lavaarena_beetletaur_fx")
    inst.AnimState:SetBuild("lavaarena_beetletaur_fx")
    inst.AnimState:PlayAnimation("defend_fx_pre")

    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGroundFixed)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", function()
        local player = inst.entity:GetParent()

        if player ~= nil and player._critdamage_player_fx == inst then
            player._critdamage_player_fx = nil
        end

        inst:Remove()
    end)

    return inst
end

return Prefab("debuff_critdamage_target_fx", targetfn, assets),
Prefab("debuff_critdamage_player_fx", playerfn, assets)