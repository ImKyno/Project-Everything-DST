local easing = require("easing")

local assets =
{
    Asset("ANIM", "anim/wagdrone_flying.zip"),
}

local prefabs =
{
    "wagdroneally_projectile",
}

local PATHCAPS =
{
    allowocean = true,
    ignorecreep = true,
    ignorewalls = true,
}

local TARGET_MAX_DISTANCE = 20
local FOLLOW_UPDATE_PERIOD = 0.05
local FOLLOW_DISTANCE = 3
local ATTACK_DISTANCE = 1

local function Target_OnUpdateFlicker(fx, dt)
    if dt > 0 then
        fx.flicker = (fx.flicker + 1) % 5

        if fx.flicker == 0 then
            fx.AnimState:SetMultColour(1, 1, 1, 0.2)
        elseif fx.flicker == 2 then
            fx.AnimState:SetMultColour(1, 1, 1, 0.3)
        end
    end
end

local function CreateTargetingFx()
    local fx = CreateEntity()

    fx:AddTag("FX")
    fx:AddTag("NOCLICK")

    fx.entity:SetCanSleep(TheWorld.ismastersim)
    fx.persists = false

    fx.entity:AddTransform()
    fx.entity:AddAnimState()
    fx.entity:AddSoundEmitter()

    fx.AnimState:SetBuild("wagdrone_projectile")
    fx.AnimState:SetBank("wagdrone_projectile")
    fx.AnimState:PlayAnimation("marker_pre")
    fx.AnimState:PushAnimation("marker_loop")

    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    fx.AnimState:SetLayer(LAYER_BACKGROUND)
    fx.AnimState:SetSortOrder(3)
    fx.AnimState:SetLightOverride(1)
    fx.AnimState:SetMultColour(1, 1, 1, 0.3)

    fx:AddComponent("updatelooper")
    fx.components.updatelooper:AddOnUpdateFn(Target_OnUpdateFlicker)

    fx.flicker = 0

    return fx
end

local function Target_SyncMarkerAnim(inst, fx)
    if inst.AnimState:IsCurrentAnimation("atk_pre") then
        local frame = inst.AnimState:GetCurrentAnimationFrame()
        local prelen = fx.AnimState:GetCurrentAnimationNumFrames()

        if frame < prelen then
            fx.AnimState:SetFrame(frame)
        else
            fx.AnimState:PlayAnimation("marker_loop", true)
            fx.AnimState:SetFrame(frame - prelen)
        end

        return true
    end

    return false
end

local function Target_OnPostUpdate(fx)
    if fx.parent == nil or not fx.parent:IsValid() then
        fx:Remove()
        return
    end

    local x, y, z = fx.parent.Transform:GetWorldPosition()

    fx.Transform:SetPosition(0, -y, 0)

    if fx.syncanim then
        fx.syncanim = false

        if not Target_SyncMarkerAnim(fx.parent, fx) then
            fx.AnimState:PlayAnimation("marker_loop", true)
            fx.AnimState:SetFrame(math.random(fx.AnimState:GetCurrentAnimationNumFrames()) - 1)
        end
    end
end

local function Target_OnUpdateCancel(fx, dt)
    local duration = 0.2

    fx.t = fx.t + dt

    if fx.t < duration then
        local a = easing.outQuad(fx.t, 1, -1, duration)
        fx.AnimState:SetMultColour(1, 1, 1, a)
    else
        fx:Remove()
    end
end

local function OnTargetingDirty(inst)
    local fx = inst._targeting_fx
    local state = inst.targeting:value()

    if state == 2 then
        if fx == nil then
            fx = CreateTargetingFx()

            fx.entity:SetParent(inst.entity)
            fx.parent = inst

            inst._targeting_fx = fx

            fx.syncanim = not (TheWorld.ismastersim or Target_SyncMarkerAnim(inst, fx))
            fx.components.updatelooper:AddPostUpdateFn(Target_OnPostUpdate)

            Target_OnPostUpdate(fx)

            fx.SoundEmitter:PlaySound("rifts5/wagdrone_flying/electro_ball_aim_LP", "loop")
        end
    elseif fx then
        inst._targeting_fx = nil

        local x, y, z = fx.Transform:GetWorldPosition()

        fx.entity:SetParent(nil)
        fx.Transform:SetPosition(x, 0, z)

        if fx:IsAsleep() then
            fx:Remove()
        else
            fx.OnEntitySleep = fx.Remove
            fx.parent = nil

            fx.components.updatelooper:RemovePostUpdateFn(Target_OnPostUpdate)

            fx.SoundEmitter:KillSound("loop")

            if state == 1 then
                fx.AnimState:PlayAnimation("marker_pst")
                fx:ListenForEvent("animover", fx.Remove)
            else
                fx.t = 0
                fx.components.updatelooper:AddOnUpdateFn(Target_OnUpdateCancel)
            end
        end
    end
end

local function ShowTargeting(inst, show, commit)
    local current = inst.targeting:value()

    if (show ~= false) ~= (current == 2) then
        inst.targeting:set((show and 2) or (commit and 1) or 0)

        if not TheNet:IsDedicated() then
            OnTargetingDirty(inst)
        end
    end
end

local function IsValidTarget(target, leader)
    if target == nil or not target:IsValid() then
        return false
    end

    if target.components.health ~= nil then
        return not target.components.health:IsDead()
    end

    return target.components.combat ~= nil
end

local function GetLeader(inst)
    if inst.components.follower ~= nil then
        local leader = inst.components.follower:GetLeader()

        if leader ~= nil and leader:IsValid() then
            return leader
        end
    end

    return nil
end

local function GetLeaderTarget(inst, leader)
    if leader == nil then
        return nil
    end

    if leader ~= nil and leader.components.combat ~= nil then
        local target = leader.components.combat.target

        if IsValidTarget(target, leader) then
            return target
        end
    end

    return nil
end

local function IsLeaderTooFarFromTarget(leader, target)
    if leader == nil or not leader:IsValid() or target == nil or not target:IsValid() then
        return true
    end

    local x, y, z = leader.Transform:GetWorldPosition()
    local tx, ty, tz = target.Transform:GetWorldPosition()

    if tx == nil or tz == nil then
        return true
    end

    local dx = tx - x
    local dz = tz - z

    return dx * dx + dz * dz > TARGET_MAX_DISTANCE * TARGET_MAX_DISTANCE
end

local function StopMoving(inst)
    if inst.components.locomotor ~= nil then
        inst.components.locomotor:Stop()
    end
end

local function MoveToTarget(inst, target)
    if target == nil then
        return
    end

    local x, y, z = target.Transform:GetWorldPosition()

    if inst.components.locomotor ~= nil then
        inst.components.locomotor:GoToPoint(Vector3(x, 0, z), nil, true)
    end
end

local function MoveToLeader(inst, leader)
    if leader == nil then
        return
    end

    local x, y, z = leader.Transform:GetWorldPosition()
    local dx, dz = 0, 0

    local ix, iy, iz = inst.Transform:GetWorldPosition()

    dx = ix - x
    dz = iz - z

    local dist_sq = dx * dx + dz * dz

    if dist_sq > 0.01 then
        local dist = math.sqrt(dist_sq)

        dx = dx / dist
        dz = dz / dist
    else
        dx = 1
        dz = 0
    end

    local target_x = x + dx * FOLLOW_DISTANCE
    local target_z = z + dz * FOLLOW_DISTANCE

    if inst.components.locomotor ~= nil then
        inst.components.locomotor:GoToPoint(Vector3(target_x, 0, target_z), nil, true)
    end
end

local function UpdateDrone(inst)
    if inst.components.combat ~= nil then
        local leader = GetLeader(inst)

        if leader == nil then
            StopMoving(inst)

            inst._attacktarget = nil
            inst.components.combat:SetTarget(nil)

            return
        end

        local leader_target = GetLeaderTarget(inst, leader)

        if inst._attacktarget ~= nil then
            if not IsValidTarget(inst._attacktarget, leader) then
                inst._attacktarget = nil
                inst.components.combat:SetTarget(nil)

                MoveToLeader(inst, leader)

                return
            end

            if IsLeaderTooFarFromTarget(leader, inst._attacktarget) then
                inst._attacktarget = nil
                inst.components.combat:SetTarget(nil)

                MoveToLeader(inst, leader)

                return
            end
        end

        if leader_target ~= nil and leader_target ~= inst._attacktarget then
            inst._attacktarget = leader_target
            inst.components.combat:SetTarget(leader_target)
        end

        if inst._attacktarget == nil then
            inst.components.combat:SetTarget(nil)

            MoveToLeader(inst, leader)

            return
        end

        local target = inst._attacktarget

        if not IsValidTarget(target, leader) then
            inst._attacktarget = nil
            inst.components.combat:SetTarget(nil)

            MoveToLeader(inst, leader)

            return
        end

        local x, y, z = inst.Transform:GetWorldPosition()
        local tx, ty, tz = target.Transform:GetWorldPosition()

        if tx == nil or tz == nil then
            inst._attacktarget = nil
            inst.components.combat:SetTarget(nil)

            MoveToLeader(inst, leader)

            return
        end

        local dx = tx - x
        local dz = tz - z

        local dist_sq = dx * dx + dz * dz

        if dist_sq > ATTACK_DISTANCE * ATTACK_DISTANCE then
            MoveToTarget(inst, target)

            return
        end

        StopMoving(inst)

        if inst._attackcooldown == nil or GetTime() >= inst._attackcooldown then
            inst:PushEvent("doattack")
        end
    end
end

local function SetLedEnabled(inst, enable)
    if enable then
        inst.AnimState:Show("LIGHT_ON")
    else
        inst.AnimState:Hide("LIGHT_ON")
    end
end

local function OnRemoveFromEntity(inst)
    if inst._targeting_fx ~= nil then
        inst._targeting_fx:Remove()
        inst._targeting_fx = nil
    end

    if inst._projectile ~= nil then
        inst._projectile:Remove()
        inst._projectile = nil
    end

    if not (inst.sg:HasStateTag("death") or inst.sg:HasStateTag("busy")) then
        inst.sg:GoToState("turnoff")
    else
        inst.sg:GoToState("death")
    end
end

local function GetStatus(inst, viewer)
    return (inst:HasTag("companion") and "FRIENDLY") or nil
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetRadius(0.5)
    inst.Light:SetIntensity(0.8)
    inst.Light:SetFalloff(0.5)
    inst.Light:SetColour(255/255, 255/255, 236/255)
    inst.Light:Enable(false)

    MakeFlyingCharacterPhysics(inst, 50, 0.4)

    inst.AnimState:SetBuild("wagdrone_flying")
    inst.AnimState:SetBank("wagdrone_flying")
    inst.AnimState:OverrideSymbol("bolt_c", "wagdrone_projectile", "bolt_c")

    inst.AnimState:SetSymbolBloom("bolt_c")
    inst.AnimState:SetSymbolLightOverride("bolt_c", 1)
    inst.AnimState:SetSymbolLightOverride("fx_ray", 1)
    inst.AnimState:SetSymbolLightOverride("light_yellow_on", 0.5)
    inst.AnimState:SetSymbolBloom("light_yellow_on")
    inst.AnimState:Hide("LIGHT_ON")

    inst:AddTag("mech")
    inst:AddTag("flying")
    inst:AddTag("soulless")
    inst:AddTag("lunar_aligned")
    inst:AddTag("companion")
    inst:AddTag("notarget")

    inst.scrapbook_proxy = "accessory_wagdroneally"

    inst.targeting = net_tinybyte(inst.GUID, "wagdroneally.targeting", "targetingdirty")

    inst:SetPrefabNameOverride("wagdrone_flying")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:ListenForEvent("targetingdirty", OnTargetingDirty)

        return inst
    end

    inst.persists = false

    inst._targeting_fx = nil
    inst._projectile = nil
    inst._attacktarget = nil

    inst:AddComponent("follower")
    inst:AddComponent("entitytracker")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.DAMAGE)
    inst.components.combat.ignorehitrange = true

    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.WALKSPEED
    inst.components.locomotor.runspeed = TUNING.OE_ACCESSORIES.WAGDRONEALLY.FOLLOWER.RUNSPEED
    inst.components.locomotor:SetExternalSpeedMultiplier(inst, "run_start", 0)
    inst.components.locomotor:EnableGroundSpeedMultiplier(false)
    inst.components.locomotor:SetTriggersCreep(false)
    inst.components.locomotor.pathcaps = PATHCAPS
    inst.components.locomotor.directdrive = true

    inst._followtask = inst:DoPeriodicTask(FOLLOW_UPDATE_PERIOD, UpdateDrone)

    inst.ShowTargeting = ShowTargeting
    inst.SetLedEnabled = SetLedEnabled

    inst:SetStateGraph("SGwagdroneally")

    inst:ListenForEvent("onremove", OnRemoveFromEntity)

    return inst
end

return Prefab("wagdroneally", fn, assets, prefabs)