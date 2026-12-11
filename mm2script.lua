-- Load Rayfield Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Create the Main Window
local Window = Rayfield:CreateWindow({
    Name = "MM2 Invis & Farm",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "by AI Assistant",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==========================================
-- HELPER FUNCTIONS
-- ==========================================
local function getPlayerRole(player)
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    local role = "Innocent"
    
    local function checkItems(container)
        if not container then return false end
        for _, item in pairs(container:GetChildren()) do
            if item.Name == "Gun" or item.Name:find("Revolver") then return "Sheriff" end
            if item.Name == "Knife" then return "Murderer" end
        end
        return nil
    end
    
    local backRole = checkItems(backpack)
    local charRole = checkItems(char)
    
    if backRole then role = backRole
    elseif charRole then role = charRole end
    
    return role
end

local function getMurderer()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if getPlayerRole(p) == "Murderer" then
                return p
            end
        end
    end
    return nil
end

-- ==========================================
-- 1. INVISIBILITY TAB
-- ==========================================
local InvisTab = Window:CreateTab("Invisibility", 4483362458)
local InvisSection = InvisTab:CreateSection("Server-Sided Invis")

local invisEnabled = false
local isR15 = true
local invisChair = nil
local savedPos = nil
local isProcessing = false

local function setTransparency(character, transparency)
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("Decal") then
            part.Transparency = transparency
        end
    end
end

local function toggleInvisibility()
    local char = LocalPlayer.Character
    if not char or isProcessing then return end
    
    isProcessing = true
    
    if not invisEnabled then
        invisEnabled = true
        savedPos = char.HumanoidRootPart.CFrame
        task.wait(0.1)
        
        char:MoveTo(Vector3.new(-25.95, 84, 3537.55))
        task.wait(0.15)
        
        invisChair = Instance.new("Seat", Workspace)
        invisChair.Anchored = false
        invisChair.CanCollide = false
        invisChair.Name = "invischair"
        invisChair.Transparency = 1
        invisChair.Position = Vector3.new(-25.95, 84, 3537.55)
        
        local torso = isR15 and char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        
        if torso then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.Sit = true end
            
            local weld = Instance.new("Weld", invisChair)
            weld.Part0 = invisChair
            weld.Part1 = torso
            
            task.wait(0.5)
            
            invisChair.CFrame = savedPos
            setTransparency(char, 0.5)
            
            StarterGui:SetCore("SendNotification", {
                Title = "Invis (on)",
                Duration = 3,
                Text = "STATUS: Server-sided"
            })
        else
            invisChair:Destroy()
            invisChair = nil
            char:MoveTo(savedPos.Position)
            invisEnabled = false
            Rayfield:Notify({Title = "Error", Content = "Could not find Torso!", Duration = 4})
        end
    else
        invisEnabled = false
        if invisChair then invisChair:Destroy(); invisChair = nil end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Sit = false end
        
        setTransparency(char, 0)
        
        StarterGui:SetCore("SendNotification", {
            Title = "Invis (off)",
            Duration = 3,
            Text = "STATUS: Visible"
        })
    end
    isProcessing = false
end

InvisTab:CreateDropdown({
    Name = "Rig Type",
    Options = {"R15", "R6"},
    CurrentOption = {"R15"},
    Flag = "RigType",
    Callback = function(option) isR15 = (option == "R15") end
})

InvisTab:CreateToggle({
    Name = "Enable Invisibility",
    CurrentValue = false,
    Flag = "InvisToggle",
    Callback = function(state)
        if state ~= invisEnabled then toggleInvisibility() end
    end
})

-- ==========================================
-- 2. MOVEMENT TAB
-- ==========================================
local MoveTab = Window:CreateTab("Movement", 4483362458)
local MoveSection = MoveTab:CreateSection("Player Modifications")

local noclipEnabled = false
local noclipConn = nil
local infJumpConn = nil
local speedLoop = nil

MoveTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "NoclipToggle",
    Callback = function(state)
        noclipEnabled = state
        if state then
            noclipConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in pairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        else
            if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJumpToggle",
    Callback = function(state)
        if state then
            infJumpConn = UserInputService.JumpRequest:Connect(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end)
        else
            if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
        end
    end
})

MoveTab:CreateSlider({
    Name = "Walk Speed (Max 21)",
    Range = {16, 21},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "SpeedSlider",
    Callback = function(value)
        if speedLoop then speedLoop:Disconnect() end
        speedLoop = RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = value end
        end)
    end
})

-- ==========================================
-- 3. ROLE ESP TAB
-- ==========================================
local ESPTab = Window:CreateTab("ESP & Farm", 4483362458)
local ESPSection = ESPTab:CreateSection("Player Visuals")

local espEnabled = false
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    
    local function setupCharacter(char)
        task.wait(0.5)
        local anchor = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        if not anchor then return end
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "MM2_ESP"
        billboard.Adornee = anchor
        billboard.Size = UDim2.new(0, 200, 0, 60)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = anchor
        
        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "Info"
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextStrokeTransparency = 0
        textLabel.Font = Enum.Font.SourceSansBold
        textLabel.TextSize = 14
        textLabel.Text = player.Name .. "\n[Innocent]"
        textLabel.Parent = billboard
        
        local highlight = Instance.new("Highlight")
        highlight.Name = "MM2_Highlight"
        highlight.Adornee = char
        highlight.FillColor = Color3.fromRGB(0, 255, 0)
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0
        highlight.Parent = char
        
        espObjects[player] = {highlight = highlight, billboard = billboard}
    end
    
    if player.Character then setupCharacter(player.Character) end
    player.CharacterAdded:Connect(setupCharacter)
end

local function clearESP()
    for _, data in pairs(espObjects) do
        if data.highlight then data.highlight:Destroy() end
        if data.billboard then data.billboard:Destroy() end
    end
    espObjects = {}
end

ESPTab:CreateToggle({
    Name = "Enable Role ESP",
    CurrentValue = false,
    Flag = "ESPToggle",
    Callback = function(state)
        espEnabled = state
        if state then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then createESP(p) end
            end
            Players.PlayerAdded:Connect(function(p)
                if espEnabled then createESP(p) end
            end)
        else
            clearESP()
        end
    end
})

-- ==========================================
-- 4. TELEPORT TAB
-- ==========================================
local TPTab = Window:CreateTab("Teleport", 4483362458)
local TPSection = TPTab:CreateSection("Player Teleporting")

local teleportTargetName = ""

TPTab:CreateInput({
    Name = "Target Username",
    PlaceholderText = "Type player name here...",
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        teleportTargetName = text
    end
})

TPTab:CreateButton({
    Name = "Teleport to Username",
    Callback = function()
        local target = Players:FindFirstChild(teleportTargetName)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            Rayfield:Notify({Title = "Teleported", Content = "Moved to " .. target.Name, Duration = 3})
        else
            Rayfield:Notify({Title = "Error", Content = "Player not found or typing invalid name.", Duration = 3})
        end
    end
})

TPTab:CreateButton({
    Name = "Teleport to Murderer",
    Callback = function()
        local murderer = getMurderer()
        if murderer then
            LocalPlayer.Character.HumanoidRootPart.CFrame = murderer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            Rayfield:Notify({Title = "Teleported", Content = "Moved to Murderer", Duration = 3})
        else
            Rayfield:Notify({Title = "Error", Content = "Murderer not found.", Duration = 3})
        end
    end
})

TPTab:CreateButton({
    Name = "Teleport to Sheriff",
    Callback = function()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                if getPlayerRole(p) == "Sheriff" then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                    Rayfield:Notify({Title = "Teleported", Content = "Moved to Sheriff", Duration = 3})
                    return
                end
            end
        end
        Rayfield:Notify({Title = "Error", Content = "Sheriff not found.", Duration = 3})
    end
})

TPTab:CreateButton({
    Name = "Teleport to Lobby",
    Callback = function()
        local regularLobby = Workspace:FindFirstChild("RegularLobby")
        local targetPart = nil
        
        if regularLobby then
            local cutsceneParts = regularLobby:FindFirstChild("CutsceneParts")
            if cutsceneParts then
                targetPart = cutsceneParts:FindFirstChild("MainLobby")
            end
            
            if not targetPart then
                targetPart = regularLobby:FindFirstChild("MainLobby")
            end
        end
        
        if targetPart then
            LocalPlayer.Character.HumanoidRootPart.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
            Rayfield:Notify({Title = "Teleported", Content = "Moved to MainLobby", Duration = 3})
        else
            local spawnLoc = Workspace:FindFirstChildOfClass("SpawnLocation")
            if spawnLoc then
                LocalPlayer.Character.HumanoidRootPart.CFrame = spawnLoc.CFrame + Vector3.new(0, 5, 0)
                Rayfield:Notify({Title = "Warning", Content = "MainLobby part not found. Used SpawnLocation.", Duration = 3})
            else
                LocalPlayer.Character:MoveTo(Vector3.new(0, 0, 0))
                Rayfield:Notify({Title = "Error", Content = "Lobby not found. Used fallback.", Duration = 3})
            end
        end
    end
})

-- ==========================================
-- 5. ROUND NOTIFIER (CHAT)
-- ==========================================
local NotifSection = ESPTab:CreateSection("Round Notifier")

local roundNotifierEnabled = false
local lastMurderer = ""
local lastSheriff = ""

ESPTab:CreateToggle({
    Name = "Enable Round Notifier",
    CurrentValue = false,
    Flag = "RoundNotifierToggle",
    Callback = function(state)
        roundNotifierEnabled = state
        if state then
            Rayfield:Notify({Title = "Notifier ON", Content = "Will announce roles in chat.", Duration = 3})
        end
    end
})

RunService.Heartbeat:Connect(function()
    if not roundNotifierEnabled then return end
    
    local currentMurderer = ""
    local currentSheriff = ""
    
    for _, p in pairs(Players:GetPlayers()) do
        local role = getPlayerRole(p)
        if role == "Murderer" then currentMurderer = p.Name end
        if role == "Sheriff" then currentSheriff = p.Name end
    end
    
    if (currentMurderer ~= "" and currentSheriff ~= "") and (currentMurderer ~= lastMurderer or currentSheriff ~= lastSheriff) then
        lastMurderer = currentMurderer
        lastSheriff = currentSheriff
        
        local msg = "murderer is " .. currentMurderer .. " sheriff is " .. currentSheriff
        local chatEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if chatEvent then
            chatEvent.SayMessageRequest:FireServer(msg, "All")
        end
    end
    
    if currentMurderer == "" and currentSheriff == "" then
        lastMurderer = ""
        lastSheriff = ""
    end
end)

-- ==========================================
-- 6. COIN FARM & GUNDROP TAB (NO REPEAT & VISIBILITY CHECK)
-- ==========================================
local FarmSection = ESPTab:CreateSection("Auto Farm")

local coinFarmEnabled = false
local isFarmingCoin = false
local lastTargetCoin = nil

local function findBestCoin()
    local searchFolder = Workspace:FindFirstChild("CoinContainer") or Workspace
    local validCoins = {}
    
    -- Gather all valid, visible coins
    for _, obj in pairs(searchFolder:GetDescendants()) do
        if obj.Name == "MainCoin" and obj:IsA("BasePart") and obj.Parent and obj.Transparency < 1 then
            -- Only add if it's NOT the last coin we targeted
            if obj ~= lastTargetCoin then
                table.insert(validCoins, obj)
            end
        end
    end
    
    -- If no new coins are available
    if #validCoins == 0 then
        return nil
    end
    
    -- Check if LocalPlayer is the Murderer
    if getPlayerRole(LocalPlayer) == "Murderer" then
        return validCoins[1]
    else
        -- Not the murderer, find furthest from the murderer
        local murderer = getMurderer()
        local murdererPos = murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart") and murderer.Character.HumanoidRootPart.Position
        local bestCoin = nil
        local maxDist = -1
        
        for _, obj in pairs(validCoins) do
            if murdererPos then
                local dist = (obj.Position - murdererPos).Magnitude
                if dist > maxDist then
                    maxDist = dist
                    bestCoin = obj
                end
            else
                return obj
            end
        end
        return bestCoin
    end
end

local function farmLoop()
    while coinFarmEnabled do
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        
        if root then
            local safeCoin = findBestCoin()
            
            if safeCoin then
                lastTargetCoin = safeCoin -- Record this so we don't go to it again
                isFarmingCoin = true
                local coinPos = safeCoin.Position
                local underMapPos = CFrame.new(coinPos.X, coinPos.Y - 30, coinPos.Z)
                
                -- Fly 30 studs down
                local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Linear)
                local tween1 = TweenService:Create(root, tweenInfo, {CFrame = underMapPos})
                tween1:Play()
                tween1.Completed:Wait()
                
                if not coinFarmEnabled then break end
                
                -- FREEZE (Anchor) for 2 seconds
                root.Anchored = true
                task.wait(2)
                root.Anchored = false
                
                if not coinFarmEnabled then break end
                
                -- CHECK IF COIN STILL EXISTS/VISIBLE (Someone might have collected it)
                if safeCoin and safeCoin.Parent and safeCoin.Transparency < 1 then
                    -- Go up to get it (Offset by 1.5 studs so the Torso goes inside the coin)
                    local torsoPos = CFrame.new(safeCoin.Position - Vector3.new(0, 1.5, 0))
                    local tween2 = TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {CFrame = torsoPos})
                    tween2:Play()
                    tween2.Completed:Wait()
                    
                    task.wait(0.2)
                    
                    -- Go back down
                    local tween3 = TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {CFrame = underMapPos})
                    tween3:Play()
                    tween3.Completed:Wait()
                else
                    -- Coin was taken while we were waiting, skip going up and find a new one
                    task.wait(0.5)
                end
            else
                -- No new safe coins found, freeze 50 studs under map
                isFarmingCoin = false
                if not root.Anchored then
                    local freezePos = CFrame.new(root.Position.X, root.Position.Y - 50, root.Position.Z)
                    root.CFrame = freezePos
                    root.Anchored = true
                end
                task.wait(1)
            end
        else
            task.wait(1)
        end
    end
end

ESPTab:CreateToggle({
    Name = "Enable Coin Farm (Safe & Frozen)",
    CurrentValue = false,
    Flag = "CoinFarmToggle",
    Callback = function(state)
        coinFarmEnabled = state
        if state then
            lastTargetCoin = nil
            Rayfield:Notify({Title = "Coin Farm ON", Content = "Farming furthest coins...", Duration = 3})
            task.spawn(farmLoop)
        else
            isFarmingCoin = false
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then root.Anchored = false end
            Rayfield:Notify({Title = "Coin Farm OFF", Content = "Stopped.", Duration = 3})
        end
    end
})

local GunESPSection = ESPTab:CreateSection("GunDrop ESP & Steal")

local gunEspEnabled = false
local autoStealEnabled = false
local gunEspObjects = {}

local function applyGunESP(part)
    if not part or not part:IsA("BasePart") then return end
    if gunEspObjects[part] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "GunDrop_Highlight"
    highlight.Adornee = part
    highlight.FillColor = Color3.fromRGB(255, 255, 0)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(255, 255, 0)
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = part
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "GunDrop_Billboard"
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 14
    textLabel.Text = "GunDrop"
    textLabel.Parent = billboard
    
    gunEspObjects[part] = {highlight = highlight, billboard = billboard}
end

local function autoStealGun(gunPart)
    if not autoStealEnabled then return end
    
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local originalPos = root.CFrame
    local gunPos = gunPart.Position
    local underGunPos = CFrame.new(gunPos.X, gunPos.Y - 5, gunPos.Z)
    
    task.spawn(function()
        local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)
        
        local tween = TweenService:Create(root, tweenInfo, {CFrame = underGunPos})
        tween:Play()
        tween.Completed:Wait()
        
        local tween2 = TweenService:Create(root, TweenInfo.new(0.3, Enum.EasingStyle.Linear), {CFrame = CFrame.new(gunPos)})
        tween2:Play()
        tween2.Completed:Wait()
        
        local tween3 = TweenService:Create(root, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {CFrame = underGunPos})
        tween3:Play()
        tween3.Completed:Wait()
        
        local tween4 = TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {CFrame = originalPos})
        tween4:Play()
        tween4.Completed:Wait()
    end)
end

Workspace.DescendantAdded:Connect(function(obj)
    if not gunEspEnabled then return end
    if obj:IsA("BasePart") then
        if string.find(string.lower(obj.Name), "gundrop") or string.find(string.lower(obj.Name), "droppedgun") then
            applyGunESP(obj)
            if autoStealEnabled then autoStealGun(obj) end
        end
    end
end)

ESPTab:CreateToggle({
    Name = "Enable GunDrop ESP",
    CurrentValue = false,
    Flag = "GunDropToggle",
    Callback = function(state)
        gunEspEnabled = state
        if state then
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "gundrop") or string.find(string.lower(obj.Name), "droppedgun")) then
                    applyGunESP(obj)
                end
            end
        else
            for part, data in pairs(gunEspObjects) do
                if data.highlight then data.highlight:Destroy() end
                if data.billboard then data.billboard:Destroy() end
            end
            gunEspObjects = {}
        end
    end
})

ESPTab:CreateToggle({
    Name = "Enable Auto Steal GunDrop",
    CurrentValue = false,
    Flag = "AutoStealToggle",
    Callback = function(state)
        autoStealEnabled = state
        if state then
            Rayfield:Notify({Title = "Auto Steal ON", Content = "Waiting for GunDrop...", Duration = 3})
        end
    end
})

-- ==========================================
-- UPDATE LOOPS
-- ==========================================
RunService.Heartbeat:Connect(function()
    if not gunEspEnabled then return end
    for part, data in pairs(gunEspObjects) do
        if not part or not part.Parent then
            if data.highlight then data.highlight:Destroy() end
            if data.billboard then data.billboard:Destroy() end
            gunEspObjects[part] = nil
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not espEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local myAnchor = char:FindFirstChild("HumanoidRootPart")
    if not myAnchor then return end
    local myPos = myAnchor.Position
    
    for player, data in pairs(espObjects) do
        local targetChar = player.Character
        if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
            local targetPos = targetChar.HumanoidRootPart.Position
            local dist = math.floor((myPos - targetPos).Magnitude)
            
            local role = getPlayerRole(player)
            
            local espColor = Color3.fromRGB(0, 255, 0)
            if role == "Murderer" then espColor = Color3.fromRGB(255, 0, 0)
            elseif role == "Sheriff" then espColor = Color3.fromRGB(0, 150, 255)
            end
            
            if data.highlight then
                data.highlight.FillColor = espColor
                data.highlight.OutlineColor = espColor
            end
            
            if data.billboard then
                local label = data.billboard:FindFirstChild("Info")
                if label then 
                    label.TextColor3 = espColor
                    label.Text = player.Name .. "\n[" .. role .. "] (" .. dist .. " studs)"
                end
            end
        else
            if data.highlight then data.highlight:Destroy() end
            if data.billboard then data.billboard:Destroy() end
            espObjects[player] = nil
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    if invisEnabled then
        invisEnabled = false
        if invisChair then invisChair:Destroy(); invisChair = nil end
    end
end)

Rayfield:Notify({
    Title = "MM2 Loaded",
    Content = "Teleport, Invis, ESP, Farm, and Notifier are ready.",
    Duration = 5
})