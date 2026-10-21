local _G = GLOBAL

local STAVES =
{
    ["firestaff_upgraded"] = "redstaff",
    ["icestaff_upgraded"]  = "bluestaff",
    ["wagstaff_tracker"]   = "diviningrod",
}

local STAFF_FX =
{
    ["firestaff_upgraded"] = "firestaff_upgraded_fx",
    ["icestaff_upgraded"]  = "icestaff_upgraded_fx",
}

local function GetStaffSymbol(staffname)
    return STAVES[staffname] or staffname
end

local function RemoveStaffFX(inst)
    if inst._staff_fx ~= nil then
        inst._staff_fx:Remove()
        inst._staff_fx = nil
    end
end

local function ShowStaffFX(inst, staffname)
    RemoveStaffFX(inst)

    local fx_prefab = STAFF_FX[staffname]

    if fx_prefab == nil then
        return
    end

    local fx = _G.SpawnPrefab(fx_prefab)

    inst._staff_fx = fx

    fx.entity:SetParent(inst.entity)

    if fx.Follower ~= nil then
        fx.Follower:FollowSymbol(inst.GUID, "swap_staffs", 0, 0, 0)
    else
        fx.Transform:SetPosition(0, 0, 0)
    end
end

local function ApplyStaffSymbol(inst, item)
    local staffname
    local skin_build

    if type(item) == "table" then
        staffname = item.prefab
        skin_build = item:GetSkinBuild()
    else
        staffname = item
    end

    local custom_symbol = STAVES[staffname]

    if custom_symbol == nil then
        RemoveStaffFX(inst)
        return
    end

    if skin_build ~= nil and type(item) == "table" then
        inst.AnimState:OverrideItemSkinSymbol("swap_staffs", skin_build, custom_symbol, item.GUID, "staffs_upgraded")
    else
        inst.AnimState:OverrideSymbol("swap_staffs", "staffs_upgraded", custom_symbol)
    end

    ShowStaffFX(inst, staffname)
end

local function GetCurrentStaff(inst)
    if inst._staffinst ~= nil then
        return inst._staffinst
    end

    if inst.components.pickable ~= nil and inst.components.pickable.caninteractwith then
        return inst.components.pickable.product
    end

    return nil
end

local function MoonbasePostInit(inst)
    if not _G.TheWorld.ismastersim then
        return
    end

    if inst.components.trader ~= nil then
        local _abletoaccepttest = inst.components.trader.abletoaccepttest

        inst.components.trader:SetAbleToAcceptTest(function(moonbase, item, ...)
            if item ~= nil and STAVES[item.prefab] ~= nil then
                return true
            end

            return _abletoaccepttest ~= nil and _abletoaccepttest(moonbase, item, ...)
        end)

        local _onaccept = inst.components.trader.onaccept

        if _onaccept ~= nil then
            inst.components.trader.onaccept = function(moonbase, giver, item, ...)
                local ret = { _onaccept(moonbase, giver, item, ...) }

                ApplyStaffSymbol(moonbase, item)

                return _G.unpack(ret)
            end
        end
    end

    local _OnLoad = inst.OnLoad

    if _OnLoad ~= nil then
        inst.OnLoad = function(moonbase, data, ...)
            local ret = { _OnLoad(moonbase, data, ...) }

            local staff = GetCurrentStaff(moonbase)

            if staff ~= nil then
                ApplyStaffSymbol(moonbase, staff)
            else
                RemoveStaffFX(moonbase)
            end

            return _G.unpack(ret)
        end
    end

    inst:ListenForEvent("onremove", function()
        RemoveStaffFX(inst)
    end)

    inst:ListenForEvent("picked", function()
        RemoveStaffFX(inst)
    end)
end

AddPrefabPostInit("moonbase", MoonbasePostInit)