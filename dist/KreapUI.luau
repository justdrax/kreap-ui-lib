-- Kreap UI Library (Single File Bundle)
-- Generated automatically. Do not edit manually.
local __modules = {}
local __cache = {}

local function __require(path)
    if __cache[path] ~= nil then return __cache[path] end
    local mod = __modules[path]
    if not mod then error("Module not found: " .. tostring(path), 2) end
    -- Cache a placeholder before loading to guard against circular dependencies.
    local placeholder = {}
    __cache[path] = placeholder
    local result = mod()
    if result ~= nil then
        __cache[path] = result
    end
    return __cache[path]
end

__modules['Animation.luau'] = function()
    --[[
        Kreap UI - Animation
        Tween presets and reusable animation helpers.
    --]
    
    local Animation = {}
    
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    
    --[=[
        TweenInfo presets used throughout the library.
    ]=]
    Animation.Presets = {
        Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        Default = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        Smooth = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        Bounce = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    }
    
    --[=[
        Creates and plays a tween for the given object.
        Optionally accepts a callback executed when the tween completes.
    ]=]    function Animation.Tween(object: Instance, info: TweenInfo, properties: { [string]: any }, callback: (() -> ())?): Tween
            local tween = TweenService:Create(object, info, properties)
        
            if callback then
                local connection: RBXScriptConnection?
                connection = tween.Completed:Connect(function()
                    if connection and connection.Connected then
                        connection:Disconnect()
                    end
                    connection = nil
                    callback()
                end)
            end
        
            tween:Play()
            return tween
        end
    
    --[=[
        Tweens a UI element's transparency properties safely.
    ]=]
    function Animation.Fade(object: GuiObject, targetTransparency: number, duration: number?, callback: (() -> ())?): Tween
        local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
        local properties: { [string]: any } = {
            BackgroundTransparency = targetTransparency,
        }
    
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            properties.TextTransparency = targetTransparency
            properties.TextStrokeTransparency = targetTransparency
        end
    
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            properties.ImageTransparency = targetTransparency
        end
    
        return Animation.Tween(object, info, properties, callback)
    end
    
    --[=[
        Tweens an element's size.
    ]=]
    function Animation.Size(object: GuiObject, targetSize: UDim2, duration: number?, callback: (() -> ())?): Tween
        local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        return Animation.Tween(object, info, { Size = targetSize }, callback)
    end
    
    --[=[
        Tweens an element's position.
    ]=]
    function Animation.Position(object: GuiObject, targetPosition: UDim2, duration: number?, callback: (() -> ())?): Tween
        local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        return Animation.Tween(object, info, { Position = targetPosition }, callback)
    end
    
    --[=[
        Simple spring-like interpolation for numeric values using lerp.
        Returns a connection that can be disconnected.
    ]=]
    function Animation.Spring(valueSetter: (number) -> (), target: number, speed: number?, damping: number?): RBXScriptConnection
        speed = speed or 12
        damping = damping or 0.8
    
        local current = target
        local velocity = 0
    
        local connection: RBXScriptConnection
        connection = RunService.RenderStepped:Connect(function(deltaTime)
            local displacement = target - current
            velocity = (velocity + displacement * speed * deltaTime) * damping
            current = current + velocity
    
            if math.abs(target - current) < 0.001 and math.abs(velocity) < 0.001 then
                current = target
                valueSetter(current)
                connection:Disconnect()
                return
            end
    
            valueSetter(current)
        end)
    
        return connection
    end
    
    return Animation
end

__modules['Elements/Button.luau'] = function()
    --[[
        Kreap UI - Button Element
        Clickable button with hover and disabled states.
    --]]
    
    local Button = {}
    Button.__index = Button
    
    local TweenService = game:GetService("TweenService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Elements/ColorPicker.luau'] = function()
    --[[
        Kreap UI - ColorPicker Element
        Color picker with RGB text inputs and live preview.
    --]]
    
    local ColorPicker = {}
    ColorPicker.__index = ColorPicker
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    --[=[
        Parses a value into a Color3.
    ]=]
    local function ParseColor(value): Color3
        if typeof(value) == "Color3" then
            return value
        elseif typeof(value) == "table" then
            return Color3.fromRGB(value[1] or 255, value[2] or 255, value[3] or 255)
        elseif typeof(value) == "string" then
            local hex = value:gsub("#", "")
            if #hex == 6 then
                local r = tonumber(hex:sub(1, 2), 16) or 255
                local g = tonumber(hex:sub(3, 4), 16) or 255
                local b = tonumber(hex:sub(5, 6), 16) or 255
                return Color3.fromRGB(r, g, b)
            end
        end
        return Color3.fromRGB(255, 255, 255)
    end
    
    --[=[
        Creates a new ColorPicker element.
    ]=]
    function ColorPicker.new(tab: any, data: { [string]: any }): ColorPicker
        local self = setmetatable({}, ColorPicker)
    
        self.Type = "ColorPicker"
        self.Tab = tab
        self.Value = ParseColor(data.Default or Color3.fromRGB(255, 255, 255))
        self.Callback = data.Callback or function() end
        self.Connections = {}
    
        local theme = Theme.Get()
    
        self.Frame = Utils.CreateFrame({
            Name = "ColorPicker",
            Size = UDim2.new(1, 0, 0, theme.ElementHeight),
            BackgroundColor3 = theme.ElementBackground,
            Parent = tab.ContentFrame,
        })
    
        local corner = Instance.new("UICorner")
        corner.CornerRadius = theme.CornerRadius
        corner.Parent = self.Frame
    
        self.Label = Utils.CreateLabel({
            Name = "Label",
            Text = data.Name or "Color",
            TextColor3 = theme.TextColor,
            TextSize = theme.TextSize,
            Size = UDim2.new(1, -70, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            Parent = self.Frame,
        })
    
        self.Swatch = Utils.CreateFrame({
            Name = "Swatch",
            Size = UDim2.new(0, 38, 0, 20),
            Position = UDim2.new(1, -54, 0.5, -10),
            BackgroundColor3 = self.Value,
            Parent = self.Frame,
        })
        local swatchCorner = Instance.new("UICorner")
        swatchCorner.CornerRadius = UDim.new(0, 4)
        swatchCorner.Parent = self.Swatch
    
        local stroke = Instance.new("UIStroke")
        stroke.Color = theme.Stroke
        stroke.Thickness = 1
        stroke.Parent = self.Swatch
    
        self:ApplyInteractions()
    
        return self
    end
    
    --[=[
        Wires up color picker interactions.
    ]=]
    function ColorPicker:ApplyInteractions()
        table.insert(self.Connections, self.Frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                self:OpenPicker()
            end
        end))
    end
    
    --[=[
        Opens a dedicated color picker dialog.
    ]=]
    function ColorPicker:OpenPicker()
        if self.PickerScreen then
            self.PickerScreen:Destroy()
            self.PickerScreen = nil
        end
    
        local theme = Theme.Get()
        local r = math.floor(self.Value.R * 255)
        local g = math.floor(self.Value.G * 255)
        local b = math.floor(self.Value.B * 255)
    
        local screen = Utils.CreateScreenGui("KreapColorPicker_" .. tostring(self):sub(-8))
        screen.DisplayOrder = 1000
        screen.ResetOnSpawn = false
    
        local backdrop = Utils.CreateFrame({
            Name = "Backdrop",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.6,
            Parent = screen,
        })
    
        local frame = Utils.CreateFrame({
            Name = "Picker",
            Size = UDim2.new(0, 280, 0, 240),
            Position = UDim2.new(0.5, -140, 0.5, -120),
            BackgroundColor3 = theme.WindowBackground,
            Parent = screen,
        })
    
        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = theme.CornerRadius
        frameCorner.Parent = frame
    
        local frameStroke = Instance.new("UIStroke")
        frameStroke.Color = theme.Stroke
        frameStroke.Thickness = 1
        frameStroke.Parent = frame
    
        local title = Utils.CreateLabel({
            Name = "Title",
            Text = "Pick Color",
            Font = theme.TitleFont,
            TextSize = theme.TitleSize,
            TextColor3 = theme.TextColor,
            Size = UDim2.new(1, 0, 0, 24),
            Position = UDim2.new(0, 0, 0, 16),
            Parent = frame,
        })
    
        local preview = Utils.CreateFrame({
            Name = "Preview",
            Size = UDim2.new(0, 80, 0, 80),
            Position = UDim2.new(0.5, -40, 0, 52),
            BackgroundColor3 = Color3.fromRGB(r, g, b),
            Parent = frame,
        })
        local previewCorner = Instance.new("UICorner")
        previewCorner.CornerRadius = theme.CornerRadius
        previewCorner.Parent = preview
    
        local function createChannelInput(name: string, value: number, y: number): TextBox
            local label = Utils.CreateLabel({
                Name = name .. "Label",
                Text = name,
                TextColor3 = theme.TextColor,
                TextSize = theme.TextSize,
                Size = UDim2.new(0, 20, 0, 26),
                Position = UDim2.new(0, 20, 0, y),
                Parent = frame,
            })
    
            local input = Instance.new("TextBox")
            input.Name = name .. "Input"
            input.Size = UDim2.new(0, 80, 0, 26)
            input.Position = UDim2.new(0, 50, 0, y)
            input.BackgroundColor3 = theme.ElementBackground
            input.TextColor3 = theme.TextColor
            input.Text = tostring(value)
            input.Font = theme.Font
            input.TextSize = theme.TextSize
            input.ClearTextOnFocus = false
            input.Parent = frame
    
            local inputCorner = Instance.new("UICorner")
            inputCorner.CornerRadius = UDim.new(0, 4)
            inputCorner.Parent = input
    
            return input
        end
    
        local rInput = createChannelInput("R", r, 140)
        local gInput = createChannelInput("G", g, 172)
        local bInput = createChannelInput("B", b, 204)
    
        local function updatePreview()
            local nr = math.clamp(tonumber(rInput.Text) or 0, 0, 255)
            local ng = math.clamp(tonumber(gInput.Text) or 0, 0, 255)
            local nb = math.clamp(tonumber(bInput.Text) or 0, 0, 255)
            preview.BackgroundColor3 = Color3.fromRGB(nr, ng, nb)
        end
    
        rInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)
        gInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)
        bInput:GetPropertyChangedSignal("Text"):Connect(updatePreview)
    
        -- Buttons
        local confirm = Instance.new("TextButton")
        confirm.Name = "Confirm"
        confirm.Size = UDim2.new(0, 90, 0, 32)
        confirm.Position = UDim2.new(0.5, 8, 1, -46)
        confirm.BackgroundColor3 = theme.Accent
        confirm.Text = "Confirm"
        confirm.TextColor3 = Color3.new(1, 1, 1)
        confirm.Font = theme.Font
        confirm.TextSize = theme.TextSize
        confirm.Parent = frame
    
        local cancel = Instance.new("TextButton")
        cancel.Name = "Cancel"
        cancel.Size = UDim2.new(0, 90, 0, 32)
        cancel.Position = UDim2.new(0.5, -98, 1, -46)
        cancel.BackgroundColor3 = theme.ElementBackground
        cancel.Text = "Cancel"
        cancel.TextColor3 = theme.TextColor
        cancel.Font = theme.Font
        cancel.TextSize = theme.TextSize
        cancel.Parent = frame
    
        for _, button in ipairs({ confirm, cancel }) do
            local buttonCorner = Instance.new("UICorner")
            buttonCorner.CornerRadius = theme.CornerRadius
            buttonCorner.Parent = button
        end
    
        confirm.MouseButton1Click:Connect(function()
            local nr = math.clamp(tonumber(rInput.Text) or 0, 0, 255)
            local ng = math.clamp(tonumber(gInput.Text) or 0, 0, 255)
            local nb = math.clamp(tonumber(bInput.Text) or 0, 0, 255)
            self:SetValue(Color3.fromRGB(nr, ng, nb))
            screen:Destroy()
            self.PickerScreen = nil
        end)
    
        cancel.MouseButton1Click:Connect(function()
            screen:Destroy()
            self.PickerScreen = nil
        end)
    
        self.PickerScreen = screen
    end
    
    --[=[
        Sets the color value.
    ]=]
    function ColorPicker:SetValue(value: Color3, suppressCallback: boolean?)
        self.Value = ParseColor(value)
        self.Swatch.BackgroundColor3 = self.Value
    
        if not suppressCallback then
            self:FireCallback()
        end
    end
    
    --[=[
        Gets the current color.
    ]=]
    function ColorPicker:GetValue(): Color3
        return self.Value
    end
    
    --[=[
        Invokes the color picker callback safely.
    ]=]
    function ColorPicker:FireCallback()
        local ok, err = pcall(self.Callback, self.Value, self)
        if not ok then
            warn("Kreap UI ColorPicker callback error:", err)
        end
    end
    
    --[=[
        Sets the color picker callback.
    ]=]
    function ColorPicker:SetCallback(callback: (value: Color3, picker: ColorPicker) -> ())
        self.Callback = callback
    end
    
    --[=[
        Sets element visibility.
    ]=]
    function ColorPicker:SetVisible(visible: boolean)
        self.Frame.Visible = visible
    end
    
    --[=[
        Destroys the color picker and cleans up connections.
    ]=]
    function ColorPicker:Destroy()
        if self.PickerScreen then
            self.PickerScreen:Destroy()
            self.PickerScreen = nil
        end
    
        Utils.DisconnectConnections(self.Connections)
        table.clear(self.Connections)
        self.Frame:Destroy()
    end
    
    return ColorPicker
end

__modules['Elements/Dropdown.luau'] = function()
    --[[
        Kreap UI - Dropdown Element
        Single and multi-select dropdown with animated expansion.
    --]]
    
    local Dropdown = {}
    Dropdown.__index = Dropdown
    
    local UserInputService = game:GetService("UserInputService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    --[=[
        Creates a new Dropdown element.
    ]=]
    function Dropdown.new(tab: any, data: { [string]: any }): Dropdown
        local self = setmetatable({}, Dropdown)
    
        self.Type = "Dropdown"
        self.Tab = tab
        self.Options = data.Options or {}
        self.MultiSelect = data.MultiSelect or false
        self.Selected = self.MultiSelect and {} or (data.Default or "")
        self.Callback = data.Callback or function() end
        self.Connections = {}
        self.Open = false
    
        local theme = Theme.Get()
    
        self.Frame = Utils.CreateFrame({
            Name = "Dropdown",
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
            Text = data.Name or "Dropdown",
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
    
        -- Dropdown arrow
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
    
        -- List container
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
        listPadding.Parent = self.List
    
        self:RefreshOptions()
        self:ApplyInteractions()
    
        return self
    end
    
    --[=[
        Formats the current selection for display.
    ]=]
    function Dropdown:FormatDisplay(): string
        if self.MultiSelect then
            local count = 0
            for _ in pairs(self.Selected) do
                count += 1
            end
            if count == 0 then
                return "None"
            elseif count == 1 then
                for key in pairs(self.Selected) do
                    return tostring(key)
                end
            else
                return count .. " selected"
            end
        else
            return self.Selected == "" and "None" or tostring(self.Selected)
        end
    
        return "None"
    end
    
    --[=[
        Refreshes the dropdown list based on current options.
    ]=]
    function Dropdown:RefreshOptions()
        for _, child in ipairs(self.List:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
    
        local theme = Theme.Get()
        local yOffset = 4
    
        for _, option in ipairs(self.Options) do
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
    
            if self.MultiSelect and self.Selected[option] then
                optionFrame.BackgroundColor3 = theme.Accent
                label.TextColor3 = Color3.new(1, 1, 1)
            elseif not self.MultiSelect and self.Selected == option then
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
        Selects an option.
    ]=]
    function Dropdown:SelectOption(option: any)
        if self.MultiSelect then
            if self.Selected[option] then
                self.Selected[option] = nil
            else
                self.Selected[option] = true
            end
        else
            self.Selected = option
            self:Toggle(false)
        end
    
        self.ValueLabel.Text = self:FormatDisplay()
        self:RefreshOptions()
        self:FireCallback()
    end
    
    --[=[
        Toggles the dropdown open or closed.
    ]=]
    function Dropdown:Toggle(open: boolean?)
        self.Open = open ~= nil and open or not self.Open
    
        if self.Open then
            self.List.Visible = true
            Animation.Tween(self.List, Animation.Presets.Fast, { Size = UDim2.new(1, 0, 0, self.List.AbsoluteSize.Y) })
        else
            Animation.Tween(self.List, Animation.Presets.Fast, { Size = UDim2.new(1, 0, 0, 0) }, function()
                self.List.Visible = false
            end)
        end
    
        Animation.Tween(self.Arrow, Animation.Presets.Fast, { Rotation = self.Open and 180 or 0 })
    end
    
    --[=[
        Updates the dropdown options.
    ]=]
    function Dropdown:SetOptions(options: { any })
        self.Options = options
        self.Selected = self.MultiSelect and {} or ""
        self.ValueLabel.Text = self:FormatDisplay()
        self:RefreshOptions()
    end
    
    --[=[
        Wires up dropdown interactions.
    ]=]
    function Dropdown:ApplyInteractions()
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
    
        local function onClick(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and not isClickInList() then
                self:Toggle()
            end
        end
    
        table.insert(self.Connections, self.Frame.InputBegan:Connect(onClick))
    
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
    function Dropdown:FireCallback()
        local ok, err = pcall(self.Callback, self.Selected, self)
        if not ok then
            warn("Kreap UI Dropdown callback error:", err)
        end
    end
    
    --[=[
        Sets the dropdown callback.
    ]=]
    function Dropdown:SetCallback(callback: (selected: any, dropdown: Dropdown) -> ())
        self.Callback = callback
    end
    
    --[=[
        Sets element visibility.
    ]=]
    function Dropdown:SetVisible(visible: boolean)
        self.Frame.Visible = visible
    end
    
    --[=[
        Destroys the dropdown and cleans up connections.
    ]=]
    function Dropdown:Destroy()
        Utils.DisconnectConnections(self.Connections)
        table.clear(self.Connections)
        self.Frame:Destroy()
    end
    
    return Dropdown
end

__modules['Elements/Keybind.luau'] = function()
    --[[
        Kreap UI - Keybind Element
        Keybind selector that listens for a key press.
    --]]
    
    local Keybind = {}
    Keybind.__index = Keybind
    
    local UserInputService = game:GetService("UserInputService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Elements/Label.luau'] = function()
    --[[
        Kreap UI - Label Element
        Static text label that can be updated dynamically.
    --]]
    
    local Label = {}
    Label.__index = Label
    
    local Theme = __require("Theme.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Elements/SearchableDropdown.luau'] = function()
    --[[
        Kreap UI - SearchableDropdown Element
        Dropdown with a search input to filter options.
    --]]
    
    local SearchableDropdown = {}
    SearchableDropdown.__index = SearchableDropdown
    
    local UserInputService = game:GetService("UserInputService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Elements/Slider.luau'] = function()
    --[[
        Kreap UI - Slider Element
        Numeric slider with smooth dragging and decimal support.
    --]]
    
    local Slider = {}
    Slider.__index = Slider
    
    local UserInputService = game:GetService("UserInputService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    --[=[
        Creates a new Slider element.
    ]=]
    function Slider.new(tab: any, data: { [string]: any }): Slider
        local self = setmetatable({}, Slider)
    
        self.Type = "Slider"
        self.Tab = tab
        self.Min = data.Min or 0
        self.Max = data.Max or 100
        self.Value = data.Value or self.Min
        self.Decimals = data.Decimals or 0
        self.Callback = data.Callback or function() end
        self.Connections = {}
        self.Dragging = false
    
        local theme = Theme.Get()
    
        self.Frame = Utils.CreateFrame({
            Name = "Slider",
            Size = UDim2.new(1, 0, 0, theme.ElementHeight + 12),
            BackgroundColor3 = theme.ElementBackground,
            Parent = tab.ContentFrame,
        })
    
        local corner = Instance.new("UICorner")
        corner.CornerRadius = theme.CornerRadius
        corner.Parent = self.Frame
    
        self.Label = Utils.CreateLabel({
            Name = "Label",
            Text = data.Name or "Slider",
            TextColor3 = theme.TextColor,
            TextSize = theme.TextSize,
            Size = UDim2.new(0.6, -12, 0, theme.ElementHeight),
            Position = UDim2.new(0, 12, 0, 0),
            Parent = self.Frame,
        })
    
        self.ValueLabel = Utils.CreateLabel({
            Name = "Value",
            Text = self:FormatValue(self.Value),
            TextColor3 = theme.SubTextColor,
            TextSize = theme.TextSize,
            Size = UDim2.new(0.4, -12, 0, theme.ElementHeight),
            Position = UDim2.new(0.6, 0, 0, 0),
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = self.Frame,
        })
    
        -- Track
        self.Track = Utils.CreateFrame({
            Name = "Track",
            Size = UDim2.new(1, -24, 0, 6),
            Position = UDim2.new(0, 12, 0, theme.ElementHeight - 2),
            BackgroundColor3 = theme.ElementBackgroundHover,
            Parent = self.Frame,
        })
        local trackCorner = Instance.new("UICorner")
        trackCorner.CornerRadius = UDim.new(1, 0)
        trackCorner.Parent = self.Track
    
        -- Fill
        self.Fill = Utils.CreateFrame({
            Name = "Fill",
            Size = UDim2.new(self:CalculateFill(), 0, 1, 0),
            BackgroundColor3 = theme.Accent,
            Parent = self.Track,
        })
        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = self.Fill
    
        self:ApplyInteractions()
    
        return self
    end
    
    --[=[
        Formats the slider value to the configured decimal places.
    ]=]
    function Slider:FormatValue(value: number): string
        return string.format("%0." .. self.Decimals .. "f", value)
    end
    
    --[=[
        Calculates the fill scale for the current value.
    ]=]
    function Slider:CalculateFill(): number
        return (self.Value - self.Min) / (self.Max - self.Min)
    end
    
    --[=[
        Wires up slider dragging interactions.
    ]=]
    function Slider:ApplyInteractions()
        local function updateFromInput(input: InputObject)
            local trackPosition = self.Track.AbsolutePosition.X
            local trackWidth = self.Track.AbsoluteSize.X
            local mouseX = input.Position.X
    
            local percent = Utils.Clamp((mouseX - trackPosition) / trackWidth, 0, 1)
            local rawValue = Utils.Map(percent, 0, 1, self.Min, self.Max)
    
            if self.Decimals > 0 then
                rawValue = Utils.Round(rawValue, self.Decimals)
            else
                rawValue = math.round(rawValue)
            end
    
            self:SetValue(rawValue)
        end
    
        table.insert(self.Connections, self.Track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                self.Dragging = true
                updateFromInput(input)
            end
        end))
    
        table.insert(self.Connections, self.Track.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                self.Dragging = false
            end
        end))
    
        table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
            if self.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateFromInput(input)
            end
        end))
    
        table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                self.Dragging = false
            end
        end))
    end
    
    --[=[
        Sets the slider value.
    ]=]
    function Slider:SetValue(value: number, suppressCallback: boolean?)
        local clamped = Utils.Clamp(value, self.Min, self.Max)
    
        if self.Decimals > 0 then
            clamped = Utils.Round(clamped, self.Decimals)
        else
            clamped = math.round(clamped)
        end
    
        if self.Value == clamped then
            return
        end
    
        self.Value = clamped
        self.ValueLabel.Text = self:FormatValue(self.Value)
    
        local fillScale = self:CalculateFill()
        Animation.Tween(self.Fill, Animation.Presets.Fast, { Size = UDim2.new(fillScale, 0, 1, 0) })
    
        if not suppressCallback then
            self:FireCallback()
        end
    end
    
    --[=[
        Gets the current value.
    ]=]
    function Slider:GetValue(): number
        return self.Value
    end
    
    --[=[
        Invokes the slider callback safely.
    ]=]
    function Slider:FireCallback()
        local ok, err = pcall(self.Callback, self.Value, self)
        if not ok then
            warn("Kreap UI Slider callback error:", err)
        end
    end
    
    --[=[
        Sets the slider callback.
    ]=]
    function Slider:SetCallback(callback: (value: number, slider: Slider) -> ())
        self.Callback = callback
    end
    
    --[=[
        Sets element visibility.
    ]=]
    function Slider:SetVisible(visible: boolean)
        self.Frame.Visible = visible
    end
    
    --[=[
        Destroys the slider and cleans up connections.
    ]=]
    function Slider:Destroy()
        Utils.DisconnectConnections(self.Connections)
        table.clear(self.Connections)
        self.Frame:Destroy()
    end
    
    return Slider
end

__modules['Elements/Textbox.luau'] = function()
    --[[
        Kreap UI - Textbox Element
        Text input with placeholder and callback events.
    --]]
    
    local Textbox = {}
    Textbox.__index = Textbox
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Elements/Toggle.luau'] = function()
    --[[
        Kreap UI - Toggle Element
        Boolean toggle with animated switch.
    --]]
    
    local Toggle = {}
    Toggle.__index = Toggle
    
    local TweenService = game:GetService("TweenService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['KeySystem.luau'] = function()
    --[[
        Kreap UI - KeySystem
        Built-in key authentication window with validation callbacks.
    --]]
    
    local KeySystem = {}
    KeySystem.__index = KeySystem
    
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    local ActiveKeySystems: { KeySystem } = {}
    
    --[=[
        Saves a validated key to a file.
    ]=]
    local function SaveKey(keyName: string, key: string)
        local success = pcall(function()
            if not isfolder("KreapUI") then
                makefolder("KreapUI")
            end
            writefile("KreapUI/" .. keyName .. ".txt", key)
        end)
        return success
    end
    
    --[=[
        Loads a previously saved key.
    ]=]
    local function LoadKey(keyName: string): string?
        local success, result = pcall(function()
            if isfolder("KreapUI") and isfile("KreapUI/" .. keyName .. ".txt") then
                return readfile("KreapUI/" .. keyName .. ".txt")
            end
            return nil
        end)
        return success and result or nil
    end
    
    --[=[
        Clears the saved key.
    ]=]
    local function ClearKey(keyName: string)
        pcall(function()
            if isfolder("KreapUI") and isfile("KreapUI/" .. keyName .. ".txt") then
                delfile("KreapUI/" .. keyName .. ".txt")
            end
        end)
    end
    
    --[=[
        Creates a new key system instance.
    ]=]
    function KeySystem.new(data: { [string]: any }): KeySystem
        local self = setmetatable({}, KeySystem)
    
        self.Title = data.Title or "Key System"
        self.Description = data.Description or "Enter your key"
        self.KeyName = data.KeyName or "default"
        self.GetKeyLink = data.GetKeyLink
        self.DiscordLink = data.DiscordLink
        self.SaveKeyEnabled = data.SaveKey ~= false
        self.Validator = data.Validator or function(key) return false end
        self.OnSuccess = data.OnSuccess or function() end
        self.OnFailure = data.OnFailure or function() end
        self.Loading = false
        self.Connections = {}
    
        self.Screen = Utils.CreateScreenGui("KreapKeySystem_" .. self.KeyName)
        self.Screen.DisplayOrder = 2000
        self.Screen.ResetOnSpawn = false
    
        self:BuildUI()
        table.insert(ActiveKeySystems, self)
    
        return self
    end
    
    --[=[
        Builds the key system UI.
    ]=]
    function KeySystem:BuildUI()
        local theme = Theme.Get()
    
        -- Backdrop
        self.Backdrop = Utils.CreateFrame({
            Name = "Backdrop",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.6,
            Parent = self.Screen,
        })
    
        -- Main card
        self.Frame = Utils.CreateFrame({
            Name = "KeyCard",
            Size = UDim2.new(0, 360, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.WindowBackground,
            Position = UDim2.new(0.5, -180, 0.5, -160),
            Parent = self.Screen,
        })
    
        local corner = Instance.new("UICorner")
        corner.CornerRadius = theme.CornerRadius
        corner.Parent = self.Frame
    
        local stroke = Instance.new("UIStroke")
        stroke.Color = theme.Stroke
        stroke.Thickness = 1
        stroke.Parent = self.Frame
    
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 20)
        padding.PaddingRight = UDim.new(0, 20)
        padding.PaddingTop = UDim.new(0, 24)
        padding.PaddingBottom = UDim.new(0, 24)
        padding.Parent = self.Frame
    
        -- Title
        self.TitleLabel = Utils.CreateLabel({
            Name = "Title",
            Text = self.Title,
            Font = theme.TitleFont,
            TextSize = theme.TitleSize + 2,
            TextColor3 = theme.TextColor,
            Size = UDim2.new(1, 0, 0, 22),
            Parent = self.Frame,
        })
    
        -- Description
        self.DescriptionLabel = Utils.CreateLabel({
            Name = "Description",
            Text = self.Description,
            TextSize = theme.TextSize,
            TextColor3 = theme.SubTextColor,
            Size = UDim2.new(1, 0, 0, 18),
            Position = UDim2.new(0, 0, 0, 30),
            Parent = self.Frame,
        })
    
        -- Key input
        self.InputBox = Instance.new("TextBox")
        self.InputBox.Name = "KeyInput"
        self.InputBox.Size = UDim2.new(1, 0, 0, 38)
        self.InputBox.Position = UDim2.new(0, 0, 0, 62)
        self.InputBox.BackgroundColor3 = theme.ElementBackground
        self.InputBox.TextColor3 = theme.TextColor
        self.InputBox.PlaceholderText = "Enter key..."
        self.InputBox.Text = ""
        self.InputBox.Font = theme.Font
        self.InputBox.TextSize = theme.TextSize
        self.InputBox.ClearTextOnFocus = false
        self.InputBox.Parent = self.Frame
    
        local inputCorner = Instance.new("UICorner")
        inputCorner.CornerRadius = theme.CornerRadius
        inputCorner.Parent = self.InputBox
    
        -- Status
        self.StatusLabel = Utils.CreateLabel({
            Name = "Status",
            Text = "",
            TextSize = theme.SmallTextSize,
            TextColor3 = theme.SubTextColor,
            Size = UDim2.new(1, 0, 0, 16),
            Position = UDim2.new(0, 0, 0, 104),
            Parent = self.Frame,
        })
    
        -- Submit button
        self.SubmitButton = Instance.new("TextButton")
        self.SubmitButton.Name = "Submit"
        self.SubmitButton.Size = UDim2.new(1, 0, 0, 36)
        self.SubmitButton.Position = UDim2.new(0, 0, 0, 128)
        self.SubmitButton.BackgroundColor3 = theme.Accent
        self.SubmitButton.Text = "Submit"
        self.SubmitButton.TextColor3 = Color3.new(1, 1, 1)
        self.SubmitButton.Font = theme.TitleFont
        self.SubmitButton.TextSize = theme.TextSize
        self.SubmitButton.AutoButtonColor = false
        self.SubmitButton.Parent = self.Frame
    
        local submitCorner = Instance.new("UICorner")
        submitCorner.CornerRadius = theme.CornerRadius
        submitCorner.Parent = self.SubmitButton
    
        -- Button row
        local buttonRow = Utils.CreateFrame({
            Name = "ButtonRow",
            Size = UDim2.new(1, 0, 0, 32),
            Position = UDim2.new(0, 0, 0, 170),
            BackgroundTransparency = 1,
            Parent = self.Frame,
        })
    
        local rowLayout = Instance.new("UIListLayout")
        rowLayout.FillDirection = Enum.FillDirection.Horizontal
        rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        rowLayout.Padding = UDim.new(0, 12)
        rowLayout.Parent = buttonRow
    
        if self.GetKeyLink then
            local getKeyBtn = Instance.new("TextButton")
            getKeyBtn.Name = "GetKey"
            getKeyBtn.Size = UDim2.new(0, 0, 1, 0)
            getKeyBtn.AutomaticSize = Enum.AutomaticSize.X
            getKeyBtn.BackgroundTransparency = 1
            getKeyBtn.Text = "Get Key"
            getKeyBtn.TextColor3 = theme.Accent
            getKeyBtn.Font = theme.Font
            getKeyBtn.TextSize = theme.SmallTextSize
            getKeyBtn.Parent = buttonRow
    
            table.insert(self.Connections, getKeyBtn.MouseButton1Click:Connect(function()
                if self.GetKeyLink then
                    pcall(function()
                        setclipboard(tostring(self.GetKeyLink))
                    end)
                end
            end))
        end
    
        if self.DiscordLink then
            local discordBtn = Instance.new("TextButton")
            discordBtn.Name = "Discord"
            discordBtn.Size = UDim2.new(0, 0, 1, 0)
            discordBtn.AutomaticSize = Enum.AutomaticSize.X
            discordBtn.BackgroundTransparency = 1
            discordBtn.Text = "Discord"
            discordBtn.TextColor3 = theme.Accent
            discordBtn.Font = theme.Font
            discordBtn.TextSize = theme.SmallTextSize
            discordBtn.Parent = buttonRow
    
            table.insert(self.Connections, discordBtn.MouseButton1Click:Connect(function()
                if self.DiscordLink then
                    pcall(function()
                        setclipboard(tostring(self.DiscordLink))
                    end)
                end
            end))
        end
    
        -- Submit interactions
        table.insert(self.Connections, self.SubmitButton.MouseButton1Click:Connect(function()
            self:Submit(self.InputBox.Text)
        end))
    
        table.insert(self.Connections, self.SubmitButton.MouseEnter:Connect(function()
            if not self.Loading then
                Animation.Tween(self.SubmitButton, Animation.Presets.Fast, { BackgroundColor3 = theme.AccentHover })
            end
        end))
    
        table.insert(self.Connections, self.SubmitButton.MouseLeave:Connect(function()
            if not self.Loading then
                Animation.Tween(self.SubmitButton, Animation.Presets.Fast, { BackgroundColor3 = theme.Accent })
            end
        end))
    
        -- Enter key support
        table.insert(self.Connections, self.InputBox.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                self:Submit(self.InputBox.Text)
            end
        end))
    end
    
    --[=[
        Sets the validation function for the key.
    ]=]
    function KeySystem:SetValidator(validator: (string) -> boolean)
        self.Validator = validator
    end
    
    --[=[
        Sets the callback invoked when the key is accepted.
    ]=]
    function KeySystem:SetOnSuccess(callback: () -> ())
        self.OnSuccess = callback
    end
    
    --[=[
        Sets the callback invoked when the key is rejected.
    ]=]
    function KeySystem:SetOnFailure(callback: () -> ())
        self.OnFailure = callback
    end
    
    --[=[
        Submits a key for validation.
    ]=]
    function KeySystem:Submit(key: string)
        if self.Loading then
            return
        end
    
        self.Loading = true
        self.StatusLabel.Text = "Checking..."
        self.StatusLabel.TextColor3 = Theme.Get().SubTextColor
        Animation.Tween(self.SubmitButton, Animation.Presets.Fast, { BackgroundColor3 = Theme.Get().AccentActive })
    
        task.defer(function()
            local ok, valid = pcall(self.Validator, key)
    
            if ok and valid then
                self.StatusLabel.Text = "Success!"
                self.StatusLabel.TextColor3 = Theme.Get().Success
                Animation.Tween(self.SubmitButton, Animation.Presets.Fast, { BackgroundColor3 = Theme.Get().Success })
    
                if self.SaveKeyEnabled then
                    SaveKey(self.KeyName, key)
                end
    
                task.delay(0.35, function()
                    self:Hide()
                    pcall(self.OnSuccess)
                end)
            else
                self.StatusLabel.Text = "Invalid key."
                self.StatusLabel.TextColor3 = Theme.Get().Error
                Animation.Tween(self.SubmitButton, Animation.Presets.Fast, { BackgroundColor3 = Theme.Get().Error })
    
                task.delay(0.35, function()
                    Animation.Tween(self.SubmitButton, Animation.Presets.Default, { BackgroundColor3 = Theme.Get().Accent })
                    pcall(self.OnFailure)
                end)
    
                self.Loading = false
            end
        end)
    end
    
    --[=[
        Shows the key system window.
    ]=]
    function KeySystem:Show()
        self.Screen.Enabled = true
        self.Frame.Size = UDim2.new(0, 360, 0, 0)
        Animation.Tween(self.Frame, Animation.Presets.Bounce, { Size = UDim2.new(0, 360, 0, 230) })
    
        -- Try saved key
        if self.SaveKeyEnabled then
            local saved = LoadKey(self.KeyName)
            if saved and saved ~= "" then
                self.InputBox.Text = saved
                self:Submit(saved)
            end
        end
    end
    
    --[=[
        Hides the key system window.
    ]=]
    function KeySystem:Hide()
        Animation.Tween(self.Frame, Animation.Presets.Default, { Size = UDim2.new(0, 360, 0, 0) }, function()
            self.Screen.Enabled = false
        end)
    end
    
    --[=[
        Resets the saved key and current state.
    ]=]
    function KeySystem:Reset()
        ClearKey(self.KeyName)
        self.InputBox.Text = ""
        self.StatusLabel.Text = ""
        self.Loading = false
    end
    
    --[=[
        Destroys the key system UI and cleans up resources.
    ]=]
    function KeySystem:Destroy()
        Utils.DisconnectConnections(self.Connections)
        table.clear(self.Connections)
    
        for index, system in ipairs(ActiveKeySystems) do
            if system == self then
                table.remove(ActiveKeySystems, index)
                break
            end
        end
    
        if self.Screen then
            self.Screen:Destroy()
        end
    end
    
    return KeySystem
end

__modules['Notification.luau'] = function()
    --[[
        Kreap UI - Notification
        Reusable notification system with queue support.
    --]]
    
    local Notification = {}
    Notification.__index = Notification
    
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    -- Notification container
    local Holder: ScreenGui?
    local List: Frame?
    local Queue: { { [string]: any } } = {}
    local ActiveNotifications: { Frame } = {}
    local Active = false
    
    local NOTIFICATION_WIDTH = 280
    local NOTIFICATION_MAX = 5
    
    --[=[
        Creates or returns the notification holder UI.
    ]=]
    function Notification.GetHolder(): Frame
        if Holder then
            return List :: Frame
        end
    
        Holder = Utils.CreateScreenGui("KreapNotifications")
        Holder.ZIndexBehavior = Enum.ZIndexBehavior.Global
    
        List = Utils.CreateFrame({
            Name = "List",
            Size = UDim2.new(0, NOTIFICATION_WIDTH + 20, 1, 0),
            Position = UDim2.new(1, -(NOTIFICATION_WIDTH + 30), 0, 20),
            BackgroundTransparency = 1,
            Parent = Holder,
        })
    
        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 10)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        layout.VerticalAlignment = Enum.VerticalAlignment.Top
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = List
    
        return List
    end
    
    --[=[
        Builds a single notification frame.
    ]=]
    local function BuildNotification(data: { [string]: any }): Frame
        local theme = Theme.Get()
        local typeInfo = {
            Info = { theme.Info, "INFO" },
            Success = { theme.Success, "SUCCESS" },
            Warning = { theme.Warning, "WARNING" },
            Error = { theme.Error, "ERROR" },
        }
    
        local info = typeInfo[data.Type] or typeInfo.Info
        local accentColor = info[1]
        local labelText = info[2]
    
        local frame = Utils.CreateFrame({
            Name = "Notification",
            Size = UDim2.new(0, NOTIFICATION_WIDTH, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.SectionBackground,
            Parent = Notification.GetHolder(),
        })
    
        local corner = Instance.new("UICorner")
        corner.CornerRadius = theme.CornerRadius
        corner.Parent = frame
    
        local stroke = Instance.new("UIStroke")
        stroke.Color = theme.Stroke
        stroke.Thickness = 1
        stroke.Transparency = 0.5
        stroke.Parent = frame
    
        local leftBar = Utils.CreateFrame({
            Name = "LeftBar",
            Size = UDim2.new(0, 4, 1, 0),
            BackgroundColor3 = accentColor,
            Parent = frame,
        })
        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(0, 2)
        barCorner.Parent = leftBar
    
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 14)
        padding.PaddingRight = UDim.new(0, 14)
        padding.PaddingTop = UDim.new(0, 12)
        padding.PaddingBottom = UDim.new(0, 12)
        padding.Parent = frame
    
        local container = Instance.new("Frame")
        container.Name = "Container"
        container.Size = UDim2.new(1, 0, 0, 0)
        container.AutomaticSize = Enum.AutomaticSize.Y
        container.BackgroundTransparency = 1
        container.Position = UDim2.new(0, 0, 0, 0)
        container.Parent = frame
    
        local title = Utils.CreateLabel({
            Name = "Title",
            Text = data.Title or labelText,
            Font = theme.TitleFont,
            TextSize = theme.TextSize,
            TextColor3 = theme.TextColor,
            Size = UDim2.new(1, -20, 0, 18),
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = container,
        })
    
        if data.Content and data.Content ~= "" then
            local content = Utils.CreateLabel({
                Name = "Content",
                Text = data.Content,
                TextSize = theme.SmallTextSize,
                TextColor3 = theme.SubTextColor,
                Size = UDim2.new(1, -20, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Position = UDim2.new(0, 0, 0, 22),
                Parent = container,
            })
        end
    
        local closeButton = Instance.new("TextButton")
        closeButton.Name = "Close"
        closeButton.Size = UDim2.new(0, 22, 0, 22)
        closeButton.Position = UDim2.new(1, -24, 0, 4)
        closeButton.BackgroundTransparency = 1
        closeButton.Text = "×"
        closeButton.TextColor3 = theme.SubTextColor
        closeButton.TextSize = 20
        closeButton.Font = theme.Font
        closeButton.Parent = frame
    
        -- Size to fit content
        frame.Size = UDim2.new(0, NOTIFICATION_WIDTH, 0, 0)
        frame.AutomaticSize = Enum.AutomaticSize.Y
    
        return frame
    end
    
    --[=[
        Shows a notification immediately.
    ]=]
    function Notification.Show(data: { [string]: any })
        local theme = Theme.Get()
        local frame = BuildNotification(data)
        table.insert(ActiveNotifications, 1, frame)
    
        local duration = data.Duration or 5
        local closed = false
    
        local function close()
            if closed then
                return
            end
            closed = true
    
            for index, notification in ipairs(ActiveNotifications) do
                if notification == frame then
                    table.remove(ActiveNotifications, index)
                    break
                end
            end
    
            Animation.Tween(frame, Animation.Presets.Default, {
                Position = UDim2.new(1, 0, 0, frame.Position.Y.Offset),
                BackgroundTransparency = 1,
            }, function()
                frame:Destroy()
            end)
        end
    
        -- Close button
        frame.Close.MouseButton1Click:Connect(close)
    
        -- Animate in
        frame.Position = UDim2.new(1, NOTIFICATION_WIDTH + 20, 0, frame.Position.Y.Offset)
        Animation.Tween(frame, Animation.Presets.Smooth, {
            Position = UDim2.new(0, 0, 0, 0),
        })
    
        -- Auto close
        if duration > 0 then
            task.delay(duration, close)
        end
    
        -- Max notifications
        while #ActiveNotifications > NOTIFICATION_MAX do
            local oldest = ActiveNotifications[#ActiveNotifications]
            if oldest then
                oldest:Destroy()
                table.remove(ActiveNotifications, #ActiveNotifications)
            end
        end
    end
    
    --[=[
        Queues a notification or shows it if under the limit.
    ]=]
    function Notification.Notify(data: { [string]: any })
        table.insert(Queue, data)
    
        if not Active then
            Active = true
    
            while #Queue > 0 do
                local nextData = Queue[1]
                table.remove(Queue, 1)
                Notification.Show(nextData)
            end
    
            Active = false
        end
    end
    
    --[=[
        Convenience methods for notification types.
    ]=]
    function Notification.Info(data: { [string]: any })
        data.Type = "Info"
        Notification.Notify(data)
    end
    
    function Notification.Success(data: { [string]: any })
        data.Type = "Success"
        Notification.Notify(data)
    end
    
    function Notification.Warning(data: { [string]: any })
        data.Type = "Warning"
        Notification.Notify(data)
    end
    
    function Notification.Error(data: { [string]: any })
        data.Type = "Error"
        Notification.Notify(data)
    end
    
    --[=[
        Clears all active notifications.
    ]=]
    function Notification.Clear()
        for _, notification in ipairs(ActiveNotifications) do
            notification:Destroy()
        end
        table.clear(ActiveNotifications)
        table.clear(Queue)
    end
    
    return Notification
end

__modules['Popup.luau'] = function()
    --[[
        Kreap UI - Popup
        Custom popup / modal dialog system.
    --]]
    
    local Popup = {}
    Popup.__index = Popup
    
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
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
end

__modules['Section.luau'] = function()
    --[[
        Kreap UI - Section
        Groups elements inside a tab with a titled container.
    --]]
    
    local Section = {}
    Section.__index = Section
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    local Button = __require("Elements/Button.luau")
    local Toggle = __require("Elements/Toggle.luau")
    local Slider = __require("Elements/Slider.luau")
    local Dropdown = __require("Elements/Dropdown.luau")
    local Textbox = __require("Elements/Textbox.luau")
    local Label = __require("Elements/Label.luau")
    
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
        local ColorPicker = __require("Elements/ColorPicker.luau")
        local picker = ColorPicker.new(self, data)
        table.insert(self.Elements, picker)
        return picker
    end
    
    --[=[
        Creates a keybind selector in this section.
    ]=]
    function Section:CreateKeybind(data: { [string]: any })
        local Keybind = __require("Elements/Keybind.luau")
        local keybind = Keybind.new(self, data)
        table.insert(self.Elements, keybind)
        return keybind
    end
    
    --[=[
        Creates a searchable dropdown in this section.
    ]=]
    function Section:CreateSearchableDropdown(data: { [string]: any })
        local SearchableDropdown = __require("Elements/SearchableDropdown.luau")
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
end

__modules['Tab.luau'] = function()
    --[[
        Kreap UI - Tab
        A single tab inside a window, holding elements.
    --]]
    
    local Tab = {}
    Tab.__index = Tab
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    local Section = __require("Section.luau")
    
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
        local Button = __require("Elements/Button.luau")
        local button = Button.new(self, data)
        table.insert(self.Elements, button)
        return button
    end
    
    function Tab:CreateToggle(data: { [string]: any })
        data = data or {}
        local Toggle = __require("Elements/Toggle.luau")
        local toggle = Toggle.new(self, data)
        table.insert(self.Elements, toggle)
        return toggle
    end
    
    function Tab:CreateSlider(data: { [string]: any })
        data = data or {}
        local Slider = __require("Elements/Slider.luau")
        local slider = Slider.new(self, data)
        table.insert(self.Elements, slider)
        return slider
    end
    
    function Tab:CreateDropdown(data: { [string]: any })
        data = data or {}
        local Dropdown = __require("Elements/Dropdown.luau")
        local dropdown = Dropdown.new(self, data)
        table.insert(self.Elements, dropdown)
        return dropdown
    end
    
    function Tab:CreateTextbox(data: { [string]: any })
        data = data or {}
        local Textbox = __require("Elements/Textbox.luau")
        local textbox = Textbox.new(self, data)
        table.insert(self.Elements, textbox)
        return textbox
    end
    
    function Tab:CreateLabel(data: { [string]: any })
        data = data or {}
        local Label = __require("Elements/Label.luau")
        local label = Label.new(self, data)
        table.insert(self.Elements, label)
        return label
    end
    
    function Tab:CreateColorPicker(data: { [string]: any })
        data = data or {}
        local ColorPicker = __require("Elements/ColorPicker.luau")
        local picker = ColorPicker.new(self, data)
        table.insert(self.Elements, picker)
        return picker
    end
    
    function Tab:CreateKeybind(data: { [string]: any })
        data = data or {}
        local Keybind = __require("Elements/Keybind.luau")
        local keybind = Keybind.new(self, data)
        table.insert(self.Elements, keybind)
        return keybind
    end
    
    function Tab:CreateSearchableDropdown(data: { [string]: any })
        data = data or {}
        local SearchableDropdown = __require("Elements/SearchableDropdown.luau")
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
end

__modules['Theme.luau'] = function()
    --[[
        Kreap UI - Theme
        Central theme manager for consistent styling.
    --]]
    
    local Theme = {}
    
    -- Default color palette and sizing tokens
    local DefaultTheme = {
        -- Backgrounds
        Background = Color3.fromRGB(25, 25, 28),
        WindowBackground = Color3.fromRGB(30, 30, 34),
        TabBackground = Color3.fromRGB(22, 22, 26),
        SectionBackground = Color3.fromRGB(35, 35, 40),
        ElementBackground = Color3.fromRGB(40, 40, 46),
        ElementBackgroundHover = Color3.fromRGB(50, 50, 58),
        ElementBackgroundActive = Color3.fromRGB(45, 45, 52),
    
        -- Text
        TextColor = Color3.fromRGB(240, 240, 245),
        SubTextColor = Color3.fromRGB(160, 160, 170),
        DisabledTextColor = Color3.fromRGB(120, 120, 130),
    
        -- Accent
        Accent = Color3.fromRGB(86, 124, 255),
        AccentHover = Color3.fromRGB(110, 145, 255),
        AccentActive = Color3.fromRGB(70, 105, 230),
    
        -- States
        Success = Color3.fromRGB(80, 200, 120),
        Warning = Color3.fromRGB(240, 180, 70),
        Error = Color3.fromRGB(230, 80, 80),
        Info = Color3.fromRGB(80, 170, 240),
    
        -- Misc
        Stroke = Color3.fromRGB(55, 55, 65),
        Shadow = Color3.fromRGB(10, 10, 12),
        Transparency = 0,
    
        -- Sizing / spacing
        CornerRadius = UDim.new(0, 6),
        Padding = 12,
        ElementHeight = 32,
        Font = Enum.Font.Gotham,
        TitleFont = Enum.Font.GothamBold,
        SmallTextSize = 12,
        TextSize = 14,
        TitleSize = 16,
    }
    
    local CurrentTheme = table.clone(DefaultTheme)
    local Listeners = {}
    
    --[=[
        Retrieves the current theme table (shallow clone).
    ]=]
    function Theme.Get(): { [string]: any }
        return table.clone(CurrentTheme)
    end
    
    --[=[
        Retrieves the default theme table.
    ]=]
    function Theme.GetDefault(): { [string]: any }
        return table.clone(DefaultTheme)
    end
    
    --[=[
        Merges the provided theme changes into the current theme.
        Notifies registered listeners of the change.
    ]=]
    function Theme.Set(newTheme: { [string]: any })
        for key, value in pairs(newTheme) do
            CurrentTheme[key] = value
        end
    
        for _, listener in ipairs(Listeners) do
            pcall(listener, table.clone(CurrentTheme))
        end
    end
    
    --[=[
        Resets the theme to its default state.
    ]=]
    function Theme.Reset()
        CurrentTheme = table.clone(DefaultTheme)
    
        for _, listener in ipairs(Listeners) do
            pcall(listener, table.clone(CurrentTheme))
        end
    end
    
    --[=[
        Registers a callback that fires whenever the theme changes.
        Returns a disconnect function.
    ]=]
    function Theme.OnChange(callback: (theme: { [string]: any }) -> ()): () -> ()
        table.insert(Listeners, callback)
    
        local disconnected = false
        return function()
            if disconnected then
                return
            end
            disconnected = true
    
            for index, listener in ipairs(Listeners) do
                if listener == callback then
                    table.remove(Listeners, index)
                    break
                end
            end
        end
    end
    
    return Theme
end

__modules['Utils.luau'] = function()
    --[[
        Kreap UI - Utils
        Shared utility functions used across the library.
    --]]
    
    local Utils = {}
    
    -- Services
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    
    --[=[
        Returns the LocalPlayer instance safely.
    ]=]
    function Utils.GetLocalPlayer()
        return Players.LocalPlayer
    end
    
    --[=[
        Returns the current camera.
    ]=]
    function Utils.GetCamera()
        return workspace.CurrentCamera
    end
    
    --[=[
        Creates a ScreenGui parented to the player's PlayerGui.
        Uses the executor's parent fallback when required.
    ]=]
    function Utils.CreateScreenGui(name: string): ScreenGui
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = name
        screenGui.ResetOnSpawn = false
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
        local function tryParent()
            if typeof(gethui) == "function" then
                screenGui.Parent = gethui()
            elseif Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui") then
                screenGui.Parent = Players.LocalPlayer.PlayerGui
            elseif game:FindFirstChild("CoreGui") then
                screenGui.Parent = game.CoreGui
            end
        end
    
        pcall(tryParent)
    
        -- If we still couldn't parent the ScreenGui, leave it unparented.
        -- The caller can decide what to do; a warning helps with debugging.
        if not screenGui.Parent then
            warn("Kreap UI: Could not parent ScreenGui '" .. name .. "' to any known container.")
        end
    
        return screenGui
    end
    
    --[=[
        Creates a new Frame with common properties.
    ]=]
    function Utils.CreateFrame(props: { [string]: any }?): Frame
        local frame = Instance.new("Frame")
        local p = props or {}
    
        frame.BackgroundColor3 = p.BackgroundColor3 or Color3.fromRGB(35, 35, 35)
        frame.BackgroundTransparency = p.BackgroundTransparency or 0
        frame.BorderSizePixel = 0
        frame.Size = p.Size or UDim2.new(1, 0, 1, 0)
        frame.Position = p.Position or UDim2.new(0, 0, 0, 0)
    
        if p.AutomaticSize then
            frame.AutomaticSize = p.AutomaticSize
        end
    
        if p.Name then
            frame.Name = p.Name
        end
    
        if p.ZIndex then
            frame.ZIndex = p.ZIndex
        end
    
        if p.Parent then
            frame.Parent = p.Parent
        end
    
        return frame
    end
    
    --[=[
        Creates a new TextLabel with common properties.
    ]=]
    function Utils.CreateLabel(props: { [string]: any }?): TextLabel
        local label = Instance.new("TextLabel")
        local p = props or {}
    
        label.BackgroundTransparency = 1
        label.Size = p.Size or UDim2.new(1, 0, 1, 0)
        label.Position = p.Position or UDim2.new(0, 0, 0, 0)
        label.Text = p.Text or ""
        label.TextColor3 = p.TextColor3 or Color3.fromRGB(255, 255, 255)
        label.TextSize = p.TextSize or 14
        label.Font = p.Font or Enum.Font.Gotham
        label.TextXAlignment = p.TextXAlignment or Enum.TextXAlignment.Left
        label.TextYAlignment = p.TextYAlignment or Enum.TextYAlignment.Center
    
        if p.AnchorPoint then
            label.AnchorPoint = p.AnchorPoint
        end
    
        if p.AutomaticSize then
            label.AutomaticSize = p.AutomaticSize
        end
    
        if p.Name then
            label.Name = p.Name
        end
    
        if p.Parent then
            label.Parent = p.Parent
        end
    
        return label
    end
    
    --[=[
        Clamps a number between min and max.
    ]=]
    function Utils.Clamp(value: number, min: number, max: number): number
        if value < min then
            return min
        elseif value > max then
            return max
        end
        return value
    end
    
    --[=[
        Linearly maps a value from one range to another.
    ]=]
    function Utils.Map(value: number, inMin: number, inMax: number, outMin: number, outMax: number): number
        return outMin + (value - inMin) * (outMax - outMin) / (inMax - inMin)
    end
    
    --[=[
        Rounds a number to the specified number of decimal places.
    ]=]
    function Utils.Round(value: number, decimals: number): number
        local factor = 10 ^ decimals
        return math.round(value * factor) / factor
    end
    
    --[=[
        Returns a tween info object with sensible defaults.
    ]=]
    function Utils.GetTweenInfo(duration: number, easingStyle: Enum.EasingStyle?, easingDirection: Enum.EasingDirection?): TweenInfo
        return TweenInfo.new(
            duration or 0.2,
            easingStyle or Enum.EasingStyle.Quad,
            easingDirection or Enum.EasingDirection.Out
        )
    end
    
    --[=[
        Creates and plays a tween, optionally invoking a callback on completion.
    ]=]
    function Utils.Tween(object: Instance, tweenInfo: TweenInfo, properties: { [string]: any }, callback: (() -> ())?): Tween
        local tween = TweenService:Create(object, tweenInfo, properties)
    
        if callback then
            local connection
            connection = tween.Completed:Connect(function()
                connection:Disconnect()
                callback()
            end)
        end
    
        tween:Play()
        return tween
    end
    
    --[=[
        Utility to safely disconnect and clear a table of connections.
    ]=]
    function Utils.DisconnectConnections(connections: { RBXScriptConnection })
        for _, connection in ipairs(connections) do
            if typeof(connection) == "RBXScriptConnection" and connection.Connected then
                connection:Disconnect()
            end
        end
        table.clear(connections)
    end
    
    --[=[
        Utility to destroy a table of instances.
    ]=]
    function Utils.DestroyInstances(instances: { Instance })
        for _, instance in ipairs(instances) do
            if typeof(instance) == "Instance" then
                instance:Destroy()
            end
        end
    end
    
    --[=[
        Generates a simple unique name suffix.
    ]=]
    function Utils.GenerateId(): string
        return tostring(math.random(100000, 999999))
    end
    
    return Utils
end

__modules['Window.luau'] = function()
    --[[
        Kreap UI - Window
        Main window with dragging, minimize, close, and tab support.
    --]]
    
    local Window = {}
    Window.__index = Window
    
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Utils = __require("Utils.luau")
    
    local Tab = __require("Tab.luau")
    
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
end

__modules['init.luau'] = function()
    --[[
        Kreap UI Library
        A modern, reusable, and maintainable Roblox UI framework.
    
        Usage (loadstring):
            local Kreap = loadstring(game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau"))()
            local Window = Kreap:CreateWindow({ Title = "Kreap UI", Size = UDim2.fromOffset(600, 400) })
            local Tab = Window:CreateTab("Main")
            Tab:CreateButton({ Name = "Click Me", Callback = function() print("Pressed") end })
    
        Author: Kreap UI
        Version: 1.0.0
    --]]
    
    local Kreap = {}
    Kreap.__index = Kreap
    
    -- Module dependencies
    local Theme = __require("Theme.luau")
    local Animation = __require("Animation.luau")
    local Notification = __require("Notification.luau")
    local Popup = __require("Popup.luau")
    local KeySystem = __require("KeySystem.luau")
    local Window = __require("Window.luau")
    local Utils = __require("Utils.luau")
    
    Kreap.Version = "1.0.0"
    Kreap.Name = "Kreap UI"
    
    --[=[
        Creates a new window.
    ]=]
    function Kreap:CreateWindow(data: { [string]: any }): Window
        return Window.new(self, data)
    end
    
    --[=[
        Creates a standalone notification.
    ]=]
    function Kreap:Notify(data: { [string]: any })
        if typeof(data) == "string" then
            data = { Title = "Notification", Content = data, Duration = 5 }
        end
        Notification.Notify(data)
    end
    
    --[=[
        Notification type shortcuts.
    ]=]
    function Kreap:NotifyInfo(data: { [string]: any })
        if typeof(data) == "string" then
            data = { Content = data }
        end
        Notification.Info(data)
    end
    
    function Kreap:NotifySuccess(data: { [string]: any })
        if typeof(data) == "string" then
            data = { Content = data }
        end
        Notification.Success(data)
    end
    
    function Kreap:NotifyWarning(data: { [string]: any })
        if typeof(data) == "string" then
            data = { Content = data }
        end
        Notification.Warning(data)
    end
    
    function Kreap:NotifyError(data: { [string]: any })
        if typeof(data) == "string" then
            data = { Content = data }
        end
        Notification.Error(data)
    end
    
    --[=[
        Creates a custom popup dialog.
    ]=]
    function Kreap:CreatePopup(data: { [string]: any }): Popup
        return Popup.new(data)
    end
    
    --[=[
        Creates a key system instance.
    ]=]
    function Kreap:CreateKeySystem(data: { [string]: any }): KeySystem
        return KeySystem.new(data)
    end
    
    --[=[
        Sets the global theme.
    ]=]
    function Kreap:SetTheme(newTheme: { [string]: any })
        Theme.Set(newTheme)
    end
    
    --[=[
        Gets the current theme.
    ]=]
    function Kreap:GetTheme(): { [string]: any }
        return Theme.Get()
    end
    
    --[=[
        Resets the theme to default.
    ]=]
    function Kreap:ResetTheme()
        Theme.Reset()
    end
    
    --[=[
        Saves the provided config to a file.
    ]=]
    function Kreap:SaveConfig(name: string, data: { [string]: any }): boolean
        local success = pcall(function()
            if not isfolder("KreapUI") then
                makefolder("KreapUI")
            end
            writefile("KreapUI/" .. tostring(name) .. ".json", game:GetService("HttpService"):JSONEncode(data))
        end)
        return success
    end
    
    --[=[
        Loads a config from a file.
    ]=]
    function Kreap:LoadConfig(name: string): { [string]: any }?
        local success, result = pcall(function()
            if isfolder("KreapUI") and isfile("KreapUI/" .. tostring(name) .. ".json") then
                return game:GetService("HttpService"):JSONDecode(readfile("KreapUI/" .. tostring(name) .. ".json"))
            end
            return nil
        end)
        return success and result or nil
    end
    
    --[=[
        Gets library version information.
    ]=]
    function Kreap:GetVersion(): string
        return self.Version
    end
    
    --[=[
        Clears all notifications and popups.
    ]=]
    function Kreap:ClearNotifications()
        Notification.Clear()
    end
    
    --[=[
        Clears all popups.
    ]=]
    function Kreap:ClearPopups()
        Popup.Clear()
    end
    
    return Kreap
end

return __require('init.luau')