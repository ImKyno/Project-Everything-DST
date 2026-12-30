local _G             = GLOBAL
local require        = _G.require
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

-- Creates a OnSave/OnLoad for all prefabs that are affected by our debuffs.
local function AnyDebuffsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil or inst.components.health ~= nil then
        OEDebuffsDefs.Sunder_SetSaveData(inst)
        OEDebuffsDefs.Chilled_SetSaveData(inst)
        OEDebuffsDefs.Bleeding_SetSaveData(inst)
        OEDebuffsDefs.Hemorrhage_SetSaveData(inst)
        OEDebuffsDefs.Looting_SetSaveData(inst)
        OEDebuffsDefs.CritDamage_SetSaveData(inst)
        OEDebuffsDefs.GodMode_SetSaveData(inst)
    end
end

local function AnyWorldLuckPostInit(inst)
    if _G.TheWorld.net == inst then
        if not _G.TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("worldluck")

        if TUNING.OE_DEBUG_MODE then
            print("Odds and Ends Mod - WorldLuck component added to:", inst)
        end
    end
end

-- Creatures can drop the Moon Pendant during full moon.
local function IsValidDropSource(inst)
    return not inst:HasAnyTag("shadow", "shadowcreature", "shadow_aligned")
end

local function IsValidDropPrefab(inst)
    return not table.contains(TUNING.OE_ACCESSORIES.MOON_PENDANT.PREFABS_BLACKLIST, inst.prefab)
end

local function AnyMoonPendantPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil and inst.components.health ~= nil and IsValidDropSource(inst) then
        inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
            if _G.TheWorld.state.isfullmoon and not inst._loot_prefab_spawned and IsValidDropPrefab(inst) then
                inst._loot_prefab_spawned = true

                if math.random() < TUNING.OE_ACCESSORIES.MOON_PENDANT.CHANCE then
                    local loot = _G.SpawnPrefab("accessory_moon_pendant")

                    if loot ~= nil then
                        _G.LaunchAt(loot, inst, nil, 1, 1)
                    end
                end
            end
        end)
    end
end

AddPrefabPostInitAny(AnyDebuffsPostInit)
AddPrefabPostInitAny(AnyWorldLuckPostInit)
AddPrefabPostInitAny(AnyMoonPendantPostInit)