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
                reader.components.talker:Say(GetString(reader, "ANNOUNCE_READ_BOOK","BOOK_BIRCHNUT"))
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