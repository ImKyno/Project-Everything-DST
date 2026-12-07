local assets =
{
    Asset("ANIM", "anim/gems_upgraded.zip"),
    Asset("ANIM", "anim/malbatross_feathers_fx.zip"),
    Asset("ANIM", "anim/shadow_transform_fx.zip"),
    Asset("ANIM", "anim/shadow_strike_fx.zip"),
}

local function blackrosefxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("gems_upgraded")
    inst.AnimState:SetBuild("gems_upgraded")
    inst.AnimState:PlayAnimation("blackgem_shatter")

    inst.AnimState:SetMultColour(0, 0, 0, 1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function malbatrossfxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("malbatross_feathers_fx")
    inst.AnimState:SetBuild("malbatross_feathers_fx")
    inst.AnimState:PlayAnimation("trail"..tostring(math.random(2, 4)))

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    inst.OnLoad = inst.Remove

    return inst
end

local function vaultdaggerfxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("shadow_transform_fx")
    inst.AnimState:SetBuild("shadow_transform_fx")
    inst.AnimState:PlayAnimation("transform")

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function slingshotammoexecutefxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("shadow_strike_fx")
    inst.AnimState:SetBuild("shadow_strike_fx")
    inst.AnimState:PlayAnimation("execute")

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

return Prefab("debuff_black_rose_particles_fx",     blackrosefxfn,            assets),
Prefab("debuff_malbatross_particles_fx",            malbatrossfxfn,           assets),
Prefab("debuff_vault_dagger_particles_fx",          vaultdaggerfxfn,          assets),
Prefab("debuff_slingshotammo_execute_particles_fx", slingshotammoexecutefxfn, assets)