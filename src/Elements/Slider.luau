--[[
    Kreap UI - Slider Element
    Numeric slider with smooth dragging and decimal support.
--]]

local Slider = {}
Slider.__index = Slider

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Slider element.
]=]
function Slider.new(tab: any, data: { [string]: any }): Slider
    local self = setmetatable({}, Slider)

    self.Type = "Slider"
    self.Tab = tab
    self.Min = data.Min or 0
    self.Max = data.Max or 100
    self.Value = data.Value or self.Min
    self.Decimals = data.Decimals or 0
    self.Callback = data.Callback or function() end
    self.Connections = {}
    self.Dragging = false

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Slider",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight + 12),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Slider",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(0.6, -12, 0, theme.ElementHeight),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self.ValueLabel = Utils.CreateLabel({
        Name = "Value",
        Text = self:FormatValue(self.Value),
        TextColor3 = theme.SubTextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(0.4, -12, 0, theme.ElementHeight),
        Position = UDim2.new(0.6, 0, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = self.Frame,
    })

    -- Track
    self.Track = Utils.CreateFrame({
        Name = "Track",
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.new(0, 12, 0, theme.ElementHeight - 2),
        BackgroundColor3 = theme.ElementBackgroundHover,
        Parent = self.Frame,
    })
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = self.Track

    -- Fill
    self.Fill = Utils.CreateFrame({
        Name = "Fill",
        Size = UDim2.new(self:CalculateFill(), 0, 1, 0),
        BackgroundColor3 = theme.Accent,
        Parent = self.Track,
    })
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = self.Fill

    self:ApplyInteractions()

    return self
end

--[=[
    Formats the slider value to the configured decimal places.
]=]
function Slider:FormatValue(value: number): string
    return string.format("%0." .. self.Decimals .. "f", value)
end

--[=[
    Calculates the fill scale for the current value.
]=]
function Slider:CalculateFill(): number
    return (self.Value - self.Min) / (self.Max - self.Min)
end

--[=[
    Wires up slider dragging interactions.
]=]
function Slider:ApplyInteractions()
    local function updateFromInput(input: InputObject)
        local trackPosition = self.Track.AbsolutePosition.X
        local trackWidth = self.Track.AbsoluteSize.X
        local mouseX = input.Position.X

        local percent = Utils.Clamp((mouseX - trackPosition) / trackWidth, 0, 1)
        local rawValue = Utils.Map(percent, 0, 1, self.Min, self.Max)

        if self.Decimals > 0 then
            rawValue = Utils.Round(rawValue, self.Decimals)
        else
            rawValue = math.round(rawValue)
        end

        self:SetValue(rawValue)
    end

    table.insert(self.Connections, self.Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.Dragging = true
            updateFromInput(input)
        end
    end))

    table.insert(self.Connections, self.Track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.Dragging = false
        end
    end))

    table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
        if self.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromInput(input)
        end
    end))

    table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.Dragging = false
        end
    end))
end

--[=[
    Sets the slider value.
]=]
function Slider:SetValue(value: number, suppressCallback: boolean?)
    local clamped = Utils.Clamp(value, self.Min, self.Max)

    if self.Decimals > 0 then
        clamped = Utils.Round(clamped, self.Decimals)
    else
        clamped = math.round(clamped)
    end

    if self.Value == clamped then
        return
    end

    self.Value = clamped
    self.ValueLabel.Text = self:FormatValue(self.Value)

    local fillScale = self:CalculateFill()
    Animation.Tween(self.Fill, Animation.Presets.Fast, { Size = UDim2.new(fillScale, 0, 1, 0) })

    if not suppressCallback then
        self:FireCallback()
    end
end

--[=[
    Gets the current value.
]=]
function Slider:GetValue(): number
    return self.Value
end

--[=[
    Invokes the slider callback safely.
]=]
function Slider:FireCallback()
    local ok, err = pcall(self.Callback, self.Value, self)
    if not ok then
        warn("Kreap UI Slider callback error:", err)
    end
end

--[=[
    Sets the slider callback.
]=]
function Slider:SetCallback(callback: (value: number, slider: Slider) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function Slider:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the slider and cleans up connections.
]=]
function Slider:Destroy()
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return Slider
