local brain = require("brains/tornadobrain")

local assets =
{
    Asset("ANIM", "anim/tornado.zip"),
    Asset("ANIM", "anim/oe_malbatross_feathers_fx.zip"),
}

local function OnDespawn(inst)
    inst.task = nil
    inst.sg:GoToState("despawn")
end

local function OnSetDuration(inst, duration)
    if inst.task ~= nil then
        inst.task:Cancel()
    end

    inst.task = inst:DoTaskInTime(duration, OnDespawn)
end

local function tornadofn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetScale(.5, .5, .5)

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("tornado")
    inst.AnimState:SetBuild("tornado")
    inst.AnimState:PlayAnimation("tornado_pre")
    inst.AnimState:PushAnimation("tornado_loop")
    inst.AnimState:SetFinalOffset(2)

    inst.SoundEmitter:PlaySound("dontstarve_DLC001/common/tornado", "spinLoop")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.WINDSTAFF_CASTER = nil
    inst.persists = false

    inst.OnSetDuration = OnSetDuration
    inst:OnSetDuration(TUNING.OE_BLOWPIPEAMMO.MOOSE.TORNADO.DURATION)

    inst:AddComponent("knownlocations")

    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = TUNING.OE_BLOWPIPEAMMO.MOOSE.TORNADO.WALKSPEED
    inst.components.locomotor.runspeed = TUNING.OE_BLOWPIPEAMMO.MOOSE.TORNADO.RUNSPEED

    inst:SetStateGraph("SGoe_blowpipeammo_moose_tornado")
    inst:SetBrain(brain)

    return inst
end

local function malbatrossfxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("oe_malbatross_feathers_fx")
    inst.AnimState:SetBuild("oe_malbatross_feathers_fx")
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

return Prefab("oe_blowpipeammo_moose_tornado", tornadofn, assets),
Prefab("oe_blowpipeammo_malbatross_fx", malbatrossfxfn, assets)