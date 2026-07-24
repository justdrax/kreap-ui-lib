--[[
    Kreap UI - Basic Window Example
    Replace the URL below if you are hosting the bundle somewhere else.
--]]

local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()

local Window = Kreap:CreateWindow({
    Title = "Basic Example",
    Size = UDim2.fromOffset(500, 350),
})

local Tab = Window:CreateTab("General")

Tab:CreateLabel({ Name = "Welcome to Kreap UI" })

Tab:CreateButton({
    Name = "Click Me",
    Callback = function()
        Kreap:Notify({ Title = "Hello", Content = "Button pressed!", Duration = 3 })
    end,
})

Tab:CreateToggle({
    Name = "Enable Feature",
    Default = false,
    Callback = function(value)
        print("Feature enabled:", value)
    end,
})

Tab:CreateSlider({
    Name = "Speed",
    Min = 0,
    Max = 100,
    Value = 50,
    Callback = function(value)
        print("Speed:", value)
    end,
})
