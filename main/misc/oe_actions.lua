local _G              = GLOBAL
local require         = _G.require
local ACTIONS         = _G.ACTIONS
local ActionHandler   = _G.ActionHandler

--[[
AddComponentAction("POINT", "aoespell", function(inst, doer, pos, actions, right, target)
    if right and inst.components.aoespell ~= nil and inst.components.aoespell.cancastfn ~= nil then
        local cancast = inst.components.aoespell.cancastfn(inst, doer, pos)

        if not cancast then
            for i, action in ipairs(actions) do
                if action == ACTIONS.CASTAOE then
                    actions[i] = nil
                end
            end
        end
    end
end)
]]--

AddComponentAction("POINT", "aoespell", function(inst, doer, pos, actions, right, target)
    if right and inst:HasTag("weaponreticulespawner") then
        local aoetargeting = inst.components.aoetargeting

        if aoetargeting ~= nil and aoetargeting.reticule ~= nil and aoetargeting.reticule.validfn ~= nil then
            local valid = aoetargeting.reticule.validfn(inst, aoetargeting.reticule, pos)

            if not valid then
                _G.RemoveByValue(actions, ACTIONS.CASTAOE)
            end
        end
    end
end)

local _CASTAOEfn = ACTIONS.CASTAOE.fn
ACTIONS.CASTAOE.fn = function(act, ...)
    local act_pos = act:GetActionPoint()

    if act.invobject ~= nil and act.invobject.components.aoespell ~= nil then
        local aoespell = act.invobject.components.aoespell

        if aoespell.cancastfn ~= nil then
            local cancast, reason = aoespell.cancastfn(aoespell.inst, act.doer, act_pos)

            if not cancast then
                return false, reason
            end
        end
    end

    return _CASTAOEfn(act, ...)
end

ACTIONS.CASTAOE.stroverridefn = function(act)
    if act.invobject.prefab == "houndstooth_blowpipe" then
        return _G.STRINGS.NAMES.OE_HOUNDSOOTH_BLOWPIPE_ULTIMATE
    end

    if act.invobject.prefab == "oe_blowpipe_ruins" then
        return _G.STRINGS.NAMES.OE_BLOWPIPE_THULECITE_ULTIMATE
    end

    if act.invobject.prefab == "oe_firestaff_upgraded" then
        return _G.STRINGS.NAMES.OE_CAST_ULTIMATE .." ".._G.STRINGS.NAMES.OE_FIRESTAFF_UPGRADED_ULTIMATE
    end

    if act.invobject.prefab == "oe_icestaff_upgraded" then
        return _G.STRINGS.NAMES.OE_CAST_ULTIMATE .." ".._G.STRINGS.NAMES.OE_ICESTAFF_UPGRADED_ULTIMATE
    end
end