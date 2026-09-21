-- Edited from Forge Items Pack: https://steamcommunity.com/sharedfiles/filedetails/?id=3721006565
local _G = GLOBAL

local function InventoryItemClassifiedPostInit(inst)
    inst.isultattacking = _G.net_bool(inst.GUID, "weapon.isultattacking")
    inst.ultattackrange = _G.net_float(inst.GUID, "weapon.ultattackrange")
end

AddPrefabPostInit("inventoryitem_classified", InventoryItemClassifiedPostInit)