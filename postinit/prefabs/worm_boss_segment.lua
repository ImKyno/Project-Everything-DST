-- GEMS DROP SOURCE - For finding this file easily.
local _G = GLOBAL

local function GenerateLoot(inst)
    if math.random() < TUNING.OE_MISC.BLACKGEM.WORM_BOSS.CHANCE then
        local item = _G.SpawnPrefab("blackgem")

        if item ~= nil then
            inst.components.lootdropper:FlingItem(item)
        end
    end
end

local function OnAnimOver(inst)
    if inst.AnimState:IsCurrentAnimation("segment_death_pst") then
        for i = 1, 3 do
            GenerateLoot(inst)
        end
    end
end

local function WormBossSegmentPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("animover", OnAnimOver)
end

AddPrefabPostInit("worm_boss_segment", WormBossSegmentPostInit)