local _G = GLOBAL

local function OnSetLunarbotVision(self, enabled)
    self.inst:PushEvent("lunarbotvision", { enabled = enabled })

    if enabled then
        self:PushForcedNightVision("LUNARBOTVISION", 100, TUNING.OE_MISC.LUNARBOTVISION.CC_TABLE, 1)
    else
        self:PopForcedNightVision("LUNARBOTVISION")
    end
end

local function OnEquipChanged(inst)
    local self = inst.components.playervision

    if self.lunarbotvision == not inst.replica.inventory:EquipHasTag("lunarbotvision") then
        self.lunarbotvision = not self.lunarbotvision

        if not self.forcelunarbotvision and self.inst == _G.ThePlayer then
            OnSetLunarbotVision(self, self.lunarbotvision)
        end
    end
end

local function OnInit(inst, self)
    inst:ListenForEvent("equip", OnEquipChanged)
    inst:ListenForEvent("unequip", OnEquipChanged)

    if not _G.TheWorld.ismastersim then
        inst:ListenForEvent("inventoryclosed", OnEquipChanged)

        if inst.replica.inventory == nil then
            return
        end
    end

    OnEquipChanged(inst)
end

AddComponentPostInit("playervision", function(self)
    self.lunarbotvision = false
    self.forcelunarbotvision = false

    function self:HasLunarbotVision()
        return self.lunarbotvision or self.forcelunarbotvision
    end

    function self:ForceLunarbotVision(force)
        if not self.forcelunarbotvision ~= not force then
            self.forcelunarbotvision = force == true

            if not self.lunarbotvision and self.inst == _G.ThePlayer then
                OnSetLunarbotVision(self, self.forcelunarbotvision)
            end
        end
    end

    self.inst:DoTaskInTime(0, OnInit, self)
end)