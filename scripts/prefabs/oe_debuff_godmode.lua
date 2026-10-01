local assets =
{
    Asset("ANIM", "anim/spawnprotectionbuff.zip"),
    Asset("ANIM", "anim/godmode_fx.zip"),
}

local function groundfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("spawnprotectionbuff")
    inst.AnimState:SetBuild("spawnprotectionbuff")
    inst.AnimState:PlayAnimation("buff_pre")
    inst.AnimState:PushAnimation("buff_idle", true)

    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetMultColour(1, 1, 1, 0.25)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    return inst
end

local function particlesfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("godmode_fx")
    inst.AnimState:SetBuild("godmode_fx")
    inst.AnimState:PlayAnimation("level1_pre")
    inst.AnimState:PushAnimation("level1_loop", true)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetMultColour(1, 1, 1, 0.50)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    return inst
end

return Prefab("debuff_godmode_ground_fx", groundfn, assets),
Prefab("debuff_godmode_particles_fx", particlesfn, assets)