local assets =
{
    Asset("ANIM", "anim/magic_candle.zip"),
    Asset("ANIM", "anim/armor_sunder_fx.zip"),
}

local prefabs =
{
    "magic_candle_flame",
    "magic_candle_fx",
    "magic_candle_marker",
    "shadow_puff",
}

local function OnSpawnFX(inst)
    local fx = SpawnPrefab("shadow_puff")

    if fx.Follower == nil then
        fx.entity:AddFollower()
    end

    if fx ~= nil then
        fx.Follower:FollowSymbol(inst.GUID, "candle", 0, 0, 0)
    end
end

local function OnExtinguish(inst)
    inst:RemoveTag("shadow_fire")
end

local function OnIgnite(inst)
    inst:AddTag("shadow_fire")
end

-- WE ARE A FLOATING CANDLE, people need to be scared of us.
local function CalcSanityAura(inst, observer)
    local lightradius = inst.components.burnable ~= nil and inst.components.burnable:GetLargestLightRadius() or 0
    return lightradius > 0 and observer:IsNear(inst, .5 * lightradius) and -TUNING.OE_ACCESSORIES.MAGIC_CANDLE.SANITY_RATE or 0
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    local shadow = inst.entity:AddDynamicShadow()
    shadow:SetSize(1, .75)

    inst.Transform:SetFourFaced()

    inst.AnimState:SetBank("magic_candle")
    inst.AnimState:SetBuild("magic_candle")
    inst.AnimState:PlayAnimation("floating_loop", true)

    inst.AnimState:SetFinalOffset(7)
    inst.AnimState:SetSortOrder(1)

    inst:AddTag("NOBLOCK")
    inst:AddTag("flying")
    inst:AddTag("notarget")
    inst:AddTag("wildfireprotected")
    inst:AddTag("magic_candle")

    if not TheNet:IsDedicated() then
        CreateMagicCandleFX(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.magic_candle_fx = SpawnPrefab("magic_candle_fx")

    if inst.magic_candle_fx ~= nil then
        inst.magic_candle_fx.Follower:FollowSymbol(inst.magic_candle.GUID, "candle", -13, 130, 0)
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aurafn = CalcSanityAura

    inst:AddComponent("burnable")
    inst.components.burnable.canlight = false
    inst.components.burnable:AddBurnFX("lighterfire_haunteddoll", Vector3(0, -100, 0), "candle", true)
    inst.components.burnable:Extinguish()

    OnSpawnFX(inst)

    inst:ListenForEvent("onextinguish", OnExtinguish)
    inst:ListenForEvent("onignite", OnIgnite)
    inst:ListenForEvent("onremove", RemoveMagicCandleFX)

    return inst
end

local function fxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    inst.Transform:SetScale(.8, .8, .8)

    inst.AnimState:SetBank("magic_candle")
    inst.AnimState:SetBuild("magic_candle")
    inst.AnimState:PlayAnimation("fx_loop", true)

    inst.AnimState:SetFinalOffset(-1)
    inst.AnimState:SetSortOrder(-1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("CLASSIFIED")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    return inst
end

local function markerfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("armor_sunder_fx")
    inst.AnimState:SetBuild("armor_sunder_fx")
    inst.AnimState:PlayAnimation("marker", false)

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

return Prefab("magic_candle", fn, assets, prefabs),
Prefab("magic_candle_marker", markerfn, assets)