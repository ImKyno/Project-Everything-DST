local function MakeSlingshotAmmoFX(data)
    local assets =
    {
        Asset("ANIM", "anim/slingshotammo_upgraded.zip"),

        Asset("SOUNDPACKAGE", "sound/oe_sounds.fev"),
        Asset("SOUND", "sound/oe_sfx.fsb"),
    }

    local function OnInit(inst)
        inst.SoundEmitter:PlaySound("dontstarve/characters/walter/slingshot/"..data.sound)
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        inst.AnimState:SetBank(data.bank or "slingshotammo_upgraded")
        inst.AnimState:SetBuild(data.build or "slingshotammo_upgraded")
        inst.AnimState:PlayAnimation(data.anim or "used")

        if data.bloom then
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        end

        inst.AnimState:OverrideSymbol("rock", data.build or "slingshotammo_upgraded", data.name)
        inst.AnimState:SetFinalOffset(3)

        inst:AddTag("FX")
        inst:AddTag("NOCLICK")
        inst:AddTag("NOBLOCK")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:DoTaskInTime(0, OnInit)

        inst.persists = false

        inst:ListenForEvent("animover", inst.Remove)

        return inst
    end

    return Prefab("slingshotammo_hitfx_"..data.name, fn, assets)
end

local ammo_fx =
{
    {
        name   = "execute",
        symbol = "execute",
        sound  = "purebrilliance",
	},
    {
        name   = "opalprecious",
        symbol = "opalprecious",
        sound  = "moonglass",
    },
}

local prefabs = {}

for i, v in pairs(ammo_fx) do
    table.insert(prefabs, MakeSlingshotAmmoFX(v))
end

return unpack(prefabs)