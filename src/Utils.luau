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
