local _G                = GLOBAL
local require           = _G.require
local OEDebuffsDefs     = require("prefabs/oe_debuffs_defs")

local TAGS_BLACKLIST    = TUNING.OE_MISC.THIEFLOOTDROPPER.TAGS_BLACKLIST
local PREFABS_BLACKLIST = TUNING.OE_MISC.THIEFLOOTDROPPER.PREFABS_BLACKLIST
local LOOT_BLACKLIST    = {}

for _, prefab in ipairs(PREFABS_BLACKLIST) do
    LOOT_BLACKLIST[prefab] = true
end

AddComponentPostInit("lootdropper", function(self)
    if self._looting_hooked then
        return
    end

    self._looting_hooked = true

    local _GetChance = self.GetChance

    function self:GetChance(chance, ...)
        local result = _GetChance(self, chance, ...)

        local data = self.inst._looting_data
        local stacks = data ~= nil and #data.tasks or 0

        if stacks > 0 then
            local modifier = TUNING.OE_DEBUFFS.LOOTING.MODIFIER

            result = result * (modifier ^ stacks)
        end

        if self._thief_looting_modifier ~= nil then
            result = result * self._thief_looting_modifier
        end

        return math.min(result, 1)
    end

    function self:IsValidThiefLootDropper(loot)
        return loot ~= nil and not LOOT_BLACKLIST[loot.prefab] and not loot:HasAnyTag(_G.unpack(TAGS_BLACKLIST))
    end

    local _DropLoot = self.DropLoot

    function self:DropLoot(pt, prefabs, ...)
        local target = self.inst
        local killer = self:GetLuckyUser()

        local thieflootdropper
        local previous_modifier = self._thief_looting_modifier

        self._thief_looting_modifier = nil

        if killer ~= nil then
            local component = _G.OEThiefLootdropperSource(killer)

            if component ~= nil and component:OnLootStart(target, killer) then
                thieflootdropper = component

                if _G.OEIsSkillActivated(killer, "wx78_circuitry_betabuffs_2") then
                    local chips = killer._thiefchips or 0

                    if chips > 0 then
                        local stacks, modifier = component:GetLootingModifier(killer)

                        if stacks > 0 then
                            self._thief_looting_modifier = OEDebuffsDefs.Looting_ApplyTemporary(stacks, modifier)
                        end
                    end
                end
            end
        end

        local result = _DropLoot(self, pt, prefabs, ...)

        self._thief_looting_modifier = previous_modifier

        if thieflootdropper ~= nil then
            thieflootdropper:OnLootFinished(target)
        end

        return result
    end
end)