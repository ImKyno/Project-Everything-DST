local brain = require("brains/magiccandlebrain")

local assets =
{
    Asset("ANIM", "anim/magic_candle.zip"),
    Asset("ANIM", "anim/armor_sunder_fx.zip"),
}

local prefabs =
{
    "magic_candle_flame",
    "magic_candle_fx",
    "shadow_puff",
}

local MAGIC_CANDLE_SANITY_RADIUS = TUNING.OE_ACCESSORIES.MAGIC_CANDLE.SANITY_RADIUS

local function OnExtinguish(inst)
    inst:RemoveTag("shadow_fire")
end

local function OnIgnite(inst)
    inst:AddTag("shadow_fire")
end

local function CalcSanityAura(inst, observer)
    local leader = inst.components.follower ~= nil and inst.components.follower:GetLeader() or nil

    if observer == leader then
        return 0
    end

    return observer:IsNear(inst, MAGIC_CANDLE_SANITY_RADIUS) and TUNING.CRAZINESS_MED or 0
end

local function OnRemoveEntity(inst)
    if inst.magic_candle_fx ~= nil then
        inst.magic_candle_fx:Remove()
        inst.magic_candle_fx = nil
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    local physics = inst.entity:AddPhysics()
    physics:SetCollisionGroup(COLLISION.CHARACTERS)
    physics:SetCollisionMask(COLLISION.GROUND)
    physics:SetMass(1)
    physics:SetSphere(1)

    local shadow = inst.entity:AddDynamicShadow()
    shadow:SetSize(1, .75)

    inst.Transform:SetFourFaced()

    inst.AnimState:SetBank("magic_candle")
    inst.AnimState:SetBuild("magic_candle")
    inst.AnimState:PlayAnimation("floating_loop", true)

    inst:AddTag("NOBLOCK")
    inst:AddTag("flying")
    inst:AddTag("notarget")
    inst:AddTag("wildfireprotected")
    inst:AddTag("magic_candle")
    inst:AddTag("shadow_aligned")

    inst.scrapbook_proxy = "accessory_magic_candle"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.magic_candle_fx = SpawnPrefab("magic_candle_fx")

    if inst.magic_candle_fx ~= nil then
        inst.magic_candle_fx.entity:SetParent(inst.entity)
        inst.magic_candle_fx.Follower:FollowSymbol(inst.GUID, "candle", -13, 130, 0)
    end

    inst:AddComponent("follower")
    inst:AddComponent("inspectable")

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aurafn = CalcSanityAura

    inst:AddComponent("burnable")
    inst.components.burnable.canlight = false
    inst.components.burnable:AddBurnFX("magic_candle_flame", Vector3(0, -100, 0), "candle", true)
    inst.components.burnable:Extinguish()

    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = TUNING.OE_ACCESSORIES.MAGIC_CANDLE.FOLLOWER.WALKSPEED
    inst.components.locomotor.runspeed = TUNING.OE_ACCESSORIES.MAGIC_CANDLE.FOLLOWER.RUNSPEED
    inst.components.locomotor.pathcaps = { allowocean = true }
    inst.components.locomotor:SetTriggersCreep(false)

    inst:SetStateGraph("SGmagic_candle")
    inst:SetBrain(brain)

    inst:ListenForEvent("onextinguish", OnExtinguish)
    inst:ListenForEvent("onignite", OnIgnite)
    inst:ListenForEvent("onremove", OnRemoveEntity)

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

    inst.AnimState:SetSortOrder(-1)

    inst:AddTag("NOBLOCK")
    inst:AddTag("NOCLICK")
    inst:AddTag("CLASSIFIED")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    return inst
end

return Prefab("magic_candle", fn, assets, prefabs),
Prefab("magic_candle_fx", fxfn, assets)