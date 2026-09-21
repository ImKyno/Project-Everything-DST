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
end)