local assets =
{
    Asset("ANIM", "anim/mooneyes_upgraded.zip"),
    Asset("ANIM", "anim/moonglassbeacon_gem_black.zip"),
    Asset("ANIM", "anim/moonglasschest_gem_black.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/oe_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/oe_minimapimages.xml"),
}

local prefabs =
{
    "globalmapicon",
}

local function OnSparkle(inst, colour)
    if not inst.AnimState:IsCurrentAnimation(colour.."gem_sparkle") then
        inst.AnimState:PlayAnimation(colour.."gem_sparkle")
        inst.AnimState:PushAnimation(colour.."gem_idle", false)
    end

    inst:DoTaskInTime(4 + math.random(), OnSparkle, colour)
end

local function OnPutInInventory(inst)
    if inst.icon ~= nil then
        inst.icon:Remove()
        inst.icon = nil
    end
end

local function OnDropped(inst)
    if inst.icon == nil then
        inst.icon = SpawnPrefab("globalmapicon")
        inst.icon:TrackEntity(inst)
    end
end

local function OnInit(inst)
    if inst.components.inventoryitem ~= nil and not inst.components.inventoryitem:IsHeld() then
        OnDropped(inst)
    end
end

local function MakeMoonEye(colour)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        local minimap = inst.entity:AddMiniMapEntity()
        minimap:SetIcon(colour.."mooneye.tex")
        minimap:SetCanUseCache(false)
        minimap:SetDrawOverFogOfWar(true)

        MakeInventoryPhysics(inst)
        MakeInventoryFloatable(inst, "small", 0.05, { 0.8, 0.75, 0.8 })

        inst.AnimState:SetBank("mooneyes_upgraded")
        inst.AnimState:SetBuild("mooneyes_upgraded")
        inst.AnimState:PlayAnimation(colour.."gem_idle")

        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

        inst:AddTag("donotautopick")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.icon = nil

        inst:AddComponent("tradable")
        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")

        inst:DoTaskInTime(0, OnInit)
        inst:DoTaskInTime(0, OnSparkle, colour)

        inst:ListenForEvent("onputininventory", OnPutInInventory)
        inst:ListenForEvent("ondropped", OnDropped)

        MakeHauntableLaunch(inst)

        return inst
    end

    return Prefab(colour.."mooneye", fn, assets, prefabs)
end

return MakeMoonEye("black")