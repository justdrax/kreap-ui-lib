--[[
    Kreap UI - Loadstring Debug Test
    Run this in a Roblox executor. It will print detailed error info.
--]]

local ok, err = pcall(function()
    print("[Kreap Debug] Fetching bundle...")
    local source = game:HttpGet("https://raw.githubusercontent.com/justdrax/kreap-ui-lib/main/dist/KreapUI.luau")
    print("[Kreap Debug] Bundle fetched, length:", #source)

    print("[Kreap Debug] Compiling bundle...")
    local func, compileErr = loadstring(source)
    if not func then
        error("Compile failed: " .. tostring(compileErr))
    end

    print("[Kreap Debug] Running bundle...")
    local Kreap = func()
    if not Kreap then
        error("Bundle returned nil")
    end
    print("[Kreap Debug] Bundle returned:", Kreap.Name, Kreap.Version)

    print("[Kreap Debug] Creating window...")
    local Window = Kreap:CreateWindow({
        Title = "Loadstring Debug",
        Size = UDim2.fromOffset(500, 350),
    })

    local Tab = Window:CreateTab("Main")
    Tab:CreateLabel({ Name = "Bundle loaded successfully!" })
    Tab:CreateButton({
        Name = "Test Notification",
        Callback = function()
            Kreap:Notify({ Title = "Success", Content = "It works!", Duration = 3 })
        end,
    })
    print("[Kreap Debug] Done.")
end)

if not ok then
    warn("[Kreap Debug] ERROR:", tostring(err))
    warn("[Kreap Debug] Traceback:", debug.traceback())
else
    print("[Kreap Debug] No errors.")
end
