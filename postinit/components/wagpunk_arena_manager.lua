local _G = GLOBAL

AddComponentPostInit("wagpunk_arena_manager", function(self)
    local _AddWagbossDefeatedRecipes = self.AddWagbossDefeatedRecipes

    self.AddWagbossDefeatedRecipes = function(self)
        if _AddWagbossDefeatedRecipes ~= nil then
            _AddWagbossDefeatedRecipes(self)
        end

        if self.workstation ~= nil and self.workstation.components.craftingstation ~= nil then
            self.workstation.components.craftingstation:LearnItem("accessory_wagdroneally", "accessory_wagdroneally")
        end
    end
end)