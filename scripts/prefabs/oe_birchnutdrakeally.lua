local brain = require("brains/birchnutdrakeallybrain")

local assets =
{
    Asset("ANIM", "anim/treedrake.zip"),

    Asset("ANIM", "anim/treedrakeally_green_build.zip"),
    Asset("ANIM", "anim/treedrakeally_orange_build.zip"),
    Asset("ANIM", "anim/treedrakeally_purple_build.zip"),
    Asset("ANIM", "anim/treedrakeally_red_build.zip"),
    Asset("ANIM", "anim/treedrakeally_yellow_build.zip"),
}

local prefabs =
{
    "acorn",
    "twigs",
}

local FRIENDLYDRAKE_BUILDS =
{
    "treedrakeally_green_build",
    "treedrakeally_orange_build",
    "treedrakeally_purple_build",
    "treedrakeally_red_build",
    "treedrakeally_yellow_build",
}

local FRIENDLYDRAKE_MUST = { "_combat", "_health" }
local FRIENDLYDRAKE_CANT = { "INLIMBO", "noauradamage", "birchnutdrakeally", "shadowcreature" }
local FRIENDLYDRAKE_MUST_ONE = { "hostile" }
local FRIENDLYDRAKE_PVP = nil

local FORMATION_RADIUS = 3

local function SetDrakeBuild(inst, build)
    inst._drakebuild = build
    inst.AnimState:SetBuild(build)
end

local function GetRandomDrakeBuild()
    return FRIENDLYDRAKE_BUILDS[math.random(#FRIENDLYDRAKE_BUILDS)]
end

local function AddFriendListener(inst, friend)
    inst._friendref = friend

    inst._friendrefcallback = function()
        inst._friendref = nil
        inst:StartFindingPlayerCommanderTasks()
    end

    inst._friendreflistener = inst:ListenForEvent("onremove", inst._friendrefcallback, inst._friendref)
end

local function RemoveFriendListener(inst)
    if inst._friendreflistener then
        inst:RemoveEventCallback("onremove", inst._friendrefcallback, inst._friendref)

        inst._friendref = nil
        inst._friendrefcallback = nil
        inst._friendreflistener = nil
    end
end

local function IsFriendly(inst)
    return inst._friendid ~= nil
end

local function MakeFriendly(inst, userid)
    if not inst._friendid then
        inst._friendid = userid
    end
end

local function GetCommander(inst)
    return inst.components.entitytracker ~= nil
    and inst.components.entitytracker:GetEntity("commander") or inst._friendref or nil
end

local function CheckFocusTarget(inst)
    if inst._focustarget ~= nil and (not inst._focustarget:IsValid()
    or (inst._focustarget.components.health ~= nil and inst._focustarget.components.health:IsDead())
    or inst._focustarget:HasTag("playerghost")) then
        inst._focustarget = nil
        inst:RemoveTag("notaunt")
    end

    return inst._focustarget
end

local function RetargetFn(inst)
    if inst:IsFriendly() then
        local commander = inst:GetCommander()

        if commander == nil then
            return nil
        end

        local pvpon = TheNet:GetPVPEnabled()

        if FRIENDLYDRAKE_PVP ~= pvpon then
            if pvpon then
                table.removearrayvalue(FRIENDLYDRAKE_CANT, "player")
                table.insert(FRIENDLYDRAKE_MUST_ONE, "player")
            else
                table.insert(FRIENDLYDRAKE_CANT, "player")
                table.removearrayvalue(FRIENDLYDRAKE_MUST_ONE, "player")
            end

            FRIENDLYDRAKE_PVP = pvpon
        end

        local ix, iy, iz = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(ix, iy, iz, TUNING.DECID_MONSTER_TARGET_DIST * 1.5, FRIENDLYDRAKE_MUST, FRIENDLYDRAKE_CANT, FRIENDLYDRAKE_MUST_ONE)

        for _, v in ipairs(ents) do
            if v ~= commander and inst.components.combat:CanTarget(v) and not inst.components.combat:IsAlly(v) then
                return v
            end
        end

        return nil
    end

    local focustarget = CheckFocusTarget(inst)

    if focustarget ~= nil then
        return focustarget, not inst.components.combat:TargetIs(focustarget)
    end

    return nil
end

local function KeepTargetFn(inst, target)
    local commander = inst:GetCommander()

    return commander ~= nil and not inst.sg:HasStateTag("exit")
    and (inst.sg:HasStateTag("hidden")
    or (target ~= nil and target.components.health ~= nil and not target.components.health:IsDead()
    and inst.components.combat:CanTarget(target) and inst:IsNear(target, 20)))
end

local function CanShareTarget(dude)
    return dude:HasTag("birchnutdrakeally") and not dude.components.health:IsDead()
end

local function OnAttacked(inst, data)
    local commander = inst:GetCommander()

    if data.attacker == commander then
        return
    end

    if inst.components.combat ~= nil then
        inst.components.combat:SetTarget(CheckFocusTarget(inst) or data.attacker)
        inst.components.combat:ShareTarget(data.attacker, 15, CanShareTarget, 10)
    end
end

local function Exit(inst)
    inst._fleetask = nil

    if inst._findcommandertask ~= nil then
        inst._findcommandertask:Cancel()
        inst._findcommandertask = nil
    end

    inst:PushEvent("exit")
end

local function Enter(inst)
    if not inst.sg:HasStateTag("hidden") then
        inst.sg:GoToState("enter")
    end
end

local function SleepTest()
    return false
end

local function DoExtinguish(inst)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
end

local function OnDeath(inst)
    inst:DoTaskInTime(0.5, DoExtinguish)
end

local function AddToArmy(inst, commander)
    if commander:HasTag("player") then
        commander:MakeGenericCommander()

        if inst.components.follower == nil then
            inst:AddComponent("follower")
            inst.components.follower:SetLeader(commander)
        end
    else
        if inst.components.follower ~= nil then
            inst.components.follower:StopFollowing()
            inst:RemoveComponent("follower")
        end
    end

    if commander.components.commander ~= nil then
        commander.components.commander:AddSoldier(inst)
    end
end

local function TryToFindCommander(inst)
    local commander = LookupPlayerInstByUserID(inst._friendid)

    if commander then
        AddFriendListener(inst, commander)
        inst:AddToArmy(commander)

        if inst._findcommandertask ~= nil then
            inst._findcommandertask:Cancel()
            inst._findcommandertask = nil
        end

        if inst._fleetask ~= nil then
            inst._fleetask:Cancel()
            inst._fleetask = nil
        end
    end
end

local function StartFindingPlayerCommanderTasks(inst)
    if inst._fleetask ~= nil then
        inst._fleetask:Cancel()
        inst._fleetask = nil
    end

    if inst._findcommandertask ~= nil then
        inst._findcommandertask:Cancel()
        inst._findcommandertask = nil
    end

    if not inst:IsFriendly() then
        return
    end

    inst._findcommandertask = inst:DoPeriodicTask(1 + math.random(), TryToFindCommander)
    inst._fleetask = inst:DoTaskInTime(TUNING.OE_BOOKS.BIRCHNUT.EXIT_TIME, Exit)
end

local function OnGotCommander(inst, data)
    local commander = inst:GetCommander()

    if commander ~= data.commander then
        if inst.components.entitytracker ~= nil then
            inst.components.entitytracker:ForgetEntity("commander")
        end

        RemoveFriendListener(inst)

        if data.commander:HasTag("player") then
            inst:MakeFriendly(data.commander.userid)
            AddFriendListener(inst, data.commander)
        end
    end
end

local function OnLostCommander(inst, data)
    local commander = inst:GetCommander()

    if commander == data.commander then
        inst._friendref = nil

        if inst.components.entitytracker ~= nil then
            inst.components.entitytracker:ForgetEntity("commander")
        end

        if inst.components.knownlocations ~= nil then
            inst.components.knownlocations:ForgetLocation("commander")
        end

        inst:StartFindingPlayerCommanderTasks()
    end
end

local function OnEntityWake(inst)
    if inst._sleeptask ~= nil then
        inst._sleeptask:Cancel()
        inst._sleeptask = nil
    end
end

local function OnEntitySleep(inst)
    if inst._sleeptask ~= nil then
        inst._sleeptask:Cancel()
        inst._sleeptask = nil
    end

    if not inst:IsFriendly() then
        inst._sleeptask = inst:DoTaskInTime(10, function()
            if inst.components.health ~= nil and not inst.components.health:IsDead() then
                inst:Remove()
            end
        end)
    end
end

local function OnSave(inst, data)
    data.drakebuild = inst._drakebuild
    data.friendid = inst._friendid
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.drakebuild ~= nil then
            inst._drakebuild = data.drakebuild
            inst.AnimState:SetBuild(data.drakebuild)
        end

        if data.friendid ~= nil then
            inst:MakeFriendly(data.friendid)
        end
    end
end

local function OnLoadPostPass(inst, newents, data)
    local commander = inst:GetCommander()

    if commander ~= nil then
        inst:AddToArmy(commander)
    else
        inst:StartFindingPlayerCommanderTasks()
    end
end

local FX_OFFSET = Vector3(0, -1, .1)

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    local shadow = inst.entity:AddDynamicShadow()
    shadow:SetSize(1.25, .75)

    inst.Transform:SetFourFaced()

    MakeCharacterPhysics(inst, 1, .25)

    inst.AnimState:SetBank("treedrake")
    inst.AnimState:SetBuild("treedrakeally_purple_build")
    inst.AnimState:PlayAnimation("enter")

    inst:AddTag("companion")
    inst:AddTag("beaverchewable")
    inst:AddTag("birchnutdrakeally")
    inst:AddTag("scarytoprey")

    inst:AddTag("__follower")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:RemoveTag("__follower")
    inst:PrereplicateComponent("follower")

    inst:AddComponent("inspectable")
    inst:AddComponent("entitytracker")
    inst:AddComponent("knownlocations")

    inst:AddComponent("sleeper")
    inst.components.sleeper.sleeptestfn = SleepTest

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(TUNING.OE_BIRCHNUTDRAKEALLY.HEALTH)
    inst.components.health:StartRegen(TUNING.OE_BIRCHNUTDRAKEALLY.REGEN.AMOUNT, TUNING.OE_BIRCHNUTDRAKEALLY.REGEN.PERIOD)

    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = TUNING.OE_BIRCHNUTDRAKEALLY.WALKSPEED
    inst.components.locomotor.runspeed = TUNING.OE_BIRCHNUTDRAKEALLY.RUNSPEED

    inst:AddComponent("lootdropper")
    inst.components.lootdropper.numrandomloot = 1
    inst.components.lootdropper:AddRandomLoot("acorn", .1)
    inst.components.lootdropper:AddRandomLoot("twigs", .1)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(TUNING.OE_BIRCHNUTDRAKEALLY.DAMAGE)
    inst.components.combat:SetAttackPeriod(TUNING.OE_BIRCHNUTDRAKEALLY.PERIOD)
    inst.components.combat:SetRange(TUNING.OE_BIRCHNUTDRAKEALLY.RANGE.MIN, TUNING.OE_BIRCHNUTDRAKEALLY.RANGE.MAX)
    inst.components.combat:SetRetargetFunction(1, RetargetFn)
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)
    inst.components.combat.playerdamagepercent = 0.5

    inst:SetStateGraph("SGbirchnutdrakeally")
    inst.sg.mem.burn_on_electrocute = true

    inst:SetBrain(brain)

    inst:DoTaskInTime(0, function()
        if inst._drakebuild == nil then
            SetDrakeBuild(inst, GetRandomDrakeBuild())
        else
            SetDrakeBuild(inst, inst._drakebuild)
        end
    end)

    inst:ListenForEvent("death", OnDeath)
    inst:ListenForEvent("attacked", OnAttacked)
    inst:ListenForEvent("gotcommander", OnGotCommander)
    inst:ListenForEvent("lostcommander", OnLostCommander)

    inst.Exit = Exit
    inst.Enter = Enter
    inst.IsFriendly = IsFriendly
    inst.MakeFriendly = MakeFriendly
    inst.AddToArmy = AddToArmy
    inst.GetCommander = GetCommander
    inst.StartFindingPlayerCommanderTasks = StartFindingPlayerCommanderTasks

    inst.OnEntityWake = OnEntityWake
    inst.OnEntitySleep = OnEntitySleep

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad
    inst.OnLoadPostPass = OnLoadPostPass

    MakeSmallBurnableCharacter(inst, "treedrake_root", FX_OFFSET)
    inst.components.burnable:SetBurnTime(6 * TUNING.PLANTMOB_BURNTIME_MULT)
    inst.components.health.fire_damage_scale = TUNING.PLANTMOB_FIRE_DAMAGE_SCALE
    inst.components.propagator.flashpoint = 5 + math.random() * 3

    MakeSmallFreezableCharacter(inst, "treedrake_root", FX_OFFSET)

    MakeHauntablePanicAndIgnite(inst)

    return inst
end

return Prefab("birchnutdrakeally", fn, assets, prefabs)