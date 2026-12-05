-- FUCK. MY. LIFE. This component is a variant of blowpipeprojectile for items... WELL, WITHOUT PROJECTILES HAHAHAHA!
local function IsTrainingDummy(target)
    return target:HasTag("equipmentmodel") and target.components.combat ~= nil
end

local function CanHitTarget(inst, attacker, target)
    if target == nil or target == attacker or not target.entity:IsValid() or not target.entity:IsVisible()
    or target.components.health == nil or target.components.health:IsDead()
    or attacker == nil or attacker.components.combat == nil then
        return false
    end

    -- I hit walls? Yes...?
    -- if target:HasTag("wall") or target:HasTag("structure") and not training_dummy then
    if target:HasTag("structure") and not IsTrainingDummy(target) then
        return false
    end

    if not IsTrainingDummy(target) and attacker.components.combat:IsAlly(target) then
        return false
    end

    if IsTrainingDummy(target) then
        return true
    end

    local combat = target.components.combat

    return combat ~= nil and attacker.components.combat:CanTarget(target) and combat:CanBeAttacked(attacker)
end

local function FindTarget(inst, attacker, position, radius, hitdist)
    local x, y, z = position:Get()

    local CANT_TAGS = { "INLIMBO", "flight", "invisible", "playerghost", "player", "companion" }
    local entities = TheSim:FindEntities(x, y, z, radius, nil, CANT_TAGS)

    local best_target = nil
    local best_distance = nil

    for _, entity in ipairs(entities) do
        if CanHitTarget(inst, attacker, entity) then
            local hit_radius = entity:GetPhysicsRadius(0) + hitdist
            local distance_sq = distsq(position, entity:GetPosition())

            if distance_sq < hit_radius * hit_radius then
                local distance_from_edge = math.sqrt(distance_sq) - hit_radius

                if best_distance == nil or distance_from_edge < best_distance then
                    best_target = entity
                    best_distance = distance_from_edge
                end
            end
        end
    end

    return best_target
end

local ThrowableProjectile = Class(function(self, inst)
    self.inst = inst

    self.owner = nil
    self.attacker = nil

    self.start = nil
    self.dest = nil

    self.flightdistance = nil
    self.hitdist = 1.5

    self.range = 6.5
    self.speed = 25
    self.stimuli = "strong"

    self.onhit = nil
    self.onmiss = nil

    self.active = false
end)

function ThrowableProjectile:SetHitDist(distance)
    self.hitdist = distance
end

function ThrowableProjectile:SetRange(range)
    self.range = range
end

function ThrowableProjectile:SetSpeed(speed)
    self.speed = speed
end

function ThrowableProjectile:SetStimuli(stimuli)
    self.stimuli = stimuli
end

function ThrowableProjectile:SetOnHitFn(fn)
    self.onhit = fn
end

function ThrowableProjectile:SetOnMissFn(fn)
    self.onmiss = fn
end

function ThrowableProjectile:RotateToTarget(targetpos)
    local direction = targetpos - self.inst:GetPosition()

    direction:Normalize()

    local angle = math.acos(direction:Dot(Vector3(1, 0, 0))) / DEGREES

    self.inst.Transform:SetRotation(angle)
    self.inst:FacePoint(targetpos)
end

function ThrowableProjectile:Throw(owner, attacker, targetpos)
    self.owner = owner
    self.attacker = attacker

    self.start = self.inst:GetPosition()

    local dx = targetpos.x - self.start.x
    local dz = targetpos.z - self.start.z

    local distance = math.sqrt(dx * dx + dz * dz)

    if distance > 0 then
        local flightdistance = math.min(distance, self.range)

        dx = dx / distance
        dz = dz / distance

        self.dest = Vector3(self.start.x + dx * flightdistance, 0, self.start.z + dz * flightdistance)
        self.flightdistance = flightdistance
    else
        self.dest = self.start
        self.flightdistance = 0
    end

    self.active = true

    if distance <= 0 then
        local target = FindTarget(self.inst, attacker, self.start, 4, self.hitdist)

        if target ~= nil then
            self:Hit(target)
        else
            self:Miss()
        end

        return
    end

    self:RotateToTarget(self.dest)

    self.inst.Physics:SetMotorVel(self.speed, 0, 0)

    self.inst:StartUpdatingComponent(self)

    self.inst:PushEvent("onthrown", { thrower = attacker })
end

function ThrowableProjectile:Stop()
    self.inst:StopUpdatingComponent(self)

    self.owner = nil
    self.attacker = nil

    self.active = false
end

function ThrowableProjectile:Miss()
    if not self.active then
        return
    end

    self.active = false

    if self.onmiss ~= nil then
        self.onmiss(self.inst, self.owner, self.attacker)
    end

    self:Stop()
end

function ThrowableProjectile:Hit(target)
    if not self.active then
        return
    end

    self.active = false

    self.inst.Physics:Stop()

    local attacker = self.attacker
    local weapon = self.owner ~= nil and self.owner.components.weapon or nil

    if attacker ~= nil and attacker.components.combat ~= nil and weapon ~= nil then
        weapon:SetIsUltAttacking(true)

        local damage, spdamage = attacker.components.combat:CalcDamage(target, self.owner, 1)

        if target.components.combat ~= nil then
            target.components.combat:GetAttacked(attacker, damage, self.owner, self.stimuli, spdamage)
        else
            target.components.health:DoDelta(-damage, false, self.owner.prefab, false, attacker)
        end

        weapon:SetIsUltAttacking(false)

        if weapon.onattack ~= nil then
            weapon.onattack(self.owner, attacker, target)
        end

        if self.owner.components.finiteuses ~= nil then
            self.owner.components.finiteuses:Use()
        end

        attacker:PushEvent("onhitother", { target = target, weapon = self.owner, stimuli = self.stimuli })

        if target.components.combat ~= nil and target:IsValid() and not target.components.health:IsDead() then
            if target.components.combat.GiveUp ~= nil then
                target.components.combat:GiveUp()
            end

            -- TAUNTS!!!
            if target.components.combat.SetTarget ~= nil then
                target.components.combat:SetTarget(attacker)
            end
        end
    end

    if self.onhit ~= nil then
        self.onhit(self.inst, self.owner, attacker, target)
    end

    self:Stop()
end

function ThrowableProjectile:OnUpdate()
    if not self.active then
        return
    end

    local position = self.inst:GetPosition()
    local target = FindTarget(self.inst, self.attacker, position, 3, self.hitdist)

    if target ~= nil then
        self:Hit(target)

        return
    end

    if distsq(self.start, position) >= self.flightdistance * self.flightdistance then
        self.inst.Transform:SetPosition(self.dest:Get())

        target = FindTarget(self.inst, self.attacker, self.dest, 3, self.hitdist)

        if target ~= nil then
            self:Hit(target)
        else
            self:Miss()
        end
    end
end

return ThrowableProjectile