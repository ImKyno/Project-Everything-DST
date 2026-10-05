local OEDebuffsDefs = require("prefabs/oe_debuffs_defs")

local assets =
{
    Asset("ANIM", "anim/books_upgraded.zip"),
    Asset("ANIM", "anim/swap_books_upgraded.zip"),

    Asset("IMAGE", "images/inventoryimages/oe_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/oe_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/oe_inventoryimages.xml", 256),
}

local assets_fx =
{
    Asset("ANIM", "anim/fx_books.zip"),
}

local LUNARSTRIKE_CANT_TAGS = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "wall", "companion", "player" }
local LUNARSTRIKE_CANT_TAGS_PVP = { "INLIMBO", "FX", "DECOR", "notarget", "noattack", "invisible", "flight", "playerghost" }
local LUNARSTRIKE_MUST_ONEOF_TAGS = { "_combat", "_health" }

local book_defs =
{
    {
        name = "book_birchnut",
        uses = TUNING.OE_BOOKS.BIRCHNUT.USES,
        read_sanity = -TUNING.SANITY_LARGE,
        peruse_sanity = -TUNING.SANITY_LARGE,
        fx = "fx_book_birchnut",
        deps = { "birchnutdrakeally" },

        fn = function(inst, reader)
            reader:MakeGenericCommander()

            local drakescount = TUNING.OE_BOOKS.BIRCHNUT.AMOUNT.MIN

            if reader.components.commander:GetNumSoldiers("birchnutdrakeally") + drakescount > TUNING.OE_BOOKS.BIRCHNUT.AMOUNT.MAX then
                return false, "TOOMANYDRAKES"
            end

            local x, y, z = reader.Transform:GetWorldPosition()

            local radius = 5 * 0.5
            local delta_theta = PI2 / drakescount

            for i = 1, drakescount do
                reader:DoTaskInTime(i * 0.075, function()
                    local pos_x, pos_y, pos_z = x + radius * math.cos((i-1) * delta_theta), 0, z + radius * math.sin((i-1) * delta_theta)

                    reader:DoTaskInTime(0.1 * i, function()
                        local fx = SpawnPrefab("fx_book_birchnut")
                        fx.Transform:SetPosition(pos_x, pos_y, pos_z)
                    end)

                    reader:DoTaskInTime(0.15 * i, function()
                        local drake = SpawnPrefab("birchnutdrakeally")
                        drake.Transform:SetPosition(pos_x, pos_y, pos_z)
                        drake:AddToArmy(reader)
                    end)
                end)
            end

            return true
        end,

        perusefn = function(inst,reader)
            if reader.peruse_birchnut then
                reader.peruse_birchnut(reader)
            end

            if reader.components.talker ~= nil then
                reader.components.talker:Say(GetString(reader, "ANNOUNCE_READ_BOOK", "BOOK_BIRCHNUT"))
            end

            return true
        end,
    },
    {
        name = "book_looting",
        uses = TUNING.OE_BOOKS.LOOTING.USES,
        read_sanity = -TUNING.SANITY_LARGE,
        peruse_sanity = TUNING.SANITY_LARGE,
        fx = "fx_book_looting",

        fn = function(inst, reader)
            local count, affected = OEDebuffsDefs.Looting_ApplyToArea(reader)

            if count == 0 then
                return false, "LOOTINGNOTARGETS"
            end

            for i, pos in ipairs(affected) do
                reader:DoTaskInTime(i * 0.075, function()
                    local fx = SpawnPrefab("fx_book_looting")

                    if fx ~= nil then
                        fx.Transform:SetPosition(pos.x, pos.y, pos.z)
                    end
                end)
            end

            return true
        end,

        perusefn = function(inst, reader)
            if reader.components.talker ~= nil then
                reader.components.talker:Say(GetString(reader, "ANNOUNCE_READ_BOOK", "BOOK_LOOTING"))
            end

            return true
        end,
    },
    {
        name = "book_lunarstrike",
        uses = TUNING.OE_BOOKS.LUNARSTRIKE.USES,
        read_sanity = -TUNING.SANITY_LARGE * 2,
        peruse_sanity = -TUNING.SANITY_LARGE * 2,
        fx = "fx_book_lunarstrike",

        fn = function(inst, reader)
            local RADIUS = TUNING.OE_BOOKS.LUNARSTRIKE.RADIUS
            local MAX_TARGETS = TUNING.OE_BOOKS.LUNARSTRIKE.MAX_TARGETS
            local BEAM_INTERVAL = TUNING.OE_BOOKS.LUNARSTRIKE.INTERVAL

            if TheWorld:HasTag("cave") then
                return false, "LUNARSTRIKENOMOON"
            end

            local CANT_TAGS = TheNet:GetPVPEnabled() and LUNARSTRIKE_CANT_TAGS_PVP or LUNARSTRIKE_CANT_TAGS
            local MUST_ONEOF_TAGS = LUNARSTRIKE_MUST_ONEOF_TAGS

            local x, y, z = reader.Transform:GetWorldPosition()

            local ents = TheSim:FindEntities(x, y, z, RADIUS, nil, CANT_TAGS, MUST_ONEOF_TAGS)
            local targets = {}

            for _, ent in ipairs(ents) do
                if ent ~= reader and ent.components.combat ~= nil
                and ent.components.health ~= nil and not ent.components.health:IsDead() then
                    table.insert(targets, ent)

                    if #targets >= MAX_TARGETS then
                        break
                    end
                end
            end

            if #targets == 0 then
                return false, "LUNARSTRIKENOTARGETS"
            end

            for i, target in ipairs(targets) do
                reader:DoTaskInTime((i - 1) * BEAM_INTERVAL, function()
                    if target ~= nil and target.components.health ~= nil and not target.components.health:IsDead() then
                        local tx, ty, tz = target.Transform:GetWorldPosition()
                        local beam = SpawnPrefab("lunarbeam_fx")

                        if beam ~= nil then
                            beam.Transform:SetPosition(tx, ty, tz)
                        end
                    end
                end)
            end

            return true
        end,

        perusefn = function(inst, reader)
            if reader.components.talker ~= nil then
                reader.components.talker:Say(GetString(reader, "ANNOUNCE_READ_BOOK", "BOOK_LUNARSTRIKE"))
            end

            return true
        end,
    },
}

local function MakeBook(def)
    local prefabs

    if def.deps ~= nil then
        prefabs = {}
        for i, v in ipairs(def.deps) do
            table.insert(prefabs, v)
        end
    end

    if def.fx ~= nil then
        prefabs = prefabs or {}
        table.insert(prefabs, def.fx)
    end

    if def.fxmount ~= nil then
        prefabs = prefabs or {}
        table.insert(prefabs, def.fxmount)
    end

    if def.fx_over ~= nil then
        prefabs = prefabs or {}
        local fx_over_prefab = "fx_"..def.fx_over.."_over_book"
        table.insert(prefabs, fx_over_prefab)
        table.insert(prefabs, fx_over_prefab.."_mount")
    end

    if def.fx_under ~= nil then
        prefabs = prefabs or {}
        local fx_under_prefab = "fx_"..def.fx_under.."_under_book"
        table.insert(prefabs, fx_under_prefab)
        table.insert(prefabs, fx_under_prefab.."_mount")
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)
        MakeInventoryFloatable(inst, "med", nil, 0.75)

        inst.AnimState:SetBank("books_upgraded")
        inst.AnimState:SetBuild("books_upgraded")
        inst.AnimState:PlayAnimation(def.name)

        inst:AddTag("book")
        inst:AddTag("bookcabinet_item")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.def = def
        inst.swap_build = "swap_books_upgraded"
        inst.swap_prefix = def.name

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")

        inst:AddComponent("book")
        inst.components.book:SetOnRead(def.fn)
        inst.components.book:SetOnPeruse(def.perusefn)
        inst.components.book:SetReadSanity(def.read_sanity)
        inst.components.book:SetPeruseSanity(def.peruse_sanity)
        inst.components.book:SetFx(def.fx, def.fxmount)

        inst:AddComponent("finiteuses")
        inst.components.finiteuses:SetMaxUses(def.uses)
        inst.components.finiteuses:SetUses(def.uses)
        inst.components.finiteuses:SetOnFinished(inst.Remove)

        inst:AddComponent("fuel")
        inst.components.fuel.fuelvalue = TUNING.MED_FUEL

        MakeSmallBurnable(inst, TUNING.MED_BURNTIME)
        MakeSmallPropagator(inst)

        MakeHauntableLaunch(inst)

        return inst
    end

    return Prefab(def.name, fn, assets, prefabs)
end

local function MakeFX(name, anim, ismount)
    if ismount then
        name = name.."_mount"
        anim = anim.."_mount"
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddFollower()
        inst.entity:AddNetwork()

        inst:AddTag("FX")

        if ismount then
            inst.Transform:SetSixFaced()
        else
            inst.Transform:SetFourFaced()
        end

        inst.AnimState:SetBank("fx_books")
        inst.AnimState:SetBuild("fx_books")
        inst.AnimState:PlayAnimation(anim)

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:ListenForEvent("animover", inst.Remove)
        inst.persists = false

        return inst
    end

    return Prefab(name, fn, assets_fx)
end

local ret = {}

for i, v in ipairs(book_defs) do
    table.insert(ret, MakeBook(v))

    if v.fx_over ~= nil then
        v.fx_over_prefab = "fx_"..v.fx_over.."_over_book"
        table.insert(ret, MakeFX(v.fx_over_prefab, v.fx_over, false))
        table.insert(ret, MakeFX(v.fx_over_prefab, v.fx_over, true))
    end

    if v.fx_under ~= nil then
        v.fx_under_prefab = "fx_"..v.fx_under.."_under_book"
        table.insert(ret, MakeFX(v.fx_under_prefab, v.fx_under, false))
        table.insert(ret, MakeFX(v.fx_under_prefab, v.fx_under, true))
    end
end

book_defs = nil

return unpack(ret)