local _G = GLOBAL

local NPCCHATFLAIRS =
{
    npcchatflair_wagstaff_radio = true,
}

AddClassPostConstruct("widgets/redux/chatline", function(self)
    if self.chattermessage == nil then
        return
    end

    local _SetFlair = self.chattermessage.SetFlair

    self.chattermessage.SetFlair = function(flair, chatflair, ...)
        if NPCCHATFLAIRS[chatflair] then
            local ATLAS = _G.resolvefilepath("images/hudimages/oe_npcchatflairimages.xml")

            flair.profileflair = chatflair
            flair.flair_img:SetTexture(ATLAS, chatflair..".tex")
        elseif _SetFlair ~= nil then
            _SetFlair(flair, chatflair, ...)
        end
    end
end)