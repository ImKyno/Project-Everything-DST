local _G = GLOBAL

local SHADOWTHRALLS =
{
    "shadowthrall_hands",
    "shadowthrall_horns",
    "shadowthrall_wings",
    "shadowthrall_mouth",
    "ruinsnightmare",
    "crawlingnightmare",
    "nightmarebeak",
    "chest_mimic_revealed",
    "merm_shadow",
    "monkey", -- When it becomes Shadow Splumonkey.
}

local function OnAttacked(inst, data)
    local attacker = data ~= nil and data.attacker or nil

    if attacker ~= nil and _G.OEWX78IsShadowbot(attacker) then
        inst.shadowbot_target = attacker
        inst.shadowbot_time = _G.GetTime()
    end
end

local function OnShouldAggro(inst, target)
    if not _G.OEWX78IsShadowbot(target) then
        return true
    end

    return inst.shadowbot_target == target and inst.shadowbot_time ~= nil
    and _G.GetTime() - inst.shadowbot_time < TUNING.OE_WX78_MODULES.SHADOWBOT.RETALIATION_TIME
end

local function ShadowThrallPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil then
        inst.components.combat:SetShouldAggroFn(OnShouldAggro)
    end

    inst:ListenForEvent("attacked", OnAttacked)
end

local function ShadowThrallParasiteHatPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return
    end

    inst:ListenForEvent("equipped", function(_, data)
        local host = data ~= nil and data.owner or nil

        if host.components.combat == nil or host.shadow_thrall_parasitehat_hooked then
            return
        end

        host.shadow_thrall_parasitehat_hooked = true

        local _shouldaggrofn = host.components.combat.shouldaggrofn

        host.components.combat:SetShouldAggroFn(function(inst, target, ...)
            if not OnShouldAggro(inst, target) then
                return false
            end

            return _shouldaggrofn == nil or _shouldaggrofn(inst, target, ...)
        end)

        host:ListenForEvent("attacked", OnAttacked)
    end)
end

for k, v in pairs(SHADOWTHRALLS) do
    AddPrefabPostInit(v, ShadowThrallPostInit)
end

AddPrefabPostInit("shadow_thrall_parasitehat", ShadowThrallParasiteHatPostInit)