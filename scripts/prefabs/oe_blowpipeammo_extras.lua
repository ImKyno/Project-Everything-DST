local brain = require("brains/tornadobrain")

local assets =
{
    Asset("ANIM", "anim/tornado.zip"),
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

    inst:SetStateGraph("SGblowpipeammo_moose_tornado")
    inst:SetBrain(brain)

    return inst
end

return Prefab("blowpipeammo_moose_tornado", tornadofn, assets)