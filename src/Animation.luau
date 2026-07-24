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
