--[[
    Kreap UI - Window
    Main window with dragging, minimize, close, and tab support.
--]]

local Window = {}
Window.__index = Window

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

local Tab = require(script.Parent.Tab)

-- Window registry for cleanup and z-ordering
local Windows: { Window } = {}

--[=[
    Brings a window to the front of other UI.
]=]
local function UpdateDisplayOrder()
    for index, window in ipairs(Windows) do
        window.Screen.DisplayOrder = 10 + index
    end
end

--[=[
    Creates a new Window.
]=]
function Window.new(library: any, data: { [string]: any }): Window
    local self = setmetatable({}, Window)

    self.Library = library
    self.Title = data.Title or "Kreap UI"
    self.Size = data.Size or UDim2.fromOffset(600, 400)
    self.Position = data.Position or UDim2.fromOffset(100, 100)
    self.Minimized = false
    self.Closed = false
    self.Tabs = {}
    self.ActiveTab = nil
    self.Connections = {}
    self.DragConnection = nil
    self.Keybind = data.Keybind or nil

    local theme = Theme.Get()

    -- ScreenGui
    self.Screen = Utils.CreateScreenGui("KreapWindow_" .. tostring(#Windows + 1))
    self.Screen.DisplayOrder = 10

    -- Backdrop shadow
    self.Shadow = Utils.CreateFrame({
        Name = "Shadow",
        Size = UDim2.new(0, self.Size.X.Offset + 24, 0, self.Size.Y.Offset + 24),
        Position = self.Position - UDim2.fromOffset(12, 12),
        BackgroundColor3 = theme.Shadow,
        BackgroundTransparency = 0.4,
        Parent = self.Screen,
    })

    -- Main window frame
    self.Frame = Utils.CreateFrame({
        Name = "Window",
        Size = UDim2.new(0, 0, 0, 0),
        Position = self.Position + UDim2.fromOffset(self.Size.X.Offset / 2, self.Size.Y.Offset / 2),
        BackgroundColor3 = theme.WindowBackground,
        Parent = self.Screen,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = theme.Stroke
    stroke.Thickness = 1
    stroke.Parent = self.Frame

    -- Title bar
    self.TitleBar = Utils.CreateFrame({
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = theme.Background,
        Parent = self.Frame,
    })

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = theme.CornerRadius
    titleCorner.Parent = self.TitleBar

    self.TitleLabel = Utils.CreateLabel({
        Name = "Title",
        Text = self.Title,
        Font = theme.TitleFont,
        TextSize = theme.TitleSize,
        TextColor3 = theme.TextColor,
        Size = UDim2.new(1, -120, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.TitleBar,
    })

    -- Minimize button
    self.MinimizeButton = Instance.new("TextButton")
    self.MinimizeButton.Name = "Minimize"
    self.MinimizeButton.Size = UDim2.new(0, 28, 0, 28)
    self.MinimizeButton.Position = UDim2.new(1, -64, 0, 4)
    self.MinimizeButton.BackgroundTransparency = 1
    self.MinimizeButton.Text = "−"
    self.MinimizeButton.TextColor3 = theme.SubTextColor
    self.MinimizeButton.TextSize = 18
    self.MinimizeButton.Font = theme.TitleFont
    self.MinimizeButton.Parent = self.TitleBar

    -- Close button
    self.CloseButton = Instance.new("TextButton")
    self.CloseButton.Name = "Close"
    self.CloseButton.Size = UDim2.new(0, 28, 0, 28)
    self.CloseButton.Position = UDim2.new(1, -36, 0, 4)
    self.CloseButton.BackgroundTransparency = 1
    self.CloseButton.Text = "×"
    self.CloseButton.TextColor3 = theme.Error
    self.CloseButton.TextSize = 20
    self.CloseButton.Font = theme.TitleFont
    self.CloseButton.Parent = self.TitleBar

    -- Tab bar
    self.TabBar = Utils.CreateFrame({
        Name = "TabBar",
        Size = UDim2.new(1, 0, 0, 34),
        Position = UDim2.new(0, 0, 0, 36),
        BackgroundColor3 = theme.TabBackground,
        Parent = self.Frame,
    })

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = self.TabBar

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 6)
    tabPadding.PaddingRight = UDim.new(0, 6)
    tabPadding.Parent = self.TabBar

    -- Content area
    self.ContentFrame = Utils.CreateFrame({
        Name = "Content",
        Size = UDim2.new(1, 0, 1, -70),
        Position = UDim2.new(0, 0, 0, 70),
        BackgroundTransparency = 1,
        Parent = self.Frame,
    })

    -- Footer / status
    self.Footer = Utils.CreateFrame({
        Name = "Footer",
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 1, -20),
        BackgroundColor3 = theme.Background,
        Parent = self.Frame,
    })

    self.VersionLabel = Utils.CreateLabel({
        Name = "Version",
        Text = library.Version or "",
        TextSize = theme.SmallTextSize,
        TextColor3 = theme.SubTextColor,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        Parent = self.Footer,
    })

    -- Initial animation target
    self.TargetSize = self.Size
    self.Frame.Size = UDim2.new(0, 0, 0, 0)
    Animation.Tween(self.Frame, Animation.Presets.Bounce, { Size = self.TargetSize, Position = self.Position })

    self:ApplyInteractions()
    table.insert(Windows, self)
    UpdateDisplayOrder()

    return self
end

--[=[
    Wires up window interactions.
]=]
function Window:ApplyInteractions()
    -- Dragging
    table.insert(self.Connections, self.TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:StartDrag(input)
        end
    end))

    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:BringToFront()
        end
    end))

    -- Minimize
    table.insert(self.Connections, self.MinimizeButton.MouseButton1Click:Connect(function()
        self:ToggleMinimize()
    end))

    -- Close
    table.insert(self.Connections, self.CloseButton.MouseButton1Click:Connect(function()
        self:Close()
    end))

    -- Keybind
    if self.Keybind then
        table.insert(self.Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not gameProcessed and input.KeyCode == self.Keybind then
                self:SetVisible(not self.Frame.Visible)
            end
        end))
    end
end

--[=[
    Starts dragging the window.
]=]
function Window:StartDrag(input: InputObject)
    if self.Minimized or self.Closed then
        return
    end

    local startPos = self.Frame.Position
    local startMouse = UserInputService:GetMouseLocation()

    if self.DragConnection then
        self.DragConnection:Disconnect()
        self.DragConnection = nil
    end

    local changedConnection: RBXScriptConnection
    local endedConnection: RBXScriptConnection

    changedConnection = UserInputService.InputChanged:Connect(function(changedInput)
        if changedInput.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end

        local currentMouse = UserInputService:GetMouseLocation()
        local delta = currentMouse - startMouse
        self.Frame.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)

        if self.Shadow then
            self.Shadow.Position = (startPos + UDim2.fromOffset(-12, -12)) + UDim2.fromOffset(delta.X, delta.Y)
        end
    end)

    endedConnection = UserInputService.InputEnded:Connect(function(endedInput)
        if endedInput.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end

        if changedConnection then
            changedConnection:Disconnect()
            changedConnection = nil
        end
        if endedConnection then
            endedConnection:Disconnect()
            endedConnection = nil
        end

        self.DragConnection = nil
    end)

    self.DragConnection = changedConnection
end

--[=[
    Brings the window to the front.
]=]
function Window:BringToFront()
    for index, window in ipairs(Windows) do
        if window == self then
            table.remove(Windows, index)
            break
        end
    end
    table.insert(Windows, self)
    UpdateDisplayOrder()
end

--[=[
    Creates a new tab in this window.
]=]
function Window:CreateTab(data: { [string]: any }): Tab
    if typeof(data) == "string" then
        data = { Name = data }
    end

    local tab = Tab.new(self, data)
    table.insert(self.Tabs, tab)

    if not self.ActiveTab then
        self:SetActiveTab(tab)
    end

    return tab
end

--[=[
    Sets the active tab.
]=]
function Window:SetActiveTab(tab: Tab)
    if self.ActiveTab == tab then
        return
    end

    if self.ActiveTab then
        self.ActiveTab:SetActive(false)
    end

    self.ActiveTab = tab
    tab:SetActive(true)
end

--[=[
    Toggles the window minimized state.
]=]
function Window:ToggleMinimize()
    if self.Minimized then
        -- Restore
        self.Minimized = false
        Animation.Tween(self.Frame, Animation.Presets.Smooth, { Size = self.TargetSize })
        self.ContentFrame.Visible = true
        self.TabBar.Visible = true
        self.Footer.Visible = true
    else
        -- Minimize
        self.Minimized = true
        Animation.Tween(self.Frame, Animation.Presets.Smooth, { Size = UDim2.new(0, self.TargetSize.X.Offset, 0, 36) })
        self.ContentFrame.Visible = false
        self.TabBar.Visible = false
        self.Footer.Visible = false
    end
end

--[=[
    Closes the window.
]=]
function Window:Close()
    if self.Closed then
        return
    end
    self.Closed = true

    Animation.Tween(self.Frame, Animation.Presets.Default, { Size = UDim2.new(0, 0, 0, 0) }, function()
        self:Destroy()
    end)
end

--[=[
    Shows or hides the window.
]=]
function Window:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the window and cleans up resources.
]=]
function Window:Destroy()
    for _, tab in ipairs(self.Tabs) do
        if typeof(tab.Destroy) == "function" then
            tab:Destroy()
        end
    end
    table.clear(self.Tabs)

    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)

    if self.DragConnection then
        self.DragConnection:Disconnect()
        self.DragConnection = nil
    end

    for index, window in ipairs(Windows) do
        if window == self then
            table.remove(Windows, index)
            break
        end
    end

    self.Screen:Destroy()
end

return Window
