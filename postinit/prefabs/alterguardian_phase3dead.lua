local _G = GLOBAL

local function AlterGuardianPhase3DeadPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("accessory_moon_pendant",     1.00)
        inst.components.lootdropper:AddChanceLoot("accessory_opalpreciousring", 0.25)
    end
end

AddPrefabPostInit("alterguardian_phase3dead", AlterGuardianPhase3DeadPostInit)