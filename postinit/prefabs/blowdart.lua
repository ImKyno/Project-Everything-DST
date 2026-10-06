local _G = GLOBAL

local function RemoveAllBlowDarts()
    local shard = _G.TheWorld:HasTag("cave") and "Caves" or "Forest"

    for prefab, enabled in pairs(TUNING.OE_RECIPES_TO_REMOVE) do
        if enabled then
            local command = 'c_removeall("'..prefab..'")'
            _G.TheNet:SendRemoteExecute(command)

            if TUNING.OE_DEBUG_MODE then
                print("Odds and Ends Mod - Removing Blow Dart prefab:", prefab, "| In Shard:", shard)
            end
        end
    end
end

if TUNING.OE_BLOWPIPEAMMO.CLEAN_UP then
    AddSimPostInit(function() RemoveAllBlowDarts() end)
end