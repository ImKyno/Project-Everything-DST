local _G = GLOBAL

local function MosquitoPostInit(inst)
    inst:AddTag("dartsammo")
end

AddPrefabPostInit("mosquito", MosquitoPostInit)