--[[
    Kreap UI - Notification
    Reusable notification system with queue support.
--]]

local Notification = {}
Notification.__index = Notification

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Theme = require(script.Parent.Theme)
local Animation = require(script.Parent.Animation)
local Utils = require(script.Parent.Utils)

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
