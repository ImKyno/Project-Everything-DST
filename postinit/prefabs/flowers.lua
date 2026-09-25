local _G = GLOBAL

local function OnBlackRoseDirty(inst)
    if inst._is_black_rose:value() then
        inst.AnimState:SetBuild("black_rose")
    end
end

local function FlowerRosePostInit(inst)
    inst._is_black_rose = _G.net_bool(inst.GUID, "flower_rose._is_black_rose", "blackrosedirty")

    if not _G.TheWorld.ismastersim then
        inst:ListenForEvent("blackrosedirty", OnBlackRoseDirty)

        return inst
    end

    if math.random() < TUNING.OE_ACCESSORIES.BLACK_ROSE.CHANCE then
        inst._is_black_rose:set(true)

        inst.AnimState:SetBuild("black_rose")

        if inst.components.inspectable ~= nil then
            inst.components.inspectable.nameoverride = "accessory_black_rose"
        end

        if inst.components.pickable ~= nil then
            inst.components.pickable:SetUp("accessory_black_rose", 1)
        end
    end
end

AddPrefabPostInit("flower_rose", FlowerRosePostInit)