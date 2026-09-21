local assets =
{
    Asset("ANIM", "anim/oe_firestaff_upgraded_fx.zip"),
    Asset("ANIM", "anim/oe_inventory_fx_firestaff_upgraded.zip"),

    Asset("ANIM", "anim/oe_icestaff_upgraded_fx.zip"),
    Asset("ANIM", "anim/oe_inventory_fx_icestaff_upgraded.zip"),
}

local function OnAnimOver(inst)
    if inst.pool.invalid then
        inst:Remove()
    else
        inst:Hide()
        table.insert(inst.pool, inst)
    end
end

local function OnReleaseParticle(inst)
    inst.Follower:StopFollowing()
end

local function OnSpawnParticle(base, name, front, x_scale, y_scale, data)
    local parent = base

    repeat
        if not parent.entity:IsVisible() then
            return
        end

        parent = parent.entity:GetParent()

    until parent == nil

    local inst

    if #base.pool > 0 then
        inst = table.remove(base.pool)
        inst:Show()
    else
        inst = CreateEntity()

        inst:AddTag("NOCLICK")
        inst:AddTag("FX")

        if TheNet:GetIsClient() then
            inst.entity:AddClientSleepable()
        end

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddFollower()

        inst.AnimState:SetScale(.5, .5, .5)

        inst.AnimState:SetBank(data.bank)
        inst.AnimState:SetBuild(data.build)

        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        inst.AnimState:SetMultColour(0.6, 0.6, 0.6, 1)

        inst.persists = false
        inst.pool = base.pool

        inst:ListenForEvent("animover", OnAnimOver)
    end

    inst.AnimState:PlayAnimation("particle_"..name)
    inst.AnimState:SetFinalOffset(front and 1 or -1)
    inst.AnimState:SetScale(x_scale, y_scale)

    inst.Follower:FollowSymbol(base.GUID, front and "swap_front" or "swap_back", 0, 0, 0)

    inst:DoTaskInTime(0, OnReleaseParticle)
end

local function OnSpawnParticleAtFrame(inst, frame, name, front, x_scale, y_scale, data)
    if frame >= 0 then
        inst:DoTaskInTime(frame * FRAMES, OnSpawnParticle, name, front, x_scale, y_scale, data)
    end
end

local function FXFrontLoop(inst, frame, data)
    frame = frame or 0

    inst.AnimState:PlayAnimation(data.anim)
    inst.AnimState:SetFrame(frame)

    OnSpawnParticleAtFrame(inst, 13 - frame, "top", true, 1.34, 1,    data)
    OnSpawnParticleAtFrame(inst, 15 - frame, "mid", true, 1.34, 1,    data)
    OnSpawnParticleAtFrame(inst, 17 - frame, "btm", true, 1.34, 1,    data)
    OnSpawnParticleAtFrame(inst, 27 - frame, "top", true, 1.22, 1.36, data)
    OnSpawnParticleAtFrame(inst, 29 - frame, "mid", true, 1.22, 1.36, data)
    OnSpawnParticleAtFrame(inst, 31 - frame, "btm", true, 1.22, 1.36, data)
end

local function FXBackLoop(inst, frame, data)
    frame = frame or 0

    inst.AnimState:PlayAnimation(data.anim)
    inst.AnimState:SetFrame(frame)

    OnSpawnParticleAtFrame(inst, 9  - frame, "top", false, -1.09, 1.16, data)
    OnSpawnParticleAtFrame(inst, 11 - frame, "mid", false, -1.09, 1.16, data)
    OnSpawnParticleAtFrame(inst, 13 - frame, "btm", false, -1.09, 1.16, data)
    OnSpawnParticleAtFrame(inst, 23 - frame, "top", false, -1.09, 1.49, data)
    OnSpawnParticleAtFrame(inst, 25 - frame, "mid", false, -1.09, 1.49, data)
    OnSpawnParticleAtFrame(inst, 27 - frame, "btm", false, -1.09, 1.49, data)
end

local function OnRemoveEntity(inst)
    for i, v in ipairs(inst.pool) do
        v:Remove()
    end

    inst.pool.invalid = true
end

local function CreateFX(front, frame, data)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.AnimState:SetScale(.5, .5, .5)

    inst.AnimState:SetBank(data.bank)
    inst.AnimState:SetBuild(data.build)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetMultColour(0.6, 0.6, 0.6, 1)

    inst:AddTag("NOCLICK")
    inst:AddTag("CLASSIFIED")

    inst.persists = false

    inst.pool = {}

    if front then
        inst.AnimState:Hide("back")
        inst.AnimState:SetFinalOffset(1)

        inst:ListenForEvent("animover", function(inst)
            FXFrontLoop(inst, nil, data)
        end)

        FXFrontLoop(inst, frame, data)
    else
        inst.AnimState:Hide("front")
        inst.AnimState:SetFinalOffset(-1)

        inst:ListenForEvent("animover", function(inst)
            FXBackLoop(inst, nil, data)
        end)

        FXBackLoop(inst, frame, data)
    end

    inst.OnRemoveEntity = OnRemoveEntity

    return inst
end

local function MakeStaffFX(data)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddFollower()
        inst.entity:AddNetwork()

        inst:AddTag("FX")
        inst:AddTag("NOCLICK")

        if not TheNet:IsDedicated() then
            local frame = math.random(32) - 1

            CreateFX(true, frame, data).entity:SetParent(inst.entity)
            CreateFX(false, frame, data).entity:SetParent(inst.entity)
        end

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        return inst
    end

    return Prefab(data.name, fn, assets)
end

local staff_fxs = {}

if TUNING.OE_FIRESTAFF_UPGRADED.ENABLED then
    table.insert(staff_fxs,
    {
        name  = "oe_firestaff_upgraded_fx",
        bank  = "oe_firestaff_upgraded_fx",
        build = "oe_firestaff_upgraded_fx",
        anim  = "objectfx",
    })
end

if TUNING.OE_ICESTAFF_UPGRADED.ENABLED then
    table.insert(staff_fxs,
    {
        name  = "oe_icestaff_upgraded_fx",
        bank  = "oe_icestaff_upgraded_fx",
        build = "oe_icestaff_upgraded_fx",
        anim  = "objectfx",
    })
end

local staff_fxs_prefabs = {}

for _, data in ipairs(staff_fxs) do
    table.insert(staff_fxs_prefabs, MakeStaffFX(data))
end

return unpack(staff_fxs_prefabs)