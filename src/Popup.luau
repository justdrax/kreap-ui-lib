--[[
    Kreap UI - Popup
    Custom popup / modal dialog system.
--]]

local Popup = {}
Popup.__index = Popup

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

local PopupScreen: ScreenGui?
local ActivePopups: { Popup } = {}

--[=[
    Ensures the shared popup ScreenGui exists.
]=]
local function EnsureScreenGui()
    if not PopupScreen then
        PopupScreen = Utils.CreateScreenGui("KreapPopups")
        PopupScreen.DisplayOrder = 1000
    end
    return PopupScreen
end

--[=[
    Creates a custom popup dialog.
]=]
function Popup.new(data: { [string]: any }): Popup
    local self = setmetatable({}, Popup)

    self.Connections = {}
    self.Result = nil
    self.Closed = false

    local theme = Theme.Get()
    local screen = EnsureScreenGui()

    -- Backdrop
    self.Backdrop = Utils.CreateFrame({
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Parent = screen,
    })

    Animation.Tween(self.Backdrop, Animation.Presets.Default, { BackgroundTransparency = 0.45 })

    -- Main window
    self.Frame = Utils.CreateFrame({
        Name = "Popup",
        Size = UDim2.new(0, 340, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.WindowBackground,
        Position = UDim2.new(0.5, -170, 0.5, -80),
        Parent = screen,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = theme.Stroke
    stroke.Thickness = 1
    stroke.Parent = self.Frame

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 18)
    padding.PaddingRight = UDim.new(0, 18)
    padding.PaddingTop = UDim.new(0, 18)
    padding.PaddingBottom = UDim.new(0, 18)
    padding.Parent = self.Frame

    -- Container for title/content/input
    self.Container = Instance.new("Frame")
    self.Container.Name = "Container"
    self.Container.Size = UDim2.new(1, 0, 0, 0)
    self.Container.AutomaticSize = Enum.AutomaticSize.Y
    self.Container.BackgroundTransparency = 1
    self.Container.Parent = self.Frame

    -- Title
    self.Title = Utils.CreateLabel({
        Name = "Title",
        Text = data.Title or "Popup",
        Font = theme.TitleFont,
        TextSize = theme.TitleSize,
        TextColor3 = theme.TextColor,
        Size = UDim2.new(1, 0, 0, 20),
        Parent = self.Container,
    })

    local contentHeight = 0
    -- Content
    if data.Content and data.Content ~= "" then
        self.Content = Utils.CreateLabel({
            Name = "Content",
            Text = data.Content,
            TextSize = theme.TextSize,
            TextColor3 = theme.SubTextColor,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            Position = UDim2.new(0, 0, 0, 28),
            Parent = self.Container,
        })
        contentHeight = 28 + 16
    end

    -- Input field
    self.InputBox = nil
    if data.HasInput then
        local inputY = 28 + (contentHeight > 0 and contentHeight - 28 or 0) + 12
        self.InputBox = Instance.new("TextBox")
        self.InputBox.Name = "Input"
        self.InputBox.Size = UDim2.new(1, 0, 0, 34)
        self.InputBox.Position = UDim2.new(0, 0, 0, inputY)
        self.InputBox.BackgroundColor3 = theme.ElementBackground
        self.InputBox.TextColor3 = theme.TextColor
        self.InputBox.PlaceholderText = data.InputPlaceholder or ""
        self.InputBox.Text = data.InputDefault or ""
        self.InputBox.Font = theme.Font
        self.InputBox.TextSize = theme.TextSize
        self.InputBox.ClearTextOnFocus = false
        self.InputBox.Parent = self.Container

        local inputCorner = Instance.new("UICorner")
        inputCorner.CornerRadius = theme.CornerRadius
        inputCorner.Parent = self.InputBox
        contentHeight = inputY + 34
    end

    -- Buttons
    local buttonsFrame = Utils.CreateFrame({
        Name = "Buttons",
        Size = UDim2.new(1, 0, 0, 34),
        Position = UDim2.new(0, 0, 0, math.max(28, contentHeight) + 12),
        BackgroundTransparency = 1,
        Parent = self.Frame,
    })

    local buttonLayout = Instance.new("UIListLayout")
    buttonLayout.FillDirection = Enum.FillDirection.Horizontal
    buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    buttonLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    buttonLayout.Padding = UDim.new(0, 10)
    buttonLayout.Parent = buttonsFrame

    local buttons = data.Buttons or { Confirm = function() end, Cancel = function() end }

    for name, callback in pairs(buttons) do
        local button = Instance.new("TextButton")
        button.Name = name .. "Button"
        button.Size = UDim2.new(0, 0, 0, 32)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.BackgroundColor3 = name == "Cancel" and theme.ElementBackground or theme.Accent
        button.Text = name
        button.TextColor3 = name == "Cancel" and theme.TextColor or Color3.new(1, 1, 1)
        button.Font = theme.Font
        button.TextSize = theme.TextSize
        button.Parent = buttonsFrame

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = theme.CornerRadius
        buttonCorner.Parent = button

        local paddingInner = Instance.new("UIPadding")
        paddingInner.PaddingLeft = UDim.new(0, 14)
        paddingInner.PaddingRight = UDim.new(0, 14)
        paddingInner.Parent = button

        table.insert(self.Connections, button.MouseButton1Click:Connect(function()
            self.Result = name
            if callback then
                callback(self.InputBox and self.InputBox.Text or nil)
            end
            self:Close()
        end))
    end

    -- Layout the buttons frame below the content/input
    local buttonsY = 0
    if data.Content and self.Content then
        buttonsY = 28 + self.Content.TextBounds.Y + 12
    end
    if data.HasInput and self.InputBox then
        buttonsY = math.max(buttonsY, self.InputBox.Position.Y.Offset + self.InputBox.AbsoluteSize.Y + 12)
    end
    buttonsFrame.Position = UDim2.new(0, 0, 0, buttonsY)

    -- Animate in
    local targetSize = UDim2.new(0, 340, 0, buttonsY + 60)
    self.Frame.Size = UDim2.new(0, 340, 0, 0)
    Animation.Tween(self.Frame, Animation.Presets.Bounce, { Size = targetSize })

    table.insert(ActivePopups, self)

    return self
end

--[=[
    Closes the popup and cleans up resources.
]=]
function Popup:Close()
    if self.Closed then
        return
    end
    self.Closed = true

    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)

    for index, popup in ipairs(ActivePopups) do
        if popup == self then
            table.remove(ActivePopups, index)
            break
        end
    end

    Animation.Tween(self.Backdrop, Animation.Presets.Fast, { BackgroundTransparency = 1 }, function()
        self.Backdrop:Destroy()
    end)

    Animation.Tween(self.Frame, Animation.Presets.Default, { Size = UDim2.new(0, 340, 0, 0) }, function()
        self.Frame:Destroy()
    end)
end

--[=[
    Destroys all active popups.
]=]
function Popup.Clear()
    while #ActivePopups > 0 do
        ActivePopups[1]:Close()
    end
end

return Popup
