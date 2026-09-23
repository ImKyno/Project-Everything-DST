-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local _ItemTradeTest
local _SetGem
local _LoseGem

local function GetGemSymbol(slot)
    return "gem"..tostring(3 - slot + 1)
end

local function ItemTradeTest(inst, item, doer, ...)
    if item and TUNING.OE_GEMS_LIST[item.prefab] then
        return true
    end

    return _ItemTradeTest(inst, item, doer, ...)
end

local function SetGem(inst, slot, gemname, item)
    _SetGem(inst, slot, gemname, item)

    if TUNING.OE_GEMS_LIST[gemname] then
        inst._gemsymfollowers[slot] = nil
        inst.AnimState:OverrideSymbol(GetGemSymbol(slot), "gems_upgraded", "swap_"..gemname)
    end
end

local function LoseGem(inst, gemname, slot, followsymbol)
    if not TUNING.OE_GEMS_LIST[gemname] then
        return _LoseGem(inst, gemname, slot, followsymbol)
    end

    local fx = _G.SpawnPrefab("winona_battery_high_shatterfx")
    fx.AnimState:SetBank("gems_upgraded")
    fx.AnimState:SetBuild("gems_upgraded")

    if not fx.AnimState:IsCurrentAnimation(gemname.."_shatter") then
        fx.AnimState:PlayAnimation(gemname.."_shatter")
    end

    if followsymbol then
        fx.entity:AddFollower():FollowSymbol(inst.GUID, followsymbol)
    else
        local x, y, z = inst.Transform:GetWorldPosition()
        fx.Transform:SetPosition(x, 2.5 + .75 * slot, z)
    end

    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
end

AddSimPostInit(function()
    if _G.Prefabs.winona_battery_high then
        _LoseGem = UpvalueHacker.GetUpvalue(_G.Prefabs.winona_battery_high.fn, "DropGems", "LoseGem")
        _SetGem = UpvalueHacker.GetUpvalue(_G.Prefabs.winona_battery_high.fn, "OnLoad", "SetGem")

        if _LoseGem ~= nil then
            UpvalueHacker.SetUpvalue(_G.Prefabs.winona_battery_high.fn, LoseGem, "DropGems", "LoseGem")
        end

        if _SetGem ~= nil then
            UpvalueHacker.SetUpvalue(_G.Prefabs.winona_battery_high.fn, SetGem, "OnLoad", "SetGem")
        end        
    end
end)

local function WinonaBatteryHighPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.trader ~= nil then
        if not _ItemTradeTest then
            _ItemTradeTest = inst.components.trader.abletoaccepttest
        end

        inst.components.trader.abletoaccepttest = ItemTradeTest
    end

    inst:DoTaskInTime(0, function()
        for slot, v in pairs(inst._gems) do
            if TUNING.OE_GEMS_LIST[v] then
                inst.AnimState:OverrideSymbol(GetGemSymbol(slot), "gems_upgraded", "swap_"..v)
            end
        end
    end)
end

AddPrefabPostInit("winona_battery_high", WinonaBatteryHighPostInit)