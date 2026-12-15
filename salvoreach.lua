
-- SALVO REACH V1
-- Mobile Sword Fight
-- Local GUI + reach visualization

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ReachEnabled = false
local VisualizerEnabled = true
local Reach = 10

local Gui = Instance.new("ScreenGui")
Gui.Name = "SalvoReach"
Gui.ResetOnSpawn = false
Gui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(270, 205)
Main.Position = UDim2.new(0.5, -135, 0.5, -102)
Main.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius =
    UDim.new(0, 10)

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
    L.TextColor3 = Color3.new(1,1,1)
    L.Font = Enum.Font.GothamBold
    L.TextSize = 13
    L.Parent = parent
    return L
end

local Title = Label(
    Main,
    "SALVO REACH",
    UDim2.new(1,0,0,38),
    UDim2.fromOffset(0,0)
)
Title.BackgroundColor3 = Color3.fromRGB(29,25,38)
Title.BackgroundTransparency = 0

local function Button(text, y)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1,-24,0,32)
    B.Position = UDim2.fromOffset(12,y)
    B.BackgroundColor3 = Color3.fromRGB(39,35,49)
    B.TextColor3 = Color3.new(1,1,1)
    B.Text = text
    B.Font = Enum.Font.GothamBold
    B.TextSize = 12
    B.Parent = Main
    Instance.new("UICorner",B).CornerRadius =
        UDim.new(0,6)
    return B
end

local ReachButton = Button("REACH: OFF",48)
local VisualButton = Button("VISUALIZER: ON",88)

local RangeLabel = Label(
    Main,
    "RANGE: 10 STUDS",
    UDim2.new(1,0,0,25),
    UDim2.fromOffset(0,128)
)

local Minus = Button("-",162)
Minus.Size = UDim2.new(0.45,-12,0,30)

local Plus = Button("+",162)
Plus.Position = UDim2.new(0.55,0,0,162)
Plus.Size = UDim2.new(0.45,-12,0,30)

local function Update()
    RangeLabel.Text = "RANGE: "..Reach.." STUDS"
end

ReachButton.MouseButton1Click:Connect(function()
    ReachEnabled = not ReachEnabled
    ReachButton.Text = ReachEnabled and
        "REACH: ON" or "REACH: OFF"
end)

VisualButton.MouseButton1Click:Connect(function()
    VisualizerEnabled = not VisualizerEnabled
    VisualButton.Text = VisualizerEnabled and
        "VISUALIZER: ON" or "VISUALIZER: OFF"
end)

Minus.MouseButton1Click:Connect(function()
    Reach = math.max(1,Reach-1)
    Update()
end)

Plus.MouseButton1Click:Connect(function()
    Reach = math.min(30,Reach+1)
    Update()
end)

-- Local range visualization
local Sphere = Instance.new("Part")
Sphere.Name = "SalvoReachVisualizer"
Sphere.Shape = Enum.PartType.Ball
Sphere.Anchored = true
Sphere.CanCollide = false
Sphere.CanTouch = false
Sphere.CanQuery = false
Sphere.Material = Enum.Material.ForceField
Sphere.Color = Color3.fromRGB(145,90,255)
Sphere.Transparency = 0.88
Sphere.Parent = workspace

RunService.RenderStepped:Connect(function()
    local Character = Player.Character
    local Root = Character and
        Character:FindFirstChild("HumanoidRootPart")

    Sphere.Size = Vector3.new(Reach*2,Reach*2,Reach*2)
    Sphere.Transparency =
        ReachEnabled and VisualizerEnabled and 0.88 or 1

    if Root then
        Sphere.CFrame = Root.CFrame
    end
end)

-- Drag window
local Dragging = false
local DragStart
local StartPosition

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if Dragging and input.UserInputType ==
        Enum.UserInputType.MouseMovement then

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
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

-- Cleanup
Gui.Destroying:Connect(function()
    Sphere:Destroy()
end)

print("SALVO REACH V1 LOADED")
