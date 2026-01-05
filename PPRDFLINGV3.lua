--====================================================
-- PPRD FLING V3 (FULL VERSION - NON OBF)
-- Delta Android Friendly
--====================================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- VARIABLES
local TargetedPlayer = nil
local ViewConnection = nil
local FlingConnection = nil
local SavedCFrame = nil
local PotionTool = nil

local AutoTargetOpen = false
local ViewOn = false
local TPOn = false
local FlingOn = false

--====================================================
-- DRAG FUNCTION
--====================================================
local function Drag(gui)
	local dragging = false
	local startPos, startGuiPos

	gui.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			startGuiPos = gui.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	gui.InputChanged:Connect(function(input)
		if dragging and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		) then
			gui.Position = UDim2.new(
				startGuiPos.X.Scale,
				startGuiPos.X.Offset + (input.Position.X - startPos.X),
				startGuiPos.Y.Scale,
				startGuiPos.Y.Offset + (input.Position.Y - startPos.Y)
			)
		end
	end)
end

--====================================================
-- POTION CHECK
--====================================================
local function CheckPotion()
	for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
		if tool:IsA("Tool") then
			PotionTool = tool
			return true
		end
	end
	return false
end

--====================================================
-- GUI SETUP
--====================================================
local gui = Instance.new("ScreenGui")
gui.Name = "PPRD_FLING_V3"
gui.Parent = game:GetService("CoreGui")

-- FLOATING BALL
local ball = Instance.new("ImageButton")
ball.Parent = gui
ball.Size = UDim2.new(0, 60, 0, 60)
ball.Position = UDim2.new(0.05, 0, 0.5, 0)
ball.Image = "rbxassetid://130284972366559"
ball.BackgroundTransparency = 1
Drag(ball)

-- MAIN FRAME
local main = Instance.new("Frame")
main.Parent = gui
main.Size = UDim2.new(0, 520, 0, 430)
main.Position = UDim2.new(0.15, 0, 0.15, 0)
main.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
main.Visible = true
Drag(main)

ball.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
end)

-- TITLE
local title = Instance.new("TextLabel")
title.Parent = main
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "PPRD FLING V3"
title.TextScaled = true
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(0, 0, 0)

--====================================================
-- MANUAL TARGET
--====================================================
local inputBox = Instance.new("TextBox")
inputBox.Parent = main
inputBox.PlaceholderText = "Ketik username..."
inputBox.Position = UDim2.new(0, 10, 0, 50)
inputBox.Size = UDim2.new(0, 300, 0, 35)
inputBox.TextColor3 = Color3.new(0, 0, 0)

local setTargetBtn = Instance.new("TextButton")
setTargetBtn.Parent = main
setTargetBtn.Text = "SET TARGET"
setTargetBtn.Position = UDim2.new(0, 320, 0, 50)
setTargetBtn.Size = UDim2.new(0, 180, 0, 35)
setTargetBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
setTargetBtn.TextColor3 = Color3.new(0, 0, 0)

setTargetBtn.MouseButton1Click:Connect(function()
	local targetName = string.gsub(inputBox.Text, "%s+", "")
	if targetName == "" then return end

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer
		and player.Name:lower() == targetName:lower() then
			TargetedPlayer = player
			AutoTargetOpen = false
			playerList.Visible = false
			break
		end
	end
end)

--====================================================
-- AUTO TARGET LIST
--====================================================
local playerList = Instance.new("ScrollingFrame")
playerList.Parent = main
playerList.Position = UDim2.new(0, 10, 0, 95)
playerList.Size = UDim2.new(0, 230, 0, 320)
playerList.CanvasSize = UDim2.new(0, 0, 0, 0)
playerList.Visible = false

local function RefreshList()
	playerList:ClearAllChildren()
	local y = 0

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local btn = Instance.new("TextButton")
			btn.Parent = playerList
			btn.Size = UDim2.new(1, -5, 0, 35)
			btn.Position = UDim2.new(0, 0, 0, y)
			btn.Text = player.Name
			btn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			btn.TextColor3 = Color3.new(0, 0, 0)

			btn.MouseButton1Click:Connect(function()
				TargetedPlayer = player
				AutoTargetOpen = false
				playerList.Visible = false
			end)

			y += 40
			playerList.CanvasSize = UDim2.new(0, 0, 0, y)
		end
	end
end

RefreshList()
Players.PlayerAdded:Connect(RefreshList)
Players.PlayerRemoving:Connect(RefreshList)

--====================================================
-- BUTTON MAKER
--====================================================
local function CreateButton(text, y)
	local btn = Instance.new("TextButton")
	btn.Parent = main
	btn.Text = text
	btn.Position = UDim2.new(0, 260, 0, y)
	btn.Size = UDim2.new(0, 240, 0, 40)
	btn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	btn.TextColor3 = Color3.new(0, 0, 0)
	return btn
end

local autoTargetBtn = CreateButton("AUTO TARGET", 60)
local viewBtn  = CreateButton("VIEW TARGET", 110)
local tpBtn    = CreateButton("TELEPORT TARGET", 160)
local flingBtn = CreateButton("POTION FLING (BRUTAL)", 210)
local stopBtn  = CreateButton("STOP / RETURN", 260)

autoTargetBtn.MouseButton1Click:Connect(function()
	AutoTargetOpen = not AutoTargetOpen
	playerList.Visible = AutoTargetOpen
end)

--====================================================
-- VIEW TARGET (TOGGLE)
--====================================================
viewBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer or not TargetedPlayer.Character then return end
	ViewOn = not ViewOn

	if ViewOn then
		if ViewConnection then ViewConnection:Disconnect() end
		ViewConnection = RunService.RenderStepped:Connect(function()
			Camera.CameraSubject =
				TargetedPlayer.Character:FindFirstChildOfClass("Humanoid")
		end)
	else
		if ViewConnection then
			ViewConnection:Disconnect()
			ViewConnection = nil
		end
		Camera.CameraSubject =
			LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	end
end)

--====================================================
-- TELEPORT TARGET (TOGGLE)
--====================================================
tpBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer or not TargetedPlayer.Character then return end
	TPOn = not TPOn

	if TPOn then
		LocalPlayer.Character.HumanoidRootPart.CFrame =
			TargetedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
	end
end)

--====================================================
-- FLING BRUTAL (TOGGLE)
--====================================================
flingBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer then return end
	if not CheckPotion() then return end
	if not TargetedPlayer.Character then return end

	FlingOn = not FlingOn

	local char = LocalPlayer.Character
	local targetChar = TargetedPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local thrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if not hrp or not thrp then return end

	if FlingOn then
		SavedCFrame = hrp.CFrame
		PotionTool.Parent = char

		local bv = Instance.new("BodyVelocity")
		bv.Name = "PPRD_FLING_FORCE"
		bv.MaxForce = Vector3.new(1e9,1e9,1e9)
		bv.Parent = hrp

		if FlingConnection then FlingConnection:Disconnect() end
		FlingConnection = RunService.Heartbeat:Connect(function()
			if not FlingOn then return end
			hrp.CFrame = thrp.CFrame * CFrame.new(0,0,-1)
			bv.Velocity = (thrp.Position - hrp.Position).Unit * 5000
		end)
	else
		if FlingConnection then FlingConnection:Disconnect() end
		local force = hrp:FindFirstChild("PPRD_FLING_FORCE")
		if force then force:Destroy() end
		if SavedCFrame then hrp.CFrame = SavedCFrame end
	end
end)

--====================================================
-- STOP / RESET ALL
--====================================================
stopBtn.MouseButton1Click:Connect(function()
	ViewOn = false
	TPOn = false
	FlingOn = false

	if ViewConnection then ViewConnection:Disconnect() end
	if FlingConnection then FlingConnection:Disconnect() end

	if LocalPlayer.Character then
		local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local f = hrp:FindFirstChild("PPRD_FLING_FORCE")
			if f then f:Destroy() end
		end
	end

	if SavedCFrame and LocalPlayer.Character then
		LocalPlayer.Character.HumanoidRootPart.CFrame = SavedCFrame
	end

	Camera.CameraSubject =
		LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
end)
