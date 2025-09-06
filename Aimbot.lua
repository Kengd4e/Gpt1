-- Roblox Aimbot with FOV Circle (LocalScript)
-- G = เปิด/ปิด Aimbot
-- FOV Circle แสดงตำแหน่งที่ล็อกได้
-- ตัวอย่างนี้ล็อกหัวของศัตรู

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- ====== CONFIG ======
local TOGGLE_KEY = Enum.KeyCode.G  -- ปุ่มเปิด/ปิด aimbot
local MAX_DIST = 150               -- ระยะสูงสุดของเป้าหมาย
local FOV_RADIUS = 120             -- ขนาด FOV (ยิ่งมาก = ล็อกได้กว้าง)
local AIM_SMOOTHNESS = 0.2         -- ความนุ่มนวลของการเล็ง (0 = พุ่งทันที)
local TEAM_CHECK = true             -- ตรวจทีม (true = ไม่ล็อกเพื่อน)
-- =====================

local aimbotEnabled = false
local target = nil

-- ====== สร้าง FOV Circle ======
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = true
fovCircle.Thickness = 1
fovCircle.NumSides = 100
fovCircle.Radius = FOV_RADIUS
fovCircle.Filled = false
fovCircle.Color = Color3.fromRGB(0, 255, 0)
fovCircle.Transparency = 0.8

-- ====== ฟังก์ชันหาเป้าหมายใน FOV ======
local function getHead(part)
	return part and part:FindFirstChild("Head")
end

local function isEnemy(player)
	if TEAM_CHECK and localPlayer.Team ~= nil then
		return player.Team ~= localPlayer.Team
	end
	return true
end

local function worldToScreen(pos)
	local screenPos, onScreen = camera:WorldToViewportPoint(pos)
	return Vector2.new(screenPos.X, screenPos.Y), onScreen
end

local function getClosestTarget()
	local myChar = localPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end

	local closestPlayer = nil
	local shortestDistance = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and isEnemy(plr) then
			local char = plr.Character
			local head = getHead(char)
			if char and head then
				local screenPos, onScreen = worldToScreen(head.Position)
				if onScreen then
					local distFromCenter = (Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2) - screenPos).Magnitude
					local worldDist = (myRoot.Position - head.Position).Magnitude

					if distFromCenter <= FOV_RADIUS and worldDist <= MAX_DIST then
						if distFromCenter < shortestDistance then
							shortestDistance = distFromCenter
							closestPlayer = plr
						end
					end
				end
			end
		end
	end

	return closestPlayer
end

-- ====== Aimbot ทำงาน ======
RunService.RenderStepped:Connect(function()
	-- อัพเดต FOV circle ให้ตรงกลางจอ
	local mouseLocation = UserInputService:GetMouseLocation()
	fovCircle.Position = mouseLocation

	if aimbotEnabled then
		target = getClosestTarget()

		if target and target.Character and getHead(target.Character) then
			local targetHead = getHead(target.Character)
			local screenPos, onScreen = worldToScreen(targetHead.Position)
			
			if onScreen then
				-- ทำให้เล็งไปที่หัวแบบ Smooth
				local mouse = UserInputService:GetMouseLocation()
				local aimDir = (screenPos - mouse)
				local move = aimDir * AIM_SMOOTHNESS

				-- เล็งกล้องไปที่หัวของเป้าหมาย
				camera.CFrame = camera.CFrame:Lerp(
					CFrame.new(camera.CFrame.Position, targetHead.Position),
					AIM_SMOOTHNESS
				)
			end
		end
	end
end)

-- ====== Toggle เปิด/ปิด Aimbot ======
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == TOGGLE_KEY then
		aimbotEnabled = not aimbotEnabled
		if aimbotEnabled then
			fovCircle.Color = Color3.fromRGB(255, 0, 0) -- สีแดงเมื่อเปิด
		else
			fovCircle.Color = Color3.fromRGB(0, 255, 0) -- สีเขียวเมื่อปิด
			target = nil
		end
	end
end)
