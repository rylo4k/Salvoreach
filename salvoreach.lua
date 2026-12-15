-- SALVO REACH V2
-- Mobile Sword Fight — Test Run Build
-- Local GUI + reach visualization + multi-part hitbox expansion & touch sweep

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

local ReachEnabled = false
local VisualizerEnabled = true
local SweepEnabled = true
local Reach = 10
local SweepCooldown = 0.08
local LastSweep = 0

local Gui = Instance.new("ScreenGui")
Gui.Name = "SalvoReach"
Gui.ResetOnSpawn = false
Gui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(270, 238)
Main.Position = UDim2.new(0.5, -135, 0.5, -119)
Main.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(115, 75, 210)
Stroke.Thickness = 1.5
Stroke.Parent = Main

local function Label(parent, text, size, pos)
	local L = Instance.new("TextLabel")
	L.Size = size
	L.Position = pos
	L.BackgroundTransparency = 1
	L.Text = text
	L.TextColor3 = Color3.new(1, 1, 1)
	L.Font = Enum.Font.GothamBold
	L.TextSize = 13
	L.Parent = parent
	return L
end

local Title = Label(
	Main,
	"SALVO REACH V2",
	UDim2.new(1, 0, 0, 36),
	UDim2.fromOffset(0, 0)
)
Title.BackgroundColor3 = Color3.fromRGB(29, 25, 38)
Title.BackgroundTransparency = 0

local function Button(text, y)
	local B = Instance.new("TextButton")
	B.Size = UDim2.new(1, -24, 0, 30)
	B.Position = UDim2.fromOffset(12, y)
	B.BackgroundColor3 = Color3.fromRGB(39, 35, 49)
	B.TextColor3 = Color3.new(1, 1, 1)
	B.Text = text
	B.Font = Enum.Font.GothamBold
	B.TextSize = 12
	B.Parent = Main
	Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)
	return B
end

local ReachButton = Button("REACH: OFF", 44)
local VisualButton = Button("VISUALIZER: ON", 80)
local SweepButton = Button("TOUCH SWEEP: ON", 116)

local RangeLabel = Label(
	Main,
	"RANGE: 10 STUDS",
	UDim2.new(1, 0, 0, 24),
	UDim2.fromOffset(0, 152)
)

local Minus = Button("-", 182)
Minus.Size = UDim2.new(0.45, -12, 0, 32)

local Plus = Button("+", 182)
Plus.Position = UDim2.new(0.55, 0, 0, 182)
Plus.Size = UDim2.new(0.45, -12, 0, 32)

-- Track original part properties using weak keys
local OriginalProps = setmetatable({}, { __mode = "k" })

local function GetEquippedTool()
	local char = Player.Character
	if not char then return nil end
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") then
			return item
		end
	end
	return nil
end

local function GetHitboxParts(tool)
	local parts = {}
	if not tool then return parts end

	local handle = tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		table.insert(parts, handle)
	end

	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("BasePart") and desc ~= handle and desc.Name ~= "FakeHandle" then
			table.insert(parts, desc)
		end
	end

	return parts
end

local function RestorePart(part)
	if not part or not part.Parent then return end
	local saved = OriginalProps[part]
	if saved then
		part.Size = saved.Size
		part.Massless = saved.Massless
		part.CanCollide = saved.CanCollide
		OriginalProps[part] = nil
	end
end

local function RestoreAllParts()
	for part in pairs(OriginalProps) do
		RestorePart(part)
	end
end

local function ApplyReachToTool(tool)
	local parts = GetHitboxParts(tool)
	local targetSize = Vector3.new(Reach * 2, Reach * 2, Reach * 2)

	for _, part in ipairs(parts) do
		if not OriginalProps[part] then
			OriginalProps[part] = {
				Size = part.Size,
				Massless = part.Massless,
				CanCollide = part.CanCollide,
			}
		end
		part.Massless = true
		part.CanCollide = false
		if part.Size ~= targetSize then
			part.Size = targetSize
		end
	end
end

local function RefreshSwordReach()
	local tool = GetEquippedTool()
	if ReachEnabled and tool then
		ApplyReachToTool(tool)
	else
		RestoreAllParts()
	end
end

local function FireTouchPair(partA, partB)
	if not partA or not partB or not partA.Parent or not partB.Parent then return end
	if typeof(firetouchinterest) == "function" then
		pcall(firetouchinterest, partA, partB, 0)
		pcall(firetouchinterest, partA, partB, 1)
	end
end

local function RunProximitySweep(rootPart, tool)
	if not SweepEnabled or not rootPart or not tool then return end
	local now = os.clock()
	if now - LastSweep < SweepCooldown then return end
	LastSweep = now

	local parts = GetHitboxParts(tool)
	local primaryPart = parts[1]
	if not primaryPart then return end

	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= Player then
			local targetChar = otherPlayer.Character
			local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
			local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")

			if targetRoot and targetHum and targetHum.Health > 0 then
				local dist = (targetRoot.Position - rootPart.Position).Magnitude
				if dist <= Reach then
					FireTouchPair(primaryPart, targetRoot)
					local targetTorso = targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("UpperTorso")
					if targetTorso and targetTorso:IsA("BasePart") then
						FireTouchPair(primaryPart, targetTorso)
					end
				end
			end
		end
	end
end

local function Update()
	RangeLabel.Text = "RANGE: " .. Reach .. " STUDS"
	if ReachEnabled then
		RefreshSwordReach()
	end
end

ReachButton.MouseButton1Click:Connect(function()
	ReachEnabled = not ReachEnabled
	ReachButton.Text = ReachEnabled and "REACH: ON" or "REACH: OFF"
	RefreshSwordReach()
end)

VisualButton.MouseButton1Click:Connect(function()
	VisualizerEnabled = not VisualizerEnabled
	VisualButton.Text = VisualizerEnabled and "VISUALIZER: ON" or "VISUALIZER: OFF"
end)

SweepButton.MouseButton1Click:Connect(function()
	SweepEnabled = not SweepEnabled
	SweepButton.Text = SweepEnabled and "TOUCH SWEEP: ON" or "TOUCH SWEEP: OFF"
end)

Minus.MouseButton1Click:Connect(function()
	Reach = math.max(1, Reach - 1)
	Update()
end)

Plus.MouseButton1Click:Connect(function()
	Reach = math.min(30, Reach + 1)
	Update()
end)

local function HookCharacter(char)
	char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			task.wait()
			RefreshSwordReach()
		end
	end)
	char.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			RefreshSwordReach()
		end
	end)
end

Player.CharacterAdded:Connect(HookCharacter)
if Player.Character then
	HookCharacter(Player.Character)
end

-- Local range visualization
local Sphere = Instance.new("Part")
Sphere.Name = "SalvoReachVisualizer"
Sphere.Shape = Enum.PartType.Ball
Sphere.Anchored = true
Sphere.CanCollide = false
Sphere.CanTouch = false
Sphere.CanQuery = false
Sphere.Material = Enum.Material.ForceField
Sphere.Color = Color3.fromRGB(145, 90, 255)
Sphere.Transparency = 0.88
Sphere.Parent = workspace

RunService.RenderStepped:Connect(function()
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	local expectedSize = Vector3.new(Reach * 2, Reach * 2, Reach * 2)

	Sphere.Size = expectedSize
	Sphere.Transparency = (ReachEnabled and VisualizerEnabled) and 0.88 or 1

	if Root then
		Sphere.CFrame = Root.CFrame
	end

	if ReachEnabled then
		local tool = GetEquippedTool()
		if tool then
			ApplyReachToTool(tool)
			if Root then
				RunProximitySweep(Root, tool)
			end
		end
	end
end)

-- Drag window (Mouse + Touch)
local Dragging = false
local DragInput
local DragStart
local StartPosition

Title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		Dragging = true
		DragInput = input
		DragStart = input.Position
		StartPosition = Main.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				Dragging = false
			end
		end)
	end
end)

Title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		DragInput = input
	end
end)

UIS.InputChanged:Connect(function(input)
	if Dragging and input == DragInput then
		local Delta = input.Position - DragStart
		Main.Position = UDim2.new(
			StartPosition.X.Scale,
			StartPosition.X.Offset + Delta.X,
			StartPosition.Y.Scale,
			StartPosition.Y.Offset + Delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input == DragInput then
		Dragging = false
		DragInput = nil
	end
end)

-- Cleanup
Gui.Destroying:Connect(function()
	RestoreAllParts()
	Sphere:Destroy()
end)

print("SALVO REACH V2 LOADED")
