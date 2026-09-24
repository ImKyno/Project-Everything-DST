local _G = GLOBAL

local BLACKGEM_DEFENSE      = TUNING.OE_MISC.BLACKGEM.CRABKING.DEFENSE
local BLACKGEM_MAX_DEFENSE  = TUNING.OE_MISC.BLACKGEM.CRABKING.MAX_DEFENSE
local BLACKGEM_DEFENSE_KEY  = "blackgem"
local BLACKGEM_DECOR        = "gems_black"

local function CountBlackGems(inst)
    local count = 0

    if inst.socketed then
        for _, data in ipairs(inst.socketed) do
            if data.itemprefab == "blackgem" then
                count = count + 1
            end
        end
    end

    return count
end

local function FixBlackGemDecor(inst)
    if inst.socketed == nil then
        return
    end

    for _, gem in ipairs(inst.socketed) do
        if gem.itemprefab == "blackgem" then
            inst.AnimState:OverrideSymbol("gem"..gem.slot, "gems_upgraded_crab_king", BLACKGEM_DECOR)
        end
    end
end

local function UpdateBlackGemDefense(inst)
    if inst.components.health ~= nil then
        local count = CountBlackGems(inst)

        inst.blackgemcount = count

        local modifier = math.min(count * BLACKGEM_DEFENSE, BLACKGEM_MAX_DEFENSE)

        inst.components.health.externalabsorbmodifiers:SetModifier(inst, modifier, BLACKGEM_DEFENSE_KEY)
    end
end

-- Reflection Chance/Damage
-- 0-1 gems : 0%  / 0% 
-- 2   gems : 10% / 10%
-- 3   gems : 15% / 15%
-- 4   gems : 20% / 20%
-- 5   gems : 25% / 25%
-- 6   gems : 30% / 30%
-- 7   gems : 35% / 35%
-- 8+ gems  : 40% / 40%
local function GetBlackGemReflectData(inst)
    local count = inst.blackgemcount or 0

    if count >= 8 then
        return 0.40, 0.40
    elseif count >= 7 then
        return 0.35, 0.35
    elseif count >= 6 then
        return 0.30, 0.30
    elseif count >= 5 then
        return 0.25, 0.25
    elseif count >= 4 then
        return 0.20, 0.20
    elseif count >= 3 then
        return 0.15, 0.15
    elseif count >= 2 then
        return 0.10, 0.10
    end

    return 0, 0
end

local function OnBlackGemAttacked(inst, data)
    if data ~= nil then
        local attacker = data.attacker
        local damage = data.damage

        if attacker == nil or damage == nil or damage <= 0 then
            return
        end

        if attacker == inst then
            return
        end

        if attacker.components.health ~= nil and not attacker.components.health:IsDead() then
            local reflect_chance, reflect_percent = GetBlackGemReflectData(inst)

            if reflect_chance <= 0 or reflect_percent <= 0 then
                return
            end

            if math.random() > reflect_chance then
                return
            end

            local reflect_damage = damage * reflect_percent

            if reflect_damage <= 0 then
                return
            end

            if attacker.components.combat ~= nil then
                attacker.components.combat:GetAttacked(inst, reflect_damage)
            end
        end
    end
end

local function CrabKingPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst.blackgemcount = 0

    local _UpdateGemCount = inst.UpdateGemCount

    inst.UpdateGemCount = function(inst, ...)
        if _UpdateGemCount ~= nil then
            _UpdateGemCount(inst, ...)
        end

        UpdateBlackGemDefense(inst)
    end

    if inst.components.trader ~= nil then
        local _onaccept = inst.components.trader.onaccept

        inst.components.trader.onaccept = function(inst, giver, item, ...)
            if _onaccept ~= nil then
                _onaccept(inst, giver, item, ...)
            end

            if item ~= nil and item.prefab == "blackgem" then
                UpdateBlackGemDefense(inst)
                FixBlackGemDecor(inst)
            end
        end
    end

    local _OnLoadPostPass = inst.OnLoadPostPass

    inst.OnLoadPostPass = function(inst, newents, data, ...)
        if _OnLoadPostPass ~= nil then
            _OnLoadPostPass(inst, newents, data, ...)
        end

        UpdateBlackGemDefense(inst)
        FixBlackGemDecor(inst)
    end

    UpdateBlackGemDefense(inst)

    inst:ListenForEvent("attacked", OnBlackGemAttacked)
end

AddPrefabPostInit("crabking", CrabKingPostInit)