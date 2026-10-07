local _G = GLOBAL

local function Daywalker2PostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if not inst._loot_prefab_spawned then
            inst._loot_prefab_spawned = true

            if inst.components.lootdropper ~= nil then
                inst.components.lootdropper:SpawnLootPrefab("wagstaff_radio_blueprint")
            end
        end
    end)
end

AddPrefabPostInit("daywalker2", Daywalker2PostInit)