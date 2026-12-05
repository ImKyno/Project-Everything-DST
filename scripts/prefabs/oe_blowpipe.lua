local function MakeBlowPipe(data)
    local assets =
    {
        Asset("ANIM", "anim/blowpipe.zip"),
        Asset("ANIM", "anim/swap_blowpipe_ruins.zip"),

        Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
        Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
        Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
    }

    local function CanUseUlt(inst)
        return data.can_ult and inst._ammo_loaded:value()
        and (inst.components.rechargeable == nil or inst.components.rechargeable:IsCharged())
    end

    local function OnUltTarget()
        return Vector3(ThePlayer.entity:LocalToWorldSpace(data.ult_reticule, 0, 0))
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
            return Vector3(x, 0, z)
        end

        local dist = math.sqrt(dist_sq)
        local max_range = data.ult_reticule

        if dist > max_range then
            local scale = max_range / dist

            dx = dx * scale
            dz = dz * scale
        end

        return Vector3(x + dx, 0, z + dz)
    end

    local function OnUpdateUltTargeting(inst)
        if inst.components.aoetargeting ~= nil then
            local can_ult = data.can_ult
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

            rotation = Lerp(current_rotation, rotation, dt * rotation_speed)
        end

        reticule.Transform:SetRotation(rotation)
    end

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
        if not data.can_ult then
            return false
        end

        if inst.components.container ~= nil then
            local ammo = inst.components.container:GetItemInSlot(1)
            return ammo ~= nil
        end
    end

    
    local function OnCastUlt(inst, caster, targetpos)
        if not data.can_ult then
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

            if not inst.components.weapon:HasUltAttack() then
                return false
            end

            inst.components.weapon:SetIsUltAttacking(true)

            if not inst.components.weapon:CanUltAttack() then
                inst.components.weapon:SetIsUltAttacking(false)
                return false
            end

            if not OnUltConsumeAmmo(inst) then
                inst.components.weapon._ult_ammo_def = nil
                inst.components.weapon:SetIsUltAttacking(false)
                return false
            end

            local success = true

            if data.ult_logic ~= nil then
                success = data.ult_logic(inst, caster, targetpos, ammo)
            end

            if not success then
                inst.components.weapon:SetIsUltAttacking(false)
                return false
            end

            if caster ~= nil then
                local cooldown = data.ult_cooldown + TUNING.OE_MISC.ULT_ANNOUNCEMENT_COOLDOWN
                caster:PushEvent("oncastultimate", { cooldown = cooldown, item = inst })
            end

            if caster.SoundEmitter ~= nil then
                caster.SoundEmitter:PlaySound(data.ult_sound)
            end

            if inst.components.rechargeable ~= nil then
                inst.components.rechargeable:Discharge(data.ult_cooldown)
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

    local function OnEquip(inst, owner)
        if owner ~= nil then
            local skin_build = inst:GetSkinBuild()

            if skin_build ~= nil then
                owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, data.swap, inst.GUID, data.swap)
            else
                owner.AnimState:OverrideSymbol("swap_object", data.swap, data.swap)
            end

            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")

            if inst.components.container ~= nil then
                inst.components.container:Open(owner)
            end
        end
    end

    local function OnUnequip(inst, owner)
        if owner ~= nil then
            local skin_build = inst:GetSkinBuild()

            if skin_build ~= nil then
                owner:PushEvent("unequipskinneditem", inst:GetSkinName())
            end

            owner.AnimState:ClearOverrideSymbol("swap_object")

            owner.AnimState:Hide("ARM_carry")
            owner.AnimState:Show("ARM_normal")

            if inst.components.container ~= nil then
                inst.components.container:Close()
            end
        end
    end

    local function OnEquipToModel(inst, owner)
        if inst.components.container ~= nil then
            inst.components.container:Close()
        end
    end

    local function OnProjectileLaunched(inst, attacker, target, projectile)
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

    local function OnAmmoLoaded(inst, ammo_data)
        if inst.components.weapon ~= nil and ammo_data ~= nil and ammo_data.item ~= nil and ammo_data.slot == 1 then
            local item_prefab = ammo_data.item.prefab
            local proj = TUNING.OE_BLOWPIPEAMMO.OVERRIDES[item_prefab] or item_prefab.."_proj"

            inst.components.weapon:SetProjectile(proj)
            inst.components.weapon:SetRange(data.range_min, data.range_max)

            inst:AddTag("blowpipe")
            inst:AddTag("blowdart")
            inst:AddTag("rangedweapon")

            if data.has_ult then
                inst._ammo_loaded:set(true)
                OnUpdateUltTargeting(inst)
            end

            ammo_data.item:PushEvent("ammoloaded", { blowpipe = inst })
        end
    end

    local function OnAmmoUnloaded(inst, ammo_data)
        if inst.components.weapon ~= nil then
            inst.components.weapon:SetProjectile(nil)
            inst.components.weapon:SetRange(nil)

            inst:RemoveTag("blowpipe")
            inst:RemoveTag("blowdart")
            inst:RemoveTag("rangedweapon")

            if data.has_ult then
                inst._ammo_loaded:set(false)
                OnUpdateUltTargeting(inst)
            end

            if ammo_data.prev_item ~= nil then
                ammo_data.prev_item:PushEvent("ammounloaded", { blowpipe = inst })
            end
        end
    end

    local function OnDeconstruct(inst, caster)
        if inst.components.container ~= nil then
            inst.components.container:DropEverything()
        end
    end

    local function OnBurnt(inst)
        if inst.components.container ~= nil then
            inst.components.container:DropEverything()
        end

        DefaultBurntFn(inst)
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)
        MakeInventoryFloatable(inst, "small", 0.05, { 0.75, 0.5, 0.75 })

        inst.AnimState:SetBank("blowpipe")
        inst.AnimState:SetBuild("blowpipe")
        inst.AnimState:PlayAnimation(data.anim)

        inst:AddTag("weapon")

        if data.tags ~= nil then
            for i, v in ipairs(data.tags) do
                inst:AddTag(v)
            end
        end

        if data.has_ult then
            inst:AddComponent("aoetargeting")
            inst.components.aoetargeting:SetAlwaysValid(true)
            inst.components.aoetargeting.reticule.reticuleprefab = "reticulelongmulti"
            inst.components.aoetargeting.reticule.pingprefab = "reticulelongmultiping"
            inst.components.aoetargeting.reticule.targetfn = OnUltTarget
            inst.components.aoetargeting.reticule.mousetargetfn = OnUltMouseTarget
            inst.components.aoetargeting.reticule.updatepositionfn = OnUltUpdatePosition
            inst.components.aoetargeting.reticule.validcolour = { 1, .75, 0, 1 }
            inst.components.aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
            inst.components.aoetargeting.reticule.ease = true
            inst.components.aoetargeting.reticule.mouseenabled = true

            inst._ammo_loaded = net_bool(inst.GUID, "blowpipe_ruins.ammo_loaded", "ammoloadeddirty")
            inst._ammo_loaded:set(false)
        end

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            inst.OnEntityReplicated = function(inst)
                inst.replica.container:WidgetSetup("blowpipe")
            end

            if data.has_ult then
                inst:ListenForEvent("ammoloadeddirty", function(inst)
                    if inst.components.aoetargeting ~= nil then
                        local has_ammo = inst._ammo_loaded:value()
                        inst.components.aoetargeting:SetEnabled(has_ammo)
                    end
                end)
            end

            return inst
        end

        local FLOATER_DATA = { sym_build = data.swap, bank = "blow_dart", anim = data.anim }
        inst.components.floater:SetBankSwapOnFloat(true, -4, FLOATER_DATA)

        inst.OnAmmoLoaded = OnAmmoLoaded
        inst.OnAmmoUnloaded = OnAmmoUnloaded

        inst:AddComponent("inventoryitem")

        inst:AddComponent("inspectable")
        inst.components.inspectable.nameoverride = data.nameoverride or nil

        inst:AddComponent("equippable")
        inst.components.equippable:SetOnEquip(OnEquip)
        inst.components.equippable:SetOnUnequip(OnUnequip)

        inst:AddComponent("weapon")
        inst.components.weapon:SetDamage(TUNING.UNARMED_DAMAGE)
        inst.components.weapon:SetOnProjectileLaunched(OnProjectileLaunched)

        inst:AddComponent("container")
        inst.components.container:WidgetSetup("blowpipe")

        if data.has_ult then
            inst.components.weapon:SetUltAttack(data.ult_damage or nil, data.ult_mult or 1, { data.ult_range_min, data.ult_range_max }, nil, nil, OnCanCastUlt)

            inst:AddComponent("aoespell")
            inst.components.aoespell:SetSpellFn(OnCastUlt)

            inst:AddComponent("rechargeable")
            inst.components.rechargeable:SetChargeTime(data.ult_cooldown)
            inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
            inst.components.rechargeable:SetOnChargedFn(OnCharged)
            inst.components.rechargeable:Discharge(0)
        end

        if data.impactfx ~= nil then
            inst.impactfx = data.impactfx
        end

        inst:ListenForEvent("itemget", inst.OnAmmoLoaded)
        inst:ListenForEvent("itemlose", inst.OnAmmoUnloaded)
        inst:ListenForEvent("ondeconstructstructure", OnDeconstruct)

        if data.burnable ~= nil then
            MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
            MakeSmallPropagator(inst)
            inst.components.burnable:SetOnBurntFn(OnBurnt)
        end

        MakeHauntableLaunch(inst)

        return inst
    end

    return Prefab(data.name, fn, assets, data.prefabs)
end

local blowpipes =
{
    {
        name           = "blowpipe",
        anim           = "idle_pipe",
        swap           = "swap_blowdart_pipe",
        nameoverride   = "blowdart_pipe",

        impactfx       = "impact",
        range_min      = TUNING.OE_BLOWPIPE.RANGE.MIN,
        range_max      = TUNING.OE_BLOWPIPE.RANGE.MAX,

        burnable       = true,

        prefabs        = { "impact" },
    },
}

if TUNING.OE_BLOWPIPE.ENABLED then
    table.insert(blowpipes,
    {
        name           = "blowpipe_ruins",
        anim           = "idle_ruins",
        swap           = "swap_blowpipe_ruins",
        tags           = { "rechargeable", "weaponultimate" },

        impactfx       = "blowpipe_ruins_proj_ult_fx",
        range_min      = TUNING.OE_BLOWPIPE_RUINS.RANGE.MIN,
        range_max      = TUNING.OE_BLOWPIPE_RUINS.RANGE.MAX,

        burnable       = false,

        has_ult        = true,
        can_ult        = TUNING.OE_BLOWPIPE_RUINS.ULT.CAN_ULT,
        ult_damage     = TUNING.OE_BLOWPIPE_RUINS.ULT.DAMAGE,
        ult_range_min  = TUNING.OE_BLOWPIPE_RUINS.ULT.RANGE,
        ult_range_max  = TUNING.OE_BLOWPIPE_RUINS.ULT.RANGE,
        ult_reticule   = TUNING.OE_BLOWPIPE_RUINS.ULT.RETICULE,
        ult_cooldown   = TUNING.OE_BLOWPIPE_RUINS.ULT.COOLDOWN,
        ult_sound      = "dontstarve/common/lava_arena/blow_dart_spread",
        ult_logic      = function(inst, caster, targetpos, ammo)
            local NUM_DARTS = TUNING.OE_BLOWPIPE_RUINS.ULT.PROJ_COUNT
            local DELAY = TUNING.OE_BLOWPIPE_RUINS.ULT.PROJ_DELAY
            local darts = {}

            for i = 1, NUM_DARTS do
                inst:DoTaskInTime(DELAY * i, function()
                    if not inst:IsValid() or not caster:IsValid() then
                        return
                    end

                    local origin = inst:GetPosition()
                    local direction = targetpos - origin

                    direction.y = 0
                    direction = direction:GetNormalized()

                    local side = Vector3(-direction.z, 0, direction.x)
                    local caster_scale = caster.components.scaler ~= nil and caster.components.scaler.scale or 1

                    local spread = (math.random() * 2 - 1) * 0.75 * caster_scale
                    local offset = side * spread

                    local projectile = SpawnPrefab("blowpipe_ruins_proj_ult")

                    if projectile ~= nil then
                        projectile.fired_weapon = inst
                        projectile.Transform:SetPosition((origin + offset):Get())

                        if projectile.components.blowpipeprojectile ~= nil then
                            if i == 1 then
                                projectile.components.blowpipeprojectile:SetStimuli("strong")
                            end

                            projectile.components.blowpipeprojectile:Throw(inst, caster, targetpos + offset)
                            projectile.components.blowpipeprojectile:DelayVisibility(projectile.projectiledelay)
                        end

                        table.insert(darts, projectile)
                    end
                end)
            end

            return true
        end,

        prefabs        =
        {
            "blowpipe_ruins_proj_ult",
            "blowpipe_ruins_proj_ult_fx",

            "reticulelongmulti",
            "reticulelongmultiping"
        },
    })
end

local blowpipe_prefabs = {}

for _, data in ipairs(blowpipes) do
    table.insert(blowpipe_prefabs, MakeBlowPipe(data))
end

-- Modded Skins.
-- Woodland Blowpipe Skin for the Blowpipe.
table.insert(blowpipe_prefabs, CreatePrefabSkin("ms_blowpipe_nature",
{
    assets =
    {
        Asset("ANIM", "anim/dynamic/ms_blowpipe_nature.zip"), -- Not actual DYN file! just for organization.
    },

    base_prefab = "blowpipe",
    build_name_override = "ms_blowpipe_nature",

    type = "item",
    rarity = "ModMade",

    skin_tags = { "BLOWPIPE" },
}))

-- Molten Splitter Skin for the Thulecite Splitter.
table.insert(blowpipe_prefabs, CreatePrefabSkin("ms_blowpipe_ruins_lavaarena",
{
    assets =
    {
        Asset("ANIM", "anim/dynamic/ms_blowpipe_ruins_lavaarena.zip"),
    },

    base_prefab = "blowpipe_ruins",
    build_name_override = "ms_blowpipe_ruins_lavaarena",

    type = "item",
    rarity = "ModMade",

    skin_tags = { "BLOWPIPE_RUINS" },
}))

return unpack(blowpipe_prefabs)