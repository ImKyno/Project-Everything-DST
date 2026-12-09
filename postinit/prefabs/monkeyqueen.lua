local _G = GLOBAL

local BANANA_ITEMS =
{
    "stash_map",
    "blackflag",
    "bananapop",
    "bananajuice",
    "frozenbananadaiquiri",
}

local function BananaItemsPostInit(inst)
    inst:AddTag("monkeyqueenbribe")
end

local function MonkeyQueenPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst.banana_rewards = {}

    local _OnSave = inst.OnSave

    inst.OnSave = function(inst, data, ...)
        data = _OnSave ~= nil and _OnSave(inst, data, ...) or data or {}

        data.banana_rewards = inst.banana_rewards

        return data
    end

    local _OnLoad = inst.OnLoad

    inst.OnLoad = function(inst, data, ...)
        if _OnLoad ~= nil then
            _OnLoad(inst, data, ...)
        end

        if data ~= nil and data.banana_rewards ~= nil then
            inst.banana_rewards = data.banana_rewards
        end
    end
end

for k, v in pairs(BANANA_ITEMS) do
    AddPrefabPostInit(v, BananaItemsPostInit)
end

AddPrefabPostInit("monkeyqueen", MonkeyQueenPostInit)