--[[
    Kreap UI - Toggle Element
    Boolean toggle with animated switch.
--]]

local Toggle = {}
Toggle.__index = Toggle

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Toggle element.
]=]
function Toggle.new(tab: any, data: { [string]: any }): Toggle
    local self = setmetatable({}, Toggle)

    self.Type = "Toggle"
    self.Tab = tab
    self.Value = data.Default or false
    self.Callback = data.Callback or function() end
    self.Connections = {}

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Toggle",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Toggle",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    -- Switch track
    self.Track = Utils.CreateFrame({
        Name = "Track",
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -52, 0.5, -10),
        BackgroundColor3 = theme.ElementBackgroundHover,
        Parent = self.Frame,
    })
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = self.Track

    -- Switch knob
    self.Knob = Utils.CreateFrame({
        Name = "Knob",
        Size = UDim2.new(0, 14, 0, 14),
        Position = self.Value and UDim2.new(0, 23, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = self.Track,
    })
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = self.Knob

    self:UpdateVisuals(false)
    self:ApplyInteractions()

    return self
end

--[=[
    Wires up toggle interactions.
]=]
function Toggle:ApplyInteractions()
    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:SetValue(not self.Value)
        end
    end))
end

--[=[
    Updates the toggle visuals based on current value.
]=]
function Toggle:UpdateVisuals(animate: boolean?)
    local theme = Theme.Get()
    local targetTrack = self.Value and theme.Accent or theme.ElementBackgroundHover
    local targetKnob = self.Value and UDim2.new(0, 23, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)

    if animate ~= false then
        Animation.Tween(self.Track, Animation.Presets.Fast, { BackgroundColor3 = targetTrack })
        Animation.Tween(self.Knob, Animation.Presets.Fast, { Position = targetKnob })
    else
        self.Track.BackgroundColor3 = targetTrack
        self.Knob.Position = targetKnob
    end
end

--[=[
    Sets the toggle value.
]=]
function Toggle:SetValue(value: boolean, suppressCallback: boolean?)
    if self.Value == value then
        return
    end

    self.Value = value
    self:UpdateVisuals(true)

    if not suppressCallback then
        self:FireCallback()
    end
end

--[=[
    Toggles the current value.
]=]
function Toggle:Toggle()
    self:SetValue(not self.Value)
end

--[=[
    Returns the current value.
]=]
function Toggle:GetValue(): boolean
    return self.Value
end

--[=[
    Invokes the toggle callback safely.
]=]
function Toggle:FireCallback()
    local ok, err = pcall(self.Callback, self.Value, self)
    if not ok then
        warn("Kreap UI Toggle callback error:", err)
    end
end

--[=[
    Sets the toggle callback.
]=]
function Toggle:SetCallback(callback: (value: boolean, toggle: Toggle) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function Toggle:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the toggle and cleans up connections.
]=]
function Toggle:Destroy()
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return Toggle
