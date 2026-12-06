local _G = GLOBAL

local function BatPostInit(inst, chance)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("accessory_gloves_lifesteal", chance)
    end
end

AddPrefabPostInit("bat", function(inst)
    BatPostInit(inst, 0.01)
end)

AddPrefabPostInit("bat_boss", function(inst)
    BatPostInit(inst, 0.10)
end)

AddPrefabPostInit("bat_boss_shadow", function(inst)
    BatPostInit(inst, 0.25)
end)