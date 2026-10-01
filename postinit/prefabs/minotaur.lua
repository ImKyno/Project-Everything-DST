local _G = GLOBAL

local function MinotaurPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if not inst._loot_prefab_spawned then
            inst._loot_prefab_spawned = true

            if math.random() < TUNING.OE_MISC.MINOTAUR.ACCESSORY_CHANCE then
                local accessory = math.random() < 0.50 and "accessory_minotaurbook" or "accessory_minotaurblood"

                if inst.components.lootdropper ~= nil then
                    inst.components.lootdropper:SpawnLootPrefab(accessory)
                end
            end
        end
    end)
end

AddPrefabPostInit("minotaur", MinotaurPostInit)