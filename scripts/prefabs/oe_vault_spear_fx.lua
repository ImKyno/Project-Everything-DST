local assets =
{
    Asset("ANIM", "anim/player_superjump.zip"),
}

local prefabs =
{
    "vault_spear_debris_fx",
}

local function OnInit(inst)
    inst.inittask = nil

    inst.SoundEmitter:PlaySoundWithParams("dontstarve/creatures/together/antlion/sfx/ground_break", { size = 1 })
end

local function OnSetTarget(inst, target, distance, fx_scale_x, fx_scale_y, debris_scale_x, debris_scale_y, r, g, b, a)
    local x, y, z = target.Transform:GetWorldPosition()
    local rot = target.Transform:GetRotation()

    if distance ~= nil then
        local theta = rot * DEGREES
        x = x + distance * math.cos(theta)
        z = z - distance * math.sin(theta)
    end

    inst.Transform:SetPosition(x, y, z)
    inst.Transform:SetRotation(rot)

    if fx_scale_x and fx_scale_y ~= nil then
        inst.AnimState:SetScale(fx_scale_x, fx_scale_y)
    end

    if r and g and b and a ~= nil then
        inst.AnimState:SetMultColour(r, g, b, a)
    else
        inst.AnimState:SetAddColour(0.7, 0.5, 0, 0)
    end

    local debris = SpawnPrefab("vault_spear_debris_fx")

    if debris then
        debris.Transform:SetPosition(x, y, z)
        debris.Transform:SetRotation(rot)
        debris.Transform:SetScale(target.Transform:GetScale())

        if debris_scale_x and debris_scale_y ~= nil then
            debris.AnimState:SetScale(debris_scale_x, debris_scale_y)
        end
    end

    if r and g and b and a ~= nil then
        debris.AnimState:SetMultColour(r, g, b, a)
    else
        debris.AnimState:SetAddColour(0.7, 0.5, 0, 0)
    end

    if inst.inittask ~= nil then
        inst.inittask:Cancel()

        OnInit(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetFourFaced()

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild("player_superjump")
    inst.AnimState:PlayAnimation("superjump_land_fx")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetFinalOffset(2)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.OnSetTarget = OnSetTarget
    inst.inittask = inst:DoTaskInTime(0, OnInit)

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function debrisfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetFourFaced()

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild("player_superjump")
    inst.AnimState:PlayAnimation("superjump_land_debris")

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("animover", inst.Remove)

    inst.persists = false

    return inst
end

return Prefab("vault_spear_fx", fn, assets, prefabs),
Prefab("vault_spear_debris_fx", debrisfn, assets)