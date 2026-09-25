local _G = GLOBAL

local function SetupBlackRose(inst)
    inst.AnimState:SetBuild("black_rose")

    if inst.components.inspectable ~= nil then
        inst.components.inspectable.nameoverride = "accessory_black_rose"
    end

    if inst.components.pickable ~= nil then
        inst.components.pickable:SetUp("accessory_black_rose", 1)
    end
end

local function FlowerPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    local _OnLoad = inst.OnLoad

    inst.OnLoad = function(inst, data, ...)
        if _OnLoad ~= nil then
            _OnLoad(inst, data, ...)
        end

        if data ~= nil and data.is_black_rose then
            SetupBlackRose(inst)
        end
    end
end

local function FlowerRosePostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst._is_black_rose = false

    if math.random() < TUNING.OE_ACCESSORIES.BLACK_ROSE.CHANCE then
        inst._is_black_rose = true
        SetupBlackRose(inst)
    end

    local _OnSave = inst.OnSave

    inst.OnSave = function(inst, data, ...)
        if _OnSave ~= nil then
            _OnSave(inst, data, ...)
        end

        data.is_black_rose = inst._is_black_rose or nil
    end
end

AddPrefabPostInit("flower", FlowerPostInit)
AddPrefabPostInit("flower_rose", FlowerRosePostInit)