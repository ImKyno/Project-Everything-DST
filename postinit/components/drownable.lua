local _G = GLOBAL

local function IsWearingDivingHat(inst)
    if inst.components.inventory ~= nil then
        local hat = inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HEAD)
        return hat ~= nil and hat:HasTag("diving_gear")
    end
end

local function OnWashedAshore(inst)
    if inst.components.inventory ~= nil then
        local hat = inst.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HEAD)

        if hat ~= nil and hat:HasTag("diving_gear") then
            hat:PushEvent("diving_washed_ashore", { owner = inst })
            print("EVENT PUSHED")
        end
    end
end

AddComponentPostInit("drownable", function(self)
    self.inst:ListenForEvent("on_washed_ashore", OnWashedAshore)

    local _ShouldDropItems = self.ShouldDropItems

    self.ShouldDropItems = function(self, ...)
        if IsWearingDivingHat(self.inst) then
            return false
        end

        return _ShouldDropItems(self, ...)
    end

    local _OnFallInOcean = self.OnFallInOcean

    self.OnFallInOcean = function(self, shore_x, shore_y, shore_z, ...)
        if not IsWearingDivingHat(self.inst) then
            return _OnFallInOcean(self, shore_x, shore_y, shore_z, ...)
        end

        local inv = self.inst.components.inventory
        local active_item = inv ~= nil and inv:GetActiveItem() or nil

        local _keepondrown = nil

        if active_item ~= nil and active_item.components.inventoryitem ~= nil then
            _keepondrown = active_item.components.inventoryitem.keepondrown
            active_item.components.inventoryitem.keepondrown = true
        end

        _OnFallInOcean(self, shore_x, shore_y, shore_z, ...)

        if active_item ~= nil and active_item:IsValid() and active_item.components.inventoryitem ~= nil then
            active_item.components.inventoryitem.keepondrown = _keepondrown
        end
    end

    local _GetDrowningDamageTuning = self.GetDrowningDamageTuning

    self.GetDrowningDamageTuning = function(self, ...)
        local tunings = _GetDrowningDamageTuning(self, ...)

        if not IsWearingDivingHat(self.inst) or tunings == nil then
            return tunings
        end

        local modified = {}

        for k, v in pairs(tunings) do
            modified[k] = v
        end

        modified.WETNESS = nil

        return modified
    end
end)