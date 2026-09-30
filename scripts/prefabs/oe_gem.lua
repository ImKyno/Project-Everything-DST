local assets =
{
    Asset("ANIM", "anim/gems_upgraded.zip"),
    Asset("ANIM", "anim/gems_upgraded_crab_king.zip"),
    Asset("ANIM", "anim/gems_upgraded_ruins.zip"),
    Asset("ANIM", "anim/gems_upgraded_ruins_small.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local FLOATER_PROPERTIES =
{
    ["black"] = { 0.10, 0.80 },
}

local function MakeGem(colour, precious)
    local function OnSparkle(inst)
        if not inst.AnimState:IsCurrentAnimation(colour.."gem_sparkle") then
            inst.AnimState:PlayAnimation(colour.."gem_sparkle")
            inst.AnimState:PushAnimation(colour.."gem_idle", true)
        end

        inst:DoTaskInTime(4 + math.random(), OnSparkle)
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        local FLOATER = FLOATER_PROPERTIES[colour]
        MakeInventoryFloatable(inst, "small", FLOATER[1], FLOATER[2])

        inst.AnimState:SetBank("gems_upgraded")
        inst.AnimState:SetBuild("gems_upgraded")
        inst.AnimState:PlayAnimation(colour.."gem_idle", true)

        inst:AddTag("gem")
        inst:AddTag("molebait")
        inst:AddTag("quakedebris")

        inst.colour = colour
        inst.pickupsound = "gem"

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("bait")
        inst:AddComponent("tradable")
        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("edible")
        inst.components.edible.healthvalue = TUNING.OE_MISC.GEMS.HEALTH
        inst.components.edible.hungervalue = TUNING.OE_MISC.GEMS.HUNGER
        inst.components.edible.sanityvalue = TUNING.OE_MISC.GEMS.SANITY
        inst.components.edible.foodtype = FOODTYPE.ELEMENTAL

        inst:AddComponent("repairer")
        inst.components.repairer.repairmaterial = MATERIALS.GEM
        inst.components.repairer.workrepairvalue = TUNING.REPAIR_GEMS_WORK
        inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC[string.upper(colour.."GEM")].REPAIR_VALUE

        MakeHauntableLaunchAndSmash(inst)

        inst:DoTaskInTime(1, OnSparkle)

        return inst
    end

    return Prefab(colour..(precious and "preciousgem" or "gem"), fn, assets)
end

return MakeGem("black")