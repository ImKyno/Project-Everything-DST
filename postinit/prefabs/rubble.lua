-- GEMS DROP SOURCE - For finding this file easily.
local _G = GLOBAL

local RUBBLES =
{
    "rubble",
    "rubble_med",
    "rubble_low",
}

local function RubblePostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("blackgem", 0.01)
    end
end

for k, v in pairs(RUBBLES) do
    AddPrefabPostInit(v, RubblePostInit)
end