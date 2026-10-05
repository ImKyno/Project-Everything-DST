local WORLDLUCK_SOURCE = "worldluck"
local WORLDLUCK_MIN = TUNING.OE_MISC.WORLDLUCK.MIN
local WORLDLUCK_MAX = TUNING.OE_MISC.WORLDLUCK.MAX

local WorldLuck = Class(function(self, inst)
    self.inst = inst

    self.worldluck = 0
    self.activeplayers = {}

    for i, player in ipairs(AllPlayers) do
        table.insert(self.activeplayers, player)
    end

    inst:ListenForEvent("ms_playerjoined", function(src, player)
        self:OnPlayerJoined(player)
    end, TheWorld)

    inst:ListenForEvent("ms_playerleft", function(src, player)
        self:OnPlayerLeft(player)
    end, TheWorld)

    inst:WatchWorldState("cycles", function(_, cycles)
        self:OnNewDay(cycles)
    end)
end)

function WorldLuck:OnPlayerJoined(player)
    for i, v in ipairs(self.activeplayers) do
        if v == player then
            self:UpdatePlayerLuck(player)

            return
        end
    end

    table.insert(self.activeplayers, player)

    self:UpdatePlayerLuck(player)
end

function WorldLuck:OnPlayerLeft(player)
    if player ~= nil and player.components.luckuser ~= nil then
        player.components.luckuser:RemoveLuckSource(WORLDLUCK_SOURCE)
    end

    for i, v in ipairs(self.activeplayers) do
        if v == player then
            table.remove(self.activeplayers, i)

            return
        end
    end
end

function WorldLuck:UpdatePlayerLuck(player)
    if player ~= nil and player.components.luckuser ~= nil then
        player.components.luckuser:SetLuckSource(self.worldluck, WORLDLUCK_SOURCE)
    end
end

function WorldLuck:UpdateAllPlayers()
    for i, player in ipairs(self.activeplayers) do
        self:UpdatePlayerLuck(player)
    end
end

function WorldLuck:GetDailyLuck(day)
    if day == 1 then
        return 0 -- Day 1 is always a Neutral Day.
    end

    if day % 5 == 0 then
        return 0.06 + math.random() * 0.09 -- Days that are multiple of 5 are always a Very Lucky Day.
    end

    if day % 6 == 0 then
        return -(0.06 + math.random() * 0.09) -- Days that are multiple of 6 are a Very Unlucky Day.
    end

    if day % 3 == 0 then
        return -(0.01 + math.random() * 0.05) -- Days that are multiple of 3 are an Unlucky Day.
    end

    if day % 2 == 0 then
        return 0.01 + math.random() * 0.04 -- Days that are multiple of 2 are a Lucky Day.
    end

    return 0 -- Neutral Day.
end

function WorldLuck:OnNewDay(cycles)
    local day = math.floor(cycles or 0) + 1

    if not TheWorld.ismastersim then
        return
    end

    local luck = self:GetDailyLuck(day)

    self:SetWorldLuck(luck)
end

function WorldLuck:GetWorldLuck()
    return self.worldluck
end

function WorldLuck:SetWorldLuck(luck, sync)
    luck = luck or 0
    luck = math.max(WORLDLUCK_MIN, math.min(WORLDLUCK_MAX, luck))

    self.worldluck = luck

    self:UpdateAllPlayers()

    -- Synchronize with the other shard.
    if sync ~= false then
        SendModRPCToShard(GetShardModRPC("WorldLuck", "SetWorldLuck"), nil, luck)
    end
end

function WorldLuck:OnSave()
    return { worldluck = self.worldluck }
end

function WorldLuck:OnLoad(data)
    if data ~= nil and data.worldluck ~= nil then
        self.worldluck = math.max(WORLDLUCK_MIN, math.min(WORLDLUCK_MAX, data.worldluck))
    end

    self.inst:DoTaskInTime(0, function()
        self:UpdateAllPlayers()
    end)
end

function WorldLuck:OnRemoveFromEntity()
    for i, player in ipairs(self.activeplayers) do
        if player ~= nil and player.components.luckuser ~= nil then
            player.components.luckuser:RemoveLuckSource(WORLDLUCK_SOURCE)
        end
    end

    self.activeplayers = {}
end

function WorldLuck:GetDebugString()
    return string.format("worldluck: %.2f players: %d", self.worldluck, #self.activeplayers)
end

return WorldLuck