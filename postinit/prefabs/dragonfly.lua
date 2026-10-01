-- GEMS DROP SOURCE - For finding this file easily.
local _G = GLOBAL

local function DragonflyPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("blackgem", 1.00)
        inst.components.lootdropper:AddChanceLoot("blackgem", 1.00)
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if inst.enraged and not inst._loot_prefab_spawned then
            inst._loot_prefab_spawned = true

            if inst.components.lootdropper ~= nil then
                inst.components.lootdropper:SpawnLootPrefab("firestaff_upgraded")
            end
        end
    end)
end

AddPrefabPostInit("dragonfly", DragonflyPostInit)