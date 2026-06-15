-- ====================================================================
--  PART 1: GAME CORE SERVICES
-- ====================================================================
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

if CoreGui:FindFirstChild("SimpleNeonSense") then
    CoreGui.SimpleNeonSense:Destroy()
end
-- ====================================================================
--  PART 2: GLOBAL OPTIONS CONFIG
-- ====================================================================
local FILE_NAME = "SimpleNeon_Config.json"
local Config = {
    Speedhack = false, SpeedValue = 16,
    Noclip = false,
    SelectedPlayer = "",
    Target = false,
    GodMode = false,
    InfHealth = false,
    AntiDie = false,
    SpinBot = false,
    SpinSpeed = 30,
    FlyMode = false,
    FlySpeedValue = 40,
    OnePunchFling = false
}
local SavedPositionBeforeTP = nil
-- ====================================================================
--  PART 3: JSON SAVE AND LOAD LOGIC
-- ====================================================================
local function saveSettings()
    if writefile then
        local success, encoded = pcall(function() return HttpService:JSONEncode(Config) end)
        if success then writefile(FILE_NAME, encoded) end
    end
end

local function loadSettings()
    if readfile and isfile and isfile(FILE_NAME) then
        local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(FILE_NAME)) end)
        if success then 
            for k, v in pairs(decoded) do 
                if k ~= "Target" and k ~= "Speedhack" and k ~= "SpinBot" and k ~= "FlyMode" then 
                    Config[k] = v 
                end
            end
        end
    end
end
loadSettings()
-- ====================================================================
--  PART 4: TOUCH SCREEN DRAG ENGINE
-- ====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SimpleNeonSense"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
-- ====================================================================
--  PART 5: ROUNDED WINDOW AND OPEN TOGGLE
-- ====================================================================
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Position = UDim2.new(0, 15, 0, 140)
OpenButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
OpenButton.Text = "⚙️"
OpenButton.TextSize = 24
OpenButton.TextColor3 = Color3.fromRGB(186, 85, 211)
OpenButton.Parent = ScreenGui
makeDraggable(OpenButton)

Instance.new("UICorner", OpenButton).CornerRadius = UDim.new(1, 0)
local ButtonStroke = Instance.new("UIStroke", OpenButton)
ButtonStroke.Color = Color3.fromRGB(186, 85, 211)
ButtonStroke.Thickness = 2

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 420, 0, 260)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
makeDraggable(MainFrame)

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(186, 85, 211)
MainStroke.Thickness = 1.5

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

local TopLayout = Instance.new("UIListLayout", TopBar)
TopLayout.FillDirection = Enum.FillDirection.Horizontal
TopLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TopLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TopLayout.Padding = UDim.new(0, 20)

local Container = Instance.new("Frame")
Container.Size = UDim2.new(1, -20, 1, -55)
Container.Position = UDim2.new(0, 10, 0, 45)
Container.BackgroundTransparency = 1
Container.Parent = MainFrame

OpenButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
-- ====================================================================
--  PART 6: TABS CONTROLLER & BASE BUTTON BUILDER
-- ====================================================================
local pages = {}
local function createTab(name)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(0, 75, 0, 30)
    TabBtn.BackgroundTransparency = 1
    TabBtn.Text = name
    TabBtn.TextColor3 = Color3.fromRGB(120, 120, 120)
    TabBtn.TextSize = 13
    TabBtn.Font = Enum.Font.SourceSansBold
    TabBtn.Parent = TopBar

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.ScrollBarThickness = 0
    Page.Parent = Container

    local PageLayout = Instance.new("UIListLayout", Page)
    PageLayout.Padding = UDim.new(0, 8)

    TabBtn.MouseButton1Click:Connect(function()
        for _, p in pairs(pages) do
            p.Page.Visible = false
            p.Btn.TextColor3 = Color3.fromRGB(120, 120, 120)
        end
        Page.Visible = true
        TabBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
    end)
    pages[name] = {Page = Page, Btn = TabBtn}
    return Page
end

local pPlayer = createTab("Player")
local pGame = createTab("Game")
local pOther = createTab("Other")
local pSettings = createTab("Settings")

pages["Player"].Page.Visible = true
pages["Player"].Btn.TextColor3 = Color3.fromRGB(186, 85, 211)

local function createRoundedToggle(parent, text, onClick)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    Btn.Text = text .. " [OFF]"
    Btn.TextColor3 = Color3.fromRGB(160, 160, 160)
    Btn.TextSize = 13
    Btn.TextWrapped = true
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
    
    local state = false
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.Text = text .. (state and " [ON]" or " [OFF]")
        Btn.TextColor3 = state and Color3.fromRGB(186, 85, 211) or Color3.fromRGB(160, 160, 160)
        onClick(state)
    end)
end
-- ====================================================================
--  PART 7: LEFT ARROW SLIDER GENERATOR
-- ====================================================================
local function createFeatureWithLeftSlider(parent, configKey, speedKey, text, min, max)
    local MainContainer = Instance.new("Frame")
    MainContainer.Size = UDim2.new(1, 0, 0, 32)
    MainContainer.BackgroundTransparency = 1
    MainContainer.Parent = parent

    local ArrowBtn = Instance.new("TextButton", MainContainer)
    ArrowBtn.Size = UDim2.new(0, 25, 1, 0)
    ArrowBtn.BackgroundTransparency = 1
    ArrowBtn.Text = "▶"
    ArrowBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
    ArrowBtn.TextSize = 14

    local ToggleBtn = Instance.new("TextButton", MainContainer)
    ToggleBtn.Size = UDim2.new(1, -30, 1, 0)
    ToggleBtn.Position = UDim2.new(0, 30, 0, 0)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    ToggleBtn.Text = text .. " (" .. tostring(Config[speedKey]) .. ") [OFF]"
    ToggleBtn.TextColor3 = Color3.fromRGB(160, 160, 160)
    ToggleBtn.TextSize = 13
    ToggleBtn.TextWrapped = true
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

    local SliderFrame = Instance.new("Frame", parent)
    SliderFrame.Size = UDim2.new(1, 0, 0, 25)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    SliderFrame.Visible = false
    Instance.new("UICorner", SliderFrame).CornerRadius = UDim.new(0, 6)

    local Bar = Instance.new("Frame", SliderFrame)
    Bar.Size = UDim2.new(1, -20, 0, 4)
    Bar.Position = UDim2.new(0, 10, 0, 10)
    Bar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)

    local Point = Instance.new("Frame", Bar)
    Point.Size = UDim2.new(0, 8, 0, 12)
    Point.Position = UDim2.new((Config[speedKey] - min) / (max - min), -4, 0.5, -6)
    Point.BackgroundColor3 = Color3.fromRGB(186, 85, 211)

    ArrowBtn.MouseButton1Click:Connect(function()
        SliderFrame.Visible = not SliderFrame.Visible
        ArrowBtn.Text = SliderFrame.Visible and "▼" or "▶"
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        saveSettings()
        ToggleBtn.Text = text .. " (" .. tostring(Config[speedKey]) .. ") " .. (Config[configKey] and "[ON]" or "[OFF]")
        ToggleBtn.TextColor3 = Config[configKey] and Color3.fromRGB(186, 85, 211) or Color3.fromRGB(160, 160, 160)
    end)

    local function updateSlider(input)
        local relX = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
        Point.Position = UDim2.new(relX, -4, 0.5, -6)
        local val = math.floor(min + (max - min) * relX)
        Config[speedKey] = val
        ToggleBtn.Text = text .. " (" .. tostring(val) .. ") " .. (Config[configKey] and "[ON]" or "[OFF]")
        saveSettings()
    end

    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateSlider(input)
            local moveCon
            moveCon = UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                    updateSlider(moveInput)
                end
            end)
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then moveCon:Disconnect() end end)
        end
    end)
end
-- ====================================================================
--  PART 8: INJECTING PLAYER TAB CHEATS
-- ====================================================================
createFeatureWithLeftSlider(pPlayer, "Speedhack", "SpeedValue", "Speedhack Speed", 16, 300)
createFeatureWithLeftSlider(pPlayer, "SpinBot", "SpinSpeed", "Spin Bot Rotation", 10, 150)
createFeatureWithLeftSlider(pPlayer, "FlyMode", "FlySpeedValue", "Fly Master Engine", 10, 300)

createRoundedToggle(pPlayer, "One Punch Fling (Touch Force)", function(v) Config.OnePunchFling = v end)
createRoundedToggle(pPlayer, "Noclip through Walls", function(v) Config.Noclip = v saveSettings() end)

createRoundedToggle(pPlayer, "Ghost God Mode (Ghost)", function(v) 
    Config.GodMode = v 
    if v and LocalPlayer.Character then
        local cam = workspace.CurrentCamera
        local oldCF = cam.CFrame
        local char = LocalPlayer.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
        LocalPlayer.CharacterAdded:Wait()
        task.wait(0.2)
        cam.CFrame = oldCF
    end
end)

createRoundedToggle(pPlayer, "Infinite Health (Loop)", function(v) Config.InfHealth = v end)
createRoundedToggle(pPlayer, "Anti-Die Teleport (Auto TP)", function(v) Config.AntiDie = v end)
-- ====================================================================
--  PART 9: GAME TAB ELEMENTS (TARGET CONTROLLER & SELECTION)
-- ====================================================================
local GameContainer = Instance.new("Frame")
GameContainer.Size = UDim2.new(1, 0, 0, 32)
GameContainer.BackgroundTransparency = 1
GameContainer.Parent = pGame

local TargetToggle = Instance.new("TextButton", GameContainer)
TargetToggle.Size = UDim2.new(1, -35, 1, 0)
TargetToggle.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
TargetToggle.Text = "Target [OFF]"
TargetToggle.TextColor3 = Color3.fromRGB(160, 160, 160)
TargetToggle.TextSize = 13
TargetToggle.TextWrapped = true
Instance.new("UICorner", TargetToggle).CornerRadius = UDim.new(0, 6)

local TargetArrow = Instance.new("TextButton", GameContainer)
TargetArrow.Size = UDim2.new(0, 30, 1, 0)
TargetArrow.Position = UDim2.new(1, -30, 0, 0)
TargetArrow.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
TargetArrow.Text = "▶"
TargetArrow.TextColor3 = Color3.fromRGB(186, 85, 211)
Instance.new("UICorner", TargetArrow).CornerRadius = UDim.new(0, 6)

local Dropdown = Instance.new("ScrollingFrame", GameContainer)
Dropdown.Size = UDim2.new(1, 0, 0, 90)
Dropdown.Position = UDim2.new(0, 0, 1, 5)
Dropdown.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
Dropdown.Visible = false
Dropdown.ZIndex = 5
Dropdown.CanvasSize = UDim2.new(0, 0, 0, 0)
Dropdown.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UICorner", Dropdown).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", Dropdown)

local function refreshDropdown()
    for _, child in pairs(Dropdown:GetChildren()) do 
        if child:IsA("TextButton") then child:Destroy() end 
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local PBtn = Instance.new("TextButton", Dropdown)
            PBtn.Size = UDim2.new(1, 0, 0, 25)
            PBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            PBtn.Text = p.Name
            PBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
            PBtn.TextSize = 12
            PBtn.ZIndex = 6
            PBtn.MouseButton1Click:Connect(function()
                Config.SelectedPlayer = p.Name
                TargetToggle.Text = "Target: " .. p.Name
                Dropdown.Visible = false
                TargetArrow.Text = "▶"
                saveSettings()
            end)
        end
    end
end

TargetArrow.MouseButton1Click:Connect(function()
    Dropdown.Visible = not Dropdown.Visible
    TargetArrow.Text = Dropdown.Visible and "▼" or "▶"
    if Dropdown.Visible then refreshDropdown() end
end)

TargetToggle.MouseButton1Click:Connect(function()
    if Config.SelectedPlayer == "" then return end
    Config.Target = not Config.Target
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if Config.Target then
        TargetToggle.Text = "Stuck to: " .. Config.SelectedPlayer
        TargetToggle.TextColor3 = Color3.fromRGB(186, 85, 211)
        if myHRP then SavedPositionBeforeTP = myHRP.CFrame end
    else
        TargetToggle.Text = "Target [OFF]"
        TargetToggle.TextColor3 = Color3.fromRGB(160, 160, 160)
        if SavedPositionBeforeTP and myHRP then
            myHRP.CFrame = SavedPositionBeforeTP
            SavedPositionBeforeTP = nil
        end
    end
end)
-- ====================================================================
--  PART 10: OTHER AND SETTINGS TABS (SERVER MATCHMAKING ENGINE)
-- ====================================================================
local RejoinBtn = Instance.new("TextButton", pOther)
RejoinBtn.Size = UDim2.new(1, 0, 0, 32)
RejoinBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
RejoinBtn.Text = "Server Rejoin"
RejoinBtn.TextColor3 = Color3.fromRGB(160, 160, 160)
RejoinBtn.TextSize = 13
Instance.new("UICorner", RejoinBtn).CornerRadius = UDim.new(0, 6)

local PrivateBtn = Instance.new("TextButton", pOther)
PrivateBtn.Size = UDim2.new(1, 0, 0, 32)
PrivateBtn.BackgroundColor3 = Color3.fromRGB(22, 14, 25)
PrivateBtn.BorderSizePixel = 1
PrivateBtn.BorderColor3 = Color3.fromRGB(186, 85, 211)
PrivateBtn.Text = "Private Server Matchmaking"
PrivateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PrivateBtn.Font = Enum.Font.SourceSansBold
PrivateBtn.TextSize = 13
Instance.new("UICorner", PrivateBtn).CornerRadius = UDim.new(0, 6)

RejoinBtn.MouseButton1Click:Connect(function()
    saveSettings()
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            TeleportService:Teleport(game.PlaceId, LocalPlayer, nil)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer, nil)
        end
    end)
end)

PrivateBtn.MouseButton1Click:Connect(function()
    PrivateBtn.Text = "Matching empty room..."
    PrivateBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
    saveSettings()
    
    local teleportSuccess = false
    local targetServerJobId = nil
    local currentMinPlayers = math.huge
    
    local successHttp, responseText = pcall(function()
        return game:HttpGet("https://roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50")
    end)
    
    if successHttp and responseText then
        local rawData = HttpService:JSONDecode(responseText)
        if rawData and rawData.data then
            for _, serverInstance in pairs(rawData.data) do
                if serverInstance.id ~= game.JobId and serverInstance.playing then
                    if serverInstance.playing < currentMinPlayers then
                        currentMinPlayers = serverInstance.playing
                        targetServerJobId = serverInstance.id
                    end
                end
            end
        end
    end
    
    if targetServerJobId then
        PrivateBtn.Text = "Isolating server... Teleporting!"
        task.wait(0.3)
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServerJobId, LocalPlayer, nil)
            teleportSuccess = true
        end)
    end
    
    if not teleportSuccess then
        PrivateBtn.Text = "Forcing pure instance..."
        task.wait(0.5)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer, nil)
        end)
    end
end)

local infoLabel = Instance.new("TextLabel", pSettings)
infoLabel.Size = UDim2.new(1, 0, 0, 30)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "All settings auto-save to JSON file"
infoLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
infoLabel.TextSize = 12
-- ====================================================================
--  PART 11: TICK THREAD, CFRAME FLY & ONE PUNCH FLING LAYER
-- ====================================================================
local flingVelocityObject = nil

RunService.RenderStepped:Connect(function()
    local Char = LocalPlayer.Character
    if not Char then return end
    local Hum = Char:FindFirstChildOfClass("Humanoid")
    local HRP = Char:FindFirstChild("HumanoidRootPart")
    if not Hum or not HRP then return end

    if Config.Speedhack then Hum.WalkSpeed = Config.SpeedValue else Hum.WalkSpeed = 16 end

    if Config.Noclip or Config.Target or Config.FlyMode or Config.OnePunchFling then
        for _, part in pairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    if Config.Target and Config.SelectedPlayer ~= "" then
        local victim = Players:FindFirstChild(Config.SelectedPlayer)
        if victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart") then
            HRP.CFrame = victim.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0.5, 2.2)
            HRP.Velocity = Vector3.new(0, 0, 0)
        else
            Config.Target = false
            if SavedPositionBeforeTP then HRP.CFrame = SavedPositionBeforeTP SavedPositionBeforeTP = nil end
        end
    end

    local AnimationScript = Char:FindFirstChild("Animate")
    if Config.FlyMode and not Config.Target then
        if AnimationScript then AnimationScript.Value = false end
        Hum.PlatformStand = true
        HRP.Velocity = Vector3.new(0, 0, 0)

        local currentCamera = workspace.CurrentCamera
        local currentMoveDirection = Hum.MoveDirection

        if currentMoveDirection.Magnitude > 0 then
            local lookVector = currentCamera.CFrame.LookVector
            local rightVector = currentCamera.CFrame.RightVector
            local finalVector = (lookVector * (currentMoveDirection.Z * -1)) + (rightVector * currentMoveDirection.X)
            if finalVector.Magnitude > 0 then finalVector = finalVector.Unit end
            HRP.CFrame = HRP.CFrame + (finalVector * (Config.FlySpeedValue * 0.016))
        end
    else
        if AnimationScript and AnimationScript.Value == false then AnimationScript.Value = true end
        if Hum.PlatformStand then Hum.PlatformStand = false end
    end

    if Config.OnePunchFling then
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= LocalPlayer and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local victimRoot = otherPlayer.Character.HumanoidRootPart
                local distanceBetween = (HRP.Position - victimRoot.Position).Magnitude
                
                if distanceBetween < 4 then
                    HRP.CFrame = victimRoot.CFrame * CFrame.new(0, 0, 0.1)
                    if not flingVelocityObject or flingVelocityObject.Parent ~= HRP then
                        if flingVelocityObject then flingVelocityObject:Destroy() end
                        flingVelocityObject = Instance.new("BodyAngularVelocity")
                        flingVelocityObject.Name = "NeonOnePunchFling"
                        flingVelocityObject.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                        flingVelocityObject.P = 9e9
                        flingVelocityObject.Parent = HRP
                    end
                    flingVelocityObject.AngularVelocity = Vector3.new(9e9, 9e9, 9e9)
                end
            end
        end
    else
        if flingVelocityObject then flingVelocityObject:Destroy() flingVelocityObject = nil end
    end

    if Config.InfHealth then Hum.Health = Hum.MaxHealth end
    if Config.AntiDie and Hum.Health > 0 and Hum.Health < 25 then
        local spawnLocation = workspace:FindFirstChildOfClass("SpawnLocation")
        if spawnLocation then HRP.CFrame = spawnLocation.CFrame + Vector3.new(0, 3, 0) else HRP.CFrame = CFrame.new(0, 50, 0) end
    end

    local spinObject = HRP:FindFirstChild("NeonSpinBot")
    if Config.SpinBot then
        if not spinObject then
            spinObject = Instance.new("AngularVelocity")
            spinObject.Name = "NeonSpinBot"
            spinObject.MaxTorque = math.huge
            spinObject.Attachment0 = HRP:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", HRP)
            spinObject.Parent = HRP
        end
        spinObject.AngularVelocity = Vector3.new(0, Config.SpinSpeed, 0)
    else
        if spinObject then spinObject:Destroy() end
    end
end)
