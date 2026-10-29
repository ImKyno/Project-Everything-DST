local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/rockygauntlet.zip"),
    Asset("ANIM", "anim/swap_rockygauntlet.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs =
{
    "rockyclaw",
    "rope",
}

local function OnAttack(inst, owner, target)
    if target ~= nil and target:IsValid() then
        inst.SoundEmitter:PlaySound("dontstarve/creatures/rocklobster/clawsnap", "clawsnap", 0.6)

        OEDebuffsDefs.Sunder_Apply(target)
    end
end

local function OnUpdateHandSymbol(inst, owner)
    if owner ~= nil then
        owner.AnimState:ClearOverrideSymbol("hand")
        owner.AnimState:ClearOverrideSymbol("swap_object")

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner.AnimState:OverrideItemSkinSymbol("hand", skin_build, "hand", inst.GUID, "swap_rockygauntlet")
        else
            owner.AnimState:OverrideSymbol("hand", "swap_rockygauntlet", "hand")
        end
    end
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        OnUpdateHandSymbol(inst, owner)

        if owner.components.combat ~= nil then
            inst._min_attack_period = owner.components.combat.min_attack_period
            owner.components.combat:SetAttackPeriod(inst._min_attack_period * inst.attackspeedsource_mult)
        end
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("unequipskinneditem", inst:GetSkinName())
        end

        owner.AnimState:ClearOverrideSymbol("hand")
        owner.AnimState:ClearOverrideSymbol("swap_object") -- This is here just for not showing objects when unnequiping.

        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")

        if owner.components.skinner ~= nil then
            owner.components.skinner:SetSkinMode() -- Re-applies hand skins.
        end

        if owner.components.combat ~= nil then
            if inst._min_attack_period ~= nil then
                owner.components.combat:SetAttackPeriod(inst._min_attack_period)
            end
        end
    end

    inst._min_attack_period = nil
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("rockygauntlet")
    inst.AnimState:SetBuild("rockygauntlet")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("tool")
    inst:AddTag("punch")
    inst:AddTag("weapon")
    inst:AddTag("attackspeedsource")

    inst.pickupsound = "rock"
    inst.foleysound = "dontstarve/movement/foley/marblearmour"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.attackspeedsource_mult = TUNING.OE_ROCKYGAUNTLET.MIN_ATTACK_PERIOD_MULT

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(true)

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.OE_ROCKYGAUNTLET.DAMAGE)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable.walkspeedmult = TUNING.OE_ROCKYGAUNTLET.SLOW

    inst:AddComponent("tool")
    inst.components.tool:SetAction(ACTIONS.HAMMER, TUNING.OE_ROCKYGAUNTLET.EFFICIENCY.HAMMER)
    inst.components.tool:EnableToughWork(true)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_ROCKYGAUNTLET.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_ROCKYGAUNTLET.USES)
    inst.components.finiteuses:SetConsumption(ACTIONS.ATTACK, 1)
    inst.components.finiteuses:SetConsumption(ACTIONS.HAMMER, 3)
    inst.components.finiteuses:SetOnFinished(inst.Remove)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("rockygauntlet", fn, assets, prefabs)