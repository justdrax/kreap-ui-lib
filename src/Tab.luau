--[[
    Kreap UI - Tab
    A single tab inside a window, holding elements.
--]]

local Tab = {}
Tab.__index = Tab

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

local Section = require(script.Parent.Section)

--[=[
    Creates a new Tab inside a window.
]=]
function Tab.new(window: any, data: { [string]: any }): Tab
    local self = setmetatable({}, Tab)

    self.Window = window
    self.Name = data.Name or "Tab"
    self.Icon = data.Icon
    self.Visible = true
    self.Elements = {}
    self.Sections = {}
    self.Connections = {}

    local theme = Theme.Get()

    -- Tab button
    self.Button = Instance.new("TextButton")
    self.Button.Name = "Tab_" .. self.Name
    self.Button.Size = UDim2.new(0, 0, 1, 0)
    self.Button.AutomaticSize = Enum.AutomaticSize.X
    self.Button.BackgroundColor3 = theme.TabBackground
    self.Button.Text = ""
    self.Button.Parent = window.TabBar

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = theme.CornerRadius
    buttonCorner.Parent = self.Button

    local buttonPadding = Instance.new("UIPadding")
    buttonPadding.PaddingLeft = UDim.new(0, 14)
    buttonPadding.PaddingRight = UDim.new(0, 14)
    buttonPadding.Parent = self.Button

    self.ButtonLabel = Utils.CreateLabel({
        Name = "Label",
        Text = self.Name,
        TextColor3 = theme.SubTextColor,
        TextSize = theme.TextSize,
        Font = theme.Font,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = self.Button,
    })

    self.ActiveIndicator = Utils.CreateFrame({
        Name = "Indicator",
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = theme.Accent,
        BackgroundTransparency = 1,
        Parent = self.Button,
    })

    -- Content container
    self.ContentFrame = Utils.CreateFrame({
        Name = "Content",
        Size = UDim2.new(1, -theme.Padding * 2, 1, -theme.Padding * 2),
        Position = UDim2.new(0, theme.Padding, 0, theme.Padding),
        BackgroundTransparency = 1,
        Parent = window.ContentFrame,
    })

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = self.ContentFrame

    self.ContentFrame.Visible = false

    self:ApplyInteractions()

    return self
end

--[=[
    Wires up tab switching interactions.
]=]
function Tab:ApplyInteractions()
    table.insert(self.Connections, self.Button.MouseButton1Click:Connect(function()
        self.Window:SetActiveTab(self)
    end))
end

--[=[
    Activates the tab visually.
]=]
function Tab:SetActive(active: boolean)
    local theme = Theme.Get()

    if active then
        self.Button.BackgroundColor3 = theme.ElementBackground
        self.ButtonLabel.TextColor3 = theme.TextColor
        Animation.Tween(self.ActiveIndicator, Animation.Presets.Fast, { BackgroundTransparency = 0 })
        self.ContentFrame.Visible = true
    else
        self.Button.BackgroundColor3 = theme.TabBackground
        self.ButtonLabel.TextColor3 = theme.SubTextColor
        Animation.Tween(self.ActiveIndicator, Animation.Presets.Fast, { BackgroundTransparency = 1 })
        self.ContentFrame.Visible = false
    end
end

--[=[
    Sets tab visibility in the tab bar.
]=]
function Tab:SetVisible(visible: boolean)
    self.Visible = visible
    self.Button.Visible = visible
    if not visible and self.Window.ActiveTab == self then
        -- Switch to the first visible tab
        for _, tab in ipairs(self.Window.Tabs) do
            if tab.Visible then
                self.Window:SetActiveTab(tab)
                break
            end
        end
    end
end

--[=[
    Creates a section in this tab.
]=]
function Tab:CreateSection(data: { [string]: any }): Section
    local section = Section.new(self, data)
    table.insert(self.Sections, section)
    return section
end

--[=[
    Element factory methods.
]=]
function Tab:CreateButton(data: { [string]: any })
    data = data or {}
    local Button = require(script.Parent.Elements.Button)
    local button = Button.new(self, data)
    table.insert(self.Elements, button)
    return button
end

function Tab:CreateToggle(data: { [string]: any })
    data = data or {}
    local Toggle = require(script.Parent.Elements.Toggle)
    local toggle = Toggle.new(self, data)
    table.insert(self.Elements, toggle)
    return toggle
end

function Tab:CreateSlider(data: { [string]: any })
    data = data or {}
    local Slider = require(script.Parent.Elements.Slider)
    local slider = Slider.new(self, data)
    table.insert(self.Elements, slider)
    return slider
end

function Tab:CreateDropdown(data: { [string]: any })
    data = data or {}
    local Dropdown = require(script.Parent.Elements.Dropdown)
    local dropdown = Dropdown.new(self, data)
    table.insert(self.Elements, dropdown)
    return dropdown
end

function Tab:CreateTextbox(data: { [string]: any })
    data = data or {}
    local Textbox = require(script.Parent.Elements.Textbox)
    local textbox = Textbox.new(self, data)
    table.insert(self.Elements, textbox)
    return textbox
end

function Tab:CreateLabel(data: { [string]: any })
    data = data or {}
    local Label = require(script.Parent.Elements.Label)
    local label = Label.new(self, data)
    table.insert(self.Elements, label)
    return label
end

function Tab:CreateColorPicker(data: { [string]: any })
    data = data or {}
    local ColorPicker = require(script.Parent.Elements.ColorPicker)
    local picker = ColorPicker.new(self, data)
    table.insert(self.Elements, picker)
    return picker
end

function Tab:CreateKeybind(data: { [string]: any })
    data = data or {}
    local Keybind = require(script.Parent.Elements.Keybind)
    local keybind = Keybind.new(self, data)
    table.insert(self.Elements, keybind)
    return keybind
end

function Tab:CreateSearchableDropdown(data: { [string]: any })
    data = data or {}
    local SearchableDropdown = require(script.Parent.Elements.SearchableDropdown)
    local dropdown = SearchableDropdown.new(self, data)
    table.insert(self.Elements, dropdown)
    return dropdown
end

--[=[
    Destroys the tab and all contained elements.
]=]
function Tab:Destroy()
    for _, element in ipairs(self.Elements) do
        if typeof(element.Destroy) == "function" then
            element:Destroy()
        end
    end
    table.clear(self.Elements)

    for _, section in ipairs(self.Sections) do
        if typeof(section.Destroy) == "function" then
            section:Destroy()
        end
    end
    table.clear(self.Sections)

    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)

    self.Button:Destroy()
    self.ContentFrame:Destroy()
end

return Tab
