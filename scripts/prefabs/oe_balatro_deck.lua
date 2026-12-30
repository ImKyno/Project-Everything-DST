local BalatroDeckDefs = require("prefabs/oe_balatro_deck_defs")

local assets =
{
    Asset("ANIM", "anim/balatro_deck.zip"),
    Asset("ANIM", "anim/swap_balatro_deck.zip"),

    Asset("IMAGE", "images/hudimages/oe_balatrodeck_cards.tex"),
    Asset("ATLAS", "images/hudimages/oe_balatrodeck_cards.xml"),

    Asset("IMAGE", "images/hudimages/oe_balatrodeck_aura.tex"),
    Asset("ATLAS", "images/hudimages/oe_balatrodeck_aura.xml"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local assets_card =
{
    Asset("ANIM", "anim/balatro_deck.zip"),
    Asset("ANIM", "anim/lavaarena_blowdart_attacks.zip"),
}

local prefabs =
{
    "balatro_deck_card",
    "balatro_deck_held_fx",
    "playing_card",
}

local prefabs_card =
{
    "abigail_vex_debuff",
    "balatro_deck_battlecry_fx",
    "balatro_deck_book_fx",
    "balatro_deck_box_back_fx",
    "balatro_deck_box_front_fx",
    "balatro_deck_darkness_fx",
    "balatro_deck_feast_fx",
    "balatro_deck_fleetfootwork_buff",
    "balatro_deck_lucy_fx",
    "balatro_deck_puff_fx",
    "balatro_deck_snap_fx",
    "balatro_deck_wanda_fx",
    "bee_poof_big",
    "beeguard",
    "book_web_ground",
    "bramblefx_armor",
    "debuff_bleeding_fx",
    "debuff_lifesteal_particles_fx",
    "debuff_slingshotammo_execute_particles_fx",
    "electrichitsparks",
    "electrichitsparks_electricimmune",
    "explode_reskin",
    "explode_small",
    "firesplash_fx",
    "fx_book_sleep",
    "groundpound_fx",
    "groundpoundring_fx",
    "impact",
    "lightning",
    "lucy_classified",
    "merm_spawn_fx",
    "mermguard",
    "shadow_puff_large_front",
    "shadowprotector",
    "shadowtentacle",
    "sleepbomb_burst",
    "spider",
    "spider_dropper",
    "spider_healer",
    "spider_hider",
    "spider_moon",
    "spider_spitter",
    "spider_warrior",
    "splash_green",
    "statue_transition_2",
    "wolfgang_mighty_fx",
    "wortox_soul_spawn",
}

local VISIBLE_CARDS = 3

local tails =
{
    ["tail_5_2"] = 0.15,
    ["tail_5_3"] = 0.15,
    ["tail_5_4"] = 0.2,
    ["tail_5_5"] = 0.8,
    ["tail_5_6"] = 1,
    ["tail_5_7"] = 1,
}

local thintails =
{
    ["tail_5_8"] = 1,
    ["tail_5_9"] = 0.5,
}

local TAIL_COLOURS =
{
    { 0.05, 0.05, 0.05 },
    { 0.10, 0.53, 0.90 },
    { 0.10, 0.65, 0.15 },
    { 0.85, 0.15, 0.15 },
}

local TAIL_JOKER = 5
local TAIL_JOKER_COLOURS = { 4, 2, 3 }

local function OnUpdateHeldFX(inst)
    if inst._heldfx == nil or not inst._heldfx:IsValid() then
        return
    end

    for i = 1, VISIBLE_CARDS do
        inst._heldfx.AnimState:OverrideSymbol("hand"..i, BalatroDeckDefs.GetCardSymbol(inst._pile[#inst._pile - i + 1], inst._heldowner))
    end
end

local function OnRemoveHeldFX(inst)
    if inst._heldfx ~= nil then
        if inst._heldfx:IsValid() then
            inst._heldfx:Remove()
        end

        inst._heldfx = nil
        inst._heldowner = nil
    end
end

local function OnCreateHeldFX(inst, owner)
    OnRemoveHeldFX(inst)

    inst._heldfx = SpawnPrefab("balatro_deck_held_fx")

    if inst._heldfx ~= nil then
        inst._heldowner = owner
        inst._heldfx:OnAttachToOwner(owner)
    end
end

local function OnUpdateHand(inst)
    local pile = inst._pile
    local top = #pile

    inst._hand:set(BalatroDeckDefs.EncodeHand(pile[top], pile[top - 1], pile[top - 2], inst._throws))

    OnUpdateHeldFX(inst)
end

-- There's always enough cards to fill the hand, a new shuffled deck goes under the last ones.
local function OnRefillPile(inst)
    if #inst._pile >= VISIBLE_CARDS then
        return false
    end

    local pile = BalatroDeckDefs.BuildPile(inst._usejokers and TUNING.OE_BALATRO_DECK.JOKERS_PER_DECK or 0)

    for _, id in ipairs(inst._pile) do
        table.insert(pile, id)
    end

    inst._pile = pile
    inst._heldjokers = 0

    return true
end

-- Characters without a joker never see one, the jokers stay out of the pile until someone that has one uses the deck.
local function OnUpdateJokers(inst, owner)
    inst._usejokers = BalatroDeckDefs.GetJokerKey(owner) ~= nil

    if inst._usejokers then
        for i = 1, inst._heldjokers do
            table.insert(inst._pile, math.random(math.max(1, #inst._pile - VISIBLE_CARDS)), BalatroDeckDefs.JOKER_ID)
        end

        inst._heldjokers = 0
    else
        for i = #inst._pile, 1, -1 do
            if inst._pile[i] == BalatroDeckDefs.JOKER_ID then
                table.remove(inst._pile, i)
                inst._heldjokers = inst._heldjokers + 1
            end
        end
    end

    OnRefillPile(inst)
    OnUpdateHand(inst)
end

local function OnDrawCard(inst)
    local id = table.remove(inst._pile)

    inst._throws = (inst._throws + 1) % 1024

    if OnRefillPile(inst) then
        inst.SoundEmitter:PlaySound("balatro/cards/shuffle")
    end

    OnUpdateHand(inst)

    return id
end

-- The next card will always be an ace.
local function OnGuaranteeAce(inst)
    local pile = inst._pile

    for i = #pile, 1, -1 do
        if BalatroDeckDefs.IsAce(pile[i]) then
            table.insert(pile, table.remove(pile, i))
            OnUpdateHand(inst)

            return
        end
    end

    -- All the aces were already played.
    table.insert(pile, BalatroDeckDefs.GetRandomAce())

    OnUpdateHand(inst)
end

local function OnGetHand(inst)
    return BalatroDeckDefs.DecodeHand(inst._hand:value())
end

local function OnProjectileLaunched(inst, attacker, target, card)
    if card == nil then
        return
    end

    local id = OnDrawCard(inst)

    card:OnSetCard(id, attacker, inst._history, inst)

    -- Wanda's joker.
    if id ~= BalatroDeckDefs.JOKER_ID then
        table.insert(inst._history, id)

        if #inst._history > VISIBLE_CARDS then
            table.remove(inst._history, 1)
        end
    end

    -- The card has its own weapon component, so the deck has to be worn out here.
    if inst.components.finiteuses ~= nil and not inst.components.finiteuses:IgnoresCombatDurabilityLoss() then
        local uses = inst.components.weapon.attackwearmultipliers:Get()

        if attacker ~= nil and attacker.components.efficientuser ~= nil then
            uses = uses * (attacker.components.efficientuser:GetMultiplier(ACTIONS.ATTACK) or 1)
        end

        inst.components.finiteuses:Use(uses)
    end
end

local function OnSetMusic(owner, enable)
    if owner.player_classified ~= nil and owner.player_classified.balatrodeckmusic ~= nil then
        owner.player_classified.balatrodeckmusic:set(enable)
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        owner.AnimState:ClearOverrideSymbol("swap_object") -- The cards are a different entity. See balatro_deck_held_fx.

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")

        OnCreateHeldFX(inst, owner)
        OnUpdateJokers(inst, owner)
        OnSetMusic(owner, true)
    end
end

local function OnUnequip(inst, owner)
    OnRemoveHeldFX(inst)

    if owner ~= nil then
        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")

        OnSetMusic(owner, false)
    end
end

local function OnEquipToModel(inst, owner)
    OnRemoveHeldFX(inst)

    if owner ~= nil then
        owner.AnimState:OverrideSymbol("swap_object", "swap_balatro_deck", "swap_balatro_deck")

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

local function OnFinished(inst)
    local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner

    inst:Remove()
end

local function OnRepaired(inst, doer)
    if doer ~= nil then
        doer:PushEvent("repair")

        if doer.SoundEmitter ~= nil then
            doer.SoundEmitter:PlaySound("balatro/cards/pickup_UI")
        end
    end
end

-- Decks only lose the cards needed for the repair instead of being entirely consumed.
local function OnRepairWithDeck(inst, doer, deckcontainer)
    local finiteuses = inst.components.finiteuses

    if finiteuses ~= nil then
        local missing = finiteuses.total - finiteuses:GetUses()
        local cards = math.min(math.ceil(missing / TUNING.OE_MISC.PLAYING_CARD.REPAIR_VALUE), deckcontainer:Count())

        if cards <= 0 then
            return false
        end

        finiteuses:Repair(cards * TUNING.OE_MISC.PLAYING_CARD.REPAIR_VALUE)

        for i = 1, cards do
            deckcontainer:RemoveCard()
        end

        OnRepaired(inst, doer)

        return true
    end
end

local function OnSave(inst, data)
    data.pile = inst._pile
    data.history = inst._history
    data.heldjokers = inst._heldjokers > 0 and inst._heldjokers or nil
end

local function OnLoadCards(cards, maxid)
    local ret = {}

    for _, id in ipairs(cards or {}) do
        if type(id) == "number" and id >= 1 and id <= maxid then
            table.insert(ret, id)
        end
    end

    return ret
end

local function OnLoad(inst, data)
    if data ~= nil and data.pile ~= nil then
        inst._pile = OnLoadCards(data.pile, BalatroDeckDefs.JOKER_ID)
        inst._history = OnLoadCards(data.history, BalatroDeckDefs.NUM_CARDS)
        inst._heldjokers = data.heldjokers or 0

        OnRefillPile(inst)
        OnUpdateHand(inst)
    end
end

local function OnDropped(inst)
    inst.AnimState:PlayAnimation("drop")
    inst.AnimState:PushAnimation("idle", true)
end

local function OnCreateTail(thintail, colour)
    local inst = CreateEntity()

    inst.entity:SetCanSleep(false)

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.AnimState:SetBank("lavaarena_blowdart_attacks")
    inst.AnimState:SetBuild("lavaarena_blowdart_attacks")
    inst.AnimState:PlayAnimation(weighted_random_choice(thintail and thintails or tails))

    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetMultColour(0, 0, 0, 1)
    inst.AnimState:SetAddColour(colour[1], colour[2], colour[3], 0)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function OnUpdateCardTail(inst)
    local suit = inst._tail:value()

    if suit == 0 or not inst.entity:IsVisible() then
        return
    end

    if suit == TAIL_JOKER then
        inst.tailcount = inst.tailcount % #TAIL_JOKER_COLOURS + 1
        suit = TAIL_JOKER_COLOURS[inst.tailcount]
    end

    local x, y, z = inst.AnimState:GetSymbolPosition("swap_card")

    if x == nil or y == nil or z == nil then
        return
    end

    local tail = OnCreateTail(inst.thintailcount > 0, TAIL_COLOURS[suit])

    tail.Transform:SetPosition(x, y, z)
    tail.Transform:SetRotation(inst.Transform:GetRotation())

    if inst.thintailcount > 0 then
        inst.thintailcount = inst.thintailcount - 1
    end
end

local function OnSetCard(inst, id, attacker, history, deck)
    inst.cardid = id
    inst.deck = deck
    inst.jokerkey = id == BalatroDeckDefs.JOKER_ID and BalatroDeckDefs.GetJokerKey(attacker) or nil
    inst.history = { unpack(history) }

    inst._tail:set(id == BalatroDeckDefs.JOKER_ID and TAIL_JOKER or (BalatroDeckDefs.GetSuitAndPip(id)))

    inst.AnimState:OverrideSymbol("swap_card", BalatroDeckDefs.GetCardSymbol(id, attacker))

    if inst.components.weapon ~= nil then
        inst.components.weapon:SetDamage(BalatroDeckDefs.GetCardDamage(id, attacker))
    end
end

local function OnCardThrown(inst, owner, target, attacker)
    if attacker ~= nil then
        if inst.components.projectile ~= nil then
            inst.components.projectile.owner = attacker
        end

        if attacker.SoundEmitter ~= nil then
            attacker.SoundEmitter:PlaySound("dontstarve/wilson/attack_whoosh")
        end
    end
end

local function OnCardPreHit(inst, attacker, target)
    if inst.cardid ~= nil then
        BalatroDeckDefs.OnPreHit(inst.cardid, inst, attacker, target)
    end
end

local function OnCardHit(inst, attacker, target)
    if target ~= nil and target:IsValid() and target.components.combat ~= nil then
        local fx = SpawnPrefab("impact")

        if fx ~= nil then
            fx.entity:AddFollower():FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
            fx:FacePoint(inst.Transform:GetWorldPosition())
        end
    end

    if inst.cardid ~= nil then
        BalatroDeckDefs.OnHit(inst.cardid, inst, attacker, target)
    end

    inst:Remove()
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "med", 0.1, 0.8)

    inst.AnimState:SetBank("balatro_deck")
    inst.AnimState:SetBuild("balatro_deck")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("weapon")
    inst:AddTag("thrown")
    inst:AddTag("rangedweapon")
    inst:AddTag("balatro_deck")

    inst._hand = net_uint(inst.GUID, "balatro_deck._hand", "balatrodeckhanddirty")

    inst.OnGetHand = OnGetHand

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._pile = {}
    inst._history = {}

    inst._throws = 0
    inst._heldjokers = 0

    inst._usejokers = true

    OnRefillPile(inst)
    OnUpdateHand(inst)

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModel)
    inst.components.equippable.dapperness = TUNING.CRAZINESS_SMALL
    inst.components.equippable.is_magic_dapperness = true

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_BALATRO_DECK.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_BALATRO_DECK.USES)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    if TUNING.OE_BALATRO_DECK.CAN_REPAIR then
        inst:AddComponent("repairable")
        inst.components.repairable.repairmaterial = MATERIALS.CARDS
        inst.components.repairable.onrepaired = OnRepaired
        inst.components.repairable.finiteusesrepairable = true
        inst.components.repairable.noannounce = true

        local _Repair = inst.components.repairable.Repair

        inst.components.repairable.Repair = function(self, doer, repair_item, ...)
            if repair_item ~= nil and repair_item.components.deckcontainer ~= nil then
                return OnRepairWithDeck(inst, doer, repair_item.components.deckcontainer)
            end

            return _Repair(self, doer, repair_item, ...)
        end
    end

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.OE_BALATRO_DECK.DAMAGE.MIN)
    inst.components.weapon:SetRange(TUNING.OE_BALATRO_DECK.RANGE.MIN, TUNING.OE_BALATRO_DECK.RANGE.MAX)
    inst.components.weapon:SetProjectile("balatro_deck_card")
    inst.components.weapon:SetOnProjectileLaunched(OnProjectileLaunched)

    inst.OnGuaranteeAce = OnGuaranteeAce

    inst:ListenForEvent("ondropped", OnDropped)
    inst:ListenForEvent("onremove", OnRemoveHeldFX)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)

    MakeHauntableLaunch(inst)

    return inst
end

local function cardfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("balatro_deck")
    inst.AnimState:SetBuild("balatro_deck")
    inst.AnimState:PlayAnimation("spin_loop", true)

    inst:AddTag("weapon")
    inst:AddTag("projectile")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst._tail = net_tinybyte(inst.GUID, "balatro_deck_card._tail")

    if not TheNet:IsDedicated() then
        inst.tailcount = 0
        inst.thintailcount = math.random(2, 4)

        inst:AddComponent("updatelooper")
        inst.components.updatelooper:AddOnUpdateFn(OnUpdateCardTail)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.OnSetCard = OnSetCard

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.OE_BALATRO_DECK.DAMAGE.MIN)
    inst.components.weapon:SetRange(TUNING.OE_BALATRO_DECK.RANGE.MIN, TUNING.OE_BALATRO_DECK.RANGE.MAX)

    inst:AddComponent("projectile")
    inst.components.projectile:SetHoming(true)
    inst.components.projectile:SetHitDist(1)
    inst.components.projectile:SetSpeed(TUNING.OE_BALATRO_DECK.SPEED)
    inst.components.projectile:SetRange(TUNING.OE_BALATRO_DECK.RANGE.MAX * 2)
    inst.components.projectile:SetOnThrownFn(OnCardThrown)
    inst.components.projectile:SetOnPreHitFn(OnCardPreHit)
    inst.components.projectile:SetOnHitFn(OnCardHit)
    inst.components.projectile:SetOnMissFn(inst.Remove)

    inst:ListenForEvent("onremove", BalatroDeckDefs.ClearCrit)

    return inst
end

return Prefab("balatro_deck", fn, assets, prefabs),
Prefab("balatro_deck_card", cardfn, assets_card, prefabs_card)