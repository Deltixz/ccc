1
Fling Things and People — Grok Fun Script v2
Lua-скрипт для Roblox · более «реальное» торнадо, робот из частей, аура-щит и защита. Полный исходный
код, 314 строк.
-- Fling Things and People - Grok Fun Script v2
-- Более "реальное" торнадо + робот + аура + защита
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Root = Character:WaitForChild("HumanoidRootPart")
local State = {
 RobotActive = false,
 TornadoActive = false,
 AuraActive = false,
 Protection = true,
 RobotParts = {},
 TornadoParts = {},
 AuraParts = {},
 TornadoCenter = Vector3.zero,
 TornadoAngle = 0
}
-- ====================== GUI ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GrokFTAPFunV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 250, 0, 300)
Main.Position = UDim2.new(0.015, 0, 0.28, 0)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 38)
Title.BackgroundTransparency = 1
Title.Text = "Grok FTAP Fun v2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.Parent = Main
local function MakeBtn(text, y, callback)
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(0.88, 0, 0, 36)
 b.Position = UDim2.new(0.06, 0, 0, y)
 b.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
 b.Text = text
 b.TextColor3 = Color3.fromRGB(240, 240, 240)
 b.Font = Enum.Font.Gotham
 b.TextSize = 14
 b.Parent = Main
 Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
 b.MouseButton1Click:Connect(callback)
 return b
end
-- ====================== ПОИСК ЧАСТЕЙ ======================
local function GetRealParts(maxDist, maxCount)
 local list = {}
 for _, obj in pairs(workspace:GetDescendants()) do
 if obj:IsA("BasePart")
2
 and not obj.Anchored
 and obj.Parent
 and not obj:IsDescendantOf(Character)
 and obj.Size.Magnitude > 1.5 then

 local dist = (obj.Position - Root.Position).Magnitude
 if dist < maxDist then
 table.insert(list, obj)
 if #list >= maxCount then break end
 end
 end
 end
 return list
end
local function ClearList(list)
 for i = #list, 1, -1 do
 table.remove(list, i)
 end
end
-- ====================== 1. РОБОТ (реальные части) ======================
local function ToggleRobot()
 if State.RobotActive then
 ClearList(State.RobotParts)
 State.RobotActive = false
 print("Робот выключен")
 return
 end
 local parts = GetRealParts(70, 14)
 if #parts < 5 then
 print("Мало частей рядом")
 return
 end
 State.RobotActive = true
 State.RobotParts = {}
 for i, part in ipairs(parts) do
 local offset = Vector3.new(
 math.sin(i * 0.9) * 3.8,
 0.8 + (i % 5) * 1.3,
 math.cos(i * 0.9) * 3.8
 )
 table.insert(State.RobotParts, {part = part, offset = offset})
 end
 print("Робот активирован (" .. #State.RobotParts .. " частей)")
end
RunService.Heartbeat:Connect(function()
 if not State.RobotActive or not Root then return end
 for _, data in pairs(State.RobotParts) do
 local p = data.part
 if p and p.Parent and not p.Anchored then
 local target = Root.CFrame * CFrame.new(data.offset)
 -- Сильно притягиваем часть к нужной позиции
 local dir = (target.Position - p.Position)
 p.AssemblyLinearVelocity = dir * 9 + Vector3.new(0, 2, 0)
 p.AssemblyAngularVelocity = Vector3.new(0, 4, 0)
 end
 end
end)
-- ====================== 2. ТОРНАДО (реальные части) ======================
local function ToggleTornado()
 if State.TornadoActive then
 ClearList(State.TornadoParts)
 State.TornadoActive = false
 print("Торнадо выключено")
 return
 end
 local parts = GetRealParts(250, 40)
3
 if #parts < 8 then
 print("Мало частей на карте")
 return
 end
 State.TornadoActive = true
 State.TornadoParts = parts
 State.TornadoAngle = 0
 State.TornadoCenter = Root.Position + Vector3.new(0, 18, 0)
 print("Торнадо запущено (" .. #parts .. " частей)")
end
RunService.Heartbeat:Connect(function(dt)
 if not State.TornadoActive then return end
 State.TornadoAngle += dt * 2.2
 -- Торнадо медленно двигается
 State.TornadoCenter = State.TornadoCenter + Vector3.new(
 math.sin(State.TornadoAngle * 0.25) * 0.6,
 0,
 math.cos(State.TornadoAngle * 0.25) * 0.6
 )
 for i, part in ipairs(State.TornadoParts) do
 if part and part.Parent and not part.Anchored then
 local radius = 6 + (i % 8) * 2.8
 local height = 3 + (i % 10) * 3.5
 local angle = State.TornadoAngle + i * 0.35
 local target = State.TornadoCenter + Vector3.new(
 math.cos(angle) * radius,
 height,
 math.sin(angle) * radius
 )
 local dir = (target - part.Position)
 part.AssemblyLinearVelocity = dir * 4.2 + Vector3.new(0, 11, 0)
 part.AssemblyAngularVelocity = Vector3.new(
 math.random(-8, 8),
 15,
 math.random(-8, 8)
 )
 end
 end
 -- Засасывание игроков
 for _, plr in pairs(Players:GetPlayers()) do
 if plr ~= LocalPlayer and plr.Character then
 local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
 if hrp then
 local dist = (hrp.Position - State.TornadoCenter).Magnitude
 if dist < 60 then
 local pull = (State.TornadoCenter - hrp.Position).Unit
 hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + pull * 55 * dt
 hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + Vector3.new(0, 30, 0) * dt
 end
 end
 end
 end
end)
-- ====================== 3. АУРА ======================
local function ToggleAura()
 if State.AuraActive then
 ClearList(State.AuraParts)
 State.AuraActive = false
 print("Аура выключена")
 return
 end
 local parts = GetRealParts(45, 10)
 if #parts < 4 then
 print("Мало частей для ауры")
 return
 end
4
 State.AuraActive = true
 State.AuraParts = {}
 for i, part in ipairs(parts) do
 local angle = (i / #parts) * math.pi
 local offset = Vector3.new(
 math.cos(angle) * 5.5,
 2.8 + math.sin(i * 1.3) * 1.2,
 math.sin(angle) * 5.5
 )
 table.insert(State.AuraParts, {part = part, offset = offset})
 end
 print("Аура включена")
end
RunService.Heartbeat:Connect(function()
 if not State.AuraActive or not Root then return end
 for _, data in pairs(State.AuraParts) do
 local p = data.part
 if p and p.Parent and not p.Anchored then
 local target = Root.CFrame * CFrame.new(data.offset)
 local dir = (target.Position - p.Position)
 p.AssemblyLinearVelocity = dir * 11
 end
 end
end)
-- ====================== 4. ЗАЩИТА (усиленная) ======================
RunService.Heartbeat:Connect(function()
 if not State.Protection or not Root or not Character then return end
 -- Анти-рагдолл / сильный отброс
 local vel = Root.AssemblyLinearVelocity
 if vel.Magnitude > 70 then
 Root.AssemblyLinearVelocity = vel * 0.18
 end
 -- Анти-огонь и дым
 for _, v in pairs(Character:GetDescendants()) do
 if v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
 v:Destroy()
 end
 end
 -- Анти-сильные BodyVelocity
 for _, v in pairs(Root:GetChildren()) do
 if v:IsA("BodyVelocity") and v.Velocity.Magnitude > 80 then
 v:Destroy()
 end
 end
 -- Пытаемся сбивать захват (сбрасываем скорость если нас тащат)
 if vel.Magnitude > 40 and math.abs(vel.Y) < 15 then
 Root.AssemblyLinearVelocity = Vector3.new(vel.X * 0.3, vel.Y, vel.Z * 0.3)
 end
end)
-- ====================== КНОПКИ ======================
MakeBtn("Робот из частей", 48, ToggleRobot)
MakeBtn("Торнадо из частей", 95, ToggleTornado)
MakeBtn("Аура-щит", 142, ToggleAura)
MakeBtn("Защита ВКЛ/ВЫКЛ", 189, function()
 State.Protection = not State.Protection
 print("Защита: " .. (State.Protection and "ВКЛ" or "ВЫКЛ"))
end)
MakeBtn("Выключить всё", 236, function()
 State.RobotActive = false
 State.TornadoActive = false
 State.AuraActive = false
 ClearList(State.RobotParts)
 ClearList(State.TornadoParts)
 ClearList(State.AuraParts)
 print("Всё выключено")
end)
5
-- Респавн
LocalPlayer.CharacterAdded:Connect(function(char)
 Character = char
 Humanoid = char:WaitForChild("Humanoid")
 Root = char:WaitForChild("HumanoidRootPart")
 State.RobotActive = false
 State.TornadoActive = false
 State.AuraActive = false
 ClearList(State.RobotParts)
 ClearList(State.TornadoParts)
 ClearList(State.AuraParts)
end)
print("Grok FTAP Fun v2 загружен")
print("Теперь торнадо и робот используют реальные части")
