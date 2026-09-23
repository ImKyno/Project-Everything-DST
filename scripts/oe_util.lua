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

OELuckFormulas =
{
    HowlitzerUltConsumeAmmo = CommonChanceLuckAdditiveAbove(0.1),
    BlowpipeAmmoTornadoSpawn = CommonChanceLuckAdditive(0.2),
}