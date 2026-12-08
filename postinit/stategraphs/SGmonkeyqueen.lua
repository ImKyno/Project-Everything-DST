local _G = GLOBAL

local BANANA_REQUIREMENTS = TUNING.OE_HATS.MONKEYQUEENCROWN.BANANA_REQUIREMENTS

AddStategraphPostInit("monkeyqueen", function(sg)
    local _getitem          = sg.states["getitem"]
    local _getitem_onenter  = _getitem.onenter
    local _getitem_animover = _getitem.events.animover.fn

    _getitem.onenter = function(inst, data, ...)
        _getitem_onenter(inst, data, ...)

        inst.sg.statemem.received_item = data ~= nil and data.item ~= nil and data.item.prefab or nil
    end

    _getitem.events.animover.fn = function(inst, ...)
        local giver = inst.sg.statemem.giver
        local item = inst.sg.statemem.received_item

        if giver ~= nil and giver:HasTag("player") and BANANA_REQUIREMENTS[item] ~= nil then
            inst.banana_rewards = inst.banana_rewards or {}
            inst.banana_rewards[item] = (inst.banana_rewards[item] or 0) + 1

            local completed = true

            for prefab, amount in pairs(BANANA_REQUIREMENTS) do
                amount = type(amount) == "number" and amount or 1

                if (inst.banana_rewards[prefab] or 0) < amount then
                    completed = false
                    break
                end
            end

            if completed then
                inst.banana_rewards = {}

                local loot = _G.SpawnPrefab("monkeyqueencrownhat")

                if loot ~= nil and inst.components.lootdropper ~= nil then
                    inst.components.lootdropper:FlingItem(loot)
                end
            end
        end

        return _getitem_animover(inst, ...)
    end
end)

--[[
AddStategraphPostInit("monkeyqueen", function(sg)
    local _getitem = sg.states["getitem"].events.animover.fn

    if _getitem ~= nil then

    end
end)
]]--