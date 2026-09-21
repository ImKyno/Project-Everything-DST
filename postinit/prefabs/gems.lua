local _G = GLOBAL

local function BlueGemPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.repairer ~= nil then
        if inst.components.repairer.finiteusesrepairvalue <= 0 then
            inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC.BLUEGEM.REPAIR_VALUE
        end
    end
end

local function RedGemPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.repairer ~= nil then
        if inst.components.repairer.finiteusesrepairvalue <= 0 then
            inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC.REDGEM.REPAIR_VALUE
        end
    end
end

AddPrefabPostInit("bluegem", BlueGemPostInit)
AddPrefabPostInit("redgem", RedGemPostInit)