local _G      = GLOBAL
local require = _G.require

require("oe_util")

local ULT_MULT = TUNING.OE_HOWLITZER.ULT.MULT
local ULT_MIN  = TUNING.OE_HOWLITZER.ULT.RANGE
local ULT_MAX  = TUNING.OE_HOWLITZER.ULT.RANGE

local function CanUseUlt(inst)
    return TUNING.OE_HOWLITZER.ULT.CAN_ULT and inst._ammo_loaded:value()
    and (inst.components.rechargeable == nil or inst.components.rechargeable:IsCharged())
end

local function OnUltTarget()
    return _G.Vector3(_G.ThePlayer.entity:LocalToWorldSpace(TUNING.OE_HOWLITZER.ULT.RETICULE, 0, 0))
end

local function OnUltMouseTarget(inst, mousepos)
    if mousepos == nil then
        return nil
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    local dx = mousepos.x - x
    local dz = mousepos.z - z
    local dist_sq = dx * dx + dz * dz

    if dist_sq <= 0 then
        return _G.Vector3(x, 0, z)
    end

    local dist = math.sqrt(dist_sq)
    local max_range = TUNING.OE_HOWLITZER.ULT.RETICULE

    if dist > max_range then
        local scale = max_range / dist

        dx = dx * scale
        dz = dz * scale
    end

    return _G.Vector3(x + dx, 0, z + dz)
end

local function OnUpdateUltTargeting(inst)
    if inst.components.aoetargeting ~= nil then
        local can_ult = TUNING.OE_HOWLITZER.ULT.CAN_ULT
        local has_ammo = inst._ammo_loaded:value()
        local charged = inst.components.rechargeable == nil or inst.components.rechargeable:IsCharged()

        inst.components.aoetargeting:SetEnabled(can_ult and has_ammo and charged)
    end
end

local function OnUltUpdatePosition(inst, targetpos, reticule, smoothrotation, rotation_speed, dt)
    local x, y, z = inst.Transform:GetWorldPosition()

    reticule.Transform:SetPosition(x, 0, z)

    local rotation = -math.atan2(targetpos.z - z, targetpos.x - x) / _G.DEGREES

    if smoothrotation and dt ~= nil then
        local current_rotation = reticule.Transform:GetRotation()
        local diff = rotation - current_rotation

        if diff > 180 then
            current_rotation = current_rotation + 360
        elseif diff < -180 then
            current_rotation = current_rotation - 360
        end

        rotation = _G.Lerp(current_rotation, rotation, dt * rotation_speed)
    end

    reticule.Transform:SetRotation(rotation)
end

--[[
local function OnUltConsumeAmmo(inst)
    if inst.components.container ~= nil then
        local ammo = inst.components.container:GetItemInSlot(1)

        if ammo == nil then
            return false
        end

        local max_consume = TUNING.OE_HOWLITZER.ULT.AMMO_LOSS
        max_consume = math.max(0, math.min(4, max_consume))

        if max_consume <= 0 then
            return true
        end

        local available = 1

        if ammo.components.stackable ~= nil then
            available = ammo.components.stackable:StackSize()
        end

        max_consume = math.min(max_consume, available)

        local consume = 0
        local ammo_chance = TUNING.OE_HOWLITZER.ULT.AMMO_LOSS_CHANCE
        local owner = inst.components.inventoryitem.owner

        if owner ~= nil then
            for i = 1, max_consume do
                local save_ammo = _G.TryLuckRoll(owner, ammo_chance, _G.OELuckFormulas.HowlitzerUltConsumeAmmo)

                if not save_ammo then
                    consume = consume + 1
                end
            end
        end

        if consume <= 0 then
            return true
        end

        if ammo.components.stackable ~= nil then
            local remaining = available - consume

            if remaining > 0 then
                ammo.components.stackable:SetStackSize(remaining)
            else
                ammo:Remove()
            end
        else
            ammo:Remove()
        end

        return true
    end

    return false
end
]]--

local function OnUltConsumeAmmo(inst)
    if inst.components.container ~= nil then
        local ammo_stack = inst.components.container:GetItemInSlot(1)
        local item = inst.components.container:RemoveItem(ammo_stack, false)

        if item ~= nil then
            item:Remove()
            return true
        end

        return false
    end
end

local function OnCanCastUlt(inst)
    if not TUNING.OE_HOWLITZER.ULT.CAN_ULT then
        return false
    end

    if inst.components.container ~= nil then
        local ammo = inst.components.container:GetItemInSlot(1)
        return ammo ~= nil
    end
end

local function OnCastUlt(inst, caster, targetpos)
    if not TUNING.OE_HOWLITZER.ULT.CAN_ULT then
        return false
    end

    if targetpos == nil then
        return false
    end

    if inst.components.container ~= nil and inst.components.weapon ~= nil then
        local ammo = inst.components.container:GetItemInSlot(1)

        if ammo == nil then
            return false
        end

        if ammo.ammo_def == nil then
            return false
        end

        if not inst.components.weapon:HasUltAttack() then
            return false
        end

        inst.components.weapon:SetIsUltAttacking(true)

        if not inst.components.weapon:CanUltAttack() then
            inst.components.weapon:SetIsUltAttacking(false)
            return false
        end

        if ammo.ammo_def ~= nil then
            inst.components.weapon._ult_ammo_def = ammo.ammo_def
        end

        if inst.components.weapon._ult_ammo_def == nil then
            inst.components.weapon:SetIsUltAttacking(false)
            return false
        end

        if not OnUltConsumeAmmo(inst) then
            inst.components.weapon._ult_ammo_def = nil
            inst.components.weapon:SetIsUltAttacking(false)
            return false
        end

        local projectile = _G.SpawnPrefab("houndstooth_proj_ult")

        if projectile ~= nil then
            projectile.ammo_def = inst.components.weapon._ult_ammo_def -- Copy ammo effects.

            -- Adds planar damage to the ammo used.
            if projectile.ammo_def.planar == nil and projectile.components.planardamage == nil then
                local PLANAR_DAMAGE = projectile.ammo_def.damage

                projectile:AddComponent("planardamage")
                projectile.components.planardamage:SetBaseDamage(PLANAR_DAMAGE)

                projectile.ammo_def.spdamage = projectile.ammo_def.spdamage or {}

                if projectile.ammo_def.spdamage.planar == nil then
                    projectile.ammo_def.spdamage.planar = PLANAR_DAMAGE
                end
            end

            if projectile.ammo_def.stimuli ~= nil then
                projectile.components.blowpipeprojectile:SetStimuli(projectile.ammo_def.stimuli)
            end

            projectile.Transform:SetPosition(inst.Transform:GetWorldPosition())
            projectile.components.blowpipeprojectile:Throw(inst, caster, targetpos)
        else
            inst.components.weapon._ult_ammo_def = nil
            inst.components.weapon:SetIsUltAttacking(false)

            return false
        end

        if caster ~= nil then
            local cooldown = TUNING.OE_HOWLITZER.ULT.COOLDOWN + TUNING.OE_MISC.ULT_ANNOUNCEMENT_COOLDOWN
            caster:PushEvent("oncastultimate", { cooldown = cooldown, item = inst })
        end

        if caster.SoundEmitter ~= nil then
            caster.SoundEmitter:PlaySound("dontstarve/common/lava_arena/blow_dart")
        end

        if inst.components.rechargeable ~= nil then
            inst.components.rechargeable:Discharge(TUNING.OE_HOWLITZER.ULT.COOLDOWN)
        end

        return true
    end

    return false
end

local function OnDischarged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnCharged(inst)
    OnUpdateUltTargeting(inst)
end

local function OnProjectileLaunched(inst, attacker, target, projectile)
    -- Adds planar damage to the ammo used.
    if projectile ~= nil and projectile.ammo_def ~= nil
    and projectile.ammo_def.planar == nil and projectile.components.planardamage == nil then
        local PLANAR_DAMAGE = projectile.ammo_def.damage

        projectile:AddComponent("planardamage")
        projectile.components.planardamage:SetBaseDamage(PLANAR_DAMAGE)
    end

    local ammo_prefab = nil

    if inst.components.container ~= nil then
        local ammo_stack = inst.components.container:GetItemInSlot(1)

        if ammo_stack ~= nil then
            ammo_prefab = ammo_stack.prefab

            local item = inst.components.container:RemoveItem(ammo_stack, false)

            if item ~= nil then
                item:Remove()
            end
        end
    end

    -- Suffer damage if allergic to bees when shooting them.
    if attacker ~= nil and attacker:HasTag("allergictobees") and (ammo_prefab == "bee" or ammo_prefab == "killerbee")
    and attacker.components.health ~= nil and not attacker.components.health:IsDead() then
        attacker.components.health:DoDelta(-TUNING.OE_BLOWPIPEAMMO.BEE.DAMAGE)
    end
end

local function OnAmmoLoaded(inst, data)
    if inst.components.weapon ~= nil and data ~= nil and data.item ~= nil and data.slot == 1 then
        local item_prefab = data.item.prefab
        local proj = TUNING.OE_BLOWPIPEAMMO.OVERRIDES[item_prefab] or item_prefab.."_proj"

        inst.components.weapon:SetProjectile(proj)
        inst.components.weapon:SetRange(TUNING.OE_HOWLITZER.RANGE.MIN, TUNING.OE_HOWLITZER.RANGE.MAX)

        if data.item.ammo_def ~= nil then
            inst.components.weapon._ult_ammo_def = data.item.ammo_def
        end

        inst._ammo_loaded:set(true)
        OnUpdateUltTargeting(inst)

        inst:AddTag("blowpipe")
        inst:AddTag("blowdart")
        inst:AddTag("rangedweapon")

        data.item:PushEvent("ammoloaded", { blowpipe = inst })
    end
end

local function OnAmmoUnloaded(inst, data)
    if inst.components.weapon ~= nil then
        inst.components.weapon:SetProjectile(nil)
        inst.components.weapon:SetRange(nil)

        inst.components.weapon._ult_ammo_def = nil

        inst._ammo_loaded:set(false)
        OnUpdateUltTargeting(inst)

        inst:RemoveTag("blowpipe")
        inst:RemoveTag("blowdart")
        inst:RemoveTag("rangedweapon")

        if data.prev_item ~= nil then
            data.prev_item:PushEvent("ammounloaded", { blowpipe = inst })
        end
    end
end

local function OnUpgraded(inst)
    if inst.components.upgradeable ~= nil and inst.components.upgradeable.numupgrades <= 0 then
        return
    end

    inst._chestupgrade_stacksize = true

    if inst.components.container ~= nil then
        inst.components.container:EnableInfiniteStackSize(true)
    end

    if inst.components.upgradeable ~= nil then
        inst.components.upgradeable.upgradetype = nil
    end
end

local function OnUpgrade(inst, performer, upgraded_from_item)
    if inst.components.upgradeable ~= nil then
        local numupgrades = inst.components.upgradeable.numupgrades

        if numupgrades == 1 then
            inst._chestupgrade_stacksize = true

            if inst.components.container ~= nil then
                inst.components.container:Close()
                inst.components.container:EnableInfiniteStackSize(true)

                inst:DoTaskInTime(0.5, function()
                    local owner = inst.components.inventoryitem.owner

                    if owner ~= nil then
                        inst.components.container:Open(owner)
                    end
                end)
            end

            if upgraded_from_item then
                local x, y, z = inst.Transform:GetWorldPosition()
                local fx = _G.SpawnPrefab("chestupgrade_stacksize_fx")
                fx.Transform:SetPosition(x, y, z)
            end
        end

        OnUpgraded(inst)
    end
end

local function OnDecontruct(inst, caster)
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
    end

    if inst.components.upgradeable ~= nil and inst.components.upgradeable.numupgrades > 0 then
        local shard = _G.SpawnPrefab("alterguardianhatshard")
        _G.LaunchAt(shard, inst, nil, 1, 1)
    end
end

local function GetStatus(inst, viewer)
    return (inst.components.upgradeable ~= nil and inst.components.upgradeable.numupgrades > 0 and "UPGRADED") or nil
end

local function OnLoad(inst, data)
    if inst.components.upgradeable ~= nil and inst.components.upgradeable.numupgrades > 0 then
        OnUpgraded(inst)
    end
end

local function OnLoadPostPass(inst, newents, data)
    if inst.components.upgradeable ~= nil and inst.components.upgradeable.numupgrades > 0 then
        OnUpgrade(inst)
    end
end

local function HoundsToothBlowPipePostInit(inst)
    inst:AddTag("rechargeable")

    if inst.components.aoetargeting == nil then
        inst:AddComponent("aoetargeting")
    end

    if inst.components.aoetargeting ~= nil then
        inst.components.aoetargeting:SetAlwaysValid(true)
        inst.components.aoetargeting.reticule.reticuleprefab = "reticulelong"
        inst.components.aoetargeting.reticule.pingprefab = "reticulelongping"
        inst.components.aoetargeting.reticule.targetfn = OnUltTarget
        inst.components.aoetargeting.reticule.mousetargetfn = OnUltMouseTarget
        inst.components.aoetargeting.reticule.updatepositionfn = OnUltUpdatePosition
        inst.components.aoetargeting.reticule.validcolour = { 1, 1, 1, 1 }
        inst.components.aoetargeting.reticule.invalidcolour = { 0.5, 0, 0, 1 }
        inst.components.aoetargeting.reticule.ease = true
        inst.components.aoetargeting.reticule.mouseenabled = true
    end

    inst._ammo_loaded = _G.net_bool(inst.GUID, "houndstooth_blowpipe.ammo_loaded", "ammoloadeddirty")
    inst._ammo_loaded:set(false)

    if not _G.TheWorld.ismastersim then
        inst:ListenForEvent("ammoloadeddirty", function(inst)
            if inst.components.aoetargeting ~= nil then
                local has_ammo = inst._ammo_loaded:value()
                inst.components.aoetargeting:SetEnabled(has_ammo)
            end
        end)

        return inst
    end

    inst.OnAmmoLoaded = OnAmmoLoaded
    inst.OnAmmoUnloaded = OnAmmoUnloaded

    if inst.components.inspectable ~= nil then
        inst.components.inspectable.getstatus = GetStatus
    end

    if inst.components.aoespell == nil then
        inst:AddComponent("aoespell")
    end

    if inst.components.aoespell ~= nil then
        inst.components.aoespell:SetSpellFn(OnCastUlt)
    end

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetOnProjectileLaunched(OnProjectileLaunched)
        inst.components.weapon:SetUltAttack(nil, ULT_MULT, { ULT_MIN, ULT_MAX }, nil, nil, OnCanCastUlt)
    end

    if inst.components.rechargeable == nil then
        inst:AddComponent("rechargeable")
    end

    if inst.components.rechargeable ~= nil then
        inst.components.rechargeable:SetChargeTime(TUNING.OE_HOWLITZER.ULT.COOLDOWN)
        inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
        inst.components.rechargeable:SetOnChargedFn(OnCharged)
        inst.components.rechargeable:Discharge(0)
    end

    if inst.components.upgradeable == nil then
        inst:AddComponent("upgradeable")
    end

    if inst.components.upgradeable ~= nil then
        inst.components.upgradeable.upgradetype = _G.UPGRADETYPES.CHEST
        inst.components.upgradeable:SetOnUpgradeFn(OnUpgrade)
    end

    inst:ListenForEvent("itemget", inst.OnAmmoLoaded)
    inst:ListenForEvent("itemlose", inst.OnAmmoUnloaded)
    inst:ListenForEvent("ondeconstructstructure", OnDecontruct)

    inst.OnLoad = OnLoad
    inst.OnLoadPostPass = OnLoadPostPass
end

if TUNING.OE_HOWLITZER.ENABLED then
    AddPrefabPostInit("houndstooth_blowpipe", HoundsToothBlowPipePostInit)
end