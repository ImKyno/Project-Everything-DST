-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local function TumbleweedSimPostInit()
    local tumbleweed_prefab = _G.Prefabs.tumbleweed

    if not tumbleweed_prefab then
        return
    end

    if tumbleweed_prefab.prefabs then
        for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
            if not table.contains(tumbleweed_prefab.prefabs, gem) then
                table.insert(tumbleweed_prefab.prefabs, gem)
            end
        end
    end

    local fn = tumbleweed_prefab.fn

    if not fn then
        return
    end

    local _MakeLoot = UpvalueHacker.GetUpvalue(fn, "MakeLoot")

    if type(_MakeLoot) ~= "function" then
        return
    end

    local MakeLoot = function(inst)
        if _MakeLoot ~= nil then
            _MakeLoot(inst)
        end

        if math.random() < 0.02 and #inst.loot > 0 then
            local idx = math.random(#inst.loot)
            inst.loot[idx] = "blackgem"
            inst.lootaggro[idx] = false
        end
    end

    UpvalueHacker.SetUpvalue(fn, MakeLoot, "MakeLoot")
    UpvalueHacker.HideFn(MakeLoot, _MakeLoot)
end

AddSimPostInit(TumbleweedSimPostInit)