local _G               = GLOBAL
local require          = _G.require
local GetModuleByNetID = require("wx78_moduledefs").GetModuleDefinitionFromNetID

local function OnHasActiveModule(classified, module_name)
    local energy = classified.overridefullcharge:value() and classified.maxenergylevel:value()
    or classified.currentenergylevel:value()

    for _, modules in pairs(classified.upgrademodulebars) do
        local remaining_charge = energy

        for _, module_netvar in ipairs(modules) do
            local definition = GetModuleByNetID(module_netvar:value())

            if definition == nil then
                break
            end

            remaining_charge = remaining_charge - definition.slots

            if remaining_charge < 0 then
                break
            elseif definition.name == module_name then
                return true
            end
        end
    end

    return false
end

AddComponentPostInit("playercontroller", function(self)
    local _OnRightClick = self.OnRightClick

    self.OnRightClick = function(self, down)
        if not down or not self:UsingMouse() or self.inst.HUD == nil then
            return _OnRightClick(self, down)
        end

        local act = self:GetRightMouseAction()

        if act ~= nil and act.target ~= nil and act.target:HasTag("wagstaff_radio") then
            local act = self:GetRightMouseAction()

            if act ~= nil and act.action == _G.ACTIONS.CLOSESPELLBOOK then
                if self.inst.HUD ~= nil then
                    self.inst.HUD:CloseSpellWheel()
                end

                return
            end
        end

        return _OnRightClick(self, down)
    end

    if self.inst ~= _G.ThePlayer then
        return
    end

    -- Remove the ugly lunacy filter! Ewww.
    local PostProcessor = _G.PostProcessor
    local PostProcessor_index = _G.getmetatable(PostProcessor).__index
    local _SetColourCubeLerp = PostProcessor_index.SetColourCubeLerp

    PostProcessor_index.SetColourCubeLerp = function(pp, channel, blend_amount, ...)
        local owner = _G.ThePlayer

        if channel == 2 then
            if owner ~= nil then
                local classified = owner.wx78_classified

                local condition = classified ~= nil and owner:HasTag("lunarbot")
                and _G.OEIsSkillActivated(owner, "wx78_circuitry_betabuffs_2") and OnHasActiveModule(classified, "lunarbot")

                if condition then
                    blend_amount = 0
                end
            end
        end

        return _SetColourCubeLerp(pp, channel, blend_amount, ...)
    end
end)