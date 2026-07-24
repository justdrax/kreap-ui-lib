--[[
    Kreap UI - Key System Example
--]]

local Kreap = require(path.to.KreapUI)

local KeySystem = Kreap:CreateKeySystem({
    Title = "Kreap Key System",
    Description = "Enter your key to continue",
    KeyName = "example_key",
    GetKeyLink = "https://example.com/getkey",
})

KeySystem:SetValidator(function(key)
    return key == "example_key"
end)

KeySystem:SetOnSuccess(function()
    Kreap:Notify({ Title = "Success", Content = "Key accepted!", Duration = 5 })

    local Window = Kreap:CreateWindow({
        Title = "Kreap UI",
        Size = UDim2.fromOffset(600, 400),
    })

    local Tab = Window:CreateTab("Main")
    Tab:CreateLabel({ Name = "You have authenticated successfully." })
end)

KeySystem:Show()
