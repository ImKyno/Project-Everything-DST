AddShardModRPCHandler("WorldLuck", "SetWorldLuck", function(shardid, luck)
    local shard = TheWorld.net

    if shard ~= nil and shard.components.worldluck ~= nil then
        shard.components.worldluck:SetWorldLuck(luck, false)
    end
end)