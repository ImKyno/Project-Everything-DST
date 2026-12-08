local _G = GLOBAL

-- Adds shii to Wandering Trader's list of shii.
local function WanderingTraderPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.WARES ~= nil then
        table.insert(inst.WARES.RANDOM_RARES,
        {
            accessory_crit_stone = { recipe = "wanderingtradershop_accessory_crit_stone", min = 1, max = 3 }
        })

        if inst.FORGETABLE_RECIPES ~= nil then
            inst.FORGETABLE_RECIPES["wanderingtradershop_accessory_crit_stone"] = true
        end
    end
end

AddPrefabPostInit("wanderingtrader", WanderingTraderPostInit)