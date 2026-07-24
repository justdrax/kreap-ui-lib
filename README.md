# Kreap UI

A modern, reusable, and maintainable Roblox UI framework written in Luau.

## Features

- **Window System**: Draggable, minimizable, closable windows with automatic positioning and multiple window support.
- **Tabs**: Animated tab switching with active indicators and visibility control.
- **UI Elements**: Button, Toggle, Slider, Dropdown, Textbox, Label, Keybind, Color Picker, Searchable Dropdown, and Section grouping.
- **Animation System**: Smooth, short, and consistent TweenService-based animations.
- **Notification System**: Info, success, warning, and error notifications with queue support.
- **Popup System**: Custom modal dialogs with buttons and input fields.
- **Key System**: Built-in key authentication with validation, saved keys, and reset support.
- **Theme System**: Central theme manager for colors, fonts, and sizing tokens.
- **Configuration**: Save and load configuration files (executor-dependent).

## Quick Start

The easiest way to use Kreap UI is through the single-file loadstring bundle.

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

## Using as a Roblox Module

If you prefer to require the module directly, replace `PATH_TO_MODULE` with the actual location of the module in your game or tool.

```luau
local Kreap = require(PATH_TO_MODULE)
```

> **Note:** `PATH_TO_MODULE` is a placeholder. If you paste the literal text `path.to.KreapUI` you will get an error like `attempt to index nil with 'to'`.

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
    Keybind.luau
    ColorPicker.luau
    SearchableDropdown.luau
  Notification.luau      -- Notification system
  Popup.luau             -- Popup system
  KeySystem.luau         -- Key authentication system
  Theme.luau             -- Theme manager
  Animation.luau         -- Animation helpers
  Utils.luau             -- Utility functions
```

## Examples

See the `examples/` folder for ready-to-run scripts, including:

- `LoadstringQuickStart.luau` - Minimal loadstring example
- `BasicWindow.luau` - Window with a few elements
- `AllElements.luau` - Every element in one place
- `KeySystemExample.luau` - Key system demo
- `LoadstringTest.luau` - Debug helper that catches and prints errors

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

## Troubleshooting

### `attempt to index nil with 'to'`

This error means you copied a placeholder like `require(path.to.KreapUI)` literally. Use the loadstring URL shown in **Quick Start** or replace `path.to.KreapUI` with the real module path.

## Building the Bundle

```bash
python build.py
```

This generates `dist/KreapUI.luau`, a single-file version of the library suitable for `loadstring`.

## License

MIT
