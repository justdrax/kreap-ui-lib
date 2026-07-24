--[[
    Kreap UI - Label Element
    Static text label that can be updated dynamically.
--]]

local Label = {}
Label.__index = Label

local Theme = require(script.Parent.Parent.Theme)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new Label element.
]=]
function Label.new(tab: any, data: { [string]: any }): Label
    local self = setmetatable({}, Label)

    self.Type = "Label"
    self.Tab = tab

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Label",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundTransparency = 1,
        Parent = tab.ContentFrame,
    })

    self.TextLabel = Utils.CreateLabel({
        Name = "Text",
        Text = data.Name or data.Text or "Label",
        TextColor3 = data.Color or theme.TextColor,
        TextSize = data.TextSize or theme.TextSize,
        Font = data.Font or theme.Font,
        TextXAlignment = data.TextXAlignment or Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    return self
end

--[=[
    Sets the label text.
]=]
function Label:SetText(text: string)
    self.TextLabel.Text = tostring(text)
end

--[=[
    Gets the current text.
]=]
function Label:GetText(): string
    return self.TextLabel.Text
end

--[=[
    Sets the label text color.
]=]
function Label:SetColor(color: Color3)
    self.TextLabel.TextColor3 = color
end

--[=[
    Sets element visibility.
]=]
function Label:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the label.
]=]
function Label:Destroy()
    self.Frame:Destroy()
end

return Label
