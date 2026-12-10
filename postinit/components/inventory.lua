local _G        = GLOBAL
local require   = _G.require
local Inventory = require("components/inventory")

local _ApplyDamage = Inventory.ApplyDamage
function Inventory:ApplyDamage(damage, attacker, weapon, spdamage, ...)
    local wx = self.inst

    if wx.shadowbot_shield_active and wx.components.resistance ~= nil and wx.components.resistance:ShouldResistDamage() then
        wx.components.resistance:ResistDamage(damage, attacker)

        return 0, nil
    end

    return _ApplyDamage(self, damage, attacker, weapon, spdamage, ...)
end