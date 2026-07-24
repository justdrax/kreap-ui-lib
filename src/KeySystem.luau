--[[
    Kreap UI - KeySystem
    Built-in key authentication window with validation callbacks.
--]]

local KeySystem = {}
KeySystem.__index = KeySystem

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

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
