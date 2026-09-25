local _G = GLOBAL

local function DeerclopsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("frozensword", 0.30)
    end
end

AddPrefabPostInit("deerclops", DeerclopsPostInit)