local _G = GLOBAL

local function BishopPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("accessory_bishophead", 0.01)
    end
end

local function BishopNightmarePostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("bishophead_broken", 0.05)
    end
end

AddPrefabPostInit("bishop",           BishopPostInit)
AddPrefabPostInit("bishop_nightmare", BishopNightmarePostInit)