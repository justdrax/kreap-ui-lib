--[[
    Kreap UI - Section
    Groups elements inside a tab with a titled container.
--]]

local Section = {}
Section.__index = Section

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

local Button = require(script.Parent.Elements.Button)
local Toggle = require(script.Parent.Elements.Toggle)
local Slider = require(script.Parent.Elements.Slider)
local Dropdown = require(script.Parent.Elements.Dropdown)
local Textbox = require(script.Parent.Elements.Textbox)
local Label = require(script.Parent.Elements.Label)

--[=[
    Creates a new Section.
]=]
function Section.new(tab: any, data: { [string]: any }): Section
    local self = setmetatable({}, Section)

    self.Tab = tab
    self.Name = data.Name or "Section"
    self.Elements = {}
    self.Connections = {}

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.SectionBackground,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 12)
    padding.PaddingTop = UDim.new(0, 12)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = self.Frame

    self.Title = Utils.CreateLabel({
        Name = "Title",
        Text = self.Name,
        Font = theme.TitleFont,
        TextSize = theme.TextSize,
        TextColor3 = theme.TextColor,
        Size = UDim2.new(1, 0, 0, 20),
        Parent = self.Frame,
    })

    self.ContentFrame = Utils.CreateFrame({
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 26),
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = self.Frame,
    })

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = self.ContentFrame

    return self
end

--[=[
    Creates a button in this section.
]=]
function Section:CreateButton(data: { [string]: any }): Button
    local button = Button.new(self, data)
    table.insert(self.Elements, button)
    return button
end

--[=[
    Creates a toggle in this section.
]=]
function Section:CreateToggle(data: { [string]: any }): Toggle
    local toggle = Toggle.new(self, data)
    table.insert(self.Elements, toggle)
    return toggle
end

--[=[
    Creates a slider in this section.
]=]
function Section:CreateSlider(data: { [string]: any }): Slider
    local slider = Slider.new(self, data)
    table.insert(self.Elements, slider)
    return slider
end

--[=[
    Creates a dropdown in this section.
]=]
function Section:CreateDropdown(data: { [string]: any }): Dropdown
    local dropdown = Dropdown.new(self, data)
    table.insert(self.Elements, dropdown)
    return dropdown
end

--[=[
    Creates a textbox in this section.
]=]
function Section:CreateTextbox(data: { [string]: any }): Textbox
    local textbox = Textbox.new(self, data)
    table.insert(self.Elements, textbox)
    return textbox
end

--[=[
    Creates a label in this section.
]=]
function Section:CreateLabel(data: { [string]: any }): Label
    local label = Label.new(self, data)
    table.insert(self.Elements, label)
    return label
end

--[=[
    Creates a color picker in this section.
]=]
function Section:CreateColorPicker(data: { [string]: any })
    local ColorPicker = require(script.Parent.Elements.ColorPicker)
    local picker = ColorPicker.new(self, data)
    table.insert(self.Elements, picker)
    return picker
end

--[=[
    Creates a keybind selector in this section.
]=]
function Section:CreateKeybind(data: { [string]: any })
    local Keybind = require(script.Parent.Elements.Keybind)
    local keybind = Keybind.new(self, data)
    table.insert(self.Elements, keybind)
    return keybind
end

--[=[
    Creates a searchable dropdown in this section.
]=]
function Section:CreateSearchableDropdown(data: { [string]: any })
    local SearchableDropdown = require(script.Parent.Elements.SearchableDropdown)
    local dropdown = SearchableDropdown.new(self, data)
    table.insert(self.Elements, dropdown)
    return dropdown
end

--[=[
    Sets section visibility.
]=]
function Section:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the section and all its elements.
]=]
function Section:Destroy()
    for _, element in ipairs(self.Elements) do
        if typeof(element.Destroy) == "function" then
            element:Destroy()
        end
    end
    table.clear(self.Elements)

    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)

    self.Frame:Destroy()
end

return Section
