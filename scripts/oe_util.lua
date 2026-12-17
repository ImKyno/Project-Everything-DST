local UpvalueHacker = require("tools/oe_upvaluehacker")

function OESetItemsAnnounceStrings(item, strings)
    for character, str in pairs(strings) do
        STRINGS.CHARACTERS[string.upper(character)][string.upper(item)] = str
    end
end

function OESetItemsDescribeStrings(item, strings)
    for character, str in pairs(strings) do
        STRINGS.CHARACTERS[string.upper(character)].DESCRIBE[string.upper(item)] = str
    end
end

-- Creates and/or converts strings into table for GetStatus.
function OESetItemsDescribeMultiStrings(item, data)
    item = string.upper(item)

    for character, str in pairs(data.strings) do
        character = string.upper(character)

        local describe = STRINGS.CHARACTERS[character].DESCRIBE
        local current = describe[item]

        if type(current) == "string" then
            describe[item] = { GENERIC = current, [data.key] = str }
        elseif type(current) == "table" then
            current[data.key] = str
        elseif current == nil then
            describe[item] = { [data.key] = str }
        end
    end
end

function OEClearTable(tbl)
    for k, v in pairs(tbl) do
        tbl[k] = nil
    end
end

function OERecipeAlreadyExists(...)
    for _, recipe in ipairs({...}) do
        if AllRecipes[recipe] ~= nil then
            return true
        end
    end

    return false
end

function OEIsEntityAlly(target, attacker)
    if not (target and attacker and target:IsValid() and attacker:IsValid()) then
        return false
    end

    if target == attacker then
        return true
    end

    if attacker.components.combat ~= nil then
        return attacker.components.combat:IsAlly(target)
    end

    return target.components.follower ~= nil and target.components.follower:GetLeader() == attacker
end

function OEIsInCombat(inst)
    local combat = inst.components.combat

    if not combat then
        return false
    end

    local lastattacker = combat.lastattacker

    if lastattacker and lastattacker:IsValid()
    and (lastattacker.components.health == nil or not lastattacker.components.health:IsDead()) then
        if lastattacker.components.combat and lastattacker.components.combat.target == inst then
            return true
        end
    end

    local t = GetTime()

    return (math.max(combat.laststartattacktime or 0, combat.lastdoattacktime or 0) + 6 > t)
    or (combat:GetLastAttackedTime() + 6 > t)
end

function OEAddGemsToWeightedTable(tbl, weight)
    for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
        if tbl[gem] == nil then
            tbl[gem] = weight or 0.1
        end
    end
end

function OEAddGemsToArray(arr)
    for gem, _ in pairs(TUNING.OE_GEMS_LIST) do
        if not table.contains(arr, gem) then
            table.insert(arr, gem)
        end
    end
end

function OEAbsorbTemperatureDamage(inst, damage, damage_per_use, tag)
    if damage <= 0 or damage_per_use == nil or damage_per_use <= 0 then
        return damage
    end

    if inst.components.inventory == nil then
        return damage
    end

    local slots = { EQUIPSLOTS.HANDS, EQUIPSLOTS.BODY, EQUIPSLOTS.HEAD, EQUIPSLOTS.PLAYERACCESSORY }

    for _, slot in ipairs(slots) do
        local item = inst.components.inventory:GetEquippedItem(slot)

        if item ~= nil and item:HasTag(tag) then
            local item_damage_per_use = damage_per_use

            if tag == "absorbsfreezing" then
                item_damage_per_use = item.freezing_damage or damage_per_use
            elseif tag == "absorbsoverheat" then
                item_damage_per_use = item.overheat_damage or damage_per_use
            end

            if item_damage_per_use > 0 then
                if item.components.finiteuses ~= nil then
                    local uses_available = item.components.finiteuses:GetUses()

                    if uses_available > 0 then
                        local uses = math.min(damage / item_damage_per_use, uses_available)
                        local absorbed = uses * item_damage_per_use

                        item.components.finiteuses:Use(uses)
                        damage = damage - absorbed
                    end
                elseif item.components.armor ~= nil and not item.components.armor:IsIndestructible() then
                    local absorbed = math.min(damage, item.components.armor.condition * item_damage_per_use)

                    item.components.armor:TakeDamage(absorbed / item_damage_per_use)
                    damage = damage - absorbed
                elseif item.components.perishable ~= nil and item.components.perishable:IsPerishing() then
                    local absorbed = math.min(damage, item_damage_per_use)
                    local perish_damage = item.perish_damage or 0.01
                    local perish_percent = absorbed / (item_damage_per_use) * perish_damage

                    item.components.perishable:ReducePercent(perish_percent)
                    damage = damage - absorbed
                elseif item.components.fueled ~= nil then
                    local uses_available = item.components.fueled.currentfuel
                    local fuel_per_damage = item.components.fueled.maxfuel * 0.01

                    if uses_available > 0 then
                        local uses = math.min(damage / item_damage_per_use * fuel_per_damage, uses_available)
                        local absorbed = uses / fuel_per_damage * item_damage_per_use

                        item.components.fueled:DoDelta(-uses)
                        damage = damage - absorbed
                    end
                end
            end

            if damage <= 0 then
                return 0
            end
        end
    end

    return damage
end

local function FindThiefLootdropper(components, owner)
    if components == nil then
        return nil
    end

    -- Player.
    for _, component in pairs(components) do
        if component.IsThief ~= nil and component.OnLootStart ~= nil and component:IsThief(owner) then
            return component
        end
    end

    -- WX-78 Modules.
    local chips = owner.components.upgrademoduleowner ~= nil
    and owner.components.upgrademoduleowner:GetModuleTypeCount("thief") or 0

    if chips > 0 then
        component = FindThiefLootdropper(owner.components.upgrademoduleowner.modules, owner)

        if component ~= nil then
            return component
        end
    end
end

function OEThiefLootdropperSource(owner)
    if owner == nil then
        return nil
    end

    local component = FindThiefLootdropper(owner.components, owner)

    if component ~= nil then
        return component
    end

    if owner.components.inventory ~= nil then
        for _, item in pairs(owner.components.inventory.equipslots) do
            if item:IsValid() then
                component = FindThiefLootdropper(item.components, owner)

                if component ~= nil then
                    return component
                end
            end
        end
    end
end

function OEIsSkillActivated(inst, skill)
    return inst.components.skilltreeupdater ~= nil and inst.components.skilltreeupdater:IsActivated(skill)
end

function OEIsWX78PossessedBody(wx)
    return wx ~= nil and wx.prefab == "wx78_possessedbody"
end

function OEIsWX78PossessedBackupBody(wx)
    return wx ~= nil and wx.prefab == "wx78_backupbody" and wx.is_possessed == true
end

function OEWX78BodyUsesTransfer(wx)
    return OEIsWX78PossessedBody(wx) or OEIsWX78PossessedBackupBody(wx)
end

-- Used by Backup/Possessed Body to transfer data.
function OEGetWX78BodyTransferKey(wx, inst)
    if wx == nil or not wx:IsValid() then
        return nil
    end

    -- Possessed Body transfer keeps the same key on the chip.
    -- While the original body is reconstructed through wx78_backupbody.
    if OEWX78BodyUsesTransfer(wx) then
        if inst ~= nil and inst._wx78_transfer_key ~= nil then
            return inst._wx78_transfer_key
        end

        return tostring(wx.GUID)
    end

    return tostring(wx.GUID)
end

function OEWX78IsLunarbot(wx)
    return wx:HasTag("lunarbot")
end

function OEWX78IsShadowbot(wx)
    return wx:HasTag("shadowbot")
end

function OEWX78CanShadowbotDash(wx)
    if not wx:HasTag("shadowbot") then
        return false
    end

    if wx.shadowbot_dash ~= nil and wx.shadowbot_dash:value() then
        return false
    end

    local hunger
    local energy

    if TheWorld.ismastersim then
        hunger = wx.components.hunger ~= nil and wx.components.hunger.current or 0
        energy = wx.components.upgrademoduleowner ~= nil and wx.components.upgrademoduleowner:GetChargeLevel() or 0
    else
        hunger = wx.replica.hunger ~= nil and wx.replica.hunger:GetCurrent() or 0
        energy = wx.wx78_classified ~= nil and wx.wx78_classified.currentenergylevel:value() or 0
    end

    return hunger >= TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWDASH.HUNGER and energy >= 2 -- Energy for at least one chip.
end

function OEIsMonkeyRoyalty(player)
    if player ~= nil and player.components.inventory ~= nil then
        if player.components.inventory:EquipHasTag("monkeyregal") then
            return true
        end
    end

    return false
end

-- UpavalueHacker Stuff.
function OEAddTagToUpvalues(prefab, fn, upvalues, tag)
    for _, upvalue in ipairs(upvalues) do
        local list = UpvalueHacker.GetUpvalue(Prefabs[prefab].fn, fn, upvalue)

        if list ~= nil and not table.contains(list, tag) then
            table.insert(list, tag)
        end
    end
end

-- Luck Stuff.
local function CommonChanceLuckAdditive(mult)
    return function(inst, chance, luck)
        return luck > 0 and chance + ( luck * mult )
    end
end

local function CommonChanceLuckAdditiveAbove(mult)
    return function(inst, chance, luck)
        return chance + math.max(0, luck * mult)
    end
end

local function CommonChanceLuckAdditiveCapped(mult, maxchance)
    return function(inst, chance, luck)
        return luck > 0 and math.min(chance + (luck * mult), maxchance) or chance
    end
end

OELuckFormulas =
{
    HowlitzerUltConsumeAmmo  = CommonChanceLuckAdditiveAbove(0.1),
    BlowpipeAmmoTornadoSpawn = CommonChanceLuckAdditive(0.2),
    CritDamage               = CommonChanceLuckAdditive(0.1),
    GreenRingDuplicateItem   = CommonChanceLuckAdditiveCapped(0.1, 0.4), -- Caps at 40%.
    SlingshotAmmoExecute     = CommonChanceLuckAdditiveCapped(0.1, 0.5),
}