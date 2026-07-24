--[[
    Kreap UI - ColorPicker Element
    Color picker with RGB text inputs and live preview.
--]]

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Parses a value into a Color3.
]=]
local function ParseColor(value): Color3
    if typeof(value) == "Color3" then
        return value
    elseif typeof(value) == "table" then
        return Color3.fromRGB(value[1] or 255, value[2] or 255, value[3] or 255)
    elseif typeof(value) == "string" then
        local hex = value:gsub("#", "")
        if #hex == 6 then
            local r = tonumber(hex:sub(1, 2), 16) or 255
            local g = tonumber(hex:sub(3, 4), 16) or 255
            local b = tonumber(hex:sub(5, 6), 16) or 255
            return Color3.fromRGB(r, g, b)
        end
    end
    return Color3.fromRGB(255, 255, 255)
end

--[=[
    Creates a new ColorPicker element.
]=]
function ColorPicker.new(tab: any, data: { [string]: any }): ColorPicker
    local self = setmetatable({}, ColorPicker)

    self.Type = "ColorPicker"
    self.Tab = tab
    self.Value = ParseColor(data.Default or Color3.fromRGB(255, 255, 255))
    self.Callback = data.Callback or function() end
    self.Connections = {}

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "ColorPicker",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Color",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self.Swatch = Utils.CreateFrame({
        Name = "Swatch",
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -54, 0.5, -10),
        BackgroundColor3 = self.Value,
        Parent = self.Frame,
    })
    local swatchCorner = Instance.new("UICorner")
    swatchCorner.CornerRadius = UDim.new(0, 4)
    swatchCorner.Parent = self.Swatch

    local stroke = Instance.new("UIStroke")
    stroke.Color = theme.Stroke
    stroke.Thickness = 1
    stroke.Parent = self.Swatch

    self:ApplyInteractions()

    return self
end

--[=[
    Wires up color picker interactions.
]=]
function ColorPicker:ApplyInteractions()
    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:OpenPicker()
        end
    end))
end

--[=[
    Opens a dedicated color picker dialog.
]=]
function ColorPicker:OpenPicker()
    if self.PickerScreen then
        self.PickerScreen:Destroy()
        self.PickerScreen = nil
    end

    local theme = Theme.Get()
    local r = math.floor(self.Value.R * 255)
    local g = math.floor(self.Value.G * 255)
    local b = math.floor(self.Value.B * 255)

    local screen = Utils.CreateScreenGui("KreapColorPicker_" .. tostring(self):sub(-8))
    screen.DisplayOrder = 1000
    screen.ResetOnSpawn = false

    local backdrop = Utils.CreateFrame({
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.6,
        Parent = screen,
    })

    local frame = Utils.CreateFrame({
        Name = "Picker",
        Size = UDim2.new(0, 280, 0, 240),
        Position = UDim2.new(0.5, -140, 0.5, -120),
        BackgroundColor3 = theme.WindowBackground,
        Parent = screen,
    })

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = theme.CornerRadius
    frameCorner.Parent = frame

    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = theme.Stroke
    frameStroke.Thickness = 1
    frameStroke.Parent = frame

    local title = Utils.CreateLabel({
        Name = "Title",
        Text = "Pick Color",
        Font = theme.TitleFont,
        TextSize = theme.TitleSize,
        TextColor3 = theme.TextColor,
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0, 16),
        Parent = frame,
    })

    local preview = Utils.CreateFrame({
        Name = "Preview",
        Size = UDim2.new(0, 80, 0, 80),
        Position = UDim2.new(0.5, -40, 0, 52),
        BackgroundColor3 = Color3.fromRGB(r, g, b),
        Parent = frame,
    })
    local previewCorner = Instance.new("UICorner")
    previewCorner.CornerRadius = theme.CornerRadius
    previewCorner.Parent = preview

    local function createChannelInput(name: string, value: number, y: number): TextBox
        local label = Utils.CreateLabel({
            Name = name .. "Label",
            Text = name,
            TextColor3 = theme.TextColor,
            TextSize = theme.TextSize,
            Size = UDim2.new(0, 20, 0, 26),
            Position = UDim2.new(0, 20, 0, y),
            Parent = frame,
        })

        local input = Instance.new("TextBox")
        input.Name = name .. "Input"
        input.Size = UDim2.new(0, 80, 0, 26)
        input.Position = UDim2.new(0, 50, 0, y)
        input.BackgroundColor3 = theme.ElementBackground
        input.TextColor3 = theme.TextColor
        input.Text = tostring(value)
        input.Font = theme.Font
        input.TextSize = theme.TextSize
        input.ClearTextOnFocus = false
        input.Parent = frame

        local inputCorner = Instance.new("UICorner")
        inputCorner.CornerRadius = UDim.new(0, 4)
        inputCorner.Parent = input

        return input
    end

    local rInput = createChannelInput("R", r, 140)
    local gInput = createChannelInput("G", g, 172)
    local bInput = createChannelInput("B", b, 204)

    local function updatePreview()
        local nr = math.clamp(tonumber(rInput.Text) or 0, 0, 255)
        local ng = math.clamp(tonumber(gInput.Text) or 0, 0, 255)
        local nb = math.clamp(tonumber(bInput.Text) or 0, 0, 255)
        preview.BackgroundColor3 = Color3.fromRGB(nr, ng, nb)
    end

    rInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)
    gInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)
    bInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)

    -- Buttons
    local confirm = Instance.new("TextButton")
    confirm.Name = "Confirm"
    confirm.Size = UDim2.new(0, 90, 0, 32)
    confirm.Position = UDim2.new(0.5, 8, 1, -46)
    confirm.BackgroundColor3 = theme.Accent
    confirm.Text = "Confirm"
    confirm.TextColor3 = Color3.new(1, 1, 1)
    confirm.Font = theme.Font
    confirm.TextSize = theme.TextSize
    confirm.Parent = frame

    local cancel = Instance.new("TextButton")
    cancel.Name = "Cancel"
    cancel.Size = UDim2.new(0, 90, 0, 32)
    cancel.Position = UDim2.new(0.5, -98, 1, -46)
    cancel.BackgroundColor3 = theme.ElementBackground
    cancel.Text = "Cancel"
    cancel.TextColor3 = theme.TextColor
    cancel.Font = theme.Font
    cancel.TextSize = theme.TextSize
    cancel.Parent = frame

    for _, button in ipairs({ confirm, cancel }) do
        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = theme.CornerRadius
        buttonCorner.Parent = button
    end

    confirm.MouseButton1Click:Connect(function()
        local nr = math.clamp(tonumber(rInput.Text) or 0, 0, 255)
        local ng = math.clamp(tonumber(gInput.Text) or 0, 0, 255)
        local nb = math.clamp(tonumber(bInput.Text) or 0, 0, 255)
        self:SetValue(Color3.fromRGB(nr, ng, nb))
        screen:Destroy()
        self.PickerScreen = nil
    end)

    cancel.MouseButton1Click:Connect(function()
        screen:Destroy()
        self.PickerScreen = nil
    end)

    self.PickerScreen = screen
end

--[=[
    Sets the color value.
]=]
function ColorPicker:SetValue(value: Color3, suppressCallback: boolean?)
    self.Value = ParseColor(value)
    self.Swatch.BackgroundColor3 = self.Value

    if not suppressCallback then
        self:FireCallback()
    end
end

--[=[
    Gets the current color.
]=]
function ColorPicker:GetValue(): Color3
    return self.Value
end

--[=[
    Invokes the color picker callback safely.
]=]
function ColorPicker:FireCallback()
    local ok, err = pcall(self.Callback, self.Value, self)
    if not ok then
        warn("Kreap UI ColorPicker callback error:", err)
    end
end

--[=[
    Sets the color picker callback.
]=]
function ColorPicker:SetCallback(callback: (value: Color3, picker: ColorPicker) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function ColorPicker:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the color picker and cleans up connections.
]=]
function ColorPicker:Destroy()
    if self.PickerScreen then
        self.PickerScreen:Destroy()
        self.PickerScreen = nil
    end

    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return ColorPicker
