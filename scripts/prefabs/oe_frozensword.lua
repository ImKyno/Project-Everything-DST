local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/frozensword.zip"),
    Asset("ANIM", "anim/swap_frozensword.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local prefabs = {}

local function OnFinished(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst:Remove()
end

local function OnAttack(inst, owner, target)
    if target ~= nil and target:IsValid() then
        inst.SoundEmitter:PlaySound("dontstarve/characters/walter/slingshot/freeze")

        if target.components.freezable ~= nil then
            target.components.freezable:SpawnShatterFX()

            if inst.components.rechargeable ~= nil and inst.components.rechargeable:IsCharged() then
                target.components.freezable:AddColdness(TUNING.OE_FROZENSWORD.COLDNESS.MAX)

                if target.components.burnable ~= nil then
                    if target.components.burnable:IsBurning() then
                        target.components.burnable:Extinguish()
                    elseif target.components.burnable:IsSmoldering() then
                        target.components.burnable:SmotherSmolder()
                    end
                end

                inst.components.rechargeable:Discharge(TUNING.OE_FROZENSWORD.COOLDOWN)
            end
        end
    end
end

local function OnGetDamage(inst)
    local season = TheWorld.state.season
    return season == "winter" and TUNING.OE_FROZENSWORD.DAMAGE.WINTER or TUNING.OE_FROZENSWORD.DAMAGE.NORMAL
end

local function GetSeasonalCritDamageChance()
    return TheWorld.state.season.iswinter and TUNING.OE_FROZENSWORD.CRITDAMAGE.CHANCE.WINTER or TUNING.OE_FROZENSWORD.CRITDAMAGE.CHANCE.NORMAL
end

local function GetSeasonalCritDamageBonus()
    return TheWorld.state.season.iswinter and TUNING.OE_FROZENSWORD.CRITDAMAGE.DAMAGE.WINTER or TUNING.OE_FROZENSWORD.CRITDAMAGE.DAMAGE.NORMAL
end

local function OnRepaired(inst, doer)
    if doer ~= nil then
        doer:PushEvent("repair")
    end
end

local function OnCheckMaterial(inst, repair_item)
    return repair_item ~= nil and repair_item.prefab == "bluegem"
end

local function OnEquip(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_AddBonus(owner, inst, GetSeasonalCritDamageChance, GetSeasonalCritDamageBonus)

        if inst.components.heater ~= nil then
            inst.components.heater:SetThermics(false, true)
        end

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("equipskinneditem", inst:GetSkinName())
            owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, "swap_frozensword", inst.GUID, "swap_frozensword")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_frozensword", "swap_frozensword")
        end

        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

local function OnUnequip(inst, owner)
    if owner ~= nil then
        OEDebuffsDefs.CritDamage_RemoveBonus(owner, inst)

        if inst.components.heater ~= nil then
            inst.components.heater:SetThermics(false, false)
        end

        local skin_build = inst:GetSkinBuild()

        if skin_build ~= nil then
            owner:PushEvent("unequipskinneditem", inst:GetSkinName())
        end

        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "med", 0.05, { 1.1, 0.5, 1.1 }, true, -9)

    inst.AnimState:SetBank("frozensword")
    inst.AnimState:SetBuild("frozensword")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sharp")
    inst:AddTag("weapon")
    inst:AddTag("rechargeable")
    inst:AddTag("HASHEATER")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(OnGetDamage)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("heater")
    inst.components.heater.equippedheat = TUNING.OE_FROZENSWORD.HEAT

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(TUNING.OE_FROZENSWORD.COOLDOWN)
    inst.components.rechargeable:Discharge(0)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.OE_FROZENSWORD.USES)
    inst.components.finiteuses:SetUses(TUNING.OE_FROZENSWORD.USES)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    inst:AddComponent("repairable")
    inst.components.repairable.repairmaterial = MATERIALS.GEM
    inst.components.repairable.noannounce = true
    inst.components.repairable.finiteusesrepairable = true
    inst.components.repairable.onrepaired = OnRepaired
    inst.components.repairable.checkmaterialfn = OnCheckMaterial

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("frozensword", fn, assets, prefabs)