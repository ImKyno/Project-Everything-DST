-- GEMS DROP SOURCE - For finding this file easily.
local _G = GLOBAL

local function DragonflyPostInit(inst)
    local function OnDeath(inst)
        if inst.components.lootdropper ~= nil then
            if inst.enraged then
                inst:DoTaskInTime(1.1, function()
                    inst.components.lootdropper:SpawnLootPrefab("firestaff_upgraded")
                end)
            end
        end
    end

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("blackgem", 1.00)
        inst.components.lootdropper:AddChanceLoot("blackgem", 1.00)
    end

    inst:ListenForEvent("death", OnDeath)
end

AddPrefabPostInit("dragonfly", DragonflyPostInit)