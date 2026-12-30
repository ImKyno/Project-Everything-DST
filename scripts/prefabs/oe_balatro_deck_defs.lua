-- Killing Deck: card IDs, piles and the effect of every card.

-- Card IDs are a single number, 1 to 52 for the regular cards and JOKER_ID for the joker.
-- Suits follow the order of the base game "deck_of_cards" build: 1 Spades, 2 Diamonds, 3 Clubs, 4 Hearts.
-- Regular cards: the suit decides the element, the rank decides the trick. Aces replace the suit effect.
-- Jokers: every character has their own, see JOKERS below. Mods can add theirs with AddJoker.
local OEDebuffsDefs                   = require("prefabs/oe_debuffs_defs")

local DECK                            = TUNING.OE_BALATRO_DECK
local ATLAS                           = "images/hudimages/oe_balatrodeck_cards.xml"

local NUM_SUITS                       = 4
local NUM_PIPS                        = 13
local NUM_CARDS                       = NUM_SUITS * NUM_PIPS
local JOKER_ID                        = NUM_CARDS + 1
local JOKER_PREFAB                    = DECK.JOKERS

local SPADES, DIAMONDS, CLUBS, HEARTS = 1, 2, 3, 4
local ACE, JACK, QUEEN, KING          = 1, 11, 12, 13

local SUIT_KEYS                       = { "SPADES", "DIAMONDS", "CLUBS", "HEARTS" }

local JOKERS                          = {}

local JOKER_ALIASES                   =
{
    wx78_possessedbody                = "wx78",
    wx78_backupbody                   = "wx78",
}

-- Hand, the three visible cards packed in a single net_uint.
-- The counter makes every throw a different value, even when the same three cards show up again.
local HAND_BASE                       = 64
local HAND_COUNTERS                   = 1024

local AOE_MUST_TAGS                   = { "_combat", "_health" }
local AOE_CANT_TAGS                   =
{
    "INLIMBO",
    "FX",
    "NOCLICK",
    "DECOR",
    "invisible",
    "notarget",
    "noattack",
    "flight",
    "playerghost",
    "companion",
    "wall",
    "structure",
}

local function GetSuitAndPip(id)
    return math.floor((id - 1) / NUM_PIPS) + 1, (id - 1) % NUM_PIPS + 1
end

-- Strength of the card, ace is the highest: 2 to 14.
local function GetPower(pip)
    return pip == ACE and NUM_PIPS + 1 or pip
end

local function GetJokerKey(owner)
    local prefab = owner ~= nil and owner.prefab or nil

    if prefab == nil then
        return nil
    end

    prefab = JOKER_ALIASES[prefab] or prefab

    return JOKERS[prefab] ~= nil and prefab or nil
end

-- data = { fn = function(ctx), damage = number, atlas = nil, tex = nil, build = nil, symbol = nil }
local function AddJoker(character, data)
    JOKERS[character] = data
end

local function GetCardImage(id, owner)
    if id == JOKER_ID then
        local key = GetJokerKey(owner)

        if key ~= nil then
            return JOKERS[key].atlas or ATLAS, JOKERS[key].tex or "joker_"..key..".tex"
        end
    elseif id ~= nil and id > 0 then
        local suit, pip = GetSuitAndPip(id)

        return ATLAS, "card"..(suit * 100 + pip)..".tex"
    end

    return ATLAS, "cardback.tex"
end

local function GetCardSymbol(id, owner)
    if id == JOKER_ID then
        local key = GetJokerKey(owner)

        if key ~= nil then
            return JOKERS[key].build or "balatro_deck", JOKERS[key].symbol or "joker_"..key
        end
    elseif id ~= nil and id > 0 then
        local suit, pip = GetSuitAndPip(id)

        return "balatro_deck", "card"..(suit * 100 + pip)
    end

    return "balatro_deck", "cardback"
end

local function GetCardName(id, owner)
    if id == JOKER_ID then
        local key = GetJokerKey(owner)
        local data = key ~= nil and STRINGS.BALATRO_DECK.JOKERS[string.upper(key)] or nil

        return data ~= nil and data.NAME or STRINGS.BALATRO_DECK.JOKER
    end

    local suit, pip = GetSuitAndPip(id)

    return STRINGS.PLAYING_CARD_NAMES["CARD"..(suit * 100 + pip)] or STRINGS.PLAYING_CARD_NAMES.CARD0
end

local function GetCardDescription(id, owner)
    if id == JOKER_ID then
        local key = GetJokerKey(owner)
        local data = key ~= nil and STRINGS.BALATRO_DECK.JOKERS[string.upper(key)] or nil

        return data ~= nil and data.DESC or ""
    end

    local suit, pip = GetSuitAndPip(id)
    local key = SUIT_KEYS[suit]

    if pip == ACE then
        return STRINGS.BALATRO_DECK.ACES[key]
    end

    return STRINGS.BALATRO_DECK.SUITS[key].."\n"..STRINGS.BALATRO_DECK.RANKS[pip]
end

local function GetCardDamage(id, owner)
    if id == JOKER_ID then
        local key = GetJokerKey(owner)

        return key ~= nil and JOKERS[key].damage or DECK.DAMAGE.MAX
    end

    local _, pip = GetSuitAndPip(id)

    return RoundBiasedUp(Remap(GetPower(pip), 2, NUM_PIPS + 1, DECK.DAMAGE.MIN, DECK.DAMAGE.MAX))
end

local function IsAce(id)
    return id ~= JOKER_ID and select(2, GetSuitAndPip(id)) == ACE
end

local function GetRandomAce()
    return (math.random(NUM_SUITS) - 1) * NUM_PIPS + ACE
end

-- Piles. The top of the pile is the last entry.
local function BuildPile(numjokers)
    local pile = {}

    for id = 1, NUM_CARDS do
        table.insert(pile, id)
    end

    for i = 1, numjokers or 0 do
        table.insert(pile, JOKER_ID)
    end

    for i = #pile, 2, -1 do
        local j = math.random(i)

        pile[i], pile[j] = pile[j], pile[i]
    end

    return pile
end

local function EncodeHand(first, second, third, counter)
    return (first or 0) + (second or 0) * HAND_BASE + (third or 0) * HAND_BASE ^ 2
    + (counter % HAND_COUNTERS) * HAND_BASE ^ 3
end

local function DecodeHand(value)
    return value % HAND_BASE, math.floor(value / HAND_BASE) % HAND_BASE,
    math.floor(value / HAND_BASE ^ 2) % HAND_BASE, math.floor(value / HAND_BASE ^ 3)
end

local function IsAlive(target)
    return target ~= nil and target:IsValid() and not target:IsInLimbo() and target.components.combat ~= nil
    and target.components.health ~= nil and not target.components.health:IsDead()
end

local function CanAct(attacker)
    return attacker ~= nil and attacker:IsValid() and attacker.components.combat ~= nil and not IsEntityDeadOrGhost(attacker)
end

local function IsBoss(target)
    return target:HasTag("epic") or target:HasTag("smallepic")
end

-- Same sizes from the Chilled Debuff.
local function GetSizeScale(target)
    return target:HasTag("smallcreature") and 0.7 or target:HasTag("largecreature") and 1.5 or 1
end

local function SpawnFX(prefab, target_or_pos, scale)
    local fx = SpawnPrefab(prefab)

    if fx == nil then
        return
    end

    if target_or_pos.Transform ~= nil then
        fx.Transform:SetPosition(target_or_pos.Transform:GetWorldPosition())
    else
        fx.Transform:SetPosition(target_or_pos:Get())
    end

    if scale ~= nil then
        fx.Transform:SetScale(scale, scale, scale)
    end

    return fx
end

-- Follows the target.
local function AttachFX(prefab, target, scale)
    local fx = SpawnPrefab(prefab)

    if fx ~= nil then
        scale = scale or 1

        fx.entity:SetParent(target.entity)
        fx.Transform:SetPosition(0, 0, 0)
        fx.AnimState:SetScale(scale, scale, scale)
    end

    return fx
end

local function PlaySound(attacker, sound, volume)
    if attacker:IsValid() and attacker.SoundEmitter ~= nil then
        attacker.SoundEmitter:PlaySound(sound, nil, volume)
    end
end

local function Delay(ctx, time, fn)
    ctx.attacker:DoTaskInTime(time, function(attacker)
        if CanAct(attacker) then
            fn()
        end
    end)
end

-- This scales with the attacker's own damage multipliers just like the card does.
local function DealDamage(ctx, target, damage, stimuli, planar)
    local attacker = ctx.attacker

    if not CanAct(attacker) or not IsAlive(target) then
        return false
    end

    local combat = attacker.components.combat
    local mult = (combat.damagemultiplier or 1) * combat.externaldamagemultipliers:Get() * (ctx.mult or 1)

    if stimuli == "electric" and IsEntityElectricImmune(target) then
        stimuli = nil
    end

    target.components.combat:GetAttacked(attacker, damage * mult, nil, stimuli,
    planar ~= nil and { planar = planar * (ctx.mult or 1) } or nil)

    return true
end

local function IsEnemy(ctx, ent)
    local combat = ctx.attacker.components.combat

    if ent == ctx.attacker or not IsAlive(ent) or not combat:CanTarget(ent) or combat:IsAlly(ent) then
        return false
    end

    if ent.isplayer or ent:HasTag("player") then
        return TheNet:GetPVPEnabled()
    end

    if ent.prefab == ctx.targetprefab then
        return true
    end

    local enttarget = ent.components.combat.target

    if enttarget ~= nil and (enttarget == ctx.attacker or combat:IsAlly(enttarget)) then
        return true
    end

    return ent:HasTag("hostile")
end

local function FindEnemies(ctx, radius, skiptarget)
    local x, y, z = ctx.pos:Get()
    local enemies = {}

    if not CanAct(ctx.attacker) then
        return enemies
    end

    if not skiptarget and IsAlive(ctx.target) and ctx.attacker.components.combat:CanTarget(ctx.target) then
        table.insert(enemies, ctx.target)
    end

    for _, ent in ipairs(TheSim:FindEntities(x, 0, z, radius + 3, AOE_MUST_TAGS, AOE_CANT_TAGS)) do
        local range = radius + ent:GetPhysicsRadius(0)

        if ent ~= ctx.target and ent:GetDistanceSqToPoint(x, 0, z) <= range * range and IsEnemy(ctx, ent) then
            table.insert(enemies, ent)
        end
    end

    return enemies
end

local function FindAllyPlayers(attacker, radius)
    local x, y, z = attacker.Transform:GetWorldPosition()
    local allies = FindPlayersInRange(x, y, z, radius, true)

    if TheNet:GetPVPEnabled() or not table.contains(allies, attacker) then
        return { attacker }
    end

    return allies
end

local function Heal(player, amount)
    local health = player.components.health

    if health == nil or health:IsDead() or not health:IsHurt() then
        return
    end

    -- Wanda only gets younger with her watches.
    health:DoDelta(amount, nil, player:HasTag("health_as_oldage") and "pocketwatch_heal" or OEDebuffsDefs.LIFESTEAL_DEBUFF_KEY)
end

local function Freeze(target, coldness)
    if target.components.freezable ~= nil then
        target.components.freezable:AddColdness(coldness)
        target.components.freezable:SpawnShatterFX()
    end

    if target.components.burnable ~= nil and target.components.burnable:IsBurning() then
        target.components.burnable:Extinguish()
    end
end

local function Shock(ctx, target, damage)
    if DealDamage(ctx, target, damage, "electric") then
        SpawnElectricHitSparks(ctx.attacker, target, true)
    end
end

local function Silence(target, duration)
    if IsAlive(target) then
        target.components.combat:BlankOutAttacks(IsBoss(target) and duration * 0.5 or duration)
    end
end

local function Lifesteal(player, victim, amount, duration, interval)
    local maxhealth = victim.components.health ~= nil and victim.components.health.maxhealth or 0

    if maxhealth > 0 then
        OEDebuffsDefs.Lifesteal_Apply(player, { victim = victim }, duration, interval, amount / maxhealth, false)
    end
end

local function Sunder(target, extra_stacks)
    if IsAlive(target) then
        OEDebuffsDefs.Sunder_Apply(target, nil, extra_stacks)
        PlaySound(target, "dontstarve/characters/walter/slingshot/stinger")
    end
end

local function Electrocute(ctx, target)
    if IsAlive(target) and CanEntityBeElectrocuted(target) and not IsEntityElectricImmune(target) then
        target:PushEventImmediate("electrocute", { attacker = ctx.attacker, stimuli = "electric", noresist = true, numforks = 0 })
    end
end

-- For the creatures that don't have a knockback animation, Giants don't move.
local function Shove(target, knocker, strength)
    if target.Physics == nil or target.components.locomotor == nil or IsBoss(target) then
        return
    end

    local x, _, z = target.Transform:GetWorldPosition()
    local x1, _, z1 = knocker.Transform:GetWorldPosition()
    local angle = math.atan2(z1 - z, x - x1)
    local speed = DECK.KNOCKBACK.SHOVE_SPEED * strength

    if target._balatro_deck_shovetask ~= nil then
        target._balatro_deck_shovetask:Cancel()
    end

    local endtime = GetTime() + DECK.KNOCKBACK.SHOVE_DURATION

    target._balatro_deck_shovetask = target:DoPeriodicTask(0, function(target)
        if GetTime() >= endtime or not IsAlive(target) then
            target._balatro_deck_shovetask:Cancel()
            target._balatro_deck_shovetask = nil

            target.Physics:ClearMotorVelOverride()

            return
        end

        local theta = angle - target.Transform:GetRotation() * DEGREES

        target.Physics:SetMotorVelOverride(math.cos(theta) * speed, 0, -math.sin(theta) * speed)
    end)
end

-- Same knockback used by the game. Enemies that get in the way are knocked back too.
local Knockback

Knockback = function(ctx, target, strength, knocker, collided)
    if not IsAlive(target) then
        return
    end

    knocker = knocker ~= nil and knocker ~= target and knocker:IsValid() and knocker or ctx.attacker

    if target.sg ~= nil and (target.sg:HasState("knockback") or target.sg:HasState("knockbacklanded")) then
        target:PushEventImmediate("knockback", { knocker = knocker, radius = 3, strengthmult = strength })
    else
        Shove(target, knocker, strength)
    end

    if collided then
        return
    end

    Delay(ctx, 0.3, function()
        if not target:IsValid() then
            return
        end

        local x, y, z = target.Transform:GetWorldPosition()

        for _, ent in ipairs(TheSim:FindEntities(x, 0, z, DECK.KNOCKBACK.COLLISION_RADIUS, AOE_MUST_TAGS, AOE_CANT_TAGS)) do
            if ent ~= target and IsEnemy(ctx, ent) and DealDamage(ctx, ent, DECK.KNOCKBACK.COLLISION_DAMAGE) then
                Knockback(ctx, ent, strength * 0.5, target, true)
            end
        end
    end)
end

local function PuffFX(target)
    SpawnFX("balatro_deck_puff_fx", target, 2 * GetSizeScale(target))
    PlaySound(target, "dontstarve/common/deathpoof")
end

local function SummonTentacles(ctx, num)
    for i = 1, num do
        local offset = FindWalkableOffset(ctx.pos, math.random() * TWOPI, 2, 6, false, true, function(pt)
            return not TheWorld.Map:IsPointNearHole(pt)
        end, false, true, true)

        if offset ~= nil then
            local tentacle = SpawnPrefab("shadowtentacle")

            if tentacle ~= nil then
                tentacle.owner = ctx.attacker
                tentacle.Transform:SetPosition(ctx.pos.x + offset.x, 0, ctx.pos.z + offset.z)

                if IsAlive(ctx.target) then
                    tentacle.components.combat:SetTarget(ctx.target)
                end
            end
        end
    end

    PlaySound(ctx.attacker, "dontstarve/common/shadowTentacleAttack_1")
end

-- Temporary allies, they don't drop loot, don't save and leave when the time is up.
local function SummonAllies(ctx, prefab, num, duration, onsummon)
    local attacker = ctx.attacker

    if attacker.components.leader == nil then
        return
    end

    for i = 1, num do
        local offset = FindWalkableOffset(ctx.pos, i * TWOPI / num, 2.5, 8, false, true)

        if offset ~= nil then
            local ally = SpawnPrefab(FunctionOrValue(prefab))

            if ally ~= nil then
                ally.persists = false
                ally.Transform:SetPosition(ctx.pos.x + offset.x, 0, ctx.pos.z + offset.z)

                PuffFX(ally)

                if ally.components.lootdropper ~= nil then
                    ally.components.lootdropper:SetLoot({})
                    ally.components.lootdropper:SetChanceLootTable(nil)
                    ally.components.lootdropper:ClearRandomLoot()
                end

                if ally.components.follower ~= nil then
                    ally.components.follower.neverexpire = true
                    ally.components.follower:KeepLeaderOnAttacked()

                    attacker.components.leader:AddFollower(ally)
                end

                if onsummon ~= nil then
                    onsummon(ally)
                end

                if IsAlive(ctx.target) then
                    ally.components.combat:SetTarget(ctx.target)
                end

                ally:DoTaskInTime(duration, function(ally)
                    if ally.components.health ~= nil and ally.components.health:IsDead() then
                        return
                    end

                    PuffFX(ally)
                    ally:Remove()
                end)
            end
        end
    end
end

local SUITS =
{
    -- Spades: Inflicts targets with Sundered Debuff.
    [SPADES] = function(ctx, target)
        Sunder(target, ctx.maxsuit and OEDebuffsDefs.SUNDER_MAX_STACKS - 1 or ctx.power > 10 and 1 or 0)
    end,

    -- Diamonds: Inflicts targets with Chilled Debuff.
    [DIAMONDS] = function(ctx, target)
        for i = 1, ctx.maxsuit and OEDebuffsDefs.CHILLED_MAX_STACKS or 1 do
            OEDebuffsDefs.Chilled_Apply(target, nil, true)
        end

        Freeze(target, DECK.DIAMONDS.COLDNESS * ctx.power)
    end,

    -- Clubs: Knockback targets back and inflicts targets with Bleeding Debuff.
    [CLUBS] = function(ctx, target)
        OEDebuffsDefs.Bleeding_Apply(target, ctx.attacker, nil, ctx.maxsuit and OEDebuffsDefs.BLEEDING_MAX_STACKS - 1 or ctx.power > 10 and 1 or 0)
        Knockback(ctx, target, DECK.KNOCKBACK.STRENGTH + DECK.KNOCKBACK.STRENGTH_PER_POWER * ctx.power, ctx.knocker)
    end,

    -- Hearts: Applies Lifesteal over time.
    [HEARTS] = function(ctx, target)
        if not ctx.healed and IsLifeDrainable(target) then
            ctx.healed = true

            local heal = DECK.HEARTS.HEAL + DECK.HEARTS.HEAL_PER_POWER * ctx.power

            if ctx.maxsuit then
                heal = heal * DECK.RANKS.DECREE_HEAL_MULT
            end

            Lifesteal(ctx.attacker, target, heal, DECK.HEARTS.DURATION, DECK.HEARTS.INTERVAL)
        end
    end,
}

local function ApplySuit(ctx, target)
    if target ~= nil and target:IsValid() and (IsAlive(target) or ctx.suit == HEARTS) then
        SUITS[ctx.suit](ctx, target)
    end
end

local RANKS =
{
    -- Pair: Strikes again for half the damage.
    [2] = function(ctx)
        Delay(ctx, 0.3, function()
            if DealDamage(ctx, ctx.target, ctx.damage * DECK.RANKS.PAIR_MULT) then
                SpawnFX("impact", ctx.target)
            end
        end)
    end,

    -- Three of a Kind: Jumps to two more targets.
    [3] = function(ctx)
        for i, ent in ipairs(FindEnemies(ctx, DECK.RANKS.JUMP_RADIUS, true)) do
            if i > 2 then
                break
            end

            DealDamage(ctx, ent, ctx.damage * DECK.RANKS.JUMP_MULT)
            ApplySuit(ctx, ent)
        end
    end,

    -- Wires Don't Talk: Deals Electric Damage.
    [4] = function(ctx)
        Shock(ctx, ctx.target, DECK.RANKS.SHOCK_DAMAGE)
    end,

    -- Reaper's Toll: Always a Critical Strike. See OnPreHit.
    [5] = function(ctx) end,

    -- Fleet Footwork: Increases movement speed for a while.
    [6] = function(ctx)
        if IsAlive(ctx.attacker) and ctx.attacker.components.playerspeedmult ~= nil then
            ctx.attacker:AddDebuff("balatro_deck_fleetfootwork_buff", "balatro_deck_fleetfootwork_buff")
        end
    end,

    -- Lucky 38: 1% chance to hit the Jackpot for 777 damage.
    [7] = function(ctx)
        if IsAlive(ctx.target) and math.random() < DECK.RANKS.JACKPOT_CHANCE then
            ctx.target.components.combat:GetAttacked(ctx.attacker, DECK.RANKS.JACKPOT_DAMAGE)

            SpawnFX("explode_reskin", ctx.pos)
            PlaySound(ctx.attacker, "balatro/balatro_cabinet/confetti")
        end
    end,

    -- Salt the Wound: Double damage against wounded targets.
    [8] = function(ctx)
        if IsAlive(ctx.target) and ctx.target.components.health:GetPercent() <= DECK.RANKS.WOUNDED_PERCENT then
            DealDamage(ctx, ctx.target, ctx.damage * DECK.RANKS.WOUNDED_MULT)
        end
    end,

    -- Cloud Nine: Bursts dealing Area Damage and knockbacks nearby targets.
    [9] = function(ctx)
        SpawnFX("explode_small", ctx.pos)

        for _, ent in ipairs(FindEnemies(ctx, DECK.RANKS.BURST_RADIUS, true)) do
            DealDamage(ctx, ent, ctx.damage * DECK.RANKS.BURST_MULT)
            Knockback(ctx, ent, 1, ctx.target, true)
        end
    end,

    -- Forbearance: The target can't perform any attacks for a while.
    [10] = function(ctx)
        Silence(ctx.target, DECK.RANKS.SILENCE_DURATION)
    end,

    -- Jack of All Trades: Inflicts the target with Ransacked Debuff. See OnPreHit.
    [JACK] = function(ctx) end,

    -- Queen's Court: Spreads the Suit effect to nearby targets.
    [QUEEN] = function(ctx)
        for _, ent in ipairs(FindEnemies(ctx, DECK.RANKS.COURT_RADIUS, true)) do
            ctx.knocker = ctx.target
            ApplySuit(ctx, ent)
        end
    end,

    -- King's Decree: Applies the Suit effect at its maximum stacks. See PlayRegularCard.
    [KING] = function(ctx) end,
}

-- Aces
local function CanExecute(target)
    local EXECUTE = TUNING.OE_SLINGSHOTAMMO.EXECUTE

    for _, tag in ipairs(EXECUTE.TAGS_BLACKLIST) do
        if target:HasTag(tag) then
            return false
        end
    end

    return not table.contains(EXECUTE.PREFABS_BLACKLIST, target.prefab)
end

local function ExecuteFX(target)
    local fx = SpawnPrefab("debuff_slingshotammo_execute_particles_fx")

    if fx ~= nil then
        local size = target:HasTag("largecreature") and 1.3 or target:HasTag("smallcreature") and 0.5 or 1

        fx.entity:SetParent(target.entity)
        fx.Transform:SetPosition(0, 0, 0)
        fx.Transform:SetScale(size, size, size)
        fx.SoundEmitter:PlaySound("oe_sounds/common/slingshotammo/execute/burst")
    end
end

local ACES =
{
    -- Death Mark: Executes wounded targets, Giants take extra damage instead.
    [SPADES] = function(ctx)
        local target = ctx.target

        if not IsAlive(target) then
            return
        end

        ExecuteFX(target)

        local health = target.components.health

        if health:GetPercent() <= DECK.ACES.EXECUTE_PERCENT and CanExecute(target) then
            health:DoDelta(-health.currenthealth, nil, ctx.attacker.prefab, nil, ctx.attacker, true)

            if health:IsDead() then
                ctx.attacker:PushEvent("killed", { victim = target, attacker = ctx.attacker })
            end
        else
            DealDamage(ctx, target, DECK.ACES.EXECUTE_DAMAGE)
            Sunder(target, 2)
        end
    end,

    -- Wintertide: Freezes the target and nearby targets.
    [DIAMONDS] = function(ctx)
        PlaySound(ctx.target, "dontstarve/characters/walter/slingshot/freeze")

        for _, ent in ipairs(FindEnemies(ctx, DECK.ACES.FREEZE_RADIUS)) do
            OEDebuffsDefs.Chilled_Apply(ent, nil, true)
            Freeze(ent, DECK.ACES.FREEZE_COLDNESS)
        end
    end,

    -- Thoughtlock: Puts the target and nearby targets to sleep.
    [CLUBS] = function(ctx)
        SpawnFX("sleepbomb_burst", ctx.pos)

        for _, ent in ipairs(FindEnemies(ctx, DECK.ACES.SLEEP_RADIUS)) do
            if ent.components.sleeper ~= nil then
                ent.components.sleeper:AddSleepiness(DECK.ACES.SLEEPINESS, DECK.ACES.SLEEP_DURATION)
            elseif ent.components.grogginess ~= nil then
                ent.components.grogginess:AddGrogginess(DECK.ACES.SLEEPINESS, DECK.ACES.SLEEP_DURATION)
            end
        end
    end,

    -- Bleeding Heart: Applies Lifesteal to you and nearby survivors.
    [HEARTS] = function(ctx)
        if ctx.lifeform then
            for _, player in ipairs(FindAllyPlayers(ctx.attacker, DECK.ACES.HEAL_RADIUS)) do
                Lifesteal(player, ctx.target, DECK.ACES.HEAL, DECK.ACES.HEAL_DURATION, DECK.ACES.HEAL_INTERVAL)
            end
        end
    end,
}

-- Jokers
-- Transmutagen: Transmute the target's essence into something useful.
AddJoker("wilson",
{
    fn = function(ctx)
        SpawnFX("explode_small", ctx.pos, 1.5)
        ShakeAllCameras(CAMERASHAKE.FULL, 0.4, 0.02, 0.4, ctx.attacker, 20)

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WILSON.RADIUS)) do
            DealDamage(ctx, ent, JOKER_PREFAB.WILSON.DAMAGE)
        end

        if ctx.lifeform and TryLuckRoll(ctx.attacker, JOKER_PREFAB.WILSON.CHANCE, OELuckFormulas.CritDamage) then
            local loot = SpawnFX(weighted_random_choice(JOKER_PREFAB.WILSON.LOOT), ctx.pos)

            if loot ~= nil and ctx.target:IsValid() then
                LaunchAt(loot, ctx.target, nil, 1, 1)
            end
        end
    end,
})

-- Backdraft: Sets the target and all nearby targets ablaze.
AddJoker("willow",
{
    fn = function(ctx)
        SpawnFX("firesplash_fx", ctx.pos)
        PlaySound(ctx.attacker, "dontstarve/common/fireAddFuel")

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WILLOW.RADIUS)) do
            DealDamage(ctx, ent, JOKER_PREFAB.WILLOW.DAMAGE)

            if IsAlive(ent) and ent.components.burnable ~= nil and not ent.components.burnable:IsBurning() then
                ent.components.burnable:Ignite(true, ctx.attacker, ctx.attacker)
            end
        end
    end,
})

-- Groundpounder: Ground Slam that inflicts Sundered Debuff and knockback everyone. Hits harder the mightier Wolfgang is.
AddJoker("wolfgang",
{
    fn = function(ctx)
        local mightiness = ctx.attacker.components.mightiness
        local damage = JOKER_PREFAB.WOLFGANG.DAMAGE

        if mightiness ~= nil then
            damage = damage + JOKER_PREFAB.WOLFGANG.DAMAGE_MIGHTY * mightiness:GetPercent()
            mightiness:DoDelta(JOKER_PREFAB.WOLFGANG.MIGHTINESS)
        end

        SpawnFX("groundpoundring_fx", ctx.pos)
        SpawnFX("groundpound_fx", ctx.pos)
        PlaySound(ctx.attacker, "dontstarve_DLC001/creatures/bearger/groundpound")
        ShakeAllCameras(CAMERASHAKE.FULL, 0.7, 0.03, 0.8, ctx.attacker, 30)

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WOLFGANG.RADIUS)) do
            DealDamage(ctx, ent, damage)
            Sunder(ent, 2)
            Knockback(ctx, ent, 1.5, ctx.target, true)
        end
    end,
})

-- Sisterhood of Vengeance: Vexes nearby targets, making them take more damage from everyone. Heals Abigail.
AddJoker("wendy",
{
    fn = function(ctx)
        SpawnFX("shadow_puff_large_front", ctx.pos)

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WENDY.RADIUS)) do
            DealDamage(ctx, ent, JOKER_PREFAB.WENDY.DAMAGE)

            if IsAlive(ent) then
                ent.components.combat.externaldamagetakenmultipliers:SetModifier("balatro_deck", JOKER_PREFAB.WENDY.VEX_MULT, "wendy")

                -- The vanilla Vex effect only lasts two seconds, renew it for the visuals.
                for i = 0, JOKER_PREFAB.WENDY.DURATION - 1 do
                    ent:DoTaskInTime(i, function(ent)
                        if IsAlive(ent) then
                            ent:AddDebuff("abigail_vex_debuff", "abigail_vex_debuff")
                        end
                    end)
                end

                if ent._balatro_deck_vextask ~= nil then
                    ent._balatro_deck_vextask:Cancel()
                end

                ent._balatro_deck_vextask = ent:DoTaskInTime(JOKER_PREFAB.WENDY.DURATION, function(ent)
                    ent._balatro_deck_vextask = nil
                    ent.components.combat.externaldamagetakenmultipliers:RemoveModifier("balatro_deck", "wendy")
                end)
            end
        end

        local ghostlybond = ctx.attacker.components.ghostlybond
        local abigail = ghostlybond ~= nil and ghostlybond.ghost or nil

        if abigail ~= nil and abigail:IsValid() and abigail.components.health ~= nil and not abigail.components.health:IsDead() then
            abigail.components.health:DoDelta(JOKER_PREFAB.WENDY.ABIGAIL_HEAL)
        end
    end,
})

-- Stormfront: Chain lightning that electrocutes up to fifteen targets. Restores three charges.
AddJoker("wx78",
{
    fn = function(ctx)
        local current = ctx.target
        local hit = {}

        local function Jump(num)
            if current == nil or not current:IsValid() then
                return
            end

            ctx.pos = current:GetPosition()
            hit[current] = true

            Shock(ctx, current, JOKER_PREFAB.WX78.DAMAGE)
            Electrocute(ctx, current)

            if num >= JOKER_PREFAB.WX78.JUMPS then
                return
            end

            current = nil

            for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WX78.RADIUS)) do
                if not hit[ent] then
                    current = ent
                    break
                end
            end

            if current ~= nil then
                Delay(ctx, JOKER_PREFAB.WX78.INTERVAL, function()
                    Jump(num + 1)
                end)
            end
        end

        Jump(1)

        local upgrademoduleowner = ctx.attacker.components.upgrademoduleowner

        if upgrademoduleowner ~= nil and not upgrademoduleowner:IsRealChargeMaxed() then
            upgrademoduleowner:DoDeltaCharge(3)
        end
    end,
})

-- Lost Chapter: Two random books manifest above the target, casting their spells upon them.
local WICKERBOTTOM_BOOKS =
{
    book_brimstone = function(ctx)
        for i = 1, JOKER_PREFAB.WICKERBOTTOM.LIGHTNINGS do
            Delay(ctx, (i - 1) * 0.25, function()
                local enemies = FindEnemies(ctx, JOKER_PREFAB.WICKERBOTTOM.RADIUS)
                local target = #enemies > 0 and enemies[math.random(#enemies)] or nil

                if target ~= nil then
                    SpawnFX("lightning", target)
                    Shock(ctx, target, JOKER_PREFAB.WICKERBOTTOM.LIGHTNING_DAMAGE)
                end
            end)
        end
    end,

    book_tentacles = function(ctx)
        SummonTentacles(ctx, JOKER_PREFAB.WICKERBOTTOM.TENTACLES)
    end,

    book_sleep = function(ctx)
        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WICKERBOTTOM.RADIUS)) do
            SpawnFX("fx_book_sleep", ent)

            if ent.components.sleeper ~= nil then
                ent.components.sleeper:AddSleepiness(JOKER_PREFAB.WICKERBOTTOM.SLEEPINESS, JOKER_PREFAB.WICKERBOTTOM.SLEEP_DURATION)
            elseif ent.components.grogginess ~= nil then
                ent.components.grogginess:AddGrogginess(JOKER_PREFAB.WICKERBOTTOM.SLEEPINESS, JOKER_PREFAB.WICKERBOTTOM.SLEEP_DURATION)
            end
        end
    end,

    book_bees = function(ctx)
        ctx.attacker:MakeGenericCommander()

        SummonAllies(ctx, "beeguard", JOKER_PREFAB.WICKERBOTTOM.BEES, JOKER_PREFAB.WICKERBOTTOM.BEES_DURATION, function(bee)
            SpawnFX("bee_poof_big", bee)
            bee:AddToArmy(ctx.attacker)
        end)
    end,

    book_temperature = function(ctx)
        PlaySound(ctx.target, "dontstarve/characters/walter/slingshot/freeze")

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WICKERBOTTOM.RADIUS)) do
            OEDebuffsDefs.Chilled_Apply(ent, nil, true)
            Freeze(ent, JOKER_PREFAB.WICKERBOTTOM.COLDNESS)
        end
    end,

    book_web = function(ctx)
        local web = SpawnFX("book_web_ground", ctx.pos)

        if web ~= nil then
            web:DoTaskInTime(JOKER_PREFAB.WICKERBOTTOM.WEB_DURATION, function(web)
                if web.task ~= nil then
                    web.task:Cancel()
                    web.task = nil
                end

                web.AnimState:PlayAnimation("despawn")
                web:ListenForEvent("animover", web.Remove)
            end)
        end
    end,
}

AddJoker("wickerbottom",
{
    fn = function(ctx)
        local books = shuffleArray(table.getkeys(WICKERBOTTOM_BOOKS))

        for i = 1, math.min(#books, JOKER_PREFAB.WICKERBOTTOM.BOOKS) do
            local book = books[i]

            Delay(ctx, (i - 1) * 0.9, function()
                if IsAlive(ctx.target) then
                    ctx.pos = ctx.target:GetPosition()
                end

                local fx = SpawnFX("balatro_deck_book_fx", ctx.pos)

                if fx ~= nil then
                    fx:OnSetBook(book)
                end

                PlaySound(ctx.attacker, "dontstarve/common/use_book")

                Delay(ctx, 0.7, function()
                    WICKERBOTTOM_BOOKS[book](ctx)
                end)
            end)
        end
    end,
})

-- Silence the Voices: Lucy slashes the target three times inflicting different Debuffs. Increased damage against Treeguards.
local WOODIE_SLASHES =
{
    { time = 5  * FRAMES, fn = function(ctx, target) Sunder(target, 1) end },
    { time = 15 * FRAMES, fn = function(ctx, target) OEDebuffsDefs.Bleeding_Apply(target, ctx.attacker, nil, 1) end },
    { time = 27 * FRAMES, fn = function(ctx, target) Knockback(ctx, target, 1.5) end },
}

AddJoker("woodie",
{
    fn = function(ctx)
        if not IsAlive(ctx.target) then
            return
        end

        local fx = AttachFX("balatro_deck_lucy_fx", ctx.target, GetSizeScale(ctx.target))

        if fx ~= nil then
            fx:OnSay(STRINGS.LUCY.balatro_deck)
        end

        for i, slash in ipairs(WOODIE_SLASHES) do
            Delay(ctx, slash.time, function()
                local target = ctx.target

                if IsAlive(target) then
                    local damage = JOKER_PREFAB.WOODIE.DAMAGE[i] * (target:HasTag("leif") and JOKER_PREFAB.WOODIE.LEIF_MULT or 1)

                    PlaySound(target, "dontstarve/wilson/attack_whoosh")
                    PlaySound(target, "dontstarve/wilson/use_axe_tree")

                    DealDamage(ctx, target, damage)

                    if IsAlive(target) then
                        slash.fn(ctx, target)
                    end
                end
            end)
        end
    end,
})

-- Unforeseen: Traps nearby targets inside an Invisible Box, preventing them from moving or attacking. It may backfire.
local WES_BOX_PST = 6 * FRAMES -- Length of the box_pst animation.

local function OnCloseBox(ent)
    if ent._balatro_deck_box ~= nil then
        for _, fx in ipairs(ent._balatro_deck_box.fx) do
            if fx:IsValid() then
                fx:KillFX()
            end
        end
    end
end

local function OnRemoveBox(ent)
    local box = ent._balatro_deck_box

    if box == nil then
        return
    end

    OnCloseBox(ent)

    ent._balatro_deck_box = nil

    box.task:Cancel()
    box.closetask:Cancel()

    if ent.components.rooted ~= nil then
        ent.components.rooted:RemoveSource(box.fx[1])
    end

    -- Moves right away instead of waiting for the next brain update.
    if ent.brain ~= nil and IsAlive(ent) then
        ent.brain:ForceUpdate()
    end

    ent:RemoveEventCallback("death", OnRemoveBox)
end

local function OnApplyBox(ent)
    OnRemoveBox(ent)

    local scale = GetSizeScale(ent) * JOKER_PREFAB.WES.BOX_SCALE
    local box = { fx = {} }

    table.insert(box.fx, AttachFX("balatro_deck_box_back_fx", ent, scale))
    table.insert(box.fx, AttachFX("balatro_deck_box_front_fx", ent, scale))

    if ent.components.combat ~= nil then
        ent.components.combat:BlankOutAttacks(JOKER_PREFAB.WES.DURATION)
    end

    if ent.components.locomotor ~= nil then
        ent.components.locomotor:Stop()
    end

    -- Can't be moved by anything, not even by leaps or charges.
    if ent.components.rooted == nil then
        ent:AddComponent("rooted")
    end

    ent.components.rooted:AddSource(box.fx[1])

    box.closetask = ent:DoTaskInTime(JOKER_PREFAB.WES.DURATION - WES_BOX_PST, OnCloseBox)
    box.task = ent:DoTaskInTime(JOKER_PREFAB.WES.DURATION, OnRemoveBox)

    ent._balatro_deck_box = box

    ent:ListenForEvent("death", OnRemoveBox)
end

AddJoker("wes",
{
    fn = function(ctx)
        if math.random() < JOKER_PREFAB.WES.BACKFIRE_CHANCE then
            OnApplyBox(ctx.attacker)
        else
            for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WES.RADIUS)) do
                OnApplyBox(ent)
            end
        end

        PlaySound(ctx.attacker, "dontstarve/common/place_structure_wood")

        if ctx.attacker.components.sanity ~= nil then
            ctx.attacker.components.sanity:DoDelta(JOKER_PREFAB.WES.SANITY)
        end
    end,
})

-- Umbral Onslaught: Summons six Shadow Clones of Maxwell that lunges at the target.
AddJoker("waxwell",
{
    fn = function(ctx)
        local target = IsAlive(ctx.target) and ctx.target or FindEnemies(ctx, JOKER_PREFAB.WAXWELL.RADIUS)[1]

        if target == nil then
            return
        end

        local shadowlunger = ctx.attacker.components.shadowlunger

        if shadowlunger == nil then
            shadowlunger = ctx.attacker:AddComponent("shadowlunger")
            shadowlunger:SetAutoSummon(false) -- Only the joker summons them, not consecutive hits.
        end

        shadowlunger:Summon(target,
        {
            build         = "waxwell",
            count         = JOKER_PREFAB.WAXWELL.SHADOWS,
            max_active    = JOKER_PREFAB.WAXWELL.SHADOWS * 2, -- Two jokers in a row still get all the clones.
            damage        = JOKER_PREFAB.WAXWELL.DAMAGE,
        })
    end,
})

-- Winnehild's Battle Cry: Calls down a Lightning Strike. For a while, Wigfrid and nearby survivors restore Health and Sanity by attacking.
local function OnRemoveBattlecry(player)
    local buff = player._balatro_deck_battlecry

    if buff == nil then
        return
    end

    player._balatro_deck_battlecry = nil

    buff.task:Cancel()

    player:RemoveEventCallback("onhitother", buff.onhitother)
    player:RemoveEventCallback("death", OnRemoveBattlecry)
end

local function OnBattlecryHit(player, data)
    if data == nil or data.target == nil or not IsLifeDrainable(data.target) or (data.damageresolved or data.damage or 0) <= 0 then
        return
    end

    Heal(player, JOKER_PREFAB.WATHGRITHR.BUFF_HEALTH)

    if player.components.sanity ~= nil then
        player.components.sanity:DoDelta(JOKER_PREFAB.WATHGRITHR.BUFF_SANITY, true)
    end
end

local function OnApplyBattlecry(player)
    local buff = player._balatro_deck_battlecry

    if buff ~= nil then
        buff.task:Cancel() -- Only renews it.
    else
        buff = { onhitother = OnBattlecryHit }

        player._balatro_deck_battlecry = buff

        player:ListenForEvent("onhitother", buff.onhitother)
        player:ListenForEvent("death", OnRemoveBattlecry)
    end

    buff.task = player:DoTaskInTime(JOKER_PREFAB.WATHGRITHR.BUFF_DURATION, OnRemoveBattlecry)

    SpawnFX("balatro_deck_battlecry_fx", player)
    PlaySound(player, "dontstarve/common/lava_arena/spell/battle_cry")
end

AddJoker("wathgrithr",
{
    fn = function(ctx)
        SpawnFX("lightning", ctx.pos)

        for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WATHGRITHR.RADIUS)) do
            Shock(ctx, ent, JOKER_PREFAB.WATHGRITHR.DAMAGE)
        end

        for _, player in ipairs(FindAllyPlayers(ctx.attacker, JOKER_PREFAB.WATHGRITHR.BUFF_RADIUS)) do
            OnApplyBattlecry(player)
        end

        if ctx.attacker.components.singinginspiration ~= nil then
            ctx.attacker.components.singinginspiration:DoDelta(JOKER_PREFAB.WATHGRITHR.INSPIRATION)
        end
    end,
})

-- Arachnid Alliance: Summons five random Spiders to fight by your side for a while.
local function OnBlockSpiderPickup(spider)
    if spider.components.inventoryitem ~= nil then
        spider.components.inventoryitem.canbepickedup = false
        spider.components.inventoryitem.canbepickedupalive = false
        spider.components.inventoryitem.trappable = false
    end
end

local function OnSummonSpider(spider)
    spider:RemoveTag("canbetrapped")

    if spider.components.lootdropper ~= nil then
        spider.components.lootdropper.trappable = false
    end

    if spider.components.eater ~= nil then
        spider.components.eater.CanEat = function() return false end
        spider.components.eater.PrefersToEat = function() return false end
    end

    if spider.components.trader ~= nil then
        spider.components.trader:Disable()
    end

    OnBlockSpiderPickup(spider)

    -- Spiders can be picked up again when they get a leader or fall asleep.
    spider:ListenForEvent("startleashing", OnBlockSpiderPickup)
    spider:ListenForEvent("gotosleep", OnBlockSpiderPickup)
end

AddJoker("webber",
{
    fn = function(ctx)
        SummonAllies(ctx, function()
            return JOKER_PREFAB.WEBBER.PREFABS[math.random(#JOKER_PREFAB.WEBBER.PREFABS)]
        end, JOKER_PREFAB.WEBBER.SPIDERS, JOKER_PREFAB.WEBBER.DURATION, OnSummonSpider)
    end,
})

-- Call of the Night: Charlie snaps her fingers, calling upon the Darkness to strike the target.
local function SnapFX(ctx)
    local fx = SpawnPrefab("balatro_deck_snap_fx")

    if fx == nil then
        return
    end

    local height = JOKER_PREFAB.WINONA.SNAP_HEIGHT

    if ctx.target:IsValid() then
        local scale = ctx.target.Transform:GetScale()

        fx.entity:SetParent(ctx.target.entity)

        fx.Transform:SetPosition(0, height * GetSizeScale(ctx.target) / scale, 0)
        fx.Transform:SetScale(1 / scale, 1 / scale, 1 / scale)
    else
        fx.Transform:SetPosition(ctx.pos.x, height, ctx.pos.z)
    end
end

AddJoker("winona",
{
    fn = function(ctx)
        SnapFX(ctx)

        -- The snap happens on this frame.
        Delay(ctx, 21 * FRAMES, function()
            if ctx.target:IsValid() then
                ctx.pos = ctx.target:GetPosition()
            end

            PlaySound(ctx.target, "dontstarve/charlie/attack")
            ShakeAllCameras(CAMERASHAKE.FULL, 0.3, 0.02, 0.4, ctx.attacker, 20)

            for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WINONA.RADIUS)) do
                SpawnFX("balatro_deck_darkness_fx", ent, GetSizeScale(ent))
                DealDamage(ctx, ent, ent == ctx.target and JOKER_PREFAB.WINONA.DAMAGE or JOKER_PREFAB.WINONA.DAMAGE_AREA, "darkness")
            end
        end)
    end,
})

-- Culinary Delight: Restores half of the Hunger of Warly and nearby survivors. Warly forgets the food he ate.
AddJoker("warly",
{
    fn = function(ctx)
        for _, player in ipairs(FindAllyPlayers(ctx.attacker, JOKER_PREFAB.WARLY.RADIUS)) do
            if player.components.hunger ~= nil then
                player.components.hunger:DoDelta(player.components.hunger.max * JOKER_PREFAB.WARLY.HUNGER_PERCENT)
            end

            AttachFX("balatro_deck_feast_fx", player)

            if player.SoundEmitter ~= nil then
                player.SoundEmitter:PlaySound("dontstarve/wilson/eat", "balatro_deck_eat")

                player:DoTaskInTime(1, function(player)
                    player.SoundEmitter:KillSound("balatro_deck_eat")
                end)
            end
        end

        local foodmemory = ctx.attacker.components.foodmemory

        if foodmemory ~= nil then
            for _, food in pairs(foodmemory.foods) do
                food.task:Cancel()
            end

            foodmemory.foods = {}
        end
    end,
})

--[[
AddJoker("warly",
{
    fn = function(ctx)
        for _, player in ipairs(FindAllyPlayers(ctx.attacker, JOKER_PREFAB.WARLY.RADIUS)) do
            local combat = player.components.combat

            Heal(player, JOKER_PREFAB.WARLY.HEAL)
            SpawnFX("farm_plant_happy", player)

            combat.externaldamagemultipliers:SetModifier("balatro_deck", JOKER_PREFAB.WARLY.DAMAGE_MULT, "warly")
            combat.externaldamagetakenmultipliers:SetModifier("balatro_deck", JOKER_PREFAB.WARLY.DAMAGE_TAKEN_MULT, "warly")

            if player._balatro_deck_mealtask ~= nil then
                player._balatro_deck_mealtask:Cancel()
            end

            player._balatro_deck_mealtask = player:DoTaskInTime(JOKER_PREFAB.WARLY.DURATION, function(player)
                player._balatro_deck_mealtask = nil
                combat.externaldamagemultipliers:RemoveModifier("balatro_deck", "warly")
                combat.externaldamagetakenmultipliers:RemoveModifier("balatro_deck", "warly")
            end)
        end
    end,
})
]]--

-- Soul Snatcher: Steals half of the target's souls and the next Soul Hop is free.
local WortoxSoulCommon

local function OnInitSouls()
    if WortoxSoulCommon ~= nil then
        return
    end

    WortoxSoulCommon = require("prefabs/wortox_soul_common")

    local _GetNumSouls = WortoxSoulCommon.GetNumSouls
    local _SpawnSoulsAt = WortoxSoulCommon.SpawnSoulsAt
    local _GiveSouls = WortoxSoulCommon.GiveSouls

    WortoxSoulCommon.GetNumSouls = function(victim, ...)
        return victim._balatro_deck_souls or _GetNumSouls(victim, ...)
    end

    WortoxSoulCommon.SpawnSoulsAt = function(victim, numsouls, ...)
        if numsouls > 0 then
            return _SpawnSoulsAt(victim, numsouls, ...)
        end
    end

    WortoxSoulCommon.GiveSouls = function(inst, num, ...)
        if num > 0 then
            return _GiveSouls(inst, num, ...)
        end
    end
end

-- Only the Soul Hop is free, other effects that spend Souls through this function still need to pay.
local function OnFreeSoulHop(inst)
    if inst.TryToPortalHop == nil then
        return
    end

    inst._balatro_deck_freehop = true

    if inst._balatro_deck_portalhop ~= nil then
        return
    end

    inst._balatro_deck_portalhop = inst.TryToPortalHop

    inst.TryToPortalHop = function(inst, ...)
        if inst._balatro_deck_freehop and inst.sg ~= nil and inst.sg.currentstate.name == "portal_jumpin_pre" then
            inst._balatro_deck_freehop = nil

            return true
        end

        return inst._balatro_deck_portalhop(inst, ...)
    end
end

AddJoker("wortox",
{
    fn = function(ctx)
        OnInitSouls()

        local target = ctx.target

        if IsAlive(target) and WortoxSoulCommon.HasSoul(target) then
            local souls = WortoxSoulCommon.GetNumSouls(target)
            local stolen = math.ceil(souls * JOKER_PREFAB.WORTOX.SOULS_PERCENT)

            target._balatro_deck_souls = souls - stolen

            WortoxSoulCommon.SpawnSoulsAt(target, stolen)
        end

        OnFreeSoulHop(ctx.attacker)
    end,
})

-- Death Blossom: Bramble Spikes erupt from the target and spread to nearby targets.
AddJoker("wormwood",
{
    fn = function(ctx)
        local current = ctx.target
        local visited = {}
        local damaged = {}

        local function Bloom(num)
            if current ~= nil and current:IsValid() then
                ctx.pos = current:GetPosition()
                visited[current] = true
            end

            local fx = SpawnPrefab("bramblefx_armor")

            if fx ~= nil then
                fx:SetFXOwner(ctx.attacker)
                fx.damage = JOKER_PREFAB.WORMWOOD.DAMAGE
                fx.ignore = damaged -- Shared, so each target is only damaged once.
                fx.Transform:SetPosition(ctx.pos:Get())
            end

            if num >= JOKER_PREFAB.WORMWOOD.JUMPS then
                return
            end

            Delay(ctx, JOKER_PREFAB.WORMWOOD.INTERVAL, function()
                current = nil

                for _, ent in ipairs(FindEnemies(ctx, JOKER_PREFAB.WORMWOOD.RADIUS)) do
                    if not visited[ent] then
                        current = ent
                        break
                    end
                end

                if current ~= nil then
                    Bloom(num + 1)
                end
            end)
        end

        damaged[ctx.attacker] = true

        Bloom(1)
    end,
})

-- Tidecaller: Increases Wetness and Summons Merm Guards to fight by your side for a while.
AddJoker("wurt",
{
    fn = function(ctx)
        SpawnFX("splash_green", ctx.attacker)
        PlaySound(ctx.attacker, "turnoftides/common/together/water/splash/large")

        if ctx.attacker.components.moisture ~= nil then
            ctx.attacker.components.moisture:DoDelta(ctx.attacker.components.moisture:GetMaxMoisture() * JOKER_PREFAB.WURT.MOISTURE_PERCENT)
        end

        SummonAllies(ctx, "mermguard", JOKER_PREFAB.WURT.MERMS, JOKER_PREFAB.WURT.DURATION, function(merm)
            SpawnFX("merm_spawn_fx", merm)
        end)
    end,
})

-- Pinetree Resolve: Walter and nearby survivors deal more damage and take less damage. Woby can't buck Walter off.
local function OnRemoveGoodGirl(player)
    if player._balatro_deck_goodgirl == nil then
        return
    end

    player._balatro_deck_goodgirl:Cancel()
    player._balatro_deck_goodgirl = nil

    player:RemoveEventCallback("death", OnRemoveGoodGirl)

    player.components.combat.externaldamagemultipliers:RemoveModifier("balatro_deck", "walter")
    player.components.combat.externaldamagetakenmultipliers:RemoveModifier("balatro_deck", "walter")
end

local function OnApplyGoodGirl(player)
    if player._balatro_deck_goodgirl ~= nil then
        player._balatro_deck_goodgirl:Cancel() -- Only renews it.
    else
        player:ListenForEvent("death", OnRemoveGoodGirl)

        player.components.combat.externaldamagemultipliers:SetModifier("balatro_deck", JOKER_PREFAB.WALTER.DAMAGE_MULT, "walter")
        player.components.combat.externaldamagetakenmultipliers:SetModifier("balatro_deck", JOKER_PREFAB.WALTER.DAMAGE_TAKEN_MULT, "walter")
    end

    player._balatro_deck_goodgirl = player:DoTaskInTime(JOKER_PREFAB.WALTER.DURATION, OnRemoveGoodGirl)

    SpawnFX("wolfgang_mighty_fx", player)
end

AddJoker("walter",
{
    fn = function(ctx)
        PlaySound(ctx.attacker, "dontstarve/characters/walter/woby/big/bark")

        Delay(ctx, 28 * FRAMES, function()
            PlaySound(ctx.attacker, "dontstarve/characters/walter/woby/big/bark")
        end)

        for _, player in ipairs(FindAllyPlayers(ctx.attacker, JOKER_PREFAB.WALTER.RADIUS)) do
            OnApplyGoodGirl(player)
        end
    end,
})

-- Timewinder: Plays the last three cards again and the next card is always an Ace.
local PlayRegularCard

AddJoker("wanda",
{
    fn = function(ctx)
        local history = ctx.history or {}

        for i = 1, #history do
            Delay(ctx, i * 0.3, function()
                PlayRegularCard(ctx, history[#history - i + 1], true)
            end)
        end

        if ctx.deck ~= nil and ctx.deck:IsValid() then
            ctx.deck:OnGuaranteeAce()
        end

        AttachFX("balatro_deck_wanda_fx", ctx.attacker)
    end,
})

-- Playing the cards.
local function CreateContext(attacker, target, pos)
    return
    {
        attacker     = attacker,
        target       = target,
        targetprefab = target ~= nil and target.prefab or nil,
        lifeform     = target ~= nil and IsLifeDrainable(target),
        pos          = pos,
    }
end

-- The card wasn't thrown, so it has to deal its own damage. Used by Wanda.
PlayRegularCard = function(source, id, replay)
    local target = source.target

    if replay and not IsAlive(target) then
        return
    end

    local ctx = CreateContext(source.attacker, target, target ~= nil and target:IsValid() and target:GetPosition() or source.pos)
    local suit, pip = GetSuitAndPip(id)

    ctx.suit    = suit
    ctx.power   = GetPower(pip)
    ctx.maxsuit = pip == KING
    ctx.damage  = GetCardDamage(id, source.attacker)
    ctx.mult    = replay and DECK.JOKERS.WANDA.MULT or 1

    if replay then
        DealDamage(ctx, target, ctx.damage)
    end

    if pip == ACE then
        ACES[suit](ctx)
    else
        ApplySuit(ctx, target)
        RANKS[pip](ctx)
    end
end

-- Before the damage of the thrown card.
local function OnPreHit(id, card, attacker, target)
    if id == JOKER_ID or not CanAct(attacker) then
        return
    end

    local _, pip = GetSuitAndPip(id)

    if pip == 5 then
        OEDebuffsDefs.CritDamage_AddBonus(attacker, card, 1)
        card._critowner = attacker
    elseif pip == JACK and target ~= nil and target:IsValid() then
        OEDebuffsDefs.Looting_Apply(target)
    end
end

local function ClearCrit(card)
    if card._critowner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(card._critowner, card)
        card._critowner = nil
    end
end

-- After the damage of the thrown card. Target may be already dead.
local function OnHit(id, card, attacker, target)
    ClearCrit(card)

    if not CanAct(attacker) or target == nil then
        return
    end

    local pos = target:IsValid() and target:GetPosition() or card:GetPosition()
    local ctx = CreateContext(attacker, target, pos)

    if id == JOKER_ID then
        local key = card.jokerkey

        if key ~= nil and JOKERS[key] ~= nil then
            ctx.history = card.history
            ctx.deck = card.deck
            ctx.damage = GetCardDamage(id, attacker)

            JOKERS[key].fn(ctx)
        end
    else
        PlayRegularCard(ctx, id)
    end
end

return
{
    ATLAS              = ATLAS,
    NUM_CARDS          = NUM_CARDS,
    JOKER_ID           = JOKER_ID,
    JOKERS             = JOKERS,
    JOKER_ALIASES      = JOKER_ALIASES,

    AddJoker           = AddJoker,
    GetJokerKey        = GetJokerKey,
    GetSuitAndPip      = GetSuitAndPip,
    GetCardImage       = GetCardImage,
    GetCardSymbol      = GetCardSymbol,
    GetCardName        = GetCardName,
    GetCardDescription = GetCardDescription,
    GetCardDamage      = GetCardDamage,
    IsAce              = IsAce,
    GetRandomAce       = GetRandomAce,

    BuildPile          = BuildPile,
    EncodeHand         = EncodeHand,
    DecodeHand         = DecodeHand,

    OnPreHit           = OnPreHit,
    OnHit              = OnHit,
    ClearCrit          = ClearCrit,
}