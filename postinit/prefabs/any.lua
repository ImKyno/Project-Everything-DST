local _G             = GLOBAL
local require        = _G.require
local BRWDebuffsUtil = require("prefabs/oe_debuffs_util")

-- Creates a OnSave/OnLoad for all prefabs that are affected by our debuffs.
local function AnyDebuffsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil or inst.components.health ~= nil then
        BRWDebuffsUtil.Sunder_SetSaveData(inst)
        BRWDebuffsUtil.Chilled_SetSaveData(inst)
        BRWDebuffsUtil.Looting_SetSaveData(inst)
    end
end

AddPrefabPostInitAny(AnyDebuffsPostInit)