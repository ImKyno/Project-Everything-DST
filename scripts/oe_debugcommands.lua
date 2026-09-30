if not TUNING.OE_DEBUG_MODE then
    return
end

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