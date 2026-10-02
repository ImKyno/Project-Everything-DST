local _G          = GLOBAL
local require     = _G.require
local CompassUtil = require("prefabs/oe_compass_defs")

AddClassPostConstruct("screens/mapscreen", function(self)
    if self.bottomright_root then
        CompassUtil.AddMapCompass(self, "hudcompass_klaus", CompassUtil.COMPASS_KLAUS_DEFS)
    end
end)