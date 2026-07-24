--[[
    Kreap UI - Theme
    Central theme manager for consistent styling.
--]]

local Theme = {}

-- Default color palette and sizing tokens
local DefaultTheme = {
    -- Backgrounds
    Background = Color3.fromRGB(25, 25, 28),
    WindowBackground = Color3.fromRGB(30, 30, 34),
    TabBackground = Color3.fromRGB(22, 22, 26),
    SectionBackground = Color3.fromRGB(35, 35, 40),
    ElementBackground = Color3.fromRGB(40, 40, 46),
    ElementBackgroundHover = Color3.fromRGB(50, 50, 58),
    ElementBackgroundActive = Color3.fromRGB(45, 45, 52),

    -- Text
    TextColor = Color3.fromRGB(240, 240, 245),
    SubTextColor = Color3.fromRGB(160, 160, 170),
    DisabledTextColor = Color3.fromRGB(120, 120, 130),

    -- Accent
    Accent = Color3.fromRGB(86, 124, 255),
    AccentHover = Color3.fromRGB(110, 145, 255),
    AccentActive = Color3.fromRGB(70, 105, 230),

    -- States
    Success = Color3.fromRGB(80, 200, 120),
    Warning = Color3.fromRGB(240, 180, 70),
    Error = Color3.fromRGB(230, 80, 80),
    Info = Color3.fromRGB(80, 170, 240),

    -- Misc
    Stroke = Color3.fromRGB(55, 55, 65),
    Shadow = Color3.fromRGB(10, 10, 12),
    Transparency = 0,

    -- Sizing / spacing
    CornerRadius = UDim.new(0, 6),
    Padding = 12,
    ElementHeight = 32,
    Font = Enum.Font.Gotham,
    TitleFont = Enum.Font.GothamBold,
    SmallTextSize = 12,
    TextSize = 14,
    TitleSize = 16,
}

local CurrentTheme = table.clone(DefaultTheme)
local Listeners = {}

--[=[
    Retrieves the current theme table (shallow clone).
]=]
function Theme.Get(): { [string]: any }
    return table.clone(CurrentTheme)
end

--[=[
    Retrieves the default theme table.
]=]
function Theme.GetDefault(): { [string]: any }
    return table.clone(DefaultTheme)
end

--[=[
    Merges the provided theme changes into the current theme.
    Notifies registered listeners of the change.
]=]
function Theme.Set(newTheme: { [string]: any })
    for key, value in pairs(newTheme) do
        CurrentTheme[key] = value
    end

    for _, listener in ipairs(Listeners) do
        pcall(listener, table.clone(CurrentTheme))
    end
end

--[=[
    Resets the theme to its default state.
]=]
function Theme.Reset()
    CurrentTheme = table.clone(DefaultTheme)

    for _, listener in ipairs(Listeners) do
        pcall(listener, table.clone(CurrentTheme))
    end
end

--[=[
    Registers a callback that fires whenever the theme changes.
    Returns a disconnect function.
]=]
function Theme.OnChange(callback: (theme: { [string]: any }) -> ()): () -> ()
    table.insert(Listeners, callback)

    local disconnected = false
    return function()
        if disconnected then
            return
        end
        disconnected = true

        for index, listener in ipairs(Listeners) do
            if listener == callback then
                table.remove(Listeners, index)
                break
            end
        end
    end
end

return Theme
