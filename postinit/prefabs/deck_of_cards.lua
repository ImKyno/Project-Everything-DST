local _G = GLOBAL

local function OnMakeRepairer(inst)
    if inst.components.repairer == nil then
        inst:AddComponent("repairer")
        inst.components.repairer.repairmaterial = _G.MATERIALS.CARDS
        inst.components.repairer.finiteusesrepairvalue = TUNING.OE_MISC.PLAYING_CARD.REPAIR_VALUE
    end
end

local function DeckOfCardsPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.tradable == nil then
        inst:AddComponent("tradable")
    end

    OnMakeRepairer(inst)
end

local function PlayingCardPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    OnMakeRepairer(inst)
end

AddPrefabPostInit("deck_of_cards", DeckOfCardsPostInit)
AddPrefabPostInit("playing_card", PlayingCardPostInit)