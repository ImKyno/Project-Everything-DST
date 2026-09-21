local function IsValidUltPosition(pos, radius)
    if pos == nil then
        return false
    end

    local map = TheWorld.Map

    if map:GetPlatformAtPoint(pos.x, 0, pos.z, 4.1) ~= nil then
        return false
    end

    local rings = 4
    local samples = 24

    for ring = 1, rings do
        local r = radius * (ring / rings)

        for i = 1, samples do
            local angle = (i / samples) * TWOPI

            local x = pos.x + math.cos(angle) * r
            local z = pos.z + math.sin(angle) * r

            if map:GetPlatformAtPoint(x, 0, z, 4.1) ~= nil then
                return false
            end
        end
    end

    if map:IsGroundTargetBlocked(pos) then
        return false
    end

    return true
end

local function MakeStaff(data)
    local assets =
    {
        Asset("ANIM", "anim/oe_staffs_upgraded.zip"),
        Asset("ANIM", "anim/swap_oe_staffs_upgraded.zip"),

        Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
        Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
        Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
    }

    local function CanUseUlt(inst)
        return data.can_ult and TUNING.OE_FIRESTAFF_UPGRADED.ULT.CAN_ULT
        and (inst.components.rechargeable == nil or inst.components.rechargeable:IsCharged())
    end

    local function CanCastUlt(inst, doer, pos)
        return IsValidUltPosition(pos, data.ult_radius)
    end

    local function IsValidUltTarget(inst, reticule, targetpos)
        return IsValidUltPosition(targetpos, data.ult_radius)
    end

    local function OnUltTarget()
        local player = ThePlayer
        local cast_range = data.ult_range
        local target = Vector3()

        for dist = cast_range, 0, -0.25 do
            target.x, target.y, target.z = player.entity:LocalToWorldSpace(dist, 0, 0)

            if IsValidUltPosition(target, data.ult_radius) then
                return target
            end
        end

        return target
    end

    local function OnUltMouseTarget(inst, mousepos)
        if mousepos == nil then
            return nil
        end

        local target = Vector3(mousepos.x, 0, mousepos.z)

        if IsValidUltPosition(target, data.ult_radius) then
            return target
        end

        return target
    end

    local function OnUpdateUltTargeting(inst)
        if inst.components.aoetargeting ~= nil then
            inst.components.aoetargeting:SetEnabled(CanUseUlt(inst))
        end
    end

    local function OnUltUpdatePosition(inst, targetpos, reticule, smoothrotation, rotation_speed, dt)
        if targetpos == nil then
            return
        end

        reticule.Transform:SetPosition(targetpos.x, 0, targetpos.z)
        reticule.Transform:SetRotation(0)
    end

    local function OnCastUlt(inst, caster, targetpos)
        if not CanUseUlt(inst) then
            return false
        end

        if not CanCastUlt(inst, caster, targetpos) then
            return false
        end

        if targetpos == nil then
            return false
        end

        if data.ult_logic ~= nil then
            local success = data.ult_logic(inst, caster, targetpos)

            if not success then
                return false
            end
        end

        if caster ~= nil then
            if caster.components.staffsanity then
                caster.components.staffsanity:DoCastingDelta(data.ult_sanity or 0)
            elseif caster.components.sanity ~= nil then
                caster.components.sanity:DoDelta(data.ult_sanity or 0)
            end
        end

        if inst.components.finiteuses ~= nil then
            inst.components.finiteuses:Use(data.ult_uses or 1)
        end

        if inst.components.rechargeable ~= nil then
            inst.components.rechargeable:Discharge(data.ult_cooldown)
        end

        OnUpdateUltTargeting(inst)

        if caster ~= nil and caster.SoundEmitter ~= nil and data.ult_sound ~= nil then
            caster.SoundEmitter:PlaySound(data.ult_sound)
        end

        return true
    end

    local function OnDischarged(inst)
        OnUpdateUltTargeting(inst)
    end

    local function OnCharged(inst)
        OnUpdateUltTargeting(inst)
    end

    local function OnFinshed(inst)
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        inst:Remove()
    end

    local function OnHideFX(inst)
        if inst.fx ~= nil then
            inst.fx:Remove()
            inst.fx = nil
        end
    end

    local function OnShowGroundFX(inst)
        if data.has_fx ~= nil then
            if inst.fx == nil then
                inst.fx = SpawnPrefab(data.fx_prefab)
            else
                inst.fx.Follower:StopFollowing()
                inst.fx.Transform:SetPosition(0, 0, 0)
            end

            inst.fx.entity:SetParent(inst.entity)
        end
    end

    local function OnShowEquippedFX(inst, owner)
        if data.has_fx ~= nil and owner ~= nil then
            if inst.fx == nil then
                inst.fx = SpawnPrefab(data.fx_prefab)
            end

            inst.fx.entity:SetParent(owner.entity)
            inst.fx.Follower:FollowSymbol(owner.GUID, "swap_object", 30, 85, 0, true)
        end
    end

    local function OnEquip(inst, owner)
        if owner ~= nil then
            local skin_build = inst:GetSkinBuild()

            if skin_build ~= nil then
                owner:PushEvent("equipskinneditem", inst:GetSkinName())
                owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, data.swap, inst.GUID, "swap_staffs")
            else
                owner.AnimState:OverrideSymbol("swap_object", "swap_oe_staffs_upgraded", data.swap)
            end

            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")

            if data.has_fx ~= nil then
                OnShowEquippedFX(inst, owner)
            end
        end
    end

    local function OnUnequip(inst, owner)
        if owner ~= nil then
            if inst:GetSkinBuild() ~= nil then
                owner:PushEvent("unequipskinneditem", inst:GetSkinName())
            end

            owner.AnimState:Hide("ARM_carry")
            owner.AnimState:Show("ARM_normal")

            if inst:IsInLimbo() then
                OnHideFX(inst)
            else
                OnShowGroundFX(inst)
            end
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
        local fx = SpawnPrefab(data.projectilefx)

        if fx ~= nil then
            fx.Transform:SetPosition((attacker:GetPosition() + direction):Get())
            fx.AnimState:SetScale(0.8, 0.8)
        end

        if inst.components.finiteuses ~= nil then
            inst.components.finiteuses:Use(1)
        end
    end

    local function OnEnterLimbo(inst, owner)
        if inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped() then
            OnHideFX(inst)
        end
    end

    local function OnExitLimbo(inst)
        if inst.components.equippable ~= nil and not inst.components.equippable:IsEquipped() then
            OnShowGroundFX(inst)
        end
    end

    local function GetBankBuild(inst)
        return inst:GetSkinBuild() and "staffs" or "oe_staffs_upgraded"
    end

    local function GetSwapBuild(inst)
        return inst:GetSkinBuild() and "swap_staffs" or "swap_oe_staffs_upgraded"
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)
        MakeInventoryFloatable(inst)

        inst.AnimState:SetBank("oe_staffs_upgraded")
        inst.AnimState:SetBuild("oe_staffs_upgraded")
        inst.AnimState:PlayAnimation(data.anim)

        inst:AddTag("weapon")
        inst:AddTag("shadowlevel")
        inst:AddTag("rangedweapon")

        if data.tags then
            for _, tag in pairs(data.tags) do
                inst:AddTag(tag)
            end
        end

        if data.has_ult then
            inst:AddComponent("aoetargeting")
            inst.components.aoetargeting:SetAllowWater(true)
            inst.components.aoetargeting:SetRange(data.ult_range)
            inst.components.aoetargeting.reticule.reticuleprefab = "reticuleaoe"
            inst.components.aoetargeting.reticule.pingprefab = "reticuleaoeping"
            inst.components.aoetargeting.reticule.validfn = IsValidUltTarget
            inst.components.aoetargeting.reticule.targetfn = OnUltTarget
            inst.components.aoetargeting.reticule.mousetargetfn = OnUltMouseTarget
            inst.components.aoetargeting.reticule.updatepositionfn = OnUltUpdatePosition
            inst.components.aoetargeting.reticule.validcolour = { 1, .75, 0, 1 }
            inst.components.aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
            inst.components.aoetargeting.reticule.ease = true
            inst.components.aoetargeting.reticule.mouseenabled = true
        end

        inst.projectiledelay = data.projectiledelay

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        if data.fxcolour ~= nil then
            inst.fxcolour = data.fxcolour
        end

        if data.castsound ~= nil then
            inst.castsound = data.castsound
        end

        if data.burn_type ~= nil then
            inst.burn_type = data.burn_type
        end

        local FLOATER_DATA = { sym_build = GetSwapBuild(inst), sym_name = data.swap, bank = GetBankBuild(inst), anim = data.anim }
        inst.components.floater:SetBankSwapOnFloat(true, -9.5, FLOATER_DATA)
        inst.components.floater:SetScale({ 0.85, 0.4, 0.85 })

        inst:AddComponent("tradable")
        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")

        inst:AddComponent("shadowlevel")
        inst.components.shadowlevel:SetDefaultLevel(data.shadowlevel or TUNING.STAFF_SHADOW_LEVEL)

        if data.has_ult then
            inst:AddComponent("aoespell")
            inst.components.aoespell:SetSpellFn(OnCastUlt)
            inst.components.aoespell:SetCanCastFn(CanCastUlt)

            inst:AddComponent("rechargeable")
            inst.components.rechargeable:SetChargeTime(data.ult_cooldown)
            inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
            inst.components.rechargeable:SetOnChargedFn(OnCharged)
            inst.components.rechargeable:Discharge(0)

            inst.ult_cooldown = data.ult_cooldown
            inst.ult_reticule_prefab = data.ult_reticule_prefab or "reticuleaoehostiletarget"
        end

        inst:AddComponent("equippable")
        inst.components.equippable:SetOnEquip(OnEquip)
        inst.components.equippable:SetOnUnequip(OnUnequip)

        inst:AddComponent("finiteuses")
        inst.components.finiteuses:SetMaxUses(data.maxuses)
        inst.components.finiteuses:SetUses(data.maxuses)
        inst.components.finiteuses:SetOnFinished(OnFinshed)

        if data.can_repair then
            inst:AddComponent("repairable")
            inst.components.repairable.repairmaterial = data.repair_material
            inst.components.repairable.checkmaterialfn = data.repair_check
            inst.components.repairable.onrepaired = data.repair_effect
            inst.components.repairable.finiteusesrepairable = true
            inst.components.repairable.noannounce = true
        end

        inst:AddComponent("weapon")
        inst.components.weapon:SetDamage(0)
        inst.components.weapon:SetRange(data.range_min, data.range_max)
        inst.components.weapon:SetProjectile(data.projectile)
        inst.components.weapon:SetOnProjectileLaunched(OnProjectLaunched)

        if data.has_fx ~= nil then
            inst.fx_prefab = data.fx_prefab

            inst:ListenForEvent("enterlimbo", OnEnterLimbo)
            inst:ListenForEvent("exitlimbo", OnExitLimbo)

            local owner = inst.components.equippable ~= nil and inst.components.equippable:IsEquipped()
            and inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil

            if owner ~= nil then
                OnShowEquippedFX(inst, owner)
            elseif not inst:IsInLimbo() then
                OnShowGroundFX(inst)
            end
        end

        MakeHauntableLaunch(inst)

        if data.haunted then
            AddHauntableCustomReaction(inst, data.haunted, true, false, true)
        end

        return inst
    end

    return Prefab(data.name, fn, assets, data.prefabs)
end

local staves =
{
    {
        name            = "oe_firestaff_upgraded",
        anim            = "redstaff",
        swap            = "swap_redstaff",
        tags            = { "firestaff", "firestaff_upgraded", "rangedlighter", "weaponreticulespawner" },

        fxcolour        = { 220/255, 100/255, 0/255 },
        castsound       = "dontstarve/common/lava_arena/spell/meteor",

        projectile      = "oe_firestaff_projectile_upgraded",
        projectilefx    = "oe_firestaff_projectile_fx",
        projectiledelay = TUNING.OE_FIRESTAFF_UPGRADED.PROJECTILE.DELAY,
        range_min       = TUNING.OE_FIRESTAFF_UPGRADED.RANGE.MIN,
        range_max       = TUNING.OE_FIRESTAFF_UPGRADED.RANGE.MAX,

        maxuses         = TUNING.OE_FIRESTAFF_UPGRADED.USES,
        shadowlevel     = TUNING.OE_FIRESTAFF_UPGRADED.SHADOWLEVEL,
        burn_type       = TUNING.OE_FIRESTAFF_UPGRADED.BURN_TYPE,

        can_repair      = TUNING.OE_FIRESTAFF_UPGRADED.CAN_REPAIR,
        repair_material = MATERIALS.GEM,
        repair_effect   = function(inst, doer, repair_item)
            doer:PushEvent("repair")
        end,
        repair_check    = function(inst, repair_item)
            return repair_item ~= nil and repair_item.prefab == "redgem"
        end,

        has_fx          = true,
        fx_prefab       = "oe_firestaff_upgraded_fx",

        has_ult         = true,
        can_ult         = TUNING.OE_FIRESTAFF_UPGRADED.ULT.CAN_ULT,
        ult_range       = TUNING.OE_FIRESTAFF_UPGRADED.ULT.RANGE,
        ult_radius      = TUNING.OE_FIRESTAFF_UPGRADED.ULT.RADIUS,
        ult_uses        = TUNING.OE_FIRESTAFF_UPGRADED.ULT.USES,
        ult_reticule    = TUNING.OE_FIRESTAFF_UPGRADED.ULT.RETICULE,
        ult_cooldown    = TUNING.OE_FIRESTAFF_UPGRADED.ULT.COOLDOWN,
        ult_sanity      = TUNING.OE_FIRESTAFF_UPGRADED.ULT.SANITY,
        ult_logic = function(inst, caster, targetpos)
            if targetpos == nil then
                return false
            end

            local x, y, z = targetpos:Get()

            -- No meteor inside caves or interiors!
            if caster ~= nil and (TheWorld:HasTag("cave")
            or (TheWorld.components.interiorspawner ~= nil and caster:IsInInteriorSpace())) then
                if TheWorld.Map:IsOceanTileAtPoint(x, y, z) then
                    return false
                end

                local pool = SpawnPrefab("oe_firestaff_projectile_meteor_pool")

                pool.Transform:SetPosition(x, 0, z)
                pool:SpawnMagmaPool(caster, inst)
                pool:DoTaskInTime(1, pool.Remove)

                return true
            end

            local meteor = SpawnPrefab("oe_firestaff_projectile_meteor")

            if meteor == nil then
                return false
            end

            meteor.Transform:SetPosition(targetpos:Get())
            meteor.caster = caster
            meteor.staff = inst

            return true
        end,

        prefabs         =
        {
            "oe_firestaff_upgraded_fx",
            "oe_firestaff_projectile_upgraded",
            "oe_firestaff_projectile_fx",
            "oe_firestaff_projectile_meteor",
            "oe_firestaff_projectile_meteor_pool",

            "reticuleaoe",
            "reticuleaoeping",
            "reticuleaoehostiletarget",
        },
    },
    {
        name            = "oe_icestaff_upgraded",
        anim            = "bluestaff",
        swap            = "swap_bluestaff",
        tags            = { "icestaff", "icestaff_upgraded", "extinguisher", "weaponreticulespawner" },

        fxcolour        = { 60/255, 120/255, 255/255 },
        castsound       = "dontstarve/common/lava_arena/spell/meteor",

        projectile      = "oe_icestaff_projectile_upgraded",
        projectilefx    = "oe_icestaff_projectile_fx",
        projectiledelay = TUNING.OE_ICESTAFF_UPGRADED.PROJECTILE.DELAY,
        range_min       = TUNING.OE_ICESTAFF_UPGRADED.RANGE.MIN,
        range_max       = TUNING.OE_ICESTAFF_UPGRADED.RANGE.MAX,

        maxuses         = TUNING.OE_ICESTAFF_UPGRADED.USES,
        shadowlevel     = TUNING.OE_ICESTAFF_UPGRADED.SHADOWLEVEL,

        can_repair      = TUNING.OE_ICESTAFF_UPGRADED.CAN_REPAIR,
        repair_material = MATERIALS.GEM,
        repair_effect   = function(inst, doer, repair_item)
            doer:PushEvent("repair")
        end,
        repair_check    = function(inst, repair_item)
            return repair_item ~= nil and repair_item.prefab == "bluegem"
        end,

        has_fx          = true,
        fx_prefab       = "oe_icestaff_upgraded_fx",

        has_ult         = true,
        can_ult         = TUNING.OE_ICESTAFF_UPGRADED.ULT.CAN_ULT,
        ult_range       = TUNING.OE_ICESTAFF_UPGRADED.ULT.RANGE,
        ult_radius      = TUNING.OE_ICESTAFF_UPGRADED.ULT.RADIUS,
        ult_uses        = TUNING.OE_ICESTAFF_UPGRADED.ULT.USES,
        ult_reticule    = TUNING.OE_ICESTAFF_UPGRADED.ULT.RETICULE,
        ult_cooldown    = TUNING.OE_ICESTAFF_UPGRADED.ULT.COOLDOWN,
        ult_sanity      = TUNING.OE_ICESTAFF_UPGRADED.ULT.SANITY,
        ult_logic = function(inst, caster, targetpos)
            if targetpos == nil then
                return false
            end

            local x, y, z = targetpos:Get()

            local ice = SpawnPrefab("oe_icestaff_projectile_geyser")

            if ice == nil then
                return false
            end

            if TheWorld.components.oceanicemanager ~= nil and TheWorld.Map:IsOceanTileAtPoint(x, y, z) then
                ice.Transform:SetPosition(x, y, z)

                local points =
                {
                    { x, z              },
                    { x + TILE_SCALE, z },
                    { x - TILE_SCALE, z },
                    { x, z + TILE_SCALE },
                    { x, z - TILE_SCALE },
                }

                for _, point in ipairs(points) do
                    ice:DoSpawnIceTileAtPoint(caster, point[1], point[2])
                end

                return true
            end

            ice.Transform:SetPosition(x, y, z)
            ice:SpawnIcePool(caster, inst)

            return true
        end,

        prefabs         =
        {
            "oe_icestaff_upgraded_fx",
            "oe_icestaff_projectile_upgraded",
            "oe_icestaff_projectile_fx",
            "oe_icestaff_projectile_geyser",

            "reticuleaoe",
            "reticuleaoeping",
            "reticuleaoehostiletarget",
        },
    },
}

local staff_prefabs = {}

for _, data in ipairs(staves) do
    table.insert(staff_prefabs, MakeStaff(data))
end

return unpack(staff_prefabs)