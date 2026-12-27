local assets =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
}

local assets_held =
{
    Asset("ANIM", "anim/balatro_deck.zip"),
}

local assets_lucy =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
    Asset("ANIM", "anim/swap_lucy_axe.zip"),
}

local assets_book =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
    Asset("ANIM", "anim/books.zip"),
}

local assets_feast =
{
    Asset("ANIM", "anim/balatro_deck_fx.zip"),
    Asset("ANIM", "anim/cook_pot_food.zip"),
}

local assets_puff =
{
    Asset("ANIM", "anim/smoke_puff_small.zip"),
}

local assets_battlecry =
{
    Asset("ANIM", "anim/lavaarena_attack_buff_effect.zip"),
}

local assets_darkness =
{
    Asset("ANIM", "anim/player_hit_darkness.zip"),
}

local FEAST_DISHES =
{
    "meatballs",
    "bonestew",
    "dragonpie",
    "waffles",
    "honeyham",
    "baconeggs",
    "perogies",
    "turkeydinner"
}

-- Cards on the hand: only the backs are visible unless the survivor is facing away from the camera.
local function OnRemoveHeld(inst)
    if inst._owner ~= nil and inst._owner.highlightchildren ~= nil then
        table.removearrayvalue(inst._owner.highlightchildren, inst)
    end
end

local function OnSetHighlightOwner(inst, owner)
    owner.highlightchildren = owner.highlightchildren or {}

    table.insert(owner.highlightchildren, inst)

    inst._owner = owner
    inst.OnRemoveEntity = OnRemoveHeld
end

local function OnHeldReplicated(inst)
    local owner = inst.entity:GetParent()

    if owner ~= nil then
        OnSetHighlightOwner(inst, owner)
    end
end

local function OnAttachToOwner(inst, owner)
    inst.entity:SetParent(owner.entity)
    inst.Follower:FollowSymbol(owner.GUID, "swap_object", nil, nil, nil, true)

    if owner.components.colouradder ~= nil then
        owner.components.colouradder:AttachChild(inst)
    end

    if owner.components.bloomer ~= nil then
        owner.components.bloomer:AttachChild(inst)
    end

    if not TheNet:IsDedicated() then
        OnSetHighlightOwner(inst, owner)
    end
end

local function heldfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()

    inst.Transform:SetEightFaced()

    inst.AnimState:SetBank("balatro_deck")
    inst.AnimState:SetBuild("balatro_deck")
    inst.AnimState:PlayAnimation("swap")

    inst:AddTag("FX")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = OnHeldReplicated

        return inst
    end

    inst.OnAttachToOwner = OnAttachToOwner

    inst.persists = false

    return inst
end

local function KillBoxFX(inst)
    if inst.killed then
        return
    end

    inst.killed = true

    inst.AnimState:PlayAnimation(inst.anim.."_pst")
    inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength(), inst.Remove)
end

local function MakeBoxFX(name, anim, offset)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        inst.AnimState:SetBank("balatro_deck_fx")
        inst.AnimState:SetBuild("balatro_deck_fx")
        inst.AnimState:PlayAnimation(anim.."_pre")
        inst.AnimState:PushAnimation(anim.."_loop", true)

        inst.AnimState:SetFinalOffset(offset)

        inst:AddTag("FX")
        inst:AddTag("NOCLICK")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.anim = anim

        inst.KillFX = KillBoxFX

        inst.persists = false

        return inst
    end

    return Prefab(name, fn, assets)
end

local function KillBattlecryFX(inst)
    if inst.killed then
        return
    end

    inst.killed = true

    inst.AnimState:PlayAnimation("out")
    inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength(), inst.Remove)
end

local function battlecryfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("lavaarena_attack_buff_effect")
    inst.AnimState:SetBuild("lavaarena_attack_buff_effect")
    inst.AnimState:PlayAnimation("in")
    inst.AnimState:PushAnimation("idle", true)

    inst.AnimState:SetFinalOffset(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.KillFX = KillBattlecryFX

    inst.persists = false

    return inst
end

local function MakeOneShotFX(name, data)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        inst.AnimState:SetBank(data.bank or "balatro_deck_fx")
        inst.AnimState:SetBuild(data.build or "balatro_deck_fx")
        inst.AnimState:PlayAnimation(data.anim)

        inst.AnimState:SetFinalOffset(3)

        if data.override ~= nil then
            inst.AnimState:OverrideSymbol(unpack(data.override))
        end

        inst:AddTag("FX")
        inst:AddTag("NOCLICK")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        if data.master_postinit ~= nil then
            data.master_postinit(inst)
        end

        inst:ListenForEvent("animover", inst.Remove)

        return inst
    end

    return Prefab(name, fn, data.assets or assets)
end

local function OnSetBook(inst, book)
    inst.AnimState:PlayAnimation(book)
end

local function OnSetDishes(inst)
    local dishes = shuffleArray(shallowcopy(FEAST_DISHES))

    for i = 1, 4 do
        inst.AnimState:OverrideSymbol("dish"..i, "cook_pot_food", dishes[i])
    end
end

return Prefab("balatro_deck_held_fx", heldfn, assets_held),
Prefab("balatro_deck_battlecry_fx", battlecryfn, assets_battlecry),

MakeBoxFX("balatro_deck_box_front_fx", "box_front", 3),
MakeBoxFX("balatro_deck_box_back_fx", "box_back", -3),

MakeOneShotFX("balatro_deck_lucy_fx",
{
    anim     = "lucy",
    assets   = assets_lucy,
    override = { "swap_lucy_axe", "swap_lucy_axe", "swap_Lucy_axe" },
}),

MakeOneShotFX("balatro_deck_book_fx",
{
    anim               = "book_brimstone",
    assets             = assets_book,
    override           = { "books01", "books", "books01" },

    master_postinit    = function(inst)
        inst.OnSetBook = OnSetBook
    end,
}),

MakeOneShotFX("balatro_deck_feast_fx",
{
    anim            = "feast",
    assets          = assets_feast,
    master_postinit = OnSetDishes,
}),

MakeOneShotFX("balatro_deck_puff_fx",
{
    bank   = "small_puff",
    build  = "smoke_puff_small",
    anim   = "puff",
    assets = assets_puff,
}),

MakeOneShotFX("balatro_deck_darkness_fx",
{
    bank   = "wilson",
    build  = "player_hit_darkness",
    anim   = "hit_darkness",
    assets = assets_darkness,
})