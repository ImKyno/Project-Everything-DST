local _G = GLOBAL

local LUNARTHRALLS =
{
    "mutatedhound",
    "mutated_penguin",
    "lunarfrog",
    "spider_moon",
    "merm_lunar",
    "mutatedbuzzard_gestalt",
    "lunarthrall_plant",
    "lunar_grazer",
    "gestalt_guard",
    "gestalt_guard_evolved",
}

local function OnAttacked(inst, data)
    local attacker = data ~= nil and data.attacker or nil

    if attacker ~= nil and _G.OEWX78IsLunarbot(attacker) then
        inst.lunarbot_target = attacker
        inst.lunarbot_time = _G.GetTime()
    end
end

local function OnShouldAggro(inst, target)
    if not _G.OEWX78IsLunarbot(target) then
        return true
    end

    return inst.lunarbot_target == target and inst.lunarbot_time ~= nil
    and _G.GetTime() - inst.lunarbot_time < TUNING.OE_WX78_MODULES.LUNARBOT.RETALIATION_TIME
end

local function LunarThrallPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil then
        inst.components.combat:SetShouldAggroFn(OnShouldAggro)
    end

    inst:ListenForEvent("attacked", OnAttacked)
end

for k, v in pairs(LUNARTHRALLS) do
    AddPrefabPostInit(v, LunarThrallPostInit)
end