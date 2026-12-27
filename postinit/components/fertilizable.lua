local _G            = GLOBAL
local require       = _G.require
local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

AddComponentPostInit("fertilizable", function(self)
    local _Fertilize = self.Fertilize

    function self:Fertilize(fertilizer, ...)
        local success = _Fertilize(self, fertilizer, ...)

        if success and fertilizer ~= nil and table.contains(TUNING.OE_DEBUFFS.HEMORRHAGE.CURES, fertilizer.prefab) then
            OEDebuffsDefs.Hemorrhage_Remove(self.inst)
        end

        return success
    end
end)