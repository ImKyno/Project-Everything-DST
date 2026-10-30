local _G = GLOBAL

AddComponentPostInit("talker", function(self)
    function self:ChatterWithCallback(strtbl, strid, time, forcetext, echotochatpriority, callback)
        if self.chatter == nil or not _G.TheWorld.ismastersim then
            return
        end

        echotochatpriority = (echotochatpriority == true and _G.CHATPRIORITIES.LOW)
        or ((echotochatpriority == false or echotochatpriority == nil) and _G.CHATPRIORITIES.NOCHAT) or echotochatpriority

        if callback ~= nil then
            local function OnDoneTalking(inst)
                inst:RemoveEventCallback("donetalking", OnDoneTalking)
                inst:DoTaskInTime(0, callback)
            end

            self.inst:ListenForEvent("donetalking", OnDoneTalking)
        end

        self:Chatter(strtbl, strid, time, forcetext, echotochatpriority)
    end

    function self:SayFormattedWithCallback(message, time, forcetext, echotochatpriority, callback)
        if message == nil or not _G.TheWorld.ismastersim then
            return
        end

        echotochatpriority = (echotochatpriority == true and _G.CHATPRIORITIES.LOW)
        or ((echotochatpriority == false or echotochatpriority == nil) and _G.CHATPRIORITIES.NOCHAT) or echotochatpriority

        if callback ~= nil then
            local function OnDoneTalking(inst)
                inst:RemoveEventCallback("donetalking", OnDoneTalking)
                inst:DoTaskInTime(0, callback)
            end

            self.inst:ListenForEvent("donetalking", OnDoneTalking)
        end

        self:Say(message, time, forcetext, forcetext, false)

        if echotochatpriority > 0 and _G.ThePlayer ~= nil
        and _G.ThePlayer.HUD ~= nil and _G.ThePlayer:GetDistanceSqToInst(self.inst) <= _G.PLAYER_CAMERA_SEE_DISTANCE_SQ then
            local name_colour = self.name_colour ~= nil and { self.name_colour.x, self.name_colour.y, self.name_colour.z, 1 } or _G.WHITE
            local colour = self.colour ~= nil and { self.colour.x, self.colour.y, self.colour.z, 1 } or _G.WHITE

            -- _G.ChatHistory:OnChatterMessage(self.inst, name_colour, message, colour, self.chaticon, self.chaticonbg, echotochatpriority)
        end
    end

    function self:ChatterSequence(lines, oncomplete, onlinestart)
        if not _G.TheWorld.ismastersim or lines == nil or #lines == 0 then
            return
        end

        local index = 1

        local function SayNextLine()
            local line = lines[index]

            if line == nil then
                if oncomplete ~= nil then
                    self.inst:DoTaskInTime(0, oncomplete)
                end

                return
            end

            index = index + 1

            if onlinestart ~= nil then
                onlinestart(line)
            end

            local function ContinueToNextLine()
                SayNextLine()
            end

            if line.formatted then
                self:SayFormattedWithCallback(line.message, line.time, line.forcetext, line.echotochatpriority, ContinueToNextLine)
            else
                self:ChatterWithCallback(line.strtbl, line.strid, line.time, line.forcetext, line.echotochatpriority, ContinueToNextLine)
            end
        end

        SayNextLine()
    end
end)