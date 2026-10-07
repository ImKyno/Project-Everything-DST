local _G         = GLOBAL
local require    = _G.require
local Vector3    = _G.Vector3
local containers = require("containers")
local params     = {}

local _widgetsetup = containers.widgetsetup
function containers.widgetsetup(container, prefab, data, ...)
    local tbl = params[prefab or container.inst.prefab]

    if tbl ~= nil then
        for k, v in pairs(tbl) do
            container[k] = v
        end

        container:SetNumSlots(container.widget.slotpos ~= nil and #container.widget.slotpos or 0)
    else
        _widgetsetup(container, prefab, data, ...)
    end
end

local BLOWPIPEAMMO_SLOT = { image = "blowpipeammo_slot.tex", atlas = "images/hudimages/oe_hudimages.xml" }

params.blowpipe =
{
    widget =
    {
        slotpos = { _G.Vector3(0, 32 + 4, 0) },
        slotbg = { BLOWPIPEAMMO_SLOT },

        animbank = "ui_cookpot_1x2",
        animbuild = "ui_cookpot_1x2",

        pos = _G.Vector3(0, 15, 0),
    },

    type = "hand_inv",
    excludefromcrafting = true,
}

function params.blowpipe.itemtestfn(container, item, slot)
    return item:HasTag("dartsammo") -- Not using blowpipeammo because houndstooth is one too.
end

if containers.params and containers.params.houndstooth_blowpipe then
    containers.params.houndstooth_blowpipe.widget.animbank_upgraded = "ui_houndstooth_blowpipe_upgraded_1x2"
    containers.params.houndstooth_blowpipe.widget.animbuild_upgraded = "ui_houndstooth_blowpipe_upgraded_1x2"

    if TUNING.OE_BLOWPIPE.ENABLED then
        containers.params.houndstooth_blowpipe.widget.slotbg = { BLOWPIPEAMMO_SLOT }
    
        local _houndstooth_blowpipe_itemtestfn = containers.params.houndstooth_blowpipe.itemtestfn
        
        containers.params.houndstooth_blowpipe.itemtestfn = function(container, item, slot)
            if item:HasTag("dartsammo") then
                return true
            end

            return _houndstooth_blowpipe_itemtestfn(container, item, slot)
        end
    end
end

params.wagstaff_tracker =
{
    widget =
    {
        slotpos = { _G.Vector3(0, 32 + 4, 0) },

        animbank = "ui_cookpot_1x2",
        animbuild = "ui_cookpot_1x2",

        pos = _G.Vector3(0, 15, 0),
    },

    type = "hand_inv",
    excludefromcrafting = true,
}

function params.wagstaff_tracker.itemtestfn(container, item, slot)
    return not item:HasAnyTag("irreplaceable", "_container", "itemtracker_invalid")
end