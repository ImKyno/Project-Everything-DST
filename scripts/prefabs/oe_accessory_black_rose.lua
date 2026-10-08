local assets =
{
    Asset("ANIM", "anim/black_rose.zip"),
    Asset("ANIM", "anim/gems_upgraded.zip"),
    Asset("ANIM", "anim/accessory_black_rose.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local DAMAGE_REFLECT = TUNING.OE_ACCESSORIES.BLACK_ROSE.DAMAGE_REFLECT

local function OnSpawnFX(attacker)
    local fx = SpawnPrefab("accessory_black_rose_fx")

    if fx ~= nil then
        fx.entity:SetParent(attacker.entity)
        fx.Transform:SetPosition(0, 0, 0)

        local scale

        if attacker:HasTag("largecreature") then
            scale = 1.2
        elseif attacker:HasTag("smallcreature") then
            scale = 0.8
        else
            scale = 1
		end

		fx.Transform:SetScale(scale, scale, scale)
    end
end

local function OnReflect(owner, data)
    if data ~= nil and data.attacker ~= nil then
        local attacker = data.attacker
        local damage = data.damageresolved or 0
        local reflect_damage = damage * DAMAGE_REFLECT

        if damage <= 0 then
            return
        end

        if data.stimuli == "accessory_black_rose" then
            return
        end

        if attacker == owner then
            return
        end

        if attacker.components.combat ~= nil and not (attacker.components.inventory ~= nil
        and attacker.components.inventory:EquipHasTag("reflective")) then
            attacker.components.combat:GetAttacked(owner, reflect_damage, nil, "accessory_black_rose")
            OnSpawnFX(attacker)
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        owner:ListenForEvent("attacked", OnReflect)
        owner:ListenForEvent("blocked", OnReflect)
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        owner:RemoveEventCallback("attacked", OnReflect)
        owner:RemoveEventCallback("blocked", OnReflect)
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

    inst.AnimState:SetBank("accessory_black_rose")
    inst.AnimState:SetBuild("accessory_black_rose")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("reflective")
    inst:AddTag("playeraccessory")
    inst:AddTag("furnituredecor")
    inst:AddTag("show_spoilage")

    inst.pickupsound = "vegetation_grassy"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("furnituredecor")

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.OE_ACCESSORIES.BLACK_ROSE.PERISHTIME)
    inst.components.perishable:SetOnPerishFn(inst.Remove)
    inst.components.perishable:StartPerishing()

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.PLAYERACCESSORY
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)

    MakeHauntableLaunch(inst)

    return inst
end

local function fxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("gems_upgraded")
    inst.AnimState:SetBuild("gems_upgraded")
    inst.AnimState:PlayAnimation("blackgem_shatter")

    inst.AnimState:SetMultColour(0, 0, 0, 1)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

return Prefab("accessory_black_rose", fn, assets, prefabs),
Prefab("accessory_black_rose_fx", fxfn, assets, prefabs)