--==================================================
-- NXO RAYFIELD MULTI-GAME HUB V3
-- 8 GAMES | 50 OPTIONS PER GAME | 400 TOTAL
-- Created by lilwaynevr
--==================================================

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "NXO RAYFIELD",
    LoadingTitle = "NXO MULTI-GAME HUB",
    LoadingSubtitle = "400 Mod Options",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "NXORAYFIELD",
        FileName = "V3"
    },
    KeySystem = false
})

local Games = {
    ["Half Punch"] = 0,
    ["The Strongest Battlegrounds"] = 10449761463,
    ["Blox Fruits"] = 2753915549,
    ["Brookhaven RP"] = 4924922222,
    ["DOORS"] = 6516141723,
    ["Arsenal"] = 286090429,
    ["BedWars"] = 6872265039,
    ["Tower of Hell"] = 1962086868
}

-- 5 categories x 10 entries = 50 options for each game.
local Categories = {
    Movement = {
        "Fly", "Fly Speed", "Jump Boost", "Walk Speed", "Sprint",
        "Infinite Jump", "Low Gravity", "High Jump", "Air Control", "Movement Reset"
    },
    Visuals = {
        "Player ESP", "Name Display", "Distance Display", "Health Display",
        "Highlight Players", "Full Bright", "Remove Fog", "Color Settings",
        "Camera Zoom", "Visual Reset"
    },
    Player = {
        "Player Information", "Character Information", "Reset Character",
        "Respawn", "Avatar Preview", "Team Display", "Player List",
        "Hide Local UI", "Show FPS", "Show Ping"
    },
    Utility = {
        "Rejoin Server", "Server Information", "Copy Username", "Copy User ID",
        "Performance Display", "Low Graphics", "Mobile Layout", "Menu Settings",
        "Save Settings", "Reset Settings"
    },
    GameTools = {
        "Training Mode", "Practice Mode", "Ability Guide", "Game Information",
        "Controls Guide", "Map Information", "Objective Tracker", "Cooldown Display",
        "Timer Display", "Game Settings"
    }
}

local Selector = Window:CreateTab("Game Selector", "gamepad-2")
local selectedGame = "Half Punch"
local loaded = {}

-- Selected-game thumbnail preview.
local gui = Instance.new("ScreenGui")
gui.Name = "NXORayfieldPreview"
gui.ResetOnSpawn = false
gui.Parent = Player:WaitForChild("PlayerGui")

local preview = Instance.new("Frame")
preview.Size = UDim2.fromOffset(180, 165)
preview.Position = UDim2.new(0, 12, 0.35, 0)
preview.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
preview.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = preview

local image = Instance.new("ImageLabel")
image.Size = UDim2.new(1, -12, 1, -40)
image.Position = UDim2.fromOffset(6, 6)
image.BackgroundTransparency = 1
image.ScaleType = Enum.ScaleType.Crop
image.Parent = preview

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -8, 0, 28)
title.Position = UDim2.new(0, 4, 1, -30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.Parent = preview

local function updatePreview(name)
    title.Text = name
    local id = Games[name]
    image.Image = id ~= 0 and ("rbxthumb://type=GameIcon&amp;id=" .. id .. "&amp;w=420&amp;h=420") or ""
end

Selector:CreateParagraph({
    Title = "Welcome to NXO RAYFIELD",
    Content = "Choose one of the eight games to open its dedicated 50-option menu."
})

Selector:CreateDropdown({
    Name = "Select Game",
    Options = {
        "Half Punch", "The Strongest Battlegrounds", "Blox Fruits", "Brookhaven RP",
        "DOORS", "Arsenal", "BedWars", "Tower of Hell"
    },
    CurrentOption = {"Half Punch"},
    MultipleOptions = false,
    Callback = function(option)
        selectedGame = typeof(option) == "table" and option[1] or option
        updatePreview(selectedGame)
    end
})

updatePreview(selectedGame)

local function getHumanoid()
    local character = Player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local character = Player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function notify(message)
    Rayfield:Notify({Title = "NXO RAYFIELD", Content = message, Duration = 3})
end

-- Local-only flight controller. Server rules/network ownership may limit it.
local flying = false
local flySpeed = 55
local flyConnection
local bodyVelocity
local bodyGyro
local mobileGui
local upHeld = false
local downHeld = false

local function removeMobileFlyButtons()
    if mobileGui then mobileGui:Destroy(); mobileGui = nil end
end

local function stopFly()
    flying = false
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    upHeld, downHeld = false, false
    removeMobileFlyButtons()
end

local function startFly()
    local root = getRoot()
    local humanoid = getHumanoid()
    if not root or not humanoid then
        notify("Character is not ready yet.")
        return
    end
    stopFly()
    flying = true

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bodyGyro.P = 1e4
    bodyGyro.CFrame = workspace.CurrentCamera.CFrame
    bodyGyro.Parent = root

    if UserInputService.TouchEnabled then
        mobileGui = Instance.new("ScreenGui")
        mobileGui.Name = "NXOMobileFly"
        mobileGui.ResetOnSpawn = false
        mobileGui.Parent = Player:WaitForChild("PlayerGui")

        local function makeButton(label, position, callback)
            local button = Instance.new("TextButton")
            button.Size = UDim2.fromOffset(64, 54)
            button.Position = position
            button.BackgroundColor3 = Color3.fromRGB(150, 20, 30)
            button.TextColor3 = Color3.new(1, 1, 1)
            button.Text = label
            button.TextScaled = true
            button.Parent = mobileGui
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)
            button.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then callback(true) end
            end)
            button.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then callback(false) end
            end)
        end
        makeButton("UP", UDim2.new(1, -150, 1, -180), function(v) upHeld = v end)
        makeButton("DOWN", UDim2.new(1, -78, 1, -180), function(v) downHeld = v end)
    end

    flyConnection = game:GetService("RunService").RenderStepped:Connect(function()
        if not flying or not root.Parent then stopFly(); return end
        local camera = workspace.CurrentCamera
        local direction = humanoid.MoveDirection
        local vertical = (upHeld and 1 or 0) - (downHeld and 1 or 0)
        bodyVelocity.Velocity = (direction * flySpeed) + Vector3.new(0, vertical * flySpeed, 0)
        bodyGyro.CFrame = camera.CFrame
    end)
end

Player.CharacterAdded:Connect(function()
    stopFly()
end)

local function createMod(tab, name)
    if name == "Fly" then
        tab:CreateToggle({Name = name, CurrentValue = false, Callback = function(value)
            if value then startFly() else stopFly() end
        end})
    elseif name == "Fly Speed" then
        tab:CreateSlider({Name = name, Range = {10, 150}, Increment = 5, CurrentValue = 55, Callback = function(value)
            flySpeed = value
        end})
    elseif name == "Walk Speed" then
        tab:CreateSlider({Name = name, Range = {16, 100}, Increment = 1, CurrentValue = 16, Callback = function(value)
            local h = getHumanoid(); if h then h.WalkSpeed = value end
        end})
    elseif name == "Jump Boost" then
        tab:CreateSlider({Name = name, Range = {50, 150}, Increment = 5, CurrentValue = 50, Callback = function(value)
            local h = getHumanoid(); if h then h.UseJumpPower = true; h.JumpPower = value end
        end})
    elseif name == "Camera Zoom" then
        tab:CreateSlider({Name = name, Range = {10, 100}, Increment = 5, CurrentValue = 20, Callback = function(value)
            Player.CameraMaxZoomDistance = value
        end})
    elseif name == "Reset Character" or name == "Respawn" then
        tab:CreateButton({Name = name, Callback = function()
            local h = getHumanoid(); if h then h.Health = 0 end
        end})
    elseif name == "Copy Username" then
        tab:CreateButton({Name = name, Callback = function()
            if setclipboard then setclipboard(Player.Name) else notify("Clipboard is not supported by this environment.") end
        end})
    elseif name == "Copy User ID" then
        tab:CreateButton({Name = name, Callback = function()
            if setclipboard then setclipboard(tostring(Player.UserId)) else notify("Clipboard is not supported by this environment.") end
        end})
    elseif name == "Full Bright" then
        tab:CreateToggle({Name = name, CurrentValue = false, Callback = function(value)
            local lighting = game:GetService("Lighting")
            lighting.Brightness = value and 3 or 1
            lighting.ClockTime = value and 14 or 12
            lighting.GlobalShadows = not value
        end})
    elseif name == "Low Graphics" then
        tab:CreateToggle({Name = name, CurrentValue = false, Callback = function(value)
            settings().Rendering.QualityLevel = value and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
        end})
    elseif name == "Infinite Jump" then
        local enabled = false
        tab:CreateToggle({Name = name, CurrentValue = false, Callback = function(value) enabled = value end})
        UserInputService.JumpRequest:Connect(function()
            if enabled then local h = getHumanoid(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
        end)
    elseif name == "Hide Local UI" then
        tab:CreateButton({Name = name, Callback = function()
            notify("Use your game's own UI controls to hide individual interfaces.")
        end})
    else
        tab:CreateButton({Name = name, Callback = function()
            notify(name .. " is a placeholder and needs game-specific implementation.")
        end})
    end
end

local function loadGame(name)
    if loaded[name] then
        notify(name .. " is already loaded.")
        return
    end
    loaded[name] = true

    for category, mods in pairs(Categories) do
        local tab = Window:CreateTab(string.sub(name, 1, 12) .. " " .. category, "settings")
        tab:CreateParagraph({Title = name, Content = category .. " - NXO RAYFIELD"})
        for _, mod in ipairs(mods) do
            createMod(tab, mod)
        end
    end
    notify(name .. " menu loaded: 50 options.")
end

Selector:CreateButton({Name = "LOAD SELECTED GAME", Callback = function()
    loadGame(selectedGame)
end})

Selector:CreateButton({Name = "HIDE / SHOW THUMBNAIL", Callback = function()
    preview.Visible = not preview.Visible
end})

local Credits = Window:CreateTab("Credits", "info")
Credits:CreateParagraph({
    Title = "NXO RAYFIELD V3",
    Content = "8 Games | 50 Options Per Game | 400 Total\nCreated by lilwaynevr"
})

notify("Select your game to begin!")
