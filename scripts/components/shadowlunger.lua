local MAX_ACTIVE = TUNING.OE_SHADOWLUNGER.MAX_ACTIVE

local function IsTargetDead(ent)
    return ent.components.health ~= nil and ent.components.health:IsDead()
end

local function IsTargetInvalid(target)
    if target == nil or not target:IsValid() then
        return true
    end

    if target.isplayer then
        return not TheNet:GetPVPEnabled()
    end

    -- Punching Bags.
    if target:HasTag("equipmentmodel") then
        return false
    end

    return target:HasTag("structure") or target:HasTag("wall")
end

local function IsValidTarget(target)
    return target ~= nil and target.components.health ~= nil and not IsTargetDead(target) and not IsTargetInvalid(target)
end

local function KeepTargetFn(inst, target)
    return target ~= nil and target:IsValid()
end

local function OnTransferAggroToOwner(shadow)
    local owner = shadow.shadowlunger_owner

    if owner ~= nil and (not owner:IsValid() or IsTargetDead(owner) or owner:HasTag("playerghost")
    or (owner.sg ~= nil and owner.sg:HasStateTag("hiding")) or not owner.entity:IsVisible()
    or not shadow:IsNear(owner, TUNING.OE_SHADOWLUNGER.AGGRO_RADIUS)) then
        owner = nil
    end

    shadow:PushEvent("transfercombattarget", owner)
end

local function OnRemoveShadow(shadow)
    if shadow:IsValid() then
        shadow:Remove()
    end
end

local function OnShadowRemoved(shadow)
    local component = shadow.shadowlunger_component

    if component ~= nil then
        component.active = math.max(0, component.active - 1)
        shadow.shadowlunger_component = nil
    end
end

local function OnShadowNewState(shadow, data)
    if data ~= nil and data.statename == "appear" then
        shadow:DoTaskInTime(0, OnRemoveShadow)
    end
end

local function OnShadowAttackOther(shadow)
    shadow.shadowlunger_attacked = true
end

local function OnStructureFallback(shadow, target)
    if shadow.shadowlunger_attacked or not IsValidTarget(target) then
        return
    end

    local modifier = TUNING.OE_SHADOWLUNGER.DAMAGE_MULT

    shadow.components.combat.externaldamagemultipliers:SetModifier(shadow, modifier, "shadowlunger")
    shadow.components.combat:DoAttack(target)
    shadow.components.combat.externaldamagemultipliers:RemoveModifier(shadow, "shadowlunger")

    shadow:DropAggro()

    if shadow.sg ~= nil then
        shadow.sg.statemem.attackdone = true
    end
end

local function ApplyCharacterVisual(shadow, owner, override_build)
    if shadow == nil or owner == nil then
        return
    end

    local build = override_build or owner.AnimState:GetBuild()

    if build ~= nil then
        shadow.AnimState:SetBuild(build)

        if shadow.components.skinner ~= nil and (override_build == nil or override_build == owner.prefab) then
            shadow.components.skinner:CopySkinsFromPlayer(owner)
        end
    end
end

local function OnSpawnShadow(owner, target, angle, burst)
    if not IsValidTarget(target) then
        return
    end

    local component = owner.components.shadowlunger

    if component == nil or component.active >= burst.max_active then
        return
    end

    local shadow = SpawnPrefab("shadowprotector")

    if shadow == nil then
        return
    end

    component.active = component.active + 1
    shadow.shadowlunger_component = component

    shadow:ListenForEvent("onremove", OnShadowRemoved)

    shadow.persists = false

    shadow.shadowlunger_owner = owner
    shadow.DropAggro = OnTransferAggroToOwner

    shadow:AddTag("notarget")
    shadow:AddTag("NOCLICK")
    shadow:StopBrain("shadowlunger")

    if shadow.components.health ~= nil then
        shadow.components.health:SetInvincible(true)
    end

    shadow.components.combat:SetRetargetFunction(nil, nil)
    shadow.components.combat:SetKeepTargetFunction(KeepTargetFn)

    ApplyCharacterVisual(shadow, owner, burst.build)

    if burst.planar_damage > 0 then
        local planardamage = shadow.components.planardamage or shadow:AddComponent("planardamage")
        planardamage:SetBaseDamage(burst.planar_damage)
    end

    if burst.ignore_planar_defense then
        shadow.components.combat:SetIgnorePlanarDefense(true)
    end

    local base_damage = TUNING.OE_SHADOWLUNGER.DAMAGE * TUNING.OE_SHADOWLUNGER.DAMAGE_MULT

    if base_damage > 0 then
        shadow.components.combat.externaldamagemultipliers:SetModifier(shadow, burst.damage / base_damage, "shadowlunger")
    end

    local tx, ty, tz = target.Transform:GetWorldPosition()

    local x = tx + burst.spawn_dist * math.cos(angle)
    local z = tz + burst.spawn_dist * math.sin(angle)

    if not TheWorld.Map:IsPassableAtPoint(x, 0, z, true) then
        x, z = tx, tz
    end

    shadow.Physics:Teleport(x, 0, z)
    shadow:ForceFacePoint(tx, ty, tz)

    local fx = SpawnPrefab("statue_transition_2")

    if fx ~= nil then
        fx.Transform:SetPosition(x, 0, z)
    end

    shadow:ListenForEvent("newstate", OnShadowNewState)
    shadow:DoTaskInTime(3, OnRemoveShadow)

    shadow.sg:GoToState("lunge_pre", target)

    if target:HasTag("structure") then
        shadow:ListenForEvent("onattackother", OnShadowAttackOther)
        shadow:DoTaskInTime(.6, OnStructureFallback, target)
    end
end

local function OnSpawnNextShadow(owner, burst)
    local component = burst.component
    local target = burst.target

    if component == nil or component.active >= burst.max_active or not IsValidTarget(target) then
        burst.task:Cancel()

        return
    end

    local n = burst.n

    burst.n = n + 1

    if burst.n >= burst.count then
        burst.task:Cancel()
    end

    OnSpawnShadow(owner, target, n / burst.count * 2 * PI, burst)
end

local function GetBurstData(self)
    return
    {
        damage                = self.damage * self.damage_mult,
        planar_damage         = self.planar_damage or 0,
        ignore_planar_defense = self.ignore_planar_defense,

        count                 = self.count,
        interval              = self.interval,
        spawn_dist            = self.spawn_dist,

        max_active            = MAX_ACTIVE,
        build                 = nil,
    }
end

local function OnStartBurst(self, target, overrides)
    local burst = GetBurstData(self)

    for k, v in pairs(overrides or {}) do
        burst[k] = v
    end

    local available = burst.max_active - self.active

    if available <= 0 then
        return false
    end

    burst.component = self
    burst.target = target

    burst.n = 0
    burst.count = math.min(burst.count, available)
    burst.task = self.inst:DoPeriodicTask(burst.interval, OnSpawnNextShadow, burst.interval, burst)

    return true
end

local function OnSummonShadows(self, target)
    if not OnStartBurst(self, target) then
        return false
    end

    if self.onsummon ~= nil then
        self.onsummon(self.inst)
    end

    self.next_activation = GetTime() + self.cooldown

    return true
end

local ShadowLunger = Class(function(self, inst)
    self.inst = inst

    self.active = 0
    self.auto_summon = true

    self.hits = TUNING.OE_SHADOWLUNGER.HITS
    self.cooldown = TUNING.OE_SHADOWLUNGER.COOLDOWN
    self.next_activation = 0
    self.grace_period = TUNING.OE_SHADOWLUNGER.GRACE_PERIOD

    self.count = TUNING.OE_SHADOWLUNGER.COUNT
    self.interval = TUNING.OE_SHADOWLUNGER.INTERVAL
    self.spawn_dist = TUNING.OE_SHADOWLUNGER.SPAWN_DIST

    self.damage = TUNING.OE_SHADOWLUNGER.DAMAGE
    self.damage_mult = TUNING.OE_SHADOWLUNGER.DAMAGE_MULT

    self.planar_damage = nil
    self.ignore_planar_defense = false

    self.target_progress = nil
    self.previous_progress = nil

    self.onsummon = nil

    self._onattackother = function(inst, data)
        self:OnAttackOther(data)
    end

    self._ondeath = function()
        self:Reset()
    end

    inst:ListenForEvent("onattackother", self._onattackother)
    inst:ListenForEvent("death", self._ondeath)
end)

function ShadowLunger:SetHitCount(count)
    self.hits = math.max(1, count or self.hits)
end

function ShadowLunger:SetCooldown(time)
    self.cooldown = math.max(0, time or 0)
end

function ShadowLunger:SetGracePeriod(time)
    self.grace_period = math.max(0, time or self.grace_period)
end

function ShadowLunger:SetShadowCount(count)
    self.count = math.max(1, count or self.count)
end

function ShadowLunger:SetInterval(time)
    self.interval = math.max(.01, time or self.interval)
end

function ShadowLunger:SetSpawnDistance(distance)
    self.spawn_dist = math.max(0, distance or self.spawn_dist)
end

function ShadowLunger:SetDamage(value, mult)
    self.damage = value or self.damage
    self.damage_mult = mult or self.damage_mult
end

function ShadowLunger:SetPlanarDamage(damage, ignore_defense)
    self.planar_damage = damage
    self.ignore_planar_defense = ignore_defense == true
end

-- Consecutive hits summon the shadows by themselves.
function ShadowLunger:SetAutoSummon(enabled)
    self.auto_summon = enabled ~= false
end

function ShadowLunger:SetOnSummon(fn)
    self.onsummon = fn
end

function ShadowLunger:Reset()
    self.target_progress = nil
    self.previous_progress = nil
end

-- Summons right away, doesn't use hits or cooldown.
-- Overrides: damage, planar_damage, ignore_planar_defense, count, interval, spawn_dist, max_active, build.
function ShadowLunger:Summon(target, overrides)
    if not IsValidTarget(target) then
        return false
    end

    return OnStartBurst(self, target, overrides)
end

function ShadowLunger:OnAttackOther(data)
    if not self.auto_summon or data == nil or data.projectile ~= nil then
        return
    end

    local target = data.target

    if not IsValidTarget(target) then
        return
    end

    local now = GetTime()
    local current = self.target_progress
    local previous = self.previous_progress

    if previous ~= nil and now - previous.last_hit > self.grace_period then
        previous = nil
        self.previous_progress = nil
    end

    if current ~= nil and current.target == target then
        current.hits = current.hits + 1
        current.last_hit = now
    elseif previous ~= nil and previous.target == target then
        self.target_progress = previous
        self.previous_progress = current

        current = self.target_progress
        current.hits = current.hits + 1
        current.last_hit = now
    else
        self.previous_progress = current
        self.target_progress = { target = target, hits = 1, last_hit = now }

        current = self.target_progress
    end

    if current.hits >= self.hits and now >= self.next_activation then
        if OnSummonShadows(self, target) then
            self:Reset()
        end
    end
end

function ShadowLunger:OnRemoveFromEntity()
    self.inst:RemoveEventCallback("onattackother", self._onattackother)
    self.inst:RemoveEventCallback("death", self._ondeath)
end

function ShadowLunger:GetDebugString()
    local hits = self.target_progress ~= nil and self.target_progress.hits or 0

    return string.format("Hits: %d/%d, Cooldown: %.2f, Active: %d/%d", hits, self.hits,
    math.max(0, self.next_activation - GetTime()), self.active, MAX_ACTIVE)
end

return ShadowLunger