local _G            = GLOBAL
local require       = _G.require
local STRINGS       = _G.STRINGS
local ACTIONS       = _G.ACTIONS
local ActionHandler = _G.ActionHandler
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

-- Willow can use her Lighter to stop Bleeding and Hemorrhage.
local function OnCanCauterize(inst, doer, target)
    return inst.prefab == "lighter" and doer.prefab == "willow"
    and target.isbleeding ~= nil and target.isbleeding:value()
end

local function OnShowFireOver(target)
    if target.components.health ~= nil then
        target.components.health:DoFireDamage(0)

        -- Willow is immune to fire, so her effect would be barely visible.
        if target.components.health.takingfiredamagelow then
            target.components.health.takingfiredamagelow = nil
            target:PushEvent("changefiredamage", { low = false })
        end
    end
end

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

AddComponentAction("EQUIPPED", "lighter", function(inst, doer, target, actions, right)
    if right and OnCanCauterize(inst, doer, target) then
        table.insert(actions, ACTIONS.CAUTERIZE)
    end
end)

AddComponentAction("USEITEM", "lighter", function(inst, doer, target, actions, right)
    if OnCanCauterize(inst, doer, target) then
        table.insert(actions, ACTIONS.CAUTERIZE)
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
-------------------------------------------------------------------------------------------------------------------------------
AddAction("SHADOWBOTDASH", STRINGS.ACTIONS.SHADOWBOTDASH, function(act)
    local pt = act:GetActionPoint()
    local doer = act.doer

    if pt then
        if doer:HasTag("shadowbot") then
            if doer.shadowbot_dash_cooldown ~= nil then
                return false
            end

            if not _G.OEWX78CanShadowbotDash(doer) then
                return false
            end
        end

        doer:ForceFacePoint(pt)

        return true
    end

    return false
end)

ACTIONS.SHADOWBOTDASH.distance = math.huge
ACTIONS.SHADOWBOTDASH.mount_valid = true
ACTIONS.SHADOWBOTDASH.invalid_hold_action = true
-------------------------------------------------------------------------------------------------------------------------------
AddAction("CAUTERIZE", STRINGS.ACTIONS.CAUTERIZE, function(act)
    local doer = act.doer
    local target = act.target or doer

    if doer == nil or target == nil or not target:IsValid() or target.components.health == nil or target.components.health:IsDead() then
        return false
    end

    if not OEDebuffsDefs.Bleeding_IsBleeding(target) and not OEDebuffsDefs.Hemorrhage_IsHemorrhaging(target) then
        return false
    end

    OEDebuffsDefs.Bleeding_Cure(target)

    local fx = _G.SpawnPrefab("cauterize_fx")

    if fx ~= nil then
        fx.entity:SetParent(target.entity)
    end

    OnShowFireOver(target)

    local health = target.components.health

    if health ~= nil and not health:IsDead() then
        health:DoDelta(-math.max(0, math.min(TUNING.OE_DEBUFFS.HEMORRHAGE.CAUTERIZE_DAMAGE, health.currenthealth - 1)), nil, "lighter")
    end

    local lighter = act.invobject

    if lighter ~= nil and lighter:IsValid() and lighter.components.fueled ~= nil then
        lighter.components.fueled:DoDelta(-lighter.components.fueled.maxfuel * TUNING.OE_DEBUFFS.HEMORRHAGE.CAUTERIZE_FUEL_COST, doer)
    end

    if target.components.talker ~= nil then
        target.components.talker:Say(target == doer and _G.GetString(doer, "ANNOUNCE_CAUTERIZE", "SELF")
        or _G.GetString(target, "ANNOUNCE_CAUTERIZED"))
    end

    return true
end)

ACTIONS.CAUTERIZE.priority = 3
ACTIONS.CAUTERIZE.mount_valid = true
-------------------------------------------------------------------------------------------------------------------------------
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
    local prefab = act.invobject.prefab
    local ultimate = STRINGS.NAMES[string.upper(prefab).."_ULTIMATE"]

    if ultimate ~= nil and act.invobject:HasTag("weaponultimate") then
        return ultimate
    end

    if act.invobject.prefab == "firestaff_upgraded" then
        return STRINGS.NAMES.CAST_ULTIMATE.." "..STRINGS.NAMES.FIRESTAFF_UPGRADED_ULTIMATE
    end

    if act.invobject.prefab == "icestaff_upgraded" then
        return STRINGS.NAMES.CAST_ULTIMATE.." "..STRINGS.NAMES.ICESTAFF_UPGRADED_ULTIMATE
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