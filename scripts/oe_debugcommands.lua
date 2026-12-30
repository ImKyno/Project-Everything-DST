local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local RANGED_WEAPONS =
{
    "blowpipe",
    "blowpipe_pierce",
    "blowpipe_ruins",
    "boomerang",
    "firestaff",
    "firestaff_upgraded",
    "icestaff",
    "icestaff2",
    "icestaff3",
    "icestaff_upgraded",
    "howlitzer",
}

local BLOWPIPEAMMO =
{
    "blowpipeammo_common",
    "blowpipeammo_heavy",
    "blowpipeammo_fire",
    "blowpipeammo_sleep",
    "blowpipeammo_electric",
    "blowpipeammo_sundering",
    "blowpipeammo_moose",
    "blowpipeammo_malbatross",
}

local RING_GEMS =
{
    "accessory_redring",
    "accessory_bluering",
    "accessory_purplering",
    "accessory_yellowring",
    "accessory_orangering",
    "accessory_greenring",
    "accessory_blackring",
}

local DUMMY_TARGETS =
{
    "punchingbag",
    "punchingbag_lunar",
    "punchingbag_shadow",
}

function c_giveallrangedweapons()
    local player = ConsoleCommandPlayer()

    if player ~= nil then
        c_select(player)

        for k, v in pairs(RANGED_WEAPONS) do
            c_give(v, nil, true)
        end
    end
end

function c_giveallblowpipeammo()
    local player = ConsoleCommandPlayer()

    if player ~= nil then
        c_select(player)

        for k, v in pairs(BLOWPIPEAMMO) do
            c_give(v, 120, true)
        end
    end
end

function c_giveallringgems()
    local player = ConsoleCommandPlayer()

    if player ~= nil then
        c_select(player)

        for k, v in pairs(RING_GEMS) do
            c_give(v, nil, true)
        end
    end
end

function c_spawndummytargets(spacing)
    local pos = ConsoleWorldPosition()
    local x, y, z = pos:Get()
    local spacing = spacing or 1.8

    for i, prefab in ipairs(DUMMY_TARGETS) do
        local bag = SpawnPrefab(prefab)

        local offset = (i - 2) * spacing
        bag.Transform:SetPosition(x + offset, y, z)
    end
end

function c_getcriticalstrikechance()
    local player = ConsoleCommandPlayer()

    if player ~= nil then
        print("---------- Critical Strike Chance ----------")

        local base_chance
        local data = player._critdamage_data

        if data.getchance ~= nil then
            base_chance = data.getchance(player, data)
        else
            local minchance = data.chance_min or TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MIN
            local maxchance = data.chance_max or TUNING.OE_DEBUFFS.CRITDAMAGE.CHANCE.MAX

            base_chance = minchance + (maxchance - minchance) * (data.chance or 0)
        end

        print(string.format("Base Critical Strike Chance: %.2f%%", base_chance * 100))

        local total_bonus = 0

        for i, bonus in pairs(data.bonuses or {}) do
            local bonus_chance = bonus.chance

            if type(bonus_chance) == "function" then
                bonus_chance = bonus_chance(player)
            end

            bonus_chance = bonus_chance or 0
            total_bonus = total_bonus + bonus_chance

            print(string.format("Bonus [%s]: %+.2f%%", tostring(i), bonus_chance * 100))
        end

        local total_chance = base_chance + total_bonus

        print("--------------------------------------------")
        print(string.format("Total Bonus: %+.2f%%", total_bonus * 100))
        print(string.format("Total Critical Strike Chance: %.2f%%", total_chance * 100))
        print("--------------------------------------------")
    end
end

function c_gotojimbo()
    local player = ConsoleCommandPlayer()
    local jimbo = c_findnext("balatro_machine")

    if player == nil or jimbo == nil then
        print("JIMBO does not exist in this world.")

        return
    end

    local pos = jimbo:GetPosition()
    local offset = FindWalkableOffset(pos, math.random() * TWOPI, 2.5, 12, true) or Vector3(0, 0, 0)

    player.Physics:Teleport((pos + offset):Get())
    player:SnapCamera()

    if TheWorld.components.playingcardsmanager ~= nil then
        local deck = TheWorld.components.playingcardsmanager:MakeDeck(TUNING.OE_BALATRO_DECK.TRADE.CARDS)

        player.components.inventory:GiveItem(deck)
    end
end

function c_startbleeding(hemorrhage)
    local player = ConsoleCommandPlayer()

    if player == nil then
        return
    end

    if not OEDebuffsDefs.Bleeding_CanBleed(player) then
        print("This character is immune to Bleeding and Hemorrhage.")

        return
    end

    if OEDebuffsDefs.Bleeding_IsProtected(player) then
        print("The equipped armor is preventing Bleeding and Hemorrhage.")

        return
    end

    if hemorrhage then
        OEDebuffsDefs.Hemorrhage_Apply(player)

        print(string.format("Hemorrhage Stacks: %d", OEDebuffsDefs.Hemorrhage_GetStacks(player)))
    else
        OEDebuffsDefs.Bleeding_Apply(player)

        print(string.format("Bleeding Stacks: %d", OEDebuffsDefs.Bleeding_GetStacks(player)))
    end
end