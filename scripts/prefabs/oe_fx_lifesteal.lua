local assets =
{
    Asset("ANIM", "anim/lifesteal_fx.zip"),
}

local function particlesfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("lifesteal_fx")
    inst.AnimState:SetBuild("lifesteal_fx")
    inst.AnimState:PlayAnimation("level1_pre")
    inst.AnimState:PushAnimation("level1_loop", true)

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

return Prefab("debuff_lifesteal_particles_fx", particlesfn, assets)