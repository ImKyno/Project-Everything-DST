-- Edited extralootdropper from Apparels Overload, I need to revisit that one and make it like this.
local ThiefLootdropper = Class(function(self, inst)
    self.inst = inst

    self.owner = nil
    self.isthief = nil

    self.lootmultiple = nil

    self.targets = {}
end)

function ThiefLootdropper:StartListening(owner)
    self:StopListening()
    self.owner = owner
end

function ThiefLootdropper:StopListening()
    for target, data in pairs(self.targets) do
        if target:IsValid() then
            target:RemoveEventCallback("loot_prefab_spawned", data.listener)
        end
    end

    self.targets = {}
    self.owner = nil
end

function ThiefLootdropper:SetLootMultiple(fn)
    self.lootmultiple = fn
end

function ThiefLootdropper:SetLootSingle()
    self.lootmultiple = nil
end

function ThiefLootdropper:SetIsThief(fn)
    self.isthief = fn
end

function ThiefLootdropper:IsThief(owner)
    if owner == nil or self.isthief == nil then
        return false
    end

    return self.isthief(owner) == true
end

function ThiefLootdropper:SetLootChance(fn)
    self.getlootchance = fn
end

function ThiefLootdropper:GetLootChance(owner)
    if owner == nil or self.getlootchance == nil then
        return nil
    end

    return self.getlootchance(owner)
end

function ThiefLootdropper:SetLootingModifier(fn)
    self.getlootingmodifier = fn
end

function ThiefLootdropper:GetLootingModifier(owner)
    if owner == nil or self.getlootingmodifier == nil then
        return 0, nil
    end

    local stacks, modifier = self.getlootingmodifier(owner)

    return stacks or 0, modifier
end

function ThiefLootdropper:OnLootStart(target, killer)
    if self.inst ~= killer or not self:IsThief(killer) or target == nil or self.targets[target] ~= nil then
        return false
    end

    self.owner = killer

    local data = { candidates = {} }

    data.listener = function(_, event)
        local loot = event ~= nil and event.loot or nil

        if target.components.lootdropper ~= nil
        and target.components.combat ~= nil and not target:HasAnyTag("nothieflootdropper") then
            if target.components.lootdropper:IsValidThiefLootDropper(loot) then
                table.insert(data.candidates, { prefab = loot.prefab, recipetouse = loot.recipetouse })
            end
        end
    end

    self.targets[target] = data
    target:ListenForEvent("loot_prefab_spawned", data.listener)

    return true
end

function ThiefLootdropper:OnLootFinished_Internal(target)
    local data = self.targets[target]

    if data == nil then
        return
    end

    self.targets[target] = nil

    if target:IsValid() then
        target:RemoveEventCallback("loot_prefab_spawned", data.listener)
    end

    if #data.candidates == 0 or not self:IsThief(self.owner) then
        return
    end

    local chance = self:GetLootChance(self.owner)

    if chance ~= nil and (chance <= 0 or math.random() >= chance) then
        return
    end

    local selected = data.candidates[math.random(#data.candidates)]
    local prefab = selected.prefab

    -- If we are a blueprint, copy the original recipe.
    if selected.recipetouse then
        prefab = string.lower(selected.recipetouse).."_blueprint"
    end

    if target.components.lootdropper ~= nil then
        target.components.lootdropper:SpawnLootPrefab(prefab)
    end
end

function ThiefLootdropper:OnLootFinishedMultiple_Internal(target, count, chance)
    local data = self.targets[target]

    if data == nil then
        return
    end

    self.targets[target] = nil

    if target:IsValid() then
        target:RemoveEventCallback("loot_prefab_spawned", data.listener)
    end

    if #data.candidates == 0 or not self:IsThief(self.owner) then
        return
    end

    count = math.max(0, math.floor(count or 0))
    chance = math.max(0, math.min(1, chance or 0))

    for i = 1, count do
        if math.random() < chance then
            local selected = data.candidates[math.random(#data.candidates)]
            local prefab = selected.prefab

            if selected.recipetouse then
                prefab = string.lower(selected.recipetouse).."_blueprint"
            end

            if target.components.lootdropper ~= nil then
                target.components.lootdropper:SpawnLootPrefab(prefab)
            end
        end
    end
end

function ThiefLootdropper:OnLootFinished(target)
    if self.lootmultiple == nil then
        return self:OnLootFinished_Internal(target)
    end

    local count, chance = self.lootmultiple(self.owner)

    return self:OnLootFinishedMultiple_Internal(target, count, chance)
end

function ThiefLootdropper:OnRemoveFromEntity()
    self:StopListening()
end

return ThiefLootdropper