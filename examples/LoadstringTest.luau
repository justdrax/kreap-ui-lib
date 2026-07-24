--[[
    Kreap UI - Loadstring Test Script
    Run this in a Roblox executor to verify the bundle works.
--]]

local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()

local Window = Kreap:CreateWindow({
    Title = "Loadstring Test",
    Size = UDim2.fromOffset(500, 350),
})

local Tab = Window:CreateTab("Main")

Tab:CreateLabel({ Name = "Loadstring bundle loaded successfully!" })

Tab:CreateButton({
    Name = "Test Notification",
    Callback = function()
        Kreap:Notify({ Title = "It works!", Content = "The loadstring bundle is functional.", Duration = 3 })
    end,
})

Tab:CreateToggle({
    Name = "Test Toggle",
    Default = true,
    Callback = function(value)
        print("Toggle:", value)
    end,
})

Tab:CreateSlider({
    Name = "Test Slider",
    Min = 0,
    Max = 100,
    Value = 50,
    Callback = function(value)
        print("Slider:", value)
    end,
})

Tab:CreateDropdown({
    Name = "Test Dropdown",
    Options = { "A", "B", "C" },
    Callback = function(value)
        print("Dropdown:", value)
    end,
})

print("Kreap UI loadstring test loaded.")
