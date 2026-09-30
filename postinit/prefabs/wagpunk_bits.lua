local _G = GLOBAL

local function WagpunkBitsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.repairer ~= nil then
        if inst.components.repairer.finiteusesrepairvalue <= 0 then
            inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC.WAGPUNK_BITS.REPAIR_VALUE
        end
    end
end

AddPrefabPostInit("wagpunk_bits", WagpunkBitsPostInit)