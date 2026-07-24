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
local Theme = require(script.Theme)
local Animation = require(script.Animation)
local Notification = require(script.Notification)
local Popup = require(script.Popup)
local KeySystem = require(script.KeySystem)
local Window = require(script.Window)
local Utils = require(script.Utils)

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
