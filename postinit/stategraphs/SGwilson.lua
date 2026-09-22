local _G = GLOBAL

-- Case where we want to say something before casting our ultimate.
-- This also spawns a reticule in the target area as well.
AddStategraphPostInit("wilson", function(sg)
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
end)