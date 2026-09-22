local _G = GLOBAL

-- Blowpipe.
_G.blowpipe_init_fn = function(inst, build_name)
    _G.basic_init_fn(inst, build_name, "blowpipe")
    inst.AnimState:SetBank(build_name)
end

_G.blowpipe_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "blowpipe")
    inst.AnimState:SetBank("blowpipe")
end

-- Thulecite Splitter.
_G.blowpipe_ruins_init_fn = function(inst, build_name)
    _G.basic_init_fn(inst, build_name, "blowpipe_ruins")
    inst.AnimState:SetBank(build_name)
end

_G.blowpipe_ruins_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "blowpipe_ruins")
    inst.AnimState:SetBank("blowpipe")
end

-- Scorched Staff uses the same skins as the Fire Staff.
local firestaff_skins = _G.PREFAB_SKINS["firestaff"]

if firestaff_skins ~= nil then
    _G.PREFAB_SKINS["firestaff_upgraded"] = firestaff_skins
    _G.PREFAB_SKINS_IDS["firestaff_upgraded"] = {}

    for i, skin in ipairs(firestaff_skins) do
        _G.PREFAB_SKINS_IDS["firestaff_upgraded"][skin] = i
        local has_item, modified_time = _G.TheInventory:CheckOwnershipGetLatest(skin)
    end
end

_G.firestaff_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "firestaff")

    if inst.prefab == "firestaff_upgraded" then
        inst.AnimState:SetBuild("staffs_upgraded")
        inst.skin_sound = nil
    end
end

-- Chilled Staff uses the same skins as the Ice Staff.
local icestaff_skins = _G.PREFAB_SKINS["icestaff"]

if icestaff_skins ~= nil then
    _G.PREFAB_SKINS["icestaff_upgraded"] = icestaff_skins
    _G.PREFAB_SKINS_IDS["icestaff_upgraded"] = {}

    for i, skin in ipairs(icestaff_skins) do
        _G.PREFAB_SKINS_IDS["icestaff_upgraded"][skin] = i
        local has_item, modified_time = _G.TheInventory:CheckOwnershipGetLatest(skin)
    end
end

_G.icestaff_clear_fn = function(inst)
    _G.basic_clear_fn(inst, "icestaff")

    if inst.prefab == "icestaff_upgraded" then
        inst.AnimState:SetBuild("staffs_upgraded")
        inst.skin_sound = nil
    end
end