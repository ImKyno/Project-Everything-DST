local _G = GLOBAL

local function OnAttack(inst, attacker, target, skipsanity)
    if TUNING.OE_DEBUG_MODE then
        print("This function does nothing!")
    end
end

local function OnProjectLaunched(inst, attacker, target, proj)
    if inst.skin_sound ~= nil then
        proj.skin_sound = inst.skin_sound
    end

    if attacker == nil or target == nil then
        return
    end

    local direction = (target:GetPosition() - attacker:GetPosition()):GetNormalized() * 1.2
    local fx = _G.SpawnPrefab("oe_firestaff_projectile_fx")

    if fx ~= nil then
        fx.Transform:SetPosition((attacker:GetPosition() + direction):Get())
        fx.AnimState:SetScale(0.8, 0.8)
    end

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:Use(1)
    end
end

local function FireStaffPostInit(inst)
    inst.projectiledelay = TUNING.OE_FIRESTAFF.PROJECTILE.DELAY

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.shadowlevel ~= nil then
        inst.components.shadowlevel:SetDefaultLevel(TUNING.OE_FIRESTAFF.SHADOWLEVEL)
    end

    if inst.components.finiteuses ~= nil then
        inst.components.finiteuses:SetMaxUses(TUNING.OE_FIRESTAFF.USES)
        inst.components.finiteuses:SetUses(TUNING.OE_FIRESTAFF.USES)
    end

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(TUNING.OE_FIRESTAFF.DAMAGE) -- This is actually 0 damage.
        inst.components.weapon:SetRange(TUNING.OE_FIRESTAFF.RANGE.MIN, TUNING.OE_FIRESTAFF.RANGE.MAX)
        inst.components.weapon:SetOnAttack(OnAttack)
        inst.components.weapon:SetProjectile("oe_firestaff_projectile")
        inst.components.weapon:SetOnProjectileLaunched(OnProjectLaunched)
    end
end

if TUNING.OE_FIRESTAFF.ENABLED then
    AddPrefabPostInit("firestaff", FireStaffPostInit)
end