local _G = GLOBAL

-- Can't use "tentacle_pillar" tag because the hole also has it.
local function TentaclePillarPostInit(inst)
    inst:AddTag("tentacle_pillar_alive")
end

AddPrefabPostInit("tentacle_pillar", TentaclePillarPostInit)