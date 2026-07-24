--[[
    Kreap UI - All Elements Example
    Replace the URL below if you are hosting the bundle somewhere else.
--]]

local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()

local Window = Kreap:CreateWindow({
    Title = "All Elements",
    Size = UDim2.fromOffset(600, 450),
})

local Tab = Window:CreateTab("Controls")
local Section = Tab:CreateSection({ Name = "Inputs" })

Section:CreateButton({
    Name = "Button",
    Callback = function() print("Button pressed") end,
})

Section:CreateToggle({
    Name = "Toggle",
    Default = true,
    Callback = function(v) print("Toggle:", v) end,
})

Section:CreateSlider({
    Name = "Slider",
    Min = 0,
    Max = 100,
    Value = 25,
    Decimals = 1,
    Callback = function(v) print("Slider:", v) end,
})

Section:CreateDropdown({
    Name = "Dropdown",
    Options = { "Option 1", "Option 2", "Option 3" },
    Callback = function(v) print("Dropdown:", v) end,
})

Section:CreateSearchableDropdown({
    Name = "Searchable Dropdown",
    Options = { "Apple", "Banana", "Cherry", "Date", "Elderberry" },
    Callback = function(v) print("Search:", v) end,
})

Section:CreateTextbox({
    Name = "Textbox",
    Placeholder = "Type here...",
    Callback = function(v) print("Textbox:", v) end,
})

Section:CreateColorPicker({
    Name = "Color",
    Default = Color3.fromRGB(86, 124, 255),
    Callback = function(v) print("Color:", v) end,
})

Section:CreateKeybind({
    Name = "Keybind",
    Key = Enum.KeyCode.F,
    Callback = function(v) print("Keybind:", v) end,
})

Kreap:Notify({ Title = "Loaded", Content = "All elements example loaded", Duration = 3 })
