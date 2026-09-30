local _G = GLOBAL

local function MinotaurPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("accessory_minotaurblood", 0.10)
    end
end

AddPrefabPostInit("minotaur", MinotaurPostInit)