local _G = GLOBAL

local function WX78ModuleThiefPostInit(inst)
    local function OnPickName(inst)
        if math.random() < 0.01 then
            if inst.components.named ~= nil then
                inst.components.named.possiblenames = _G.STRINGS.NAMES.WX78MODULE_THIEF_RANDOM
                inst.components.named:PickNewName()
            end
        end
    end

    inst:AddTag("_named")

    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:RemoveTag("_named")

    inst:AddComponent("named")

    inst:DoTaskInTime(0, OnPickName)
end

AddPrefabPostInit("wx78module_thief", WX78ModuleThiefPostInit)