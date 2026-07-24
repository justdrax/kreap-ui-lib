--[[
    Kreap UI - Keybind Element
    Keybind selector that listens for a key press.
--]]

local Keybind = {}
Keybind.__index = Keybind

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Keybind element.
]=]
function Keybind.new(tab: any, data: { [string]: any }): Keybind
    local self = setmetatable({}, Keybind)

    self.Type = "Keybind"
    self.Tab = tab
    self.Value = data.Key or data.Default or Enum.KeyCode.E
    self.Callback = data.Callback or function() end
    self.Connections = {}
    self.Listening = false

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Keybind",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Keybind",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self.KeyButton = Instance.new("TextButton")
    self.KeyButton.Name = "KeyButton"
    self.KeyButton.Size = UDim2.new(0, 80, 0, 24)
    self.KeyButton.Position = UDim2.new(1, -94, 0.5, -12)
    self.KeyButton.BackgroundColor3 = theme.SectionBackground
    self.KeyButton.Text = self.Value.Name
    self.KeyButton.TextColor3 = theme.TextColor
    self.KeyButton.Font = theme.Font
    self.KeyButton.TextSize = theme.TextSize
    self.KeyButton.AutoButtonColor = false
    self.KeyButton.Parent = self.Frame

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 4)
    buttonCorner.Parent = self.KeyButton

    self:ApplyInteractions(theme)

    return self
end

--[=[
    Wires up keybind interactions.
]=]
function Keybind:ApplyInteractions(theme: { [string]: any })
    table.insert(self.Connections, self.KeyButton.MouseButton1Click:Connect(function()
        if self.Listening then
            return
        end

        self.Listening = true
        self.KeyButton.Text = "..."
        self.KeyButton.TextColor3 = theme.Accent

        if self.ListenConnection then
            self.ListenConnection:Disconnect()
        end

        self.ListenConnection = UserInputService.InputBegan:Connect(function(input)
            if not self.Listening then
                if self.ListenConnection then
                    self.ListenConnection:Disconnect()
                    self.ListenConnection = nil
                end
                return
            end

            if input.KeyCode ~= Enum.KeyCode.Unknown then
                self:SetValue(input.KeyCode)
                self.Listening = false
                self.KeyButton.TextColor3 = theme.TextColor

                if self.ListenConnection then
                    self.ListenConnection:Disconnect()
                    self.ListenConnection = nil
                end
            end
        end)
    end))

    table.insert(self.Connections, self.KeyButton.MouseEnter:Connect(function()
        Animation.Tween(self.KeyButton, Animation.Presets.Fast, { BackgroundColor3 = theme.ElementBackgroundHover })
    end))

    table.insert(self.Connections, self.KeyButton.MouseLeave:Connect(function()
        Animation.Tween(self.KeyButton, Animation.Presets.Fast, { BackgroundColor3 = theme.SectionBackground })
    end))
end

--[=[
    Sets the keybind value.
]=]
function Keybind:SetValue(key: Enum.KeyCode, suppressCallback: boolean?)
    self.Value = key
    self.KeyButton.Text = key.Name

    if not suppressCallback then
        self:FireCallback()
    end
end

--[=[
    Gets the current keybind.
]=]
function Keybind:GetValue(): Enum.KeyCode
    return self.Value
end

--[=[
    Invokes the keybind callback safely.
]=]
function Keybind:FireCallback()
    local ok, err = pcall(self.Callback, self.Value, self)
    if not ok then
        warn("Kreap UI Keybind callback error:", err)
    end
end

--[=[
    Sets the keybind callback.
]=]
function Keybind:SetCallback(callback: (key: Enum.KeyCode, keybind: Keybind) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function Keybind:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the keybind and cleans up connections.
]=]
function Keybind:Destroy()
    self.Listening = false
    if self.ListenConnection then
        self.ListenConnection:Disconnect()
        self.ListenConnection = nil
    end
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return Keybind
