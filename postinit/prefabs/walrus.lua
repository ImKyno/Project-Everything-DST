local _G  = GLOBAL
local MIN = TUNING.OE_BLOWPIPEAMMO.SUNDERING.STACKSIZE.MIN
local MAX = TUNING.OE_BLOWPIPEAMMO.SUNDERING.STACKSIZE.MAX

local function WalrusPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
        if data ~= nil and data.loot ~= nil then
            local loot = data.loot

            if loot.prefab == "oe_blowpipeammo_sundering" and loot.components.stackable ~= nil then
                loot.components.stackable:SetStackSize(math.random(MIN, MAX))
            end
        end
    end)
end

if TUNING.OE_BLOWPIPE.ENABLED then
    AddPrefabPostInit("walrus", WalrusPostInit)
end