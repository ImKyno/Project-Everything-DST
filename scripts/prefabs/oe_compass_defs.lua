local HudCompass_EntityTracker = require("widgets/hudcompass_entitytracker")

local COMPASS_KLAUS_DEFS =
{
    tag          = "compass_klaus",
    masterid     = "klaus",

    needle_bank  = "compass_klaus_needle",
    needle_build = "compass_klaus_needle",

    bg_bank      = "compass_klaus_bg",
    bg_build     = "compass_klaus_bg",

    hud_bank     = "compass_klaus_hud",
    hud_build    = "compass_klaus_hud",
}

-- Compass Widget (Map Screen)
local function AddMapCompass(mapscreen, name, defs)
    if mapscreen == nil or mapscreen.bottomright_root == nil then
        return nil
    end

    local compass = mapscreen.bottomright_root:AddChild(HudCompass_EntityTracker(mapscreen.owner, false, defs))
    compass:SetBasePosition(-160, 70, 0)

    mapscreen[name] = compass

    return compass
end

-- Compass Widget (Inventory Bar)
local function AddInventoryCompass(inventorybar, name, defs)
    if inventorybar == nil or inventorybar.root == nil then
        return nil
    end

    local compass = inventorybar.root:AddChild(HudCompass_EntityTracker(inventorybar.owner, true, defs))
    compass:SetScale(1.5, 1.5)
    compass:MoveToBack()
    compass:SetMaster()

    inventorybar[name] = compass

    return compass
end

local function UpdateInventoryCompassPosition(inventorybar, name)
    if inventorybar == nil then
        return
    end

    local compass = inventorybar[name]

    if compass ~= nil and inventorybar.hudcompass ~= nil then
        local compasspos = inventorybar.hudcompass:GetPosition()
        compass:SetBasePosition(compasspos.x, compasspos.y)
    end
end

return
{
    COMPASS_KLAUS_DEFS             = COMPASS_KLAUS_DEFS,

    AddMapCompass                  = AddMapCompass,
    AddInventoryCompass            = AddInventoryCompass,

    UpdateInventoryCompassPosition = UpdateInventoryCompassPosition,
}