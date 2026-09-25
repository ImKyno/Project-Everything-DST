local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function AddGemToList(gemlist, gem)
    for _, existing_gem in ipairs(gemlist) do
        if existing_gem == gem then
            return
        end
    end

    table.insert(gemlist, gem)
end

local function StatueRuinsPostInit(inst, small)
    local prefab_fn = _G.Prefabs[inst.prefab].fn

    if prefab_fn == nil then
        return
    end

    local gemfn = UpvalueHacker.GetUpvalue(prefab_fn, "gem")

    if gemfn == nil then
        return
    end

    local gemlist = UpvalueHacker.GetUpvalue(gemfn, "gemlist")

    if gemlist ~= nil then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            AddGemToList(gemlist, gem)
        end
    end

    local _SetGemmed = UpvalueHacker.GetUpvalue(gemfn, "SetGemmed")

    if _SetGemmed ~= nil then
        local SetGemmed = function(inst, gem, ...)
            if TUNING.OE_GEMS_LIST[gem] then
                inst.gemmed = gem

                local gem_small_sym = "gems_upgraded_ruins_small"
                local gem_large_sym = "gems_upgraded_ruins"

                inst.AnimState:OverrideSymbol("swap_gem", inst.small and gem_small_sym or gem_large_sym, gem)

                inst.components.lootdropper:SetLoot({"thulecite", gem})
                inst.components.lootdropper:AddChanceLoot("thulecite", .05)
            else
                _SetGemmed(inst, gem, ...)
            end
        end

        UpvalueHacker.SetUpvalue(gemfn, SetGemmed, "SetGemmed")
        UpvalueHacker.HideFn(SetGemmed, _SetGemmed)
    end
end

AddPrefabPostInit("ruins_statue_head", function(inst)
    StatueRuinsPostInit(inst, true)
end)

AddPrefabPostInit("ruins_statue_mage", function(inst)
    StatueRuinsPostInit(inst, false)
end)