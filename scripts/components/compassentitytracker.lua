local CompassEntityTracker = Class(function(self, inst)
    self.inst = inst
    self.inst:AddTag("compassentitytracker")

    self.targets = {}
    self.target_index = 1

    self.onswitchtargetfn = nil
    self.onupdatetargetfn = nil
    self.targetmode = nil
end)

function CompassEntityTracker:SetTargets(targets)
    self.targets = targets or {}
    self.target_index = 1

    if self.targetmode ~= nil then
        self.targetmode:set(self.target_index)
    end
end

function CompassEntityTracker:SetTargetMode(netvar)
    self.targetmode = netvar

    if self.targetmode ~= nil then
        self.targetmode:set(self.target_index)
    end
end

function CompassEntityTracker:GetTargetIndex()
    return self.targetmode ~= nil and self.targetmode:value() or self.target_index
end

function CompassEntityTracker:GetTargetData()
    return self.targets[self:GetTargetIndex()]
end

function CompassEntityTracker:FindTarget(owner)
    if owner == nil then
        return nil
    end

    local targetdata = self:GetTargetData()

    if targetdata == nil then
        return nil
    end

    local target = TheSim:FindFirstEntityWithTag(targetdata.tag)

    if target ~= nil and target ~= self.inst and target.prefab == targetdata.prefab
    and target.entity:IsVisible() and not target:IsInLimbo() then
        return target
    end

    return nil
end

function CompassEntityTracker:SetUpdateTargetFn(fn)
    self.onupdatetargetfn = fn
end

function CompassEntityTracker:SetOnSwitchTargetFn(fn)
    self.onswitchtargetfn = fn
end

function CompassEntityTracker:SwitchTarget()
    local numtargets = #self.targets

    if numtargets <= 1 then
        return
    end

    self.target_index = self:GetTargetIndex() % numtargets + 1

    self.inst.tracked_item = nil

    if self.inst._hastarget ~= nil then
        self.inst._hastarget:set(false)
    end

    if self.targetmode ~= nil then
        self.targetmode:set(self.target_index)
    end

    if self.onupdatetargetfn ~= nil then
        self.onupdatetargetfn(self.inst)
    end

    if self.onswitchtargetfn ~= nil then
        self.onswitchtargetfn(self.inst, self:GetTargetData(), self.target_index)
    end
end

function CompassEntityTracker:OnSave()
    return { target_index = self:GetTargetIndex() }
end

function CompassEntityTracker:OnLoad(data)
    if data ~= nil and data.target_index ~= nil and data.target_index >= 1 and data.target_index <= #self.targets then
        self.target_index = data.target_index

        if self.targetmode ~= nil then
            self.targetmode:set(self.target_index)
        end
    end
end

return CompassEntityTracker