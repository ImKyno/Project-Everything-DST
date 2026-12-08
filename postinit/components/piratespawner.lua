local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

AddComponentPostInit("piratespawner", function(self)
    local activeplayers = UpvalueHacker.GetUpvalue(self.OnUpdate, "_activeplayers")
    local lasttic_players = UpvalueHacker.GetUpvalue(self.OnUpdate, "_lasttic_players")

    if activeplayers == nil or lasttic_players == nil then
        return
    end

    local _OnUpdate = self.OnUpdate

    function self:OnUpdate(dt, ...)
        for i, player in ipairs(activeplayers) do
            if _G.OEIsMonkeyRoyalty(player) then
                lasttic_players[player] = nil -- Temporarily exclude this player from pirate raids.
            end
        end

        return _OnUpdate(self, dt, ...)
    end
end)