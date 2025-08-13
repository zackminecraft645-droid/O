local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local X = {}
X.Name = "X"
X.Version = "1.0"
X.Script = script
X.d = {
noclip = false,
expandOthers = false,
speedBoost = false,
fullbright = false,
policeHitboxEnabled = false,
civilianHitboxEnabled = false,
aimlockOthers = false,
aimlockPolice = false,
aimlockCivilians = false,
teleportEnabled = false,
espEnabled = false,
espBoxes = true,
espNames = true,
espHealth = true,
espDistance = true,
silentAimEnabled = false,
otherHitboxSize = 5,
policeHitboxSize = 5,
civilianHitboxSize = 5,
aimlockSensitivity = 0.02,
aimlockStickiness = 100,
customSpeed = 16,
scriptRunning = true,
teleportMenuVisible = false,
lastAimlockCheck = 0,
aimlockCheckInterval = 0.1,
lastHitboxUpdate = 0,
hitboxUpdateInterval = 0.2,
currentAimlockTarget = nil
}
X.e = {
Players = {},
Police = {},
Civilians = {}
}
X.f = {}
X.a = {}
function X.a:_i()
self:_upl()
self:_unl()
X.f.PlayerAdded = Players.PlayerAdded:Connect(function(p) self:_opa(p) end)
X.f.PlayerRemoving = Players.PlayerRemoving:Connect(function(p) self:_opr(p) end)
X.f.Stepped = RunService.Stepped:Connect(function() self:_s() end)
X.f.RenderStepped = RunService.RenderStepped:Connect(function() self:_r() end)
X.f.InputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessed)
if not gameProcessed then
X.b:_sa(input)
end
end)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player then
self:_opa(p)
end
end
end
function X.a:_upl()
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player then
X.e.Players[p] = p.Character
end
end
end
function X.a:_unl()
table.clear(X.e.Police)
table.clear(X.e.Civilians)
for _, entity in ipairs(workspace:GetDescendants()) do
if entity:IsA("Model") and entity:FindFirstChild("Humanoid") and entity:FindFirstChild("Head") then
local name = entity.Name:lower()
if name:find("police") then
table.insert(X.e.Police, entity)
elseif name:find("civilian") then
table.insert(X.e.Civilians, entity)
end
end
end
end
function X.a:_opa(p)
X.e.Players[p] = p.Character
p.CharacterAdded:Connect(function(char)
X.e.Players[p] = char
end)
end
function X.a:_opr(p)
X.e.Players[p] = nil
end
function X.a:_s()
if not X.d.scriptRunning then return end
X.b:_nc()
end
function X.a:_r()
if not X.d.scriptRunning then return end
local currentTime = tick()
if currentTime - X.d.lastHitboxUpdate >= X.d.hitboxUpdateInterval then
X.d.lastHitboxUpdate = currentTime
X.b:_uh()
end
if X.d.speedBoost then
X.b:_sp()
end
if currentTime - X.d.lastAimlockCheck >= X.d.aimlockCheckInterval then
X.d.lastAimlockCheck = currentTime
if X.d.aimlockOthers or X.d.aimlockPolice or X.d.aimlockCivilians then
X.b:_aat()
else
X.d.currentAimlockTarget = nil
end
end
X.b._esp:_ua()
end
function X.a:_sd()
X.d.scriptRunning = false
for _, connection in pairs(X.f) do
connection:Disconnect()
end
X.c:_d()
if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
player.Character:FindFirstChildOfClass("Humanoid").PlatformStand = false
end
X.b:_tf(false)
X.Script:Destroy()
end
X.b = {}
function X.b:_nc()
if not player.Character or not player.Character:FindFirstChildOfClass("Humanoid") then return end
local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
if X.d.noclip then
humanoid.PlatformStand = true
else
humanoid.PlatformStand = false
end
end
function X.b:_sp()
if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = X.d.customSpeed
end
end
function X.b:_uh()
if X.d.expandOthers then
for _, char in pairs(X.e.Players) do
if char and char:FindFirstChild("HumanoidRootPart") then
local root = char.HumanoidRootPart
root.Size = Vector3.new(X.d.otherHitboxSize, X.d.otherHitboxSize, X.d.otherHitboxSize)
root.Transparency = 0.7
root.BrickColor = BrickColor.new("Bright red")
end
end
end
if X.d.policeHitboxEnabled then
for _, npc in ipairs(X.e.Police) do
if npc and npc:FindFirstChild("HumanoidRootPart") then
local root = npc.HumanoidRootPart
root.Size = Vector3.new(X.d.policeHitboxSize, X.d.policeHitboxSize, X.d.policeHitboxSize)
root.Transparency = 0.7
root.BrickColor = BrickColor.new("Bright blue")
end
end
end
if X.d.civilianHitboxEnabled then
for _, npc in ipairs(X.e.Civilians) do
if npc and npc:FindFirstChild("HumanoidRootPart") then
local root = npc.HumanoidRootPart
root.Size = Vector3.new(X.d.civilianHitboxSize, X.d.civilianHitboxSize, X.d.civilianHitboxSize)
root.Transparency = 0.7
root.BrickColor = BrickColor.new("Bright yellow")
end
end
end
end
function X.b:_tf(state)
if state then
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.FogEnd = 100000
Lighting.GlobalShadows = false
Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
else
Lighting.Brightness = 1
Lighting.ClockTime = 12
Lighting.FogEnd = 100000
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
end
end
function X.b:_gct(targetType)
local closestDistance = math.huge
local closestTarget = nil
local targets = {}
if targetType == "others" then
for _, char in pairs(X.e.Players) do
if char and char:FindFirstChild("Head") and char:FindFirstChildOfClass("Humanoid").Health > 0 then
table.insert(targets, char.Head)
end
end
elseif targetType == "police" then
for _, npc in ipairs(X.e.Police) do
if npc and npc:FindFirstChild("Head") and npc:FindFirstChildOfClass("Humanoid").Health > 0 then
table.insert(targets, npc.Head)
end
end
elseif targetType == "civilians" then
for _, npc in ipairs(X.e.Civilians) do
if npc and npc:FindFirstChild("Head") and npc:FindFirstChildOfClass("Humanoid").Health > 0 then
table.insert(targets, npc.Head)
end
end
end
for _, target in ipairs(targets) do
local distance = (Camera.CFrame.Position - target.Position).Magnitude
if distance < closestDistance then
closestDistance = distance
closestTarget = target
end
end
return closestTarget
end
function X.b:_itv(target)
if not target then return false end
local rayOrigin = Camera.CFrame.Position
local rayDirection = (target.Position - rayOrigin).Unit * math.min((target.Position - rayOrigin).Magnitude, 500)
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams.FilterDescendantsInstances = {player.Character}
local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
if not raycastResult then return true end
local hitDistance = (raycastResult.Position - rayOrigin).Magnitude
local targetDistance = (target.Position - rayOrigin).Magnitude
return hitDistance >= (targetDistance - 5)
end
function X.b:_aat()
local newTarget = nil
if X.d.aimlockOthers then
newTarget = self:_gct("others")
elseif X.d.aimlockPolice then
newTarget = self:_gct("police")
elseif X.d.aimlockCivilians then
newTarget = self:_gct("civilians")
end
if X.d.currentAimlockTarget and newTarget then
local _, onScreen = Camera:WorldToViewportPoint(X.d.currentAimlockTarget.Position)
if onScreen and self:_itv(X.d.currentAimlockTarget) then
local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
local targetPos, _ = Camera:WorldToViewportPoint(X.d.currentAimlockTarget.Position)
local currentDistance = (Vector2.new(targetPos.X, targetPos.Y) - screenCenter).Magnitude
if currentDistance < X.d.aimlockStickiness then
newTarget = X.d.currentAimlockTarget
end
end
end
X.d.currentAimlockTarget = newTarget
if X.d.currentAimlockTarget then
local target = X.d.currentAimlockTarget
local _, onScreen = Camera:WorldToViewportPoint(target.Position)
if onScreen and self:_itv(target) then
local humanoid = target.Parent:FindFirstChildOfClass("Humanoid")
if humanoid and humanoid.Health > 0 then
local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, X.d.aimlockSensitivity)
else
X.d.currentAimlockTarget = nil
end
else
X.d.currentAimlockTarget = nil
end
end
end
function X.b:_sa(input)
if not X.d.silentAimEnabled then return end
if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local target = X.d.currentAimlockTarget
if target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid").Health > 0 then
local originalCFrame = Camera.CFrame
Camera.CFrame = CFrame.lookAt(originalCFrame.Position, target.Position)
wait()
Camera.CFrame = originalCFrame
end
end
X.b._esp = {}
X.b._esp.trackedPlayers = {}
function X.b._esp:_c(character)
if not character or self.trackedPlayers[character] then return end
local espData = {}
local humanoid = character:FindFirstChildOfClass("Humanoid")
if not humanoid then return end
local billboard = Instance.new("BillboardGui")
billboard.Name = "ESP_Billboard"
billboard.Size = UDim2.new(0, 200, 0, 100)
billboard.Adornee = character:FindFirstChild("Head")
billboard.AlwaysOnTop = true
billboard.ResetOnSpawn = false
billboard.Parent = character
local box = Instance.new("Frame")
box.Name = "Box"
box.Size = UDim2.new(1, 0, 1, 0)
box.BackgroundTransparency = 1
box.BorderSizePixel = 2
box.BorderColor3 = Color3.fromRGB(255, 0, 0)
box.Parent = billboard
local nameLabel = Instance.new("TextLabel")
nameLabel.Name = "NameLabel"
nameLabel.Size = UDim2.new(1, 0, 0.2, 0)
nameLabel.Position = UDim2.new(0, 0, -0.3, 0)
nameLabel.BackgroundTransparency = 1
nameLabel.TextColor3 = Color3.new(1, 1, 1)
nameLabel.TextScaled = true
nameLabel.Font = Enum.Font.SourceSansBold
nameLabel.Text = character.Parent.Name
nameLabel.Parent = billboard
local healthBar = Instance.new("Frame")
healthBar.Name = "HealthBar"
healthBar.Size = UDim2.new(1, 0, 0.1, 0)
healthBar.Position = UDim2.new(0, 0, 1.1, 0)
healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
healthBar.BorderSizePixel = 0
healthBar.Parent = billboard
local healthBarBg = Instance.new("Frame")
healthBarBg.Name = "HealthBarBg"
healthBarBg.Size = UDim2.new(1, 0, 0.1, 0)
healthBarBg.Position = UDim2.new(0, 0, 1.1, 0)
healthBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
healthBarBg.BackgroundTransparency = 0.5
healthBarBg.ZIndex = -1
healthBarBg.Parent = healthBar
local distanceLabel = Instance.new("TextLabel")
distanceLabel.Name = "DistanceLabel"
distanceLabel.Size = UDim2.new(1, 0, 0.2, 0)
distanceLabel.Position = UDim2.new(0, 0, 1.3, 0)
distanceLabel.BackgroundTransparency = 1
distanceLabel.TextColor3 = Color3.new(1, 1, 1)
distanceLabel.TextScaled = true
distanceLabel.Font = Enum.Font.SourceSans
distanceLabel.Parent = billboard
espData.billboard = billboard
espData.box = box
espData.nameLabel = nameLabel
espData.healthBar = healthBar
espData.distanceLabel = distanceLabel
espData.humanoid = humanoid
self.trackedPlayers[character] = espData
end
function X.b._esp:_d(character)
if self.trackedPlayers[character] then
self.trackedPlayers[character].billboard:Destroy()
self.trackedPlayers[character] = nil
end
end
function X.b._esp:_ua()
if not X.d.espEnabled then
for char, _ in pairs(self.trackedPlayers) do
self:_d(char)
end
return
end
local localPlayerChar = player.Character
if not localPlayerChar then return end
for p, char in pairs(X.e.Players) do
if char and char:FindFirstChild("Head") and char:FindFirstChildOfClass("Humanoid").Health > 0 then
if not self.trackedPlayers[char] then
self:_c(char)
end
local espData = self.trackedPlayers[char]
if espData then
espData.box.Visible = X.d.espBoxes
espData.nameLabel.Visible = X.d.espNames
espData.healthBar.Visible = X.d.espHealth
espData.distanceLabel.Visible = X.d.espDistance
local healthPercent = espData.humanoid.Health / espData.humanoid.MaxHealth
espData.healthBar.Size = UDim2.new(healthPercent, 0, 0.1, 0)
local distance = (localPlayerChar.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
espData.distanceLabel.Text = string.format("%.1fm", distance)
end
else
if self.trackedPlayers[char] then
self:_d(char)
end
end
end
end
X.c = {}
X.c.Elements = {}
function X.c:_c()
    local function rn()
        local l = math.random(10, 20)
        local s = ""
        for i = 1, l do
            s = s .. string.char(math.random(97, 122))
        end
        return s
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = rn()
    ScreenGui.ResetOnSpawn = false
    self.Elements.ScreenGui = ScreenGui

    local MenuFrame = Instance.new("Frame")
    MenuFrame.Name = rn()
    MenuFrame.Size = UDim2.new(0, 800, 0, 400)
    MenuFrame.Position = UDim2.new(0.5, -400, 0.3, 0)
    MenuFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    MenuFrame.BorderSizePixel = 2
    MenuFrame.BorderColor3 = Color3.fromRGB(100, 100, 100)
    MenuFrame.Visible = true
    MenuFrame.Parent = ScreenGui
    self.Elements.MenuFrame = MenuFrame

    self:_cb()
    self:_ctb()
    self:_ctm()

    local success, err = pcall(function()
        ScreenGui.Parent = game:GetService("CoreGui")
    end)
    if not success then
        ScreenGui.Parent = player:WaitForChild("PlayerGui")
    end
end
function X.c:_cb()
local function makeButton(text, posX, posY, parent)
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(0, posX, 0, posY)
btn.Text = text
btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
btn.TextColor3 = Color3.new(1, 1, 1)
btn.BorderSizePixel = 1
btn.BorderColor3 = Color3.fromRGB(80, 80, 80)
btn.Parent = parent
return btn
end
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30); CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.Text = "X"; CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.Parent = self.Elements.MenuFrame
CloseButton.MouseButton1Click:Connect(function() X.a:_sd() end)
local NoclipButton = makeButton(string.char(78, 111, 99, 108, 105, 112, 58, 32, 79, 70, 70), 10, 40, self.Elements.MenuFrame)
NoclipButton.MouseButton1Click:Connect(function()
X.d.noclip = not X.d.noclip
NoclipButton.Text = X.d.noclip and string.char(78, 111, 99, 108, 105, 112, 58, 32, 79, 78) or string.char(78, 111, 99, 108, 105, 112, 58, 32, 79, 70, 70)
end)
local ExpandOthersButton = makeButton("Expand Others: OFF", 170, 40, self.Elements.MenuFrame)
ExpandOthersButton.MouseButton1Click:Connect(function()
X.d.expandOthers = not X.d.expandOthers
ExpandOthersButton.Text = X.d.expandOthers and "Expand Others: ON" or "Expand Others: OFF"
end)
local SpeedButton = makeButton("Speed: OFF", 330, 40, self.Elements.MenuFrame)
SpeedButton.MouseButton1Click:Connect(function()
X.d.speedBoost = not X.d.speedBoost
SpeedButton.Text = X.d.speedBoost and "Speed: ON" or "Speed: OFF"
if not X.d.speedBoost and player.Character then
player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
end
end)
local PoliceHitboxButton = makeButton("Police Hitbox: OFF", 490, 40, self.Elements.MenuFrame)
PoliceHitboxButton.MouseButton1Click:Connect(function()
X.d.policeHitboxEnabled = not X.d.policeHitboxEnabled
PoliceHitboxButton.Text = X.d.policeHitboxEnabled and "Police Hitbox: ON" or "Police Hitbox: OFF"
end)
local CivilianHitboxButton = makeButton("Civilian Hitbox: OFF", 650, 40, self.Elements.MenuFrame)
CivilianHitboxButton.MouseButton1Click:Connect(function()
X.d.civilianHitboxEnabled = not X.d.civilianHitboxEnabled
CivilianHitboxButton.Text = X.d.civilianHitboxEnabled and "Civilian Hitbox: ON" or "Civilian Hitbox: OFF"
end)
local AimlockOthersButton = makeButton("Aimlock Others: OFF", 10, 100, self.Elements.MenuFrame)
local AimlockPoliceButton = makeButton("Aimlock Police: OFF", 170, 100, self.Elements.MenuFrame)
local AimlockCiviliansButton = makeButton("Aimlock Civilians: OFF", 330, 100, self.Elements.MenuFrame)
AimlockOthersButton.MouseButton1Click:Connect(function()
X.d.aimlockOthers = not X.d.aimlockOthers
if X.d.aimlockOthers then
X.d.aimlockPolice = false
X.d.aimlockCivilians = false
AimlockPoliceButton.Text = "Aimlock Police: OFF"
AimlockCiviliansButton.Text = "Aimlock Civilians: OFF"
end
AimlockOthersButton.Text = X.d.aimlockOthers and "Aimlock Others: ON" or "Aimlock Others: OFF"
end)
AimlockPoliceButton.MouseButton1Click:Connect(function()
X.d.aimlockPolice = not X.d.aimlockPolice
if X.d.aimlockPolice then
X.d.aimlockOthers = false
X.d.aimlockCivilians = false
AimlockOthersButton.Text = "Aimlock Others: OFF"
AimlockCiviliansButton.Text = "Aimlock Civilians: OFF"
end
AimlockPoliceButton.Text = X.d.aimlockPolice and "Aimlock Police: ON" or "Aimlock Police: OFF"
end)
AimlockCiviliansButton.MouseButton1Click:Connect(function()
X.d.aimlockCivilians = not X.d.aimlockCivilians
if X.d.aimlockCivilians then
X.d.aimlockOthers = false
X.d.aimlockPolice = false
AimlockOthersButton.Text = "Aimlock Others: OFF"
AimlockPoliceButton.Text = "Aimlock Police: OFF"
end
AimlockCiviliansButton.Text = X.d.aimlockCivilians and "Aimlock Civilians: ON" or "Aimlock Civilians: OFF"
end)
local FullbrightButton = makeButton("Fullbright: OFF", 490, 100, self.Elements.MenuFrame)
FullbrightButton.MouseButton1Click:Connect(function()
X.d.fullbright = not X.d.fullbright
FullbrightButton.Text = X.d.fullbright and "Fullbright: ON" or "Fullbright: OFF"
X.b:_tf(X.d.fullbright)
end)
local ESPButton = makeButton("ESP: OFF", 650, 100, self.Elements.MenuFrame)
ESPButton.MouseButton1Click:Connect(function()
X.d.espEnabled = not X.d.espEnabled
ESPButton.Text = X.d.espEnabled and "ESP: ON" or "ESP: OFF"
end)
local SilentAimButton = makeButton("Silent Aim: OFF", 10, 160, self.Elements.MenuFrame)
SilentAimButton.MouseButton1Click:Connect(function()
X.d.silentAimEnabled = not X.d.silentAimEnabled
SilentAimButton.Text = X.d.silentAimEnabled and "Silent Aim: ON" or "Silent Aim: OFF"
end)
end
function X.c:_ctb()
local function makeLabelBox(labelText, defaultVal, posX, posY, parent, callback)
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 140, 0, 20); label.Position = UDim2.new(0, posX, 0, posY)
label.Text = labelText; label.TextColor3 = Color3.new(1, 1, 1); label.BackgroundTransparency = 1
label.Parent = parent
local box = Instance.new("TextBox")
box.Size = UDim2.new(0, 140, 0, 30); box.Position = UDim2.new(0, posX, 0, posY + 20)
box.Text = tostring(defaultVal); box.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
box.TextColor3 = Color3.new(1, 1, 1); box.ClearTextOnFocus = false
box.Parent = parent
box.FocusLost:Connect(function()
local val = tonumber(box.Text)
if val and val > 0 then
callback(val)
else
box.Text = tostring(defaultVal)
end
end)
end
makeLabelBox(string.char(77, 121, 32, 83, 112, 101, 101, 100), X.d.customSpeed, 490, 160, self.Elements.MenuFrame, function(val)
X.d.customSpeed = val
if X.d.speedBoost and player.Character then
player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = val
end
end)
end
function X.c:_ctm()
end
function X.c:_d()
if self.Elements.ScreenGui then
self.Elements.ScreenGui:Destroy()
end
end
X.c:_c()
X.a:_i()
