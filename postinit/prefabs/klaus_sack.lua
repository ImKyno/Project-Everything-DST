local _G = GLOBAL

local function KlausSackPostInit(inst)
    inst:AddTag("klaus_sack") -- For Naughty Compass.

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.maprevealable == nil then
        inst:AddComponent("maprevealable")
    end

    if inst.components.maprevealable ~= nil then
        inst.components.maprevealable:AddRevealSource(inst, "compassklausbearer")
        inst.components.maprevealable:SetIconPriority(15)
    end
end

AddPrefabPostInit("klaus_sack", KlausSackPostInit)