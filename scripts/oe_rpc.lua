AddShardModRPCHandler("WorldLuck", "SetWorldLuck", function(shardid, luck)
    local shard = TheWorld.net

    if shard ~= nil and shard.components.worldluck ~= nil then
        shard.components.worldluck:SetWorldLuck(luck, false)
    end
end)

AddModRPCHandler("WagstaffRadio", "ExecuteCommand", function(player, radio, cmd)
    if radio ~= nil and radio.prefab == "wagstaff_radio" then
        if player:IsNear(radio, 6) then
            local classified = radio.wagstaff_radio_classified

            if classified ~= nil then
                classified:OnExecuteCommand(cmd)
            end
        end
    end
end)