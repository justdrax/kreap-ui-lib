--[[
    Kreap UI - SearchableDropdown Element
    Dropdown with a search input to filter options.
--]]

local SearchableDropdown = {}
SearchableDropdown.__index = SearchableDropdown

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Parent.Theme)
local Animation = require(script.Parent.Parent.Animation)
local Utils = require(script.Parent.Parent.Utils)

--[=[
    Creates a new SearchableDropdown element.
]=]
function SearchableDropdown.new(tab: any, data: { [string]: any }): SearchableDropdown
    local self = setmetatable({}, SearchableDropdown)

    self.Type = "SearchableDropdown"
    self.Tab = tab
    self.Options = data.Options or {}
    self.FilteredOptions = table.clone(self.Options)
    self.Selected = data.Default or ""
    self.Callback = data.Callback or function() end
    self.Connections = {}
    self.Open = false

    local theme = Theme.Get()

    self.Frame = Utils.CreateFrame({
        Name = "SearchableDropdown",
        Size = UDim2.new(1, 0, 0, theme.ElementHeight),
        BackgroundColor3 = theme.ElementBackground,
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = tab.ContentFrame,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.CornerRadius
    corner.Parent = self.Frame

    self.Label = Utils.CreateLabel({
        Name = "Label",
        Text = data.Name or "Search",
        TextColor3 = theme.TextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Parent = self.Frame,
    })

    self.ValueLabel = Utils.CreateLabel({
        Name = "Value",
        Text = self:FormatDisplay(),
        TextColor3 = theme.SubTextColor,
        TextSize = theme.TextSize,
        Size = UDim2.new(0, 0, 1, 0),
        Position = UDim2.new(1, -44, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        TextXAlignment = Enum.TextXAlignment.Right,
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = self.Frame,
    })

    self.Arrow = Instance.new("TextLabel")
    self.Arrow.Name = "Arrow"
    self.Arrow.Size = UDim2.new(0, 20, 0, 20)
    self.Arrow.Position = UDim2.new(1, -28, 0.5, -10)
    self.Arrow.BackgroundTransparency = 1
    self.Arrow.Text = "▼"
    self.Arrow.TextColor3 = theme.SubTextColor
    self.Arrow.TextSize = 12
    self.Arrow.Font = theme.Font
    self.Arrow.Parent = self.Frame

    self.List = Utils.CreateFrame({
        Name = "List",
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, theme.ElementHeight + 4),
        BackgroundColor3 = theme.SectionBackground,
        Visible = false,
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = self.Frame,
    })

    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = theme.CornerRadius
    listCorner.Parent = self.List

    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingTop = UDim.new(0, 4)
    listPadding.PaddingBottom = UDim.new(0, 4)
    listPadding.PaddingLeft = UDim.new(0, 6)
    listPadding.PaddingRight = UDim.new(0, 6)
    listPadding.Parent = self.List

    -- Search input
    self.SearchInput = Instance.new("TextBox")
    self.SearchInput.Name = "SearchInput"
    self.SearchInput.Size = UDim2.new(1, -12, 0, 28)
    self.SearchInput.Position = UDim2.new(0, 6, 0, 6)
    self.SearchInput.BackgroundColor3 = theme.ElementBackground
    self.SearchInput.TextColor3 = theme.TextColor
    self.SearchInput.PlaceholderText = "Search..."
    self.SearchInput.Text = ""
    self.SearchInput.Font = theme.Font
    self.SearchInput.TextSize = theme.TextSize
    self.SearchInput.ClearTextOnFocus = false
    self.SearchInput.Parent = self.List

    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 4)
    inputCorner.Parent = self.SearchInput

    self:RefreshOptions()
    self:ApplyInteractions()

    return self
end

--[=[
    Formats the current selection for display.
]=]
function SearchableDropdown:FormatDisplay(): string
    return self.Selected == "" and "None" or tostring(self.Selected)
end

--[=[
    Refreshes the dropdown list based on the current search.
]=]
function SearchableDropdown:RefreshOptions()
    for _, child in ipairs(self.List:GetChildren()) do
        if child:IsA("GuiObject") and child.Name ~= "SearchInput" then
            child:Destroy()
        end
    end

    local theme = Theme.Get()
    local yOffset = 40

    for _, option in ipairs(self.FilteredOptions) do
        local optionFrame = Utils.CreateFrame({
            Name = "Option_" .. tostring(option),
            Size = UDim2.new(1, -8, 0, 28),
            Position = UDim2.new(0, 4, 0, yOffset),
            BackgroundColor3 = theme.SectionBackground,
            Parent = self.List,
        })

        local optionCorner = Instance.new("UICorner")
        optionCorner.CornerRadius = UDim.new(0, 4)
        optionCorner.Parent = optionFrame

        local label = Utils.CreateLabel({
            Name = "Label",
            Text = tostring(option),
            TextColor3 = theme.TextColor,
            TextSize = theme.TextSize,
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            Parent = optionFrame,
        })

        if self.Selected == option then
            optionFrame.BackgroundColor3 = theme.Accent
            label.TextColor3 = Color3.new(1, 1, 1)
        end

        optionFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                self:SelectOption(option)
            end
        end)

        yOffset += 32
    end

    self.List.Size = UDim2.new(1, 0, 0, yOffset + 4)
end

--[=[
    Filters options based on the search query.
]=]
function SearchableDropdown:Filter(query: string)
    local lowerQuery = string.lower(query)
    self.FilteredOptions = {}

    for _, option in ipairs(self.Options) do
        if string.find(string.lower(tostring(option)), lowerQuery, 1, true) then
            table.insert(self.FilteredOptions, option)
        end
    end

    self:RefreshOptions()
end

--[=[
    Selects an option.
]=]
function SearchableDropdown:SelectOption(option: any)
    self.Selected = option
    self.ValueLabel.Text = self:FormatDisplay()
    self.SearchInput.Text = ""
    self:Filter("")
    self:Toggle(false)
    self:FireCallback()
end

--[=[
    Updates the dropdown options.
]=]
function SearchableDropdown:SetOptions(options: { any })
    self.Options = options
    self.FilteredOptions = table.clone(options)
    self.Selected = ""
    self.ValueLabel.Text = self:FormatDisplay()
    self.SearchInput.Text = ""
    self:RefreshOptions()
end

--[=[
    Toggles the dropdown open or closed.
]=]
function SearchableDropdown:Toggle(open: boolean?)
    self.Open = open ~= nil and open or not self.Open

    if self.Open then
        self.List.Visible = true
        Animation.Tween(self.List, Animation.Presets.Fast, { Size = UDim2.new(1, 0, 0, self.List.AbsoluteSize.Y) })
        self.SearchInput:CaptureFocus()
    else
        Animation.Tween(self.List, Animation.Presets.Fast, { Size = UDim2.new(1, 0, 0, 0) }, function()
            self.List.Visible = false
        end)
    end

    Animation.Tween(self.Arrow, Animation.Presets.Fast, { Rotation = self.Open and 180 or 0 })
end

--[=[
    Wires up dropdown interactions.
]=]
function SearchableDropdown:ApplyInteractions()
    local function isClickInList()
        if not self.Open or not self.List.Visible then
            return false
        end
        local mousePos = UserInputService:GetMouseLocation()
        local listPos = self.List.AbsolutePosition
        local listSize = self.List.AbsoluteSize
        return mousePos.X >= listPos.X and mousePos.X <= listPos.X + listSize.X and
               mousePos.Y >= listPos.Y and mousePos.Y <= listPos.Y + listSize.Y
    end

    table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not isClickInList() then
            self:Toggle()
        end
    end))

    table.insert(self.Connections, self.SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        self:Filter(self.SearchInput.Text)
    end))

    table.insert(self.Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if self.Open and input.UserInputType == Enum.UserInputType.MouseButton1 then
            local mousePosition = UserInputService:GetMouseLocation()
            local listBounds = self.List.AbsolutePosition + self.List.AbsoluteSize
            local frameBounds = self.Frame.AbsolutePosition + self.Frame.AbsoluteSize

            if mousePosition.X < self.Frame.AbsolutePosition.X or mousePosition.X > frameBounds.X or
               mousePosition.Y < self.Frame.AbsolutePosition.Y or mousePosition.Y > listBounds.Y then
                self:Toggle(false)
            end
        end
    end))
end

--[=[
    Invokes the dropdown callback safely.
]=]
function SearchableDropdown:FireCallback()
    local ok, err = pcall(self.Callback, self.Selected, self)
    if not ok then
        warn("Kreap UI SearchableDropdown callback error:", err)
    end
end

--[=[
    Sets the dropdown callback.
]=]
function SearchableDropdown:SetCallback(callback: (selected: any, dropdown: SearchableDropdown) -> ())
    self.Callback = callback
end

--[=[
    Sets element visibility.
]=]
function SearchableDropdown:SetVisible(visible: boolean)
    self.Frame.Visible = visible
end

--[=[
    Destroys the dropdown and cleans up connections.
]=]
function SearchableDropdown:Destroy()
    Utils.DisconnectConnections(self.Connections)
    table.clear(self.Connections)
    self.Frame:Destroy()
end

return SearchableDropdown
