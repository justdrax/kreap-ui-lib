# Kreap UI

A modern, reusable, and maintainable Roblox UI framework written in Luau.

## Features

- **Window System**: Draggable, minimizable, closable windows with automatic positioning and multiple window support.
- **Tabs**: Animated tab switching with active indicators and visibility control.
- **UI Elements**: Button, Toggle, Slider, Dropdown, Textbox, Label, and Section grouping.
- **Animation System**: Smooth, short, and consistent TweenService-based animations.
- **Notification System**: Info, success, warning, and error notifications with queue support.
- **Popup System**: Custom modal dialogs with buttons and input fields.
- **Key System**: Built-in key authentication with validation, saved keys, and reset support.
- **Theme System**: Central theme manager for colors, fonts, and sizing tokens.
- **Configuration**: Save and load configuration files (executor-dependent).

## Quick Start

### Roblox Module

```luau
local Kreap = require(path.to.KreapUI)
```

### Loadstring (Single File)

Use the bundled file in `dist/KreapUI.luau`:

```luau
local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()
```

### Create a Window

```luau
local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()

local Window = Kreap:CreateWindow({
    Title = "Kreap UI",
    Size = UDim2.fromOffset(600, 400)
})

local Tab = Window:CreateTab("Main")

Tab:CreateButton({
    Name = "Button",
    Callback = function()
        print("Pressed")
    end
})

Tab:CreateToggle({
    Name = "Enable Feature",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end
})

Tab:CreateSlider({
    Name = "Speed",
    Min = 0,
    Max = 100,
    Value = 50,
    Decimals = 0,
    Callback = function(value)
        print("Slider:", value)
    end
})
```

## Project Structure

```
src/
  init.luau              -- Main library entry point
  Window.luau            -- Window system
  Tab.luau               -- Tab system
  Section.luau           -- Section grouping
  Elements/
    Button.luau
    Toggle.luau
    Slider.luau
    Dropdown.luau
    Textbox.luau
    Label.luau
  Notification.luau      -- Notification system
  Popup.luau             -- Popup system
  KeySystem.luau       -- Key authentication system
  Theme.luau             -- Theme manager
  Animation.luau         -- Animation helpers
  Utils.luau             -- Utility functions
```

## Theme

```luau
Kreap:SetTheme({
    Accent = Color3.fromRGB(0, 170, 255)
})
```

## Notifications

```luau
Kreap:Notify({
    Title = "Success",
    Content = "Settings saved",
    Duration = 5
})
```

## Key System

```luau
local KeySystem = Kreap:CreateKeySystem({
    Title = "Kreap Key System",
    Description = "Enter your key"
})

KeySystem:SetValidator(function(key)
    return key == "example_key"
end)

KeySystem:Show()
```

## License

MIT
