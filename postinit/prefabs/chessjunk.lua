-- GEMS DROP SOURCE - For finding this file easily.
local _G = GLOBAL

local CHESS_JUNKS =
{
    "chessjunk",
    "chessjunk1",
    "chessjunk2",
    "chessjunk3",
}

local function ChessJunkPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("blackgem", 0.05)
    end
end

for k, v in pairs(CHESS_JUNKS) do
    AddPrefabPostInit(v, ChessJunkPostInit)
end