local _G = GLOBAL

local function KlausPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("compass_klaus_blueprint", 1.00)
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if inst.enraged and inst:IsUnchained() and not inst._loot_prefab_spawned then
            inst._loot_prefab_spawned = true

            if inst.components.lootdropper ~= nil then
                inst.components.lootdropper:SpawnLootPrefab("icestaff_upgraded")
            end
        end
    end)
end

AddPrefabPostInit("klaus", KlausPostInit)