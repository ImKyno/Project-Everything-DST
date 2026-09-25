local _G = GLOBAL

local function MoosePostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("accessory_boots_moose", 0.30)
    end
end

AddPrefabPostInit("moose", MoosePostInit)