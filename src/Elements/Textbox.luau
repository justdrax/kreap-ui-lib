--[[
    Kreap UI - Textbox Element
    Text input with placeholder and callback events.
--]]

local Textbox = {}
Textbox.__index = Textbox

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Textbox element.
]=]
function Textbox.new(tab: any, data: { [string]: any }): Textbox
    local self = setmetatable({}, Textbox)

    self.Type = "Textbox"
    self.Tab = tab
    self.Placeholder = data.Placeholder or ""
    self.Callback = data.Callback or function() end
    self.Connections = {}

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Textbox",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Textbox",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(0.5, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self.Input = Instance.new("TextBox")
    self.Input.Name = "Input"
    self.Input.Size = UDim2.new(0.5, -12, 0, 26)
    self.Input.Position = UDim2.new(0.5, 0, 0.5, -13)
    self.Input.BackgroundColor3 = theme.SectionBackground
    self.Input.TextColor3 = theme.TextColor
    self.Input.PlaceholderText = self.Placeholder
    self.Input.Text = data.Default or ""
    self.Input.Font = theme.Font
    self.Input.TextSize = theme.TextSize
    self.Input.ClearTextOnFocus = data.ClearOnFocus or false
    self.Input.Parent = self.Frame

    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 4)
    inputCorner.Parent = self.Input

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = self.Input

    self:ApplyInteractions()

    return self
end

--[=[
    Wires up textbox interactions.
]=]
function Textbox:ApplyInteractions()
    table.insert(self.Connections, self.Input.Focused:Connect(function()
        Animation.Tween(self.Input, Animation.Presets.Fast, { BackgroundColor3 = Theme.Get().ElementBackground })
    end))

    table.insert(self.Connections, self.Input.FocusLost:Connect(function(enterPressed)
        Animation.Tween(self.Input, Animation.Presets.Fast, { BackgroundColor3 = Theme.Get().SectionBackground })
        self:FireCallback()
    end))

    table.insert(self.Connections, self.Input:GetPropertyChangedSignal("Text"):Connect(function()
        self:FireCallback()
    end))
end

--[=[
    Sets the textbox text.
]=]
function Textbox:SetText(text: string)
    self.Input.Text = tostring(text)
end

--[=[
    Gets the current text.
]=]
function Textbox:GetText(): string
    return self.Input.Text
end

--[=[
    Clears the textbox.
]=]
function Textbox:Clear()
    self.Input.Text = ""
end

--[=[
    Invokes the textbox callback safely.
]=]
function Textbox:FireCallback()
    local ok, err = pcall(self.Callback, self.Input.Text, self)
    if not ok then
        warn("Kreap UI Textbox callback error:", err)
    end
end

--[=[
    Sets the textbox callback.
]=]
function Textbox:SetCallback(callback: (text: string, textbox: Textbox) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function Textbox:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the textbox and cleans up connections.
]=]
function Textbox:Destroy()
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return Textbox
