local assets =
{
    Asset("ANIM", "anim/lunarblast.fx.zip"),
}

local LUNARBLAST_RADIUS
local LUNARBLAST_DAMAGE

local AOE_NO_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "wall", "companion", "player" }
local AOE_NO_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }

local function OnTossLaunch(inst, launcher)
    local x0, y0, z0 = launcher.Transform:GetWorldPosition()
    local x1, y1, z1 = inst.Transform:GetWorldPosition()

    local dx = x1 - x0
    local dz = z1 - z0
    local dist = math.sqrt(dx * dx + dz * dz)

    local angle

    if dist > 0 then
        angle = math.atan2(dz, dx)
    else
        angle = math.random() * TWOPI
    end

    local speed = 4 + math.random() * 2

    inst.Physics:SetVel(math.cos(angle) * speed, 5 + math.random() * 2, math.sin(angle) * speed)
end

local function OnExplode(inst)
    if not inst:IsValid() then
        return
    end

    LUNARBLAST_RADIUS = inst.lunarblast_radius or TUNING.OE_WX78_MODULES.LUNARBOT.LUNARBLAST.RADIUS.NORMAL

    local x, y, z = inst.Transform:GetWorldPosition()

    local NO_TAGS = TheNet:GetPVPEnabled() and AOE_NO_TAGS_PVP or AOE_NO_TAGS
    local entities = TheSim:FindEntities(x, y, z, LUNARBLAST_RADIUS, nil, NO_TAGS, { "_combat", "_inventoryitem" })

    for _, v in ipairs(entities) do
        if v ~= inst and v ~= inst.caster and v:IsValid() and not v:IsInLimbo() then
            local physrad = v:GetPhysicsRadius(0)
            local range = LUNARBLAST_RADIUS + physrad

            if v:GetDistanceSqToPoint(x, y, z) < range * range then
                if v.components.combat ~= nil and v.components.health ~= nil
                and not v.components.health:IsDead() and inst.components.combat:CanTarget(v) then
                    inst.components.combat:DoAttack(v)
                elseif v.components.inventoryitem ~= nil and v.components.locomotor == nil
                and v.Physics ~= nil and not v.components.inventoryitem.nobounce then
                    OnTossLaunch(v, inst)
                end
            end
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.Light:SetIntensity(0.5)
    inst.Light:SetFalloff(0.95)
    inst.Light:SetColour(0.01, 0.35, 1)
    inst.Light:Enable(true)

    inst.AnimState:SetBank("lunarblast_fx")
    inst.AnimState:SetBuild("lunarblast_fx")
    inst.AnimState:PlayAnimation("explosion")
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetLightOverride(0.3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    LUNARBLAST_DAMAGE = inst.lunarblast_damage or TUNING.OE_WX78_MODULES.LUNARBOT.LUNARBLAST.DAMAGE

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(0)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(TUNING.OE_WX78_MODULES.LUNARBOT.LUNARBLAST.DAMAGE)

    inst:AddComponent("damagetypebonus")
    inst.components.damagetypebonus:AddBonus("shadow_aligned", inst, TUNING.OE_WX78_MODULES.LUNARBOT.LUNARBLAST.DAMAGE_SHADOW)

    inst:DoTaskInTime(0, OnExplode)

    inst.persists = false

    return inst
end

return Prefab("lunarblast_fx", fn, assets)