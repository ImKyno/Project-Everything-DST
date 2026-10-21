local _G         = GLOBAL
local ACTIONS    = _G.ACTIONS
local require    = _G.require
local WX78Common = require("prefabs/wx78_common")

require("stategraphs/commonstates")

local function GetWX78SpinState(inst, target)
    if target ~= nil and target.components.pickable ~= nil and inst.GetModuleTypeCount and inst:GetModuleTypeCount("spin") > 0
    and not target.components.pickable.quickpick then
        local item = inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HANDS)

        if WX78Common.CanSpinUsingItem(item) then
            return not inst.sg:HasStateTag("prespin")
            and (inst.sg:HasStateTag("spinning") and "wx_spin" or "wx_spin_start") or nil
        end
    end
end

local function IsHasted(inst)
    local item = inst.replica.inventory ~= nil
    and inst.replica.inventory:GetEquippedItem(_G.EQUIPSLOTS.PLAYERACCESSORY) or nil

    if item ~= nil and item:HasTag("hastesource") then
        return true
    end

    return false
end

-- Case where we want to say something before casting our ultimate.
-- This also spawns a reticule in the target area as well.
local function UltimateStategraphPostInit(sg)
    local _castspell = sg.states["castspell"]
    local _castspell_onenter = _castspell.onenter

    _castspell.onenter = function(inst, ...)
        local item = inst.components.inventory ~= nil and inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HANDS) or nil

        if item ~= nil and item:HasTag("weaponreticulespawner") then
            local cooldown = item.ult_cooldown + TUNING.OE_MISC.ULT_ANNOUNCEMENT_COOLDOWN or 0
            inst:PushEvent("oncastultimate", { cooldown = cooldown, item = item })

            local buffaction = inst:GetBufferedAction()

            if buffaction ~= nil then
                local targetpos = buffaction:GetActionPoint()

                if targetpos ~= nil then
                    local reticule = _G.SpawnPrefab(item.ult_reticule_prefab)

                    if reticule ~= nil then
                        reticule.Transform:SetPosition(targetpos.x, 0, targetpos.z)

                        inst.sg.statemem.ultreticule = reticule

                        reticule:DoTaskInTime(2, function(reticule)
                            if reticule:IsValid() then
                                if reticule.KillFX ~= nil then
                                    reticule:KillFX()
                                else
                                    reticule:Remove()
                                end
                            end
                        end)
                    end
                end
            end
        end

        return _castspell_onenter(inst, ...)
    end
end

local function AbacusStategraphPostInit(sg)
    local _attack = sg.states["attack"]
    local _attack_onenter = _attack.onenter

    _attack.onenter = function(inst, ...)
        local item = inst.components.inventory ~= nil and inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HANDS) or nil

        if item ~= nil and item:HasTag("abacus") then
            if inst.components.combat ~= nil and inst.components.combat:InCooldown() then
                inst.sg:RemoveStateTag("abouttoattack")
                inst:ClearBufferedAction()
                inst.sg:GoToState("idle", true)

                return
            end

            if inst.sg.laststate == inst.sg.currentstate then
                inst.sg.statemem.chained = true
            end

            local buffaction = inst:GetBufferedAction()
            local target = buffaction ~= nil and buffaction.target or nil

            if inst.components.combat ~= nil then
                inst.components.combat:SetTarget(target)
                inst.components.combat:StartAttack()
                inst.components.locomotor:Stop()

                local cooldown = inst.components.combat.min_attack_period

                inst.AnimState:PlayAnimation("attack_book")
                inst.sg.statemem.isbook = true

                inst.SoundEmitter:PlaySound("dontstarve/wilson/attack_whoosh", nil, nil, true)

                cooldown = math.max(cooldown, 19 * _G.FRAMES)

                inst.sg:SetTimeout(cooldown)

                if target ~= nil then
                    inst.components.combat:BattleCry()

                    if target:IsValid() then
                        inst:FacePoint(target:GetPosition())
                        inst.sg.statemem.attacktarget = target
                        inst.sg.statemem.retarget = target
                    end
                end

                return
            end
        end

        _attack_onenter(inst, ...)
    end
end

local function OrangeRingStategraphPostInit(sg)
    local _pickhandler       = sg.actionhandlers[ACTIONS.PICK].deststate
    local _harvesthandler    = sg.actionhandlers[ACTIONS.HARVEST].deststate
    local _buildhandler      = sg.actionhandlers[ACTIONS.BUILD].deststate
    local _dismantlehandler  = sg.actionhandlers[ACTIONS.DISMANTLE].deststate
    local _takeitemhandler   = sg.actionhandlers[ACTIONS.TAKEITEM].deststate
    local _takesinglehandler = sg.actionhandlers[ACTIONS.TAKESINGLEITEM].deststate

    sg.actionhandlers[ACTIONS.PICK].deststate = function(inst, action, ...)
        if IsHasted(inst) then
            if spinstate ~= nil then
                return spinstate
            end

            return "doshortaction"
        end

        return _pickhandler(inst, action, ...)
    end

    sg.actionhandlers[ACTIONS.HARVEST].deststate = function(inst, action, ...)
        local target = action.target or action.invobject

        if IsHasted(inst) then
            return "doshortaction"
        end

        return _harvesthandler(inst, action, ...)
    end

    sg.actionhandlers[ACTIONS.BUILD].deststate = function(inst, action, ...)
        local target = action.target or action.invobject
        local recipe = _G.GetValidRecipe(action.recipe)

    if recipe ~= nil and not TUNING.OE_STATEGRAPH_ACTIONS_BLACKLIST[recipe.sg_state] and IsHasted(inst) then
            return "domediumaction" -- doshortaction is too fast, ruins the mood.
        end

        return _buildhandler(inst, action, ...)
    end

    sg.actionhandlers[ACTIONS.DISMANTLE].deststate = function(inst, action, ...)
        local target = action.target or action.invobject

        if IsHasted(inst) then
            return "doshortaction"
        end

        return _dismantlehandler(inst, action, ...)
    end

    sg.actionhandlers[ACTIONS.TAKEITEM].deststate = function(inst, action, ...)
        local target = action.target or action.invobject

        if IsHasted(inst) then
            return "doshortaction"
        end

        return _takeitemhandler(inst, action, ...)
    end

    sg.actionhandlers[ACTIONS.TAKESINGLEITEM].deststate = function(inst, action, ...)
        local target = action.target or action.invobject

        if IsHasted(inst) then
            return "doshortaction"
        end

        return _takesinglehandler(inst, action, ...)
    end
end

local function AttackSpeedStategraphPostInit(sg)
    local slots = { _G.EQUIPSLOTS.HANDS, _G.EQUIPSLOTS.BODY, _G.EQUIPSLOTS.HEAD }

    for _, statename in ipairs(TUNING.OE_STATEGRAPH_ATTACKS_WHITELIST) do
        local state = sg.states[statename]

        if state ~= nil and state.onenter ~= nil then
            local _onenter = state.onenter

            state.onenter = function(inst, ...)
                local item

                if inst.components.inventory ~= nil then
                    for _, slot in ipairs(slots) do
                        local equipped = inst.components.inventory:GetEquippedItem(slot)

                        if equipped ~= nil and equipped:HasTag("attackspeedsource") and equipped.attackspeedsource_mult ~= nil then
                            item = equipped
                            break
                        end
                    end
                end

                if item == nil then
                    return _onenter(inst, ...)
                end

                local mult = item.attackspeedsource_mult
                local _SetTimeout = inst.sg.SetTimeout

                inst.sg.SetTimeout = function(sgself, timeout)
                    _SetTimeout(sgself, timeout * mult)
                end

                _onenter(inst, ...)

                inst.sg.SetTimeout = _SetTimeout
            end
        end
    end
end

AddStategraphPostInit("wilson", UltimateStategraphPostInit)
AddStategraphPostInit("wilson", AbacusStategraphPostInit)
AddStategraphPostInit("wilson", OrangeRingStategraphPostInit)
AddStategraphPostInit("wilson", AttackSpeedStategraphPostInit)