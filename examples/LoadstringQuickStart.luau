--[[
    Kreap UI - Loadstring Quick Start
    Copy-paste this into your executor to test the library.
--]]

local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()

local Window = Kreap:CreateWindow({
    Title = "Quick Start",
    Size = UDim2.fromOffset(500, 350),
})

local Tab = Window:CreateTab("Main")

Tab:CreateLabel({ Name = "Kreap UI loaded via loadstring!" })

Tab:CreateButton({
    Name = "Notify Me",
    Callback = function()
        Kreap:Notify({ Title = "Hello", Content = "It works!", Duration = 3 })
    end,
})

Tab:CreateToggle({
    Name = "Enable",
    Default = false,
    Callback = function(value)
        print("Toggled:", value)
    end,
})
