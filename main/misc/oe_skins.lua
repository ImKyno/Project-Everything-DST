local _G = GLOBAL

-- Blowpipe.
_G.oe_blowpipe_init_fn = function(inst, build_name)
    _G.basic_init_fn(inst, build_name, "oe_blowpipe")
    inst.AnimState:SetBank(build_name)
end

_G.oe_blowpipe_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "oe_blowpipe")
    inst.AnimState:SetBank("oe_blowpipe")
end

-- Thulecite Splitter.
_G.oe_blowpipe_ruins_init_fn = function(inst, build_name)
    _G.basic_init_fn(inst, build_name, "oe_blowpipe_ruins")
    inst.AnimState:SetBank(build_name)
end

_G.oe_blowpipe_ruins_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "oe_blowpipe_ruins")
    inst.AnimState:SetBank("oe_blowpipe")
end

-- Scorched Staff uses the same skins as the Fire Staff.
local firestaff_skins = _G.PREFAB_SKINS["firestaff"]

if firestaff_skins ~= nil then
    _G.PREFAB_SKINS["oe_firestaff_upgraded"] = firestaff_skins
    _G.PREFAB_SKINS_IDS["oe_firestaff_upgraded"] = {}

    for i, skin in ipairs(firestaff_skins) do
        _G.PREFAB_SKINS_IDS["oe_firestaff_upgraded"][skin] = i
        local has_item, modified_time = _G.TheInventory:CheckOwnershipGetLatest(skin)
    end
end

_G.firestaff_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "firestaff")

    if inst.prefab == "oe_firestaff_upgraded" then
        inst.AnimState:SetBuild("oe_staffs_upgraded")
    end
end

-- Chilled Staff uses the same skins as the Ice Staff.
local icestaff_skins = _G.PREFAB_SKINS["icestaff"]

if icestaff_skins ~= nil then
    _G.PREFAB_SKINS["oe_icestaff_upgraded"] = icestaff_skins
    _G.PREFAB_SKINS_IDS["oe_icestaff_upgraded"] = {}

    for i, skin in ipairs(icestaff_skins) do
        _G.PREFAB_SKINS_IDS["oe_icestaff_upgraded"][skin] = i
        local has_item, modified_time = _G.TheInventory:CheckOwnershipGetLatest(skin)
    end
end

_G.icestaff_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "icestaff")

    if inst.prefab == "oe_icestaff_upgraded" then
        inst.AnimState:SetBuild("oe_staffs_upgraded")
    end
end