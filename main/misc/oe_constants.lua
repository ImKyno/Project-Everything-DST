local _G      = GLOBAL
local require = _G.require

-- Accessories Inventory Equip Slot.
_G.EQUIPSLOTS.PLAYERACCESSORY = "playeraccessory"

for k, v in pairs(TUNING.OE_MISC.NEW_MATERIALS) do
    _G.MATERIALS[k] = v
end

-- Voxola Radio NPC Chat Flair.
table.insert(_G.DST_NPCCHATTERLIST, "wagstaff_radio")