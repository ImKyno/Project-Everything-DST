local _G            = GLOBAL
local require       = _G.require
local STRINGS       = _G.STRINGS
local ACTIONS       = _G.ACTIONS
local ActionHandler = _G.ActionHandler

AddComponentAction("SCENE", "spellbook", function(inst, doer, actions, right)
    if right and inst:HasTag("wagstaff_radio") and not inst:HasTag("wagstaff_radio_talking") then
        if doer.HUD ~= nil and doer.HUD:GetCurrentOpenSpellBook() == inst then
            table.insert(actions, ACTIONS.CLOSESPELLBOOK)

            return
        end

        if inst.replica.inventoryitem ~= nil then
            local spellbook = inst.components.spellbook

            if spellbook ~= nil and spellbook:CanBeUsedBy(doer) and doer.replica.inventory:GetActiveItem() == nil then
                table.insert(actions, ACTIONS.USESPELLBOOK)
            end
        end
    end
end)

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

ACTIONS.CASTAOE.stroverridefn = function(act, ...)
    if act.invobject.prefab == "houndstooth_blowpipe" then
        return STRINGS.NAMES.HOUNDSOOTH_BLOWPIPE_ULTIMATE
    end

    if act.invobject.prefab == "blowpipe_ruins" then
        return STRINGS.NAMES.BLOWPIPE_THULECITE_ULTIMATE
    end

    if act.invobject.prefab == "firestaff_upgraded" then
        return STRINGS.NAMES.CAST_ULTIMATE .." "..STRINGS.NAMES.FIRESTAFF_UPGRADED_ULTIMATE
    end

    if act.invobject.prefab == "icestaff_upgraded" then
        return STRINGS.NAMES.CAST_ULTIMATE .." "..STRINGS.NAMES.ICESTAFF_UPGRADED_ULTIMATE
    end
end

ACTIONS.USESPELLBOOK.stroverridefn = function(act, ...)
    local obj = act.invobject or act.target

    if obj ~= nil and obj.prefab == "wagstaff_radio" then
        return STRINGS.ACTIONS.USESPELLBOOK.WAGSTAFF_RADIO
    end
end

ACTIONS.CLOSESPELLBOOK.stroverridefn = function(act, ...)
    local obj = act.invobject or act.target

    if obj ~= nil and obj.prefab == "wagstaff_radio" then
        return STRINGS.ACTIONS.CLOSESPELLBOOK.WAGSTAFF_RADIO
    end
end