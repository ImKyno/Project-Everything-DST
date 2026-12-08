local _G      = GLOBAL
local require = _G.require

require("behaviours/faceentity")

local TRADE_DIST = 20
local TRADE_DIST_SQ = TRADE_DIST * TRADE_DIST
local STEAL_DIST_SQ = 15 * 15

local function GetTraderFn(inst)
    if inst.components.trader ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        local players = _G.FindPlayersInRangeSq(x, y, z, TRADE_DIST_SQ, true)

        for _, player in ipairs(players) do
            if inst.components.trader:IsTryingToTradeWithMe(player) then
                return player
            end
        end
    end
end

local function KeepTraderFn(inst, target)
    return inst.components.trader ~= nil and inst.components.trader:IsTryingToTradeWithMe(target)
end

local function IsNearbyMonkeyRoyalty(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local players = _G.FindPlayersInRangeSq(x, y, z, STEAL_DIST_SQ, true)

    for _, player in ipairs(players) do
        if player.components.inventory ~= nil and player.components.inventory:EquipHasTag("monkeyregal") then
            return true
        end
    end

    return false
end

local function PowderMonkeyBrainPostInit(brain)
    local root = brain.bt.root
    local steal_node

    local function FindStealNode(node)
        if node.name == "steal" and node.getactionfn ~= nil then
            steal_node = node

            return
        end

        for _, child in ipairs(node.children or {}) do
            FindStealNode(child)

            if steal_node ~= nil then
                return
            end
        end
    end

    FindStealNode(root)

    if steal_node ~= nil then
        local getactionfn = steal_node.getactionfn

        steal_node.getactionfn = function(inst)
            if IsNearbyMonkeyRoyalty(inst) then
                return nil
            end

            return getactionfn(inst)
        end

        local top_level_node = steal_node

        while top_level_node.parent ~= root do
            top_level_node = top_level_node.parent
        end

        for index, child in ipairs(root.children) do
            if child == top_level_node then
                local face_trader = _G.FaceEntity(brain.inst, GetTraderFn, KeepTraderFn)

                face_trader.parent = root
                table.insert(root.children, index, face_trader)

                break
            end
        end
    end
end

AddBrainPostInit("powdermonkeybrain", PowderMonkeyBrainPostInit)