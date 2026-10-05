local _G = GLOBAL

local function WagDronePartsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.repairer == nil then
        inst:AddComponent("repairer")
        inst.components.repairer.repairmaterial = _G.MATERIALS.WAGDRONE_PARTS
    end

    if inst.components.repairer ~= nil then
        if inst.components.repairer.finiteusesrepairvalue <= 0 then
            inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC.WAGDRONE_PARTS.REPAIR_VALUE
        end
    end
end

AddPrefabPostInit("wagdrone_parts", WagDronePartsPostInit)