local _G = GLOBAL

local STAVES =
{
    ["icestaff"]  = "icestaff_projectile",
    ["icestaff2"] = "icestaff_projectile_2",
    ["icestaff3"] = "icestaff_projectile_3",
}

local function OnAttack(inst, attacker, target, skipsanity)

end

local function OnProjectLaunched(inst, attacker, target, proj)
    if inst.skin_sound ~= nil then
        proj.skin_sound = inst.skin_sound
    end

    if attacker == nil or target == nil then
        return
    end

    local direction = (target:GetPosition() - attacker:GetPosition()):GetNormalized() * 1.2
    local fx = _G.SpawnPrefab("icestaff_projectile_fx")

    if fx ~= nil then
        fx.Transform:SetPosition((attacker:GetPosition() + direction):Get())
        fx.AnimState:SetScale(0.8, 0.8)
    end

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:Use(1)
    end
end

local function IceStaffPostInit(inst, proj_prefab)
    inst.proj_prefab = proj_prefab
    inst.projectiledelay = TUNING.OE_ICESTAFF.PROJECTILE.DELAY

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.shadowlevel ~= nil then
        inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_ICESTAFF.SHADOWLEVEL)
    end

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:SetMaxUses(TUNING.OE_ICESTAFF.USES)
        inst.components.finiteuses:SetUses(TUNING.OE_ICESTAFF.USES)
    end

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(TUNING.OE_ICESTAFF.DAMAGE) -- This is actually 0 damage.
        inst.components.weapon:SetRange(TUNING.OE_ICESTAFF.RANGE.MIN, TUNING.OE_ICESTAFF.RANGE.MAX)
        inst.components.weapon:SetOnAttack(OnAttack)
        inst.components.weapon:SetProjectile(inst.proj_prefab)
        inst.components.weapon:SetOnProjectileLaunched(OnProjectLaunched)
    end
end

if TUNING.OE_ICESTAFF.ENABLED then
    for staff_prefab, proj_prefab in pairs(STAVES) do
        AddPrefabPostInit(staff_prefab, function(inst)
            IceStaffPostInit(inst, proj_prefab)
        end)
    end
end