-- GEMS DROP SOURCE - For finding this file easily.
-- From Beneath the World Below: https://steamcommunity.com/sharedfiles/filedetails/?id=3360553731
local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/oe_upvaluehacker")

local GEM_COUNT = 0

for _ in pairs(TUNING.OE_GEMS_LIST) do
    GEM_COUNT = GEM_COUNT + 1
end

local function TryGiveToChest(chest, item)
    if chest ~= nil and chest.components.container ~= nil then
        return chest.components.container:GiveItem(item)
    end

    return false
end

local function GiveItemsWithOverflow(chest, items)
    if chest == nil or chest.components.container == nil then
        return
    end

    local x, y, z = chest.Transform:GetWorldPosition()

    for _, item in ipairs(items) do
        if item ~= nil and not TryGiveToChest(chest, item) then
            item.Transform:SetPosition(x + math.random() * 4 - 2, 0, z + math.random() * 4 - 2)
        end
    end
end

local function MinotaurChestSpawnerPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:DoTaskInTime(0, function()
        if inst.task == nil then
            return
        end

        local _taskfn = inst.task.fn

        if _taskfn == nil then
            return
        end

        local function DoSpawnChest(inst2, loading)
            _taskfn(inst2, loading)

            local x, y, z = inst2.Transform:GetWorldPosition()
            local ents = _G.TheSim:FindEntities(x, y, z, 4, nil, { "INLIMBO" })

            for _, ent in ipairs(ents) do
                if ent.prefab == "minotaurchest" and ent.components.container ~= nil then
                    local all_items = {}
                    local has_blackgem = false

                    for _, v in pairs(ent.components.container.slots) do
                        if v ~= nil and TUNING.OE_GEMS_LIST[v.prefab] then
                            has_blackgem = true
                            break
                        end
                    end

                    if not has_blackgem then
                        local gem_stacks = {}
                        local total_gems = 0

                        for k, v in pairs(ent.components.container.slots) do
                            if v ~= nil and TUNING.OE_GREENGEM_TIER[v.prefab] then
                                local count = v.components.stackable ~= nil and v.components.stackable:StackSize() or 1

                                table.insert(gem_stacks, { slot = k, count = count, item = v })

                                total_gems = total_gems + count
                            end
                        end

                        for _, stack in pairs(gem_stacks) do
                            local removed = ent.components.container:RemoveItem(stack.item, true)

                            if removed ~= nil then
                                removed:Remove()
                            end
                        end

                        local new_total = total_gems

                        if GEM_COUNT > 0 then
                            new_total = math.floor(total_gems * (3 + GEM_COUNT) / 3 + 0.5)
                        end

                        if new_total > 0 then
                            local limits =
                            {
                                yellowgem = { min = 2, max = 4 },
                                orangegem = { min = 2, max = 4 },
                                greengem  = { min = 2, max = 3 },
                                blackgem  = { min = 2, max = 3 },
                            }

                            local pool = {}

                            for gem, _ in pairs(limits) do
                                table.insert(pool, gem)
                            end

                            local counts = {}
                            local allocated = 0

                            for gem, lim in pairs(limits) do
                                counts[gem] = lim.min
                                allocated = allocated + lim.min
                            end

                            local remaining = new_total - allocated

                            for i = 1, remaining do
                                local available = {}

                                for _, gem in ipairs(pool) do
                                    if counts[gem] < limits[gem].max then
                                        table.insert(available, gem)
                                    end
                                end

                                if #available == 0 then
                                    break
                                end

                                local gem = available[math.random(#available)]

                                counts[gem] = counts[gem] + 1
                            end

                            for gem, count in pairs(counts) do
                                for i = 1, count do
                                    local new_gem = _G.SpawnPrefab(gem)

                                    if new_gem ~= nil then
                                        table.insert(all_items, new_gem)
                                    end
                                end
                            end
                        end
                    end

                    --[[
                    local blackitemlist = { "blackamulet" }

                    local has_blackitems = false

                    for _, v in pairs(ent.components.container.slots) do
                        if v ~= nil and table.contains(blackitemlist, v.prefab) then
                            has_blackitems = true
                            break
                        end
                    end

                    if not has_blackitems and math.random() < TUNING.OE_MISC.MINOTAUR.CHEST_CHANCE then
                        local black_item = _G.SpawnPrefab(blackitemlist[math.random(#blackitemlist)])

                        if black_item ~= nil then
                            table.insert(all_items, black_item)
                        end
                    end
                    ]]--

                    if #all_items > 0 then
                        GiveItemsWithOverflow(ent, all_items)
                    end

                    break
                end
            end
        end

        inst.task.fn = DoSpawnChest
    end)
end

AddPrefabPostInit("minotaurchestspawner", MinotaurChestSpawnerPostInit)