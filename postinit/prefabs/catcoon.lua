local _G = GLOBAL

local function CatcoonPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.trader ~= nil then
        local _test = inst.components.trader.test

        inst.components.trader:SetAcceptTest(function(inst, item, giver, ...)
            if item ~= nil and TUNING.OE_MISC.CATCOON.ACCESSORY_REWARDS[item.prefab] ~= nil then
                return true
            end

            return _test ~= nil and _test(inst, item, giver, ...) or false
        end)

        local _onaccept = inst.components.trader.onaccept

        inst.components.trader.onaccept = function(inst, giver, item, ...)
            if item ~= nil then
                local reward = TUNING.OE_MISC.CATCOON.ACCESSORY_REWARDS[item.prefab]

                if reward ~= nil then
                    inst._accessory_reward = reward

                    item:Remove()

                    if giver then
                        giver:PushEvent("makefriend") -- Don't become a follower through this interaction.

                        inst:FacePoint(giver.Transform:GetWorldPosition())
                        inst.sg:GoToState("pawground_accessory")
                    end

                    return
                end
            end

            if _onaccept ~= nil then
                _onaccept(inst, giver, item, ...)
            end
        end
    end
end

AddPrefabPostInit("catcoon", CatcoonPostInit)