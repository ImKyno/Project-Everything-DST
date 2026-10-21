local _G = GLOBAL

-- This should fix a bug with the Rocky Gauntlet where it becomes invisible during save/load.
AddComponentPostInit("skinner", function(self)
    local _SetSkinMode = self.SetSkinMode

    function self:SetSkinMode(...)
        if _SetSkinMode ~= nil then
            _SetSkinMode(self, ...)
        end

        self.inst:DoTaskInTime(0, function()
            local owner = self.inst

            if owner ~= nil and owner.components.inventory ~= nil then
                local weapon = owner.components.inventory:GetEquippedItem(_G.EQUIPSLOTS.HANDS)

                if weapon ~= nil and weapon.prefab == "rockygauntlet" then
                    local skin_build = weapon:GetSkinBuild()

                    if skin_build ~= nil then
                        owner.AnimState:OverrideItemSkinSymbol("hand", skin_build, "hand", weapon.GUID, "swap_rockygauntlet")
                    else
                        owner.AnimState:OverrideSymbol("hand", "swap_rockygauntlet", "hand")
                    end
                end
            end
        end)
    end
end)