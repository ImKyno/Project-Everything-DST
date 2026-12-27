if not TUNING.OE_IS_TWL_ENABLED then
    if TUNING.OE_DEBUG_MODE then
        print("Odds and Ends Mod - The Winterlands is not enabled!")
        print("Odds and Ends Mod - Skipping Mod Compatibility!")
    end

    return
end

local _G = GLOBAL

if TUNING.OE_BLOWPIPE.ENABLED then
    local WALRUS_TRADE_ITEMS =
    {
        blowdart_pipe =
        {
            product     = "blowpipeammo_sundering",
            ingredients = { _G.Ingredient("smallmeat", 2) },
            limits      = { min = 3, max = 4 },
            numtogive   = 2,
            chance      = 1,
        },

        blowdart_sleep =
        {
            product     = "blowpipeammo_sleep",
            ingredients = { _G.Ingredient("smallmeat", 1) },
            limits      = { min = 4, max = 6 },
            numtogive   = 3,
            chance      = 1,
        },
    }

    local NEW_WALRUS_TRADE_ITEMS = {}

    for _, replacement in pairs(WALRUS_TRADE_ITEMS) do
        NEW_WALRUS_TRADE_ITEMS[replacement.product] = true
    end

    local function RemoveWalrusRecipe(recipe_name)
        if _G.AllRecipes[recipe_name] == nil then
            return
        end

        _G.AllRecipes[recipe_name] = nil
        _G.AllBuilderTaggedRecipes[recipe_name] = nil
    end

    local function AddWalrusRecipe(recipe_name, trade)
        local upper_product = string.upper(trade.product)
        local base_name = _G.STRINGS.NAMES[upper_product] or trade.product

        if trade.numtogive ~= nil then
            _G.STRINGS.NAMES[string.upper(recipe_name)] = string.format("%s x%d", base_name, trade.numtogive)
        end

        local description = trade.description or "walrustrade_"..trade.product

        if trade.desc ~= nil and _G.STRINGS.RECIPE_DESC[string.upper(description)] == nil then
            _G.STRINGS.RECIPE_DESC[string.upper(description)] = trade.desc
        end

        AddRecipe2(recipe_name, trade.ingredients, _G.TECH.LOST,
        {
            nounlock      = true,
            limitedamount = true,
            actionstr     = "WALRUSSHOP",
            sg_state      = "give",
            hint_msg      = "NEEDSWANDERINGWALRUSSHOP",
            product       = trade.product,
            description   = description,
            numtogive     = trade.numtogive,
            nameoverride  = trade.nameoverride,
            image         = trade.image,
        },

        { "CRAFTING_STATION" })
    end

    local function WalrusTradePostInit()
        local data = _G.POLARWALRUS_TRADEDATA

        if data == nil then
            return
        end

        for walrus, walrus_data in pairs(data) do
            local product_counts = {}

            for i, trade in ipairs(walrus_data) do
                product_counts[trade.product] = (product_counts[trade.product] or 0) + 1

                local replacement = WALRUS_TRADE_ITEMS[trade.product]

                if replacement ~= nil then
                    RemoveWalrusRecipe(string.format(walrus.."_trade_%s%d", trade.product, product_counts[trade.product]))

                    walrus_data[i] = replacement
                end
            end
        end

        for walrus, walrus_data in pairs(data) do
            local product_counts = {}

            for _, trade in ipairs(walrus_data) do
                product_counts[trade.product] = (product_counts[trade.product] or 0) + 1

                if NEW_WALRUS_TRADE_ITEMS[trade.product] then
                    local recipe_name = string.format(walrus.."_trade_%s%d", trade.product, product_counts[trade.product])

                    if _G.AllRecipes[recipe_name] == nil then
                        AddWalrusRecipe(recipe_name, trade)
                    end
                end
            end
        end
    end

    local TUMBLEWEED_POLAR_LOOT =
    {
        blowdart_pipe = { "blowpipeammo_sundering", "blowpipeammo_heavy" },
    }

    local function TumbleweedPolarPostInit(inst)
        if not _G.TheWorld.ismastersim then
            return inst
        end

        if inst.loot ~= nil then
            for i, v in ipairs(inst.loot) do
                local options = TUMBLEWEED_POLAR_LOOT[v]

                if options ~= nil then
                    inst.loot[i] = options[math.random(#options)]
                end
            end
        end
    end

    AddSimPostInit(WalrusTradePostInit)
    AddPrefabPostInit("tumbleweed_polar", TumbleweedPolarPostInit)
end

TUNING.OE_DEBUFFS.BLEEDING = TUNING.OE_DEBUFFS.BLEEDING or {}

TUNING.OE_DEBUFFS.BLEEDING.MOBS["polarwarg"]        = {}

TUNING.OE_DEBUFFS.BLEEDING.TRAPS["trap_polarteeth"] = {}
TUNING.OE_DEBUFFS.BLEEDING.TRAPS["walrus_beartrap"] = {}