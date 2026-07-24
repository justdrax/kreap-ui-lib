--[[
    Kreap UI - Button Element
    Clickable button with hover and disabled states.
--]]

local Button = {}
Button.__index = Button

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Button element.
]=]
function Button.new(tab: any, data: { [string]: any }): Button
    local self = setmetatable({}, Button)

    self.Type = "Button"
    self.Tab = tab
    self.Callback = data.Callback or function() end
    self.Connections = {}
    self.Disabled = false

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Button",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Button",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self:ApplyInteractions(theme)

    return self
end

--[=[
    Wires up button hover and click interactions.
]=]
function Button:ApplyInteractions(theme: { [string]: any })
    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if self.Disabled then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            Animation.Tween(self.Frame, Animation.Presets.Fast, { BackgroundColor3 = theme.ElementBackgroundHover })
        end
    end))

    table.insert(self.Connections, self.Frame.InputEnded:Connect(function(input)
        if self.Disabled then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            Animation.Tween(self.Frame, Animation.Presets.Fast, { BackgroundColor3 = theme.ElementBackground })
        end
    end))

    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if self.Disabled then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Animation.Tween(self.Frame, Animation.Presets.Fast, { BackgroundColor3 = theme.ElementBackgroundActive })
            task.delay(0.08, function()
                Animation.Tween(self.Frame, Animation.Presets.Fast, { BackgroundColor3 = theme.ElementBackgroundHover })
            end)
            self:FireCallback()
        end
    end))
end

--[=[
    Invokes the button callback safely.
]=]
function Button:FireCallback()
    local ok, err = pcall(self.Callback, self)
    if not ok then
        warn("Kreap UI Button callback error:", err)
    end
end

--[=[
    Sets the button text.
]=]
function Button:SetText(text: string)
    self.Label.Text = tostring(text)
end

--[=[
    Enables or disables the button.
]=]
function Button:SetDisabled(disabled: boolean)
    self.Disabled = disabled
    self.Label.TextColor3 = disabled and Theme.Get().DisabledTextColor or Theme.Get().TextColor
    self.Frame.BackgroundColor3 = disabled and Theme.Get().ElementBackground or self.Frame.BackgroundColor3
end

--[=[
    Sets the button callback.
]=]
function Button:SetCallback(callback: (button: Button) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function Button:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the button and cleans up connections.
]=]
function Button:Destroy()
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return Button
