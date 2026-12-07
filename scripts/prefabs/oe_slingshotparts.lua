local SLINGSHOTPARTS_DEFS = require("prefabs/oe_slingshotparts_defs")

local assets =
{
    band =
    {
        Asset("ANIM", "anim/slingshot_bands_upgraded.zip"),
        Asset("SCRIPT", "scripts/prefabs/oe_slingshotparts_defs.lua"),
    },

    handle =
    {
        Asset("ANIM", "anim/slingshot_handles_upgraded.zip"),
        Asset("SCRIPT", "scripts/prefabs/oe_slingshotparts_defs.lua"),
    },

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local function OnValidContainer(inst, containerinst)
    return containerinst.prefab == "slingshotmodscontainer"
end

local function MakeSlingshotPart(name, def)
    local _assets = ConcatArrays(assets[def.slot])

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        if def.slot == "band" then
            MakeInventoryFloatable(inst, "small", 0.14, { 0.9, 0.93, 1 })
        elseif def.slot == "frame" then
            MakeInventoryFloatable(inst, "small", 0.17, { 1.1, 1, 1 })
        elseif def.slot == "handle" then
            MakeInventoryFloatable(inst, "small", 0.19, { 0.9, 1, 1 })
        end

        inst.AnimState:SetBank(def.bank)
        inst.AnimState:SetBuild(def.build)
        inst.AnimState:PlayAnimation(def.anim)

        if def.slot == "band" then
            inst:AddTag("slingshot_band")
        elseif def.slot == "frame" then
            inst:AddTag("slingshot_frame")
        elseif def.slot == "handle" then
            inst:AddTag("slingshot_handle")
        end

        inst:AddComponent("clientpickupsoundsuppressor")

        inst:AddComponent("containerinstallableitem")
        inst.components.containerinstallableitem:SetValidContainerFn(OnValidContainer)

        inst.REQUIRED_SKILL = def.skill

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.slingshot_slot = def.slot
        inst.swap_build = def.build
        inst.swap_symbol = def.swap_symbol

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")

        inst.components.containerinstallableitem:SetInstalledFn(def.oninstalledfn)
        inst.components.containerinstallableitem:SetUninstalledFn(def.onuninstalledfn)
        inst.components.containerinstallableitem:SetUseDeferredUninstall(def.usedeferreduninstall)

        return inst
    end

    return Prefab(name, fn, _assets, def.prefabs)
end

local prefabs = {}

for k, v in pairs(SLINGSHOTPARTS_DEFS) do
    table.insert(prefabs, MakeSlingshotPart(k, v))
end

return unpack(prefabs)