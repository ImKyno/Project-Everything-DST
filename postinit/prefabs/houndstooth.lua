local _G = GLOBAL

local function HoundsToothPostInit(inst)
    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst.ammo_def =
    {
        damage = TUNING.HOUNDSTOOTH_BLOWPIPE_DAMAGE,

        spdamage =
        {
            planar = TUNING.HOUNDSTOOTH_BLOWPIPE_PLANAR_DAMAGE,
        },

        damagetypebonus =
        {
            shadow_aligned = TUNING.HOUNDSTOOTH_BLOWPIPE_VS_SHADOW_BONUS,
        },
    }
end

if TUNING.OE_HOWLITZER.ENABLED then
    AddPrefabPostInit("houndstooth",      HoundsToothPostInit)
    AddPrefabPostInit("houndstooth_proj", HoundsToothPostInit)
end