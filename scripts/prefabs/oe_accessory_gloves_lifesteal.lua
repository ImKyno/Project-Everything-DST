local assets =
{
    Asset("ANIM", "anim/accessory_gloves_lifesteal.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "debuff_lifesteal_particles_fx",
}

local LIFESTEAL_AMOUNT = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.AMOUNT
local LIFESTEAL_DURATION = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.DURATION
local LIFESTEAL_INTERVAL = TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.INTERVAL

local function StopLifestealFX(owner)
    local fx = owner.lifestealing

    if fx ~= nil and fx:IsValid() then
        fx.AnimState:PlayAnimation("level1_pst")
    end
end

local function OnSpawnFX(owner)
    if owner.lifestealing ~= nil and owner.lifestealing:IsValid() then
        return
    end

    local fx = SpawnPrefab("debuff_lifesteal_particles_fx")

    if fx ~= nil then
        owner.lifestealing = fx

        fx.entity:SetParent(owner.entity)
        fx.Transform:SetPosition(0, 0, 0)

        fx:ListenForEvent("onremove", function()
            if owner:IsValid() then
                owner.lifestealing = nil
            end
        end)

        fx:ListenForEvent("animover", function()
            if fx.AnimState:IsCurrentAnimation("level1_pst") then
                fx:Remove()
            end
        end)
    end
end

local function OnKilled(owner, data)
    local victim = data ~= nil and data.victim or nil

    if victim ~= nil and (not victim:HasAnyTag(NON_LIFEFORM_TARGET_TAGS) or victim:HasTag("lifedrainable")) then
        if owner ~= nil and owner.components.health ~= nil and victim.components.health ~= nil then
            local health = owner.components.health

            -- Min 1 health because low HP creatures like butterflies glitches the UI.
            local amount = math.max(1, victim.components.health.maxhealth * LIFESTEAL_AMOUNT)

            if amount <= 0 or health:IsDead() or health:IsInvincible() or not health:IsHurt() then
                return
            end

            local ticks = math.min(math.ceil(LIFESTEAL_DURATION / LIFESTEAL_INTERVAL), math.max(1, math.floor(amount)))
            local heal = amount / ticks
            local remaining = amount

            OnSpawnFX(owner)

            for i = 1, ticks do
                owner:DoTaskInTime(i * LIFESTEAL_INTERVAL, function()
                    if not owner:IsValid() or owner.components.health == nil or owner.components.health:IsDead() then
                        StopLifestealFX(owner)

                        return
                    end

                    local health = owner.components.health

                    if remaining <= 0 or not health:IsHurt() then
                        StopLifestealFX(owner)

                        return
                    end

                    local actualheal = math.min(heal, remaining, health.maxhealth - health.currenthealth)

                    if actualheal > 0 then
                        health:DoDelta(actualheal, nil, "accessory_gloves_lifesteal")
                        remaining = remaining - actualheal
                    end

                    if remaining <= 0 or not health:IsHurt() or i == ticks then
                        StopLifestealFX(owner)
                    end
                end)
            end
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        if inst.components.fueled ~= nil then
            inst.components.fueled:StartConsuming()
        end

        inst:ListenForEvent("killed", OnKilled, owner)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        if inst.components.fueled ~= nil then
            inst.components.fueled:StopConsuming()
        end

        inst:RemoveEventCallback("killed", OnKilled, owner)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    inst.AnimState:SetBank("accessory_gloves_lifesteal")
    inst.AnimState:SetBuild("accessory_gloves_lifesteal")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")

    inst.pickupsound = "cloth"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.USAGE
    inst.components.fueled:InitializeFuelLevel(TUNING.OE_ACCESSORIES.GLOVES_LIFESTEAL.PERISHTIME)
    inst.components.fueled:SetDepletedFn(inst.Remove)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable.dapperness = TUNING.CRAZINESS_SMALL
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("accessory_gloves_lifesteal", fn, assets, prefabs)