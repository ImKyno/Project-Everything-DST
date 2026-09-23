local _G = GLOBAL

local function OnInvincibleToggle(inst, data)
    if data ~= nil and data.invincible ~= nil then
        inst.healthinvincible:set(data.invincible == true)
    end
end

local function PlayerPostInit(inst)
    inst.healthinvincible = _G.net_bool(inst.GUID, "healthinvincible")
    inst.healthinvincible:set(false)

    if not _G.TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("invincibletoggle", OnInvincibleToggle)
end

AddPlayerPostInit(PlayerPostInit)