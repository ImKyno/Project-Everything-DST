-- Edited from Forge Items Pack: https://steamcommunity.com/sharedfiles/filedetails/?id=3721006565
local function ShowProjectile(inst, self)
    self.delaytask = nil
    inst:Show()
end

local function CanHitTarget(inst, attacker, entity, oncanhit)
    return entity ~= nil and entity ~= attacker and entity.entity:IsValid() and entity.entity:IsVisible()
    and entity.components.health ~= nil and not entity.components.health:IsDead()
    and entity.components.combat ~= nil and attacker ~= nil and attacker.components.combat ~= nil
    and attacker.components.combat:CanTarget(entity) and entity.components.combat:CanBeAttacked(attacker)
    and (oncanhit == nil or oncanhit(inst, attacker, entity))
    and not attacker.components.combat:IsAlly(entity)
end

local BlowPipeProjectile = Class(function(self, inst)
    self.inst = inst

    self.owner = nil
    self.attacker = nil

    self.start = nil
    self.dest = nil

    self.hitdist = 1
    self.range = 10
    self.speed = 20

    self.explodes = false
    self.exploderadius = 3

    self.stimuli = nil

    self.onthrown = nil
    self.onhit = nil
    self.onmiss = nil
    self.oncanhit = nil

    self.launchoffset = nil
    self.delaytask = nil
end)

function BlowPipeProjectile:SetHitDist(distance)
    self.hitdist = distance
end

function BlowPipeProjectile:SetRange(range)
    self.range = range
end

function BlowPipeProjectile:SetSpeed(speed)
    self.speed = speed
end

function BlowPipeProjectile:SetExplodes(explodes)
    self.explodes = explodes == true
end

function BlowPipeProjectile:SetExplosionRadius(radius)
    self.exploderadius = radius
end

function BlowPipeProjectile:SetStimuli(stimuli)
    self.stimuli = stimuli
end

function BlowPipeProjectile:SetOnThrownFn(fn)
    self.onthrown = fn
end

function BlowPipeProjectile:SetOnHitFn(fn)
    self.onhit = fn
end

function BlowPipeProjectile:SetOnMissFn(fn)
    self.onmiss = fn
end

function BlowPipeProjectile:SetCanHitFn(fn)
    self.oncanhit = fn
end

function BlowPipeProjectile:SetLaunchOffset(offset)
    self.launchoffset = offset
end

function BlowPipeProjectile:RotateToTarget(targetpos)
    local direction = targetpos - self.inst:GetPosition()

    direction:Normalize()

    local angle = math.acos(direction:Dot(Vector3(1, 0, 0))) / DEGREES

    self.inst.Transform:SetRotation(angle)
    self.inst:FacePoint(targetpos)
end

function BlowPipeProjectile:Throw(owner, attacker, targetpos)
    self.owner = owner
    self.attacker = attacker

    self.start = owner:GetPosition()

    local dx = targetpos.x - self.start.x
    local dz = targetpos.z - self.start.z

    local distance_sq = dx * dx + dz * dz

    if distance_sq <= 0 then
        dx = 1
        dz = 0
    else
        local distance = math.sqrt(distance_sq)

        dx = dx / distance
        dz = dz / distance
    end

    self.dest = Vector3(self.start.x + dx * self.range, 0, self.start.z + dz * self.range)

    if attacker ~= nil and self.launchoffset ~= nil then
        local x, y, z = self.inst.Transform:GetWorldPosition()
        local facing_angle = attacker.Transform:GetRotation() * DEGREES

        local tx = x + self.launchoffset.x * math.cos(facing_angle)
        local ty = y + self.launchoffset.y
        local tz = z - self.launchoffset.x * math.sin(facing_angle)

        self.inst.Transform:SetPosition(tx, ty, tz)
    end

    self:RotateToTarget(self.dest)

    if attacker ~= nil and attacker:IsValid() then
        local x, y, z = self.inst.Transform:GetWorldPosition()

        local entities = TheSim:FindEntities(x, 0, z, 4, { "_combat", "_health" },
        { "INLIMBO", "notarget", "noattack", "flight", "invisible", "playerghost", "companion", "player", "wall" })

        local best_target = nil
        local best_distance = nil

        for _, entity in ipairs(entities) do
            if CanHitTarget(self.inst, attacker, entity, self.oncanhit) then
                local hit_radius = entity:GetPhysicsRadius(0) + self.hitdist
                local distance_sq = entity:GetDistanceSqToPoint(x, 0, z)

                if distance_sq < hit_radius * hit_radius then
                    local distance_from_edge = math.sqrt(distance_sq) - hit_radius

                    if best_distance == nil or distance_from_edge < best_distance then
                        best_target = entity
                        best_distance = distance_from_edge
                    end
                end
            end
        end

        if best_target ~= nil then
            self:Hit(best_target)

            return
        end
    end

    self.inst.Physics:SetMotorVel(self.speed, 0, 0)

    self.inst:StartUpdatingComponent(self)

    self.inst:PushEvent("onthrown", { thrower = attacker, })

    if self.onthrown ~= nil then
        self.onthrown(self.inst, owner, attacker, targetpos)
    end
end

function BlowPipeProjectile:Stop()
    self.inst:StopUpdatingComponent(self)

    self.target = nil
    self.attacker = nil
    self.owner = nil
end

function BlowPipeProjectile:Miss()
    if self.explodes then
        self:Explode()

        return
    end

    if self.onmiss ~= nil then
        self.onmiss(self.inst, self.owner, self.attacker)
    end

    self:Stop()
end

function BlowPipeProjectile:Hit(target)
    if self.explodes then
        self:Explode()

        return
    end

    self.inst.Physics:Stop()

    if self.attacker ~= nil and self.owner ~= nil and self.owner.components.weapon ~= nil then
        self.owner.components.weapon:DoUltAttack(self.attacker, target, nil, self.stimuli)
    end

    if self.onhit ~= nil then
        self.onhit(self.inst, self.owner, self.attacker, target)
    end

    self:Stop()
end

function BlowPipeProjectile:Explode(target)
    if self.exploded then
        return
    end

    self.exploded = true

    self.inst.Physics:Stop()

    local attacker = self.attacker
    local owner = self.owner
    local x, y, z = self.inst.Transform:GetWorldPosition()

    local entities = TheSim:FindEntities(x, y, z, self.exploderadius or 3, nil, { "player", "companion" })

    local hit_targets = {}

    for _, entity in ipairs(entities) do
        if entity ~= nil and entity.entity:IsValid() and entity.entity:IsVisible() and not OEIsEntityAlly(entity, attacker)
        and entity.components.health ~= nil and not entity.components.health:IsDead() and entity.components.combat ~= nil
        and attacker ~= nil and attacker.components.combat ~= nil and attacker.components.combat:IsValidTarget(entity) then
            hit_targets[entity] = true

            if owner ~= nil and owner.components.weapon ~= nil then
                owner.components.weapon:DoUltAttack(attacker, entity, nil, self.stimuli)
            end
        end
    end

    if self.onhit ~= nil then
        self.onhit(self.inst, owner, attacker, target, hit_targets)
    end

    if owner ~= nil and owner.components.weapon ~= nil then
        owner.components.weapon:SetIsUltAttacking(false)
    end

    self:Stop()
end

function BlowPipeProjectile:OnUpdate(dt)
    local projectile_pos = self.inst:GetPosition()

    local x, y, z = projectile_pos:Get()

    local entities = TheSim:FindEntities(x, y, z, 3, nil, { "player", "companion" })
    local best_target = nil
    local best_distance = nil

    for _, entity in ipairs(entities) do
        if CanHitTarget(self.inst, self.attacker, entity, self.oncanhit) and not OEIsEntityAlly(entity, self.attacker) then
            local hit_radius = entity:GetPhysicsRadius(0) + self.hitdist
            local distance_sq = distsq(projectile_pos, entity:GetPosition())

            if distance_sq < hit_radius * hit_radius then
                local distance_from_edge = math.sqrt(distance_sq) - hit_radius

                if best_distance == nil or distance_from_edge < best_distance then
                    best_target = entity
                    best_distance = distance_from_edge
                end
            end
        end
    end

    if best_target ~= nil then
        self:Hit(best_target)
        return
    end

    if self.range ~= nil and distsq(self.start, projectile_pos) >= self.range * self.range then
        self.inst.Transform:SetPosition(self.dest.x, self.dest.y, self.dest.z)

        self:Miss()

        return
    end
end

function BlowPipeProjectile:DelayVisibility(delay)
    if self.delaytask ~= nil then
        self.delaytask:Cancel()
    end

    self.inst:Hide()

    self.delaytask = self.inst:DoTaskInTime(delay, ShowProjectile, self)
end

return BlowPipeProjectile