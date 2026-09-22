local _G = GLOBAL

local function RockyPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("rockyclaw", 0.50)
        inst.components.lootdropper:AddChanceLoot("rockyclaw", 0.25)
    end
end

AddPrefabPostInit("rocky", RockyPostInit)