local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local BEES =
{
    "bee",
    "killerbee",
}

local function IsBeeProtected(target)
    if target ~= nil and target.components.inventory ~= nil then
        local body = target.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.BODY)
        return body ~= nil and body:HasTag("flowered")
    end
end

local function BeePostInit(inst)
    inst:AddTag("dartsammo")

    if not _G.TheWorld.ismastersim then
        return inst
    end

    if inst.components.combat ~= nil then
        if inst.components.combat._can_target_hooked then
            return
        end

        local _CanTarget = inst.components.combat.CanTarget

        inst.components.combat.CanTarget = function(self, target, ...)
            if IsBeeProtected(target) then
                return false
            end

            return _CanTarget(self, target, ...)
        end

        inst.components.combat._can_target_hooked = true
    end
end

for k, v in pairs(BEES) do
    AddPrefabPostInit(v, BeePostInit)
end