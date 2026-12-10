local _G                    = GLOBAL
local require               = _G.require
local SpawnPrefab           = _G.SpawnPrefab
local CIRCUIT_BARS          = _G.CIRCUIT_BARS
local OEDebuffsDefs         = require("prefabs/oe_debuffs_defs")
local WX78Common            = require("prefabs/wx78_common")
local WX78ShadowbotShield   = require("prefabs/oe_wx78_shadowbot_shield")
local WX78_MODULES_DEF      = require("wx78_moduledefs")

local module_definitions    = WX78_MODULES_DEF.module_definitions
local oe_module_definitions = {}

local function IsSkillActivated(wx, skill)
    return wx.components.skilltreeupdater ~= nil and wx.components.skilltreeupdater:IsActivated(skill)
end

local function Circuit_SetUpSkillCb(inst, wx, skillnames, activatecb, deactivatecb, isloading)
    local is_one_skill = type(skillnames) == "string"
    local skilltreeupdater = wx.components.skilltreeupdater

    if skilltreeupdater == nil and wx.components.follower ~= nil then
        local leader = wx.components.follower:GetLeader()
        skilltreeupdater = leader and leader.components.skilltreeupdater
    end

    if skilltreeupdater then
        local do_activate = false

        if is_one_skill then
            do_activate = skilltreeupdater:IsActivated(skillnames)
        else
            for skill in pairs(skillnames) do
                if skilltreeupdater:IsActivated(skill) then
                    do_activate = true
                    break
                end
            end
        end

        if do_activate then
            activatecb(inst, wx, isloading)
            inst._circuit_skill_activated = true
        end
    end

    inst._onactivateskill_handler = function(_, data)
        if (is_one_skill and data.skill == skillnames) or (not is_one_skill and skillnames[data.skill]) then
            activatecb(inst, wx, isloading, true)
            inst._circuit_skill_activated = true
        end
    end

    inst._ondeactivateskill_handler = function(_, data)
        if (is_one_skill and data.skill == skillnames) or (not is_one_skill and skillnames[data.skill]) or data.force then
            deactivatecb(inst, wx, isloading)
            inst._circuit_skill_activated = nil
        end
    end

    if wx.isplayer then
        inst:ListenForEvent("onactivateskill_server", inst._onactivateskill_handler, wx)
        inst:ListenForEvent("ondeactivateskill_server", inst._ondeactivateskill_handler, wx)
    elseif wx.components.follower ~= nil then
        inst._onleaderchanged_handler = function(_, data)
            local oldleader = data.old

            if oldleader ~= nil then
                inst:RemoveEventCallback("onactivateskill_server", inst._onactivateskill_handler, oldleader)
                inst:RemoveEventCallback("ondeactivateskill_server", inst._ondeactivateskill_handler, oldleader)
            end

            local newleader = data.new

            if newleader ~= nil then
                inst:ListenForEvent("onactivateskill_server", inst._onactivateskill_handler, newleader)
                inst:ListenForEvent("ondeactivateskill_server", inst._ondeactivateskill_handler, newleader)
            end
        end

        local leader = wx.components.follower:GetLeader()

        if leader ~= nil then
            inst:ListenForEvent("onactivateskill_server", inst._onactivateskill_handler, leader)
            inst:ListenForEvent("ondeactivateskill_server", inst._ondeactivateskill_handler, leader)
        end

        inst:ListenForEvent("leaderchanged", inst._onleaderchanged_handler, wx)
    end
end

local function Circuit_DestroySkillCb(inst, wx)
    if inst._circuit_skill_activated then
        inst._ondeactivateskill_handler(wx, { force = true })
    end

    if wx.isplayer then
        inst:RemoveEventCallback("onactivateskill_server", inst._onactivateskill_handler, wx)
        inst:RemoveEventCallback("ondeactivateskill_server", inst._ondeactivateskill_handler, wx)
    elseif wx.components.follower ~= nil then
        local leader = wx.components.follower:GetLeader()

        if leader ~= nil then
            inst:RemoveEventCallback("onactivateskill_server", inst._onactivateskill_handler, leader)
            inst:RemoveEventCallback("ondeactivateskill_server", inst._ondeactivateskill_handler, leader)
        end

        inst:RemoveEventCallback("leaderchanged", inst._onleaderchanged_handler, wx)
    end

    inst._onactivateskill_handler = nil
    inst._ondeactivateskill_handler = nil
    inst._onleaderchanged_handler = nil
end

-- Juggernaut Circuit.
-- Grants all effects from Super-Hardy, Super-Processing and Super-Gastrogain Circuits combined.
-- Alpha Circuits Tinkering I and II provides all effects from the circuits above.
-- Recipe is scanned from Enlightened W.A.R.B.O.T.
local MAXSTATS_BUFF_SKILLS =
{
    ["wx78_circuitry_alphabuffs_1"] = true,
    ["wx78_circuitry_alphabuffs_2"] = true,
}

local function GetEquippableDapperness(owner, equippable)
    local dapperness = equippable:GetDapperness(owner, owner.components.sanity.no_moisture_penalty)

    if dapperness > 0 then
        local dapperness_mult = 1

        if IsSkillActivated(owner, "wx78_circuitry_alphabuffs_2") then
            for k, v in ipairs(owner.components.upgrademoduleowner:GetAllModules()) do
                if v._skill_maxstats_dapperness_mult and v.components.upgrademodule.activated then
                    dapperness_mult = dapperness_mult + v._skill_maxstats_dapperness_mult
                end
            end
        end

        return dapperness * dapperness_mult
    end

    return dapperness
end

local function MaxStatsOnUpgrade(inst, wx, isloading)
    if wx.components.combat ~= nil then
        local armor = 0

        if IsSkillActivated(wx, "wx78_circuitry_alphabuffs_2") then
            local base_armor = TUNING.SKILLS.WX78.MAXHEALTH_ARMOR_ALPHABUFF_2

            for k, v in ipairs(wx.components.upgrademoduleowner:GetAllModules()) do
                if v._skill_maxstats_armor_mult and v.components.upgrademodule.activated then
                    armor = armor + (base_armor * v._skill_maxstats_armor_mult)
                end
            end
        end

        local damagetakenmult = 1 - armor

        wx.components.combat.externaldamagetakenmultipliers:SetModifier(wx, damagetakenmult, "maxstatsmoduleskill")
    end

    if wx.components.hunger ~= nil then
        if inst._maxstats_skill_burnrate_modifiers ~= nil and (IsSkillActivated(wx, "wx78_circuitry_alphabuffs_2")
        or IsSkillActivated(wx, "wx78_circuitry_alphabuffs_1")) then
            local index = IsSkillActivated(wx, "wx78_circuitry_alphabuffs_2") and 2
            or IsSkillActivated(wx, "wx78_circuitry_alphabuffs_1") and 1

            wx.components.hunger.burnratemodifiers:SetModifier(inst, inst._maxstats_skill_burnrate_modifiers[index])
        else
            wx.components.hunger.burnratemodifiers:SetModifier(inst, inst._maxstats_module_burnrate or 1)
        end
    end

    if wx.components.sanity ~= nil then
        if IsSkillActivated(wx, "wx78_circuitry_alphabuffs_2") then
            wx.components.sanity.get_equippable_dappernessfn = GetEquippableDapperness
            wx.components.sanity.neg_aura_modifiers:SetModifier(inst, TUNING.SKILLS.WX78.MAXSANITY_SANITY_MOD_ALPHABUFF)
        else
            wx.components.sanity.neg_aura_modifiers:RemoveModifier(inst)
        end
    end
end

local function MaxStatsActivate(inst, wx, isloading)
    local maxhealth_boost = TUNING.OE_WX78_MODULES.MAXSTATS.HEALTH * TUNING.OE_WX78_MODULES.MAXSTATS.HEALTH_MULT
    inst._skill_maxstats_armor_mult = TUNING.OE_WX78_MODULES.MAXSTATS.ARMOR_MULT

    if wx.components.health then
        local current_health_percent = wx.components.health:GetPercent()

        wx.components.health.maxhealth = wx.components.health.maxhealth + maxhealth_boost

        if not isloading then
            wx.components.health:SetPercent(current_health_percent)

            local up = maxhealth_boost > 0
            wx:PushEvent("forcehealthpulse", { up = up, down = not up })
        end
    end

    inst._maxstats_module_burnrate = TUNING.OE_WX78_MODULES.MAXSTATS.HUNGER_MULT
    inst._maxstats_skill_burnrate_modifiers =
    {
        TUNING.SKILLS.WX78.MAXHUNGER_SLOWPERCENT_ALPHABUFF,
        TUNING.SKILLS.WX78.MAXHUNGER_SLOWPERCENT_ALPHABUFF_2,
    }

    if wx.components.hunger ~= nil then
        local current_hunger_percent = wx.components.hunger:GetPercent()

        wx.components.hunger:SetMax(wx.components.hunger.max + TUNING.OE_WX78_MODULES.MAXSTATS.HUNGER)
        wx.components.hunger.burnratemodifiers:SetModifier(inst, inst._maxstats_module_burnrate)

        if not isloading then
            wx.components.hunger:SetPercent(current_hunger_percent, false)
        end
    end

    inst._skill_maxstats_dapperness_mult = TUNING.SKILLS.WX78.MAXSANITY_DAPPERNESS_MULT

    if wx.components.sanity ~= nil then
        local current_sanity_percent = wx.components.sanity:GetPercent()

        wx.components.sanity.dapperness = wx.components.sanity.dapperness + TUNING.OE_WX78_MODULES.MAXSTATS.SANITY_MULT
        wx.components.sanity:SetMax(wx.components.sanity.max + TUNING.OE_WX78_MODULES.MAXSTATS.SANITY)

        if not isloading then
            wx.components.sanity:SetPercent(current_sanity_percent, false)
        end
    end

    Circuit_SetUpSkillCb(inst, wx, MAXSTATS_BUFF_SKILLS, MaxStatsOnUpgrade, MaxStatsOnUpgrade, isloading)
end

local function MaxStatsDeactivate(inst, wx)
    local maxhealth_boost = TUNING.OE_WX78_MODULES.MAXSTATS.HEALTH * TUNING.OE_WX78_MODULES.MAXSTATS.HEALTH_MULT

    if wx.components.health ~= nil then
        local current_health_percent = wx.components.health:GetPercent()

        wx.components.health.maxhealth = wx.components.health.maxhealth - maxhealth_boost
        wx.components.health:SetPercent(current_health_percent)
    end

    inst._maxstats_module_burnrate = 1

    if wx.components.hunger ~= nil then
        local current_hunger_percent = wx.components.hunger:GetPercent()

        wx.components.hunger:SetMax(wx.components.hunger.max - TUNING.OE_WX78_MODULES.MAXSTATS.HUNGER)
        wx.components.hunger.burnratemodifiers:SetModifier(inst, 1)
        wx.components.hunger:SetPercent(current_hunger_percent, false)
    end

    if wx.components.sanity ~= nil then
        local current_sanity_percent = wx.components.sanity:GetPercent()

        wx.components.sanity.dapperness = wx.components.sanity.dapperness - TUNING.OE_WX78_MODULES.MAXSTATS.SANITY_MULT
        wx.components.sanity:SetMax(wx.components.sanity.max - TUNING.OE_WX78_MODULES.MAXSTATS.SANITY)
        wx.components.sanity:SetPercent(current_sanity_percent, false)
        wx.components.sanity.neg_aura_modifiers:RemoveModifier(inst)
    end

    Circuit_DestroySkillCb(inst, wx)
end

local MAXSTATS_MODULE_DATA =
{
    name                = "maxstats",
    slots               = 2,
    type                = CIRCUIT_BARS.ALPHA,

    activatefn          = MaxStatsActivate,
    deactivatefn        = MaxStatsDeactivate,

    overridebank        = "wx78_chips_upgraded",
    overridebuild       = "wx78_chips_upgraded",
    overrideminiuibuild = "wx78_status_upgraded",
    overrideuibuild     = "wx78_status_chest_upgraded",
}

table.insert(oe_module_definitions, MAXSTATS_MODULE_DATA)

-- Impervious Circuit
-- Provides 25% waterproofness.
-- Beta Circuits Tinkering II provides more 50% waterproofness.
-- Recipe is scanned from a Tentacle, Big Tentacle or Baby Tentacle.
local function OnStartRain(wx)
    wx:PushEvent("onwx78startrain")
end

local function WaterproofOnUpdate(inst, wx)
    local chips = wx._waterproofchips or 0

    local VALUE = TUNING.OE_WX78_MODULES.WATERPROOF.WATERPROOFNESS
    local MULT = TUNING.OE_WX78_MODULES.WATERPROOF.WATERPROOFNESS_MULT or 1

    local waterproofness = VALUE

    if IsSkillActivated(wx, "wx78_circuitry_betabuffs_2") then
        waterproofness = waterproofness * MULT
    end

    if wx.components.moisture ~= nil then
        -- if chips > 0 and inst.components.upgrademodule ~= nil and inst.components.upgrademodule.activated then
        if chips > 0 then
            wx.components.moisture.waterproofnessmodifiers:SetModifier(inst, waterproofness, "waterproofmoduleskill")
        else
            wx.components.moisture.waterproofnessmodifiers:RemoveModifier(inst, "waterproofmoduleskill")
        end
    end

    local total_waterproofness = waterproofness * chips

    if total_waterproofness >= 1 then
        wx:WatchWorldState("startrain", OnStartRain)

        if wx.components.moisture ~= nil then
            wx.components.moisture:ForceDry(true, wx)
        end
    else
        wx:StopWatchingWorldState("startrain", OnStartRain)

        if wx.components.moisture ~= nil then
            wx.components.moisture:ForceDry(false, wx)
        end
    end
end

local function WaterproofSkillActivate(inst, wx)
    WaterproofOnUpdate(inst, wx)
end

local function WaterproofSkillDeactivate(inst, wx)
    WaterproofOnUpdate(inst, wx)
end

local function WaterproofActivate(inst, wx, isloading)
    wx._waterproofchips = (wx._waterproofchips or 0) + 1

    WaterproofOnUpdate(inst, wx)

    if wx._waterproofchips == 1 then
        wx._waterproofskillcbowner = inst
        Circuit_SetUpSkillCb(inst, wx, "wx78_circuitry_betabuffs_2", WaterproofSkillActivate, WaterproofSkillDeactivate)
    end

    if wx.components.moisture ~= nil then
        local current_waterproofness = wx.components.moisture:GetWaterproofness()

        if current_waterproofness >= 1 then
            if _G.TheWorld.state.israining then
                OnStartRain(wx)
            end
        end
    end
end

local function WaterproofDeactivate(inst, wx)
    wx._waterproofchips = math.max(0, (wx._waterproofchips or 1) - 1)

    if wx._waterproofchips <= 0 then
        Circuit_DestroySkillCb(wx._waterproofskillcbowner or inst, wx)
        wx._waterproofskillcbowner = nil
    end

    WaterproofOnUpdate(inst, wx)

    if wx.components.moisture ~= nil then
        wx.components.moisture.waterproofnessmodifiers:RemoveModifier(inst, "waterproofmoduleskill")
    end
end

local WATERPROOF_MODULE_DATA =
{
    name                = "waterproof",
    slots               = 1,
    type                = CIRCUIT_BARS.BETA,

    activatefn          = WaterproofActivate,
    deactivatefn        = WaterproofDeactivate,

    overridebank        = "wx78_chips_upgraded",
    overridebuild       = "wx78_chips_upgraded",
    overrideminiuibuild = "wx78_status_upgraded",
    overrideuibuild     = "wx78_status_chest_upgraded",
}

table.insert(oe_module_definitions, WATERPROOF_MODULE_DATA)

-- Shadow Harbinger Circuit
-- Shadow Lunge after 3 consecutive hits against the same target.
-- Shadow Creatures and Rift Monsters do not attack on sight.
-- Using a Possessed Shadow Atrium provides Shadow Shield.
-- Beta Circuits Tinkering I:
--- Provides 5% Critical Strike Chance and Damage.
--- Shadow Lunge Cooldown Reduced to 15 seconds cooldown.
--- Shadow Lunge Damaged Increased by 10%.
-- Beta Circuits Tinkering II:
-- Provides 10% Critical Strike Chance and Damage.
--- Shadow Lunge Cooldown Reduced to 10 seconds cooldown.
--- Shadow Lunge Damaged Increased by 20%.
--- Allows to perform Shadowstep a short dash by double tapping a direction.
-- Recipe is scanned from Shrouded Queen.
local SHADOWBOT_BUFF_SKILLS =
{
    ["wx78_circuitry_betabuffs_1"] = true,
    ["wx78_circuitry_betabuffs_2"] = true,
}

local SHADOWBOT_CRIT_CHANCE_BETA_1              = TUNING.OE_WX78_MODULES.SHADOWBOT.CRITDAMAGE.CHANCE.BETA_CIRCUITS_1
local SHADOWBOT_CRIT_DAMAGE_BETA_1              = TUNING.OE_WX78_MODULES.SHADOWBOT.CRITDAMAGE.MODIFIER.BETA_CIRCUITS_1
local SHADOWBOT_CRIT_CHANCE_BETA_2              = TUNING.OE_WX78_MODULES.SHADOWBOT.CRITDAMAGE.CHANCE.BETA_CIRCUITS_2
local SHADOWBOT_CRIT_DAMAGE_BETA_2              = TUNING.OE_WX78_MODULES.SHADOWBOT.CRITDAMAGE.MODIFIER.BETA_CIRCUITS_2

local SHADOWBOT_SHADOWLUNGER_HITS               = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.HITS.NORMAL
local SHADOWBOT_SHADOWLUNGER_HITS_BETA_1        = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.HITS.BETA_CIRCUITS_1
local SHADOWBOT_SHADOWLUNGER_HITS_BETA_2        = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.HITS.BETA_CIRCUITS_2

local SHADOWBOT_SHADOWLUNGER_COOLDOWN           = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.COOLDOWN.NORMAL
local SHADOWBOT_SHADOWLUNGER_COOLDOWN_BETA_1    = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.COOLDOWN.BETA_CIRCUITS_1
local SHADOWBOT_SHADOWLUNGER_COOLDOWN_BETA_2    = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.COOLDOWN.BETA_CIRCUITS_2

local SHADOWBOT_SHADOWLUNGER_DAMAGE             = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.DAMAGE

local SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT        = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.DAMAGE_MULT.NORMAL
local SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT_BETA_1 = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.DAMAGE_MULT.BETA_CIRCUITS_1
local SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT_BETA_2 = TUNING.OE_WX78_MODULES.SHADOWBOT.SHADOWLUNGER.DAMAGE_MULT.BETA_CIRCUITS_2

local function OnSpawnShadowFX(wx)
    local fx = SpawnPrefab("ghostlyelixir_player_shadow_dripfx")

    if fx ~= nil then
        fx.entity:SetParent(wx.entity)
    end
end

local function ShadowbotFXStop(wx)
    if wx._shadowbot_fx_task ~= nil then
        wx._shadowbot_fx_task:Cancel()
        wx._shadowbot_fx_task = nil
    end
end

local function ShadowbotFXStart(wx)
    if wx._shadowbot_fx_task ~= nil then
        return
    end

    wx._shadowbot_fx_task = wx:DoPeriodicTask(math.random(10, 20), function()
        local chips = wx._shadowbotchips or 0
        local hasenergy = wx.components.upgrademoduleowner ~= nil and wx.components.upgrademoduleowner:GetChargeLevel() > 0

        if chips <= 0 then
            ShadowbotFXStop(wx)

            return
        end

        if not hasenergy then
            return
        end

        OnSpawnShadowFX(wx)
    end)

    if wx.components.upgrademoduleowner ~= nil and wx.components.upgrademoduleowner:GetChargeLevel() > 0 then
        OnSpawnShadowFX(wx)
    end
end

local function OnSummonShadows(wx)
    local cooldown = SHADOWBOT_SHADOWLUNGER_COOLDOWN + TUNING.OE_MISC.ULT_ANNOUNCEMENT_COOLDOWN or 0

    wx:PushEvent("onsummonshadows")
    wx:PushEvent("onwx78summonshadows", { cooldown = cooldown })
end

local function OnShadowHeartImplanted(wx)
    if wx.components.socketholder ~= nil then
        local socketholder = wx.components.socketholder
        local positions = socketholder:GetAllFullSocketPositions()

        for _, position in ipairs(positions or {}) do
            local quality = socketholder:GetQualityForPosition(position)

            local metadata = socketholder.socketmetadata
            local socketname = metadata and metadata[position] and metadata[position].socketname

            if socketname == "socket_shadow" and quality == _G.SOCKETQUALITY.PERFECT then
                return true
            end
        end
    end

    return false
end

local function ShadowbotOnUpdateShield(wx)
    if wx ~= nil and wx:IsValid() then
        local allegiance = wx:HasTag("player_shadow_aligned")
        local chips = wx._shadowbotchips or 0

        local heart = OnShadowHeartImplanted(wx)
        local enabled = allegiance and chips > 0 and heart

        WX78ShadowbotShield.OnUpdateShield(wx, enabled)
    end
end

local function ShadowbotOnUpdate(inst, wx, isloading)
    local chips = wx._shadowbotchips or 0
    local allegiance = wx:HasTag("player_shadow_aligned")

    -- Should we check for allegiance or just let players use both lunar and shadow chips together?
    if allegiance then
        if chips > 0 then
            wx:AddTag("shadowbot")
            wx:AddTag("inherentshadowdominance")
            wx:AddTag("shadowdominance")
        else
            wx:RemoveTag("shadowbot")
            wx:RemoveTag("inherentshadowdominance")

            local has_equipped_shadowdominance = false

            -- A item with shadowdominance is equipped, don't remove the shadowdominance tag.
            if wx.components.inventory ~= nil then
                for k, v in pairs(wx.components.inventory.equipslots) do
                    if v ~= nil and v.components.shadowdominance ~= nil then
                        has_equipped_shadowdominance = true
                        break
                    end
                end
            end

            if not has_equipped_shadowdominance then
                wx:RemoveTag("shadowdominance")
            end
        end

        -- Crit thingies.
        local crit_chance = 0
        local crit_damage = 0

        if IsSkillActivated(wx, "wx78_circuitry_betabuffs_2") then
            crit_chance = SHADOWBOT_CRIT_CHANCE_BETA_2
            crit_damage = SHADOWBOT_CRIT_DAMAGE_BETA_2
        end

        --[[
        elseif IsSkillActivated(wx, "wx78_circuitry_betabuffs_1") then
            crit_chance = SHADOWBOT_CRIT_CHANCE_BETA_1
            crit_damage = SHADOWBOT_CRIT_DAMAGE_BETA_1
        end
        ]]--

        if chips > 0 and (crit_chance and crit_damage) > 0 then
            OEDebuffsDefs.CritDamage_AddBonus(wx, "shadowbotmoduleskill", crit_chance * chips, crit_damage * chips)
        else
            OEDebuffsDefs.CritDamage_RemoveBonus(wx, "shadowbotmoduleskill")
        end

        -- Shadow Lunge.
        if chips > 0 then
            local shadowlunger = wx.components.shadowlunger

            if shadowlunger == nil then
                wx:AddComponent("shadowlunger")
                shadowlunger = wx.components.shadowlunger
            end

            local hits        = SHADOWBOT_SHADOWLUNGER_HITS
            local cooldown    = SHADOWBOT_SHADOWLUNGER_COOLDOWN
            local damage      = SHADOWBOT_SHADOWLUNGER_DAMAGE
            local damage_mult = SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT

            if IsSkillActivated(wx, "wx78_circuitry_betabuffs_2") then
                hits        = SHADOWBOT_SHADOWLUNGER_HITS_BETA_2
                cooldown    = SHADOWBOT_SHADOWLUNGER_COOLDOWN_BETA_2
                damage_mult = SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT_BETA_2
            end

            --[[
            elseif IsSkillActivated(wx, "wx78_circuitry_betabuffs_1") then
                hits        = SHADOWBOT_SHADOWLUNGER_HITS_BETA_1
                cooldown    = SHADOWBOT_SHADOWLUNGER_COOLDOWN_BETA_1
                damage_mult = SHADOWBOT_SHADOWLUNGER_DAMAGE_MULT_BETA_1
            end
            ]]--

            shadowlunger:SetHitCount(hits)
            shadowlunger:SetCooldown(cooldown)
            shadowlunger:SetDamage(damage, damage_mult)
            shadowlunger:SetPlanarDamage(damage, false)
            shadowlunger:SetOnSummon(OnSummonShadows)
        else
            if wx.components.shadowlunger ~= nil then
                wx:RemoveComponent("shadowlunger")
            end
        end

        -- Free bone armor for us, muahah!
        ShadowbotOnUpdateShield(wx)
    else
        ShadowbotOnUpdateShield(wx)
    end
end

local function ShadowbotSkillActivate(inst, wx)
    ShadowbotOnUpdate(inst, wx)
end

local function ShadowbotSkillDeactivate(inst, wx)
    ShadowbotOnUpdate(inst, wx)
end

local function ShadowbotActivate(inst, wx, isloading)
    wx._shadowbotchips = (wx._shadowbotchips or 0) + 1

    ShadowbotOnUpdate(inst, wx)

    if wx._shadowbotchips == 1 then
        wx._shadowbotskillcbowner = inst

        Circuit_SetUpSkillCb(inst, wx, "wx78_circuitry_betabuffs_2", ShadowbotSkillActivate, ShadowbotSkillDeactivate, isloading)

        ShadowbotFXStart(wx)

        wx._shadowbot_socket_fn = function()
            ShadowbotOnUpdateShield(wx)
        end

        wx:ListenForEvent("onsocketeditem", wx._shadowbot_socket_fn)
        wx:ListenForEvent("onunsocketeditem", wx._shadowbot_socket_fn)
    end

    if isloading then
        wx:DoTaskInTime(5, function()
            if wx:IsValid() and inst:IsValid() then
                ShadowbotOnUpdate(inst, wx)
            end
        end)
    end
end

local function ShadowbotDeactivate(inst, wx)
    wx._shadowbotchips = math.max(0, (wx._shadowbotchips or 1) - 1)

    if wx._shadowbotchips <= 0 then
        Circuit_DestroySkillCb(wx._shadowbotskillcbowner or inst, wx)

        ShadowbotFXStop(wx)

        wx._shadowbotskillcbowner = nil

        if wx._shadowbot_socket_fn ~= nil then
            wx:RemoveEventCallback("onsocketeditem", wx._shadowbot_socket_fn)
            wx:RemoveEventCallback("onunsocketeditem", wx._shadowbot_socket_fn)

            wx._shadowbot_socket_fn = nil
        end
    end

    ShadowbotOnUpdate(inst, wx)
end

local SHADOWBOT_MODULE_DATA =
{
    name                = "shadowbot",
    slots               = 2,
    type                = CIRCUIT_BARS.BETA,

    activatefn          = ShadowbotActivate,
    deactivatefn        = ShadowbotDeactivate,

    overridebank        = "wx78_chips_upgraded",
    overridebuild       = "wx78_chips_upgraded",
    overrideminiuibuild = "wx78_status_upgraded",
    overrideuibuild     = "wx78_status_chest_upgraded",
}

table.insert(oe_module_definitions, SHADOWBOT_MODULE_DATA)

-- New scannable creatures.
local SCANNABLE_CREATURES =
{
    charlie_boss        = { module = "maxstats",   maxdata = 10 },
    wagboss_robot       = { module = "maxstats",   maxdata = 10 },

    tentacle            = { module = "waterproof", maxdata = 4  },
    tentacle_pillar     = { module = "waterproof", maxdata = 6  },
    tentacle_pillar_arm = { module = "waterproof", maxdata = 2  },

    shrouden            = { module = "shadowbot",  maxdata = 10 },
    -- alterguardian_phase4_lunarrift = { module = "lunarbot", maxdata = 10 },
}

-- Register the new circuits and scannable creatures.
for creature, data in pairs(SCANNABLE_CREATURES) do
    WX78_MODULES_DEF.AddCreatureScanDataDefinition(creature, data.module, data.maxdata)
end

for i, definition in ipairs(oe_module_definitions) do
    local module_def = oe_module_definitions[i]

    WX78_MODULES_DEF.AddNewModuleDefinition(definition)
    table.insert(WX78_MODULES_DEF.module_definitions, module_def)
end