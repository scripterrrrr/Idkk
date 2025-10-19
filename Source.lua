local player = game.Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local run_service = game:GetService("RunService")
local DE_SYNC_STEP_NAME = "GhostDesyncStep"
local GHOST_PLATFORM_NAME = "DesyncGhostPlatform"
local DESYNC_HEIGHT = 150 
local surface_position = nil
local under_map_position = nil
local is_desynced = false 

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DesyncActivationGui"
ScreenGui.Parent = PlayerGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ActivateDesyncButton"
ToggleButton.Size = UDim2.new(0, 150, 0, 50)
ToggleButton.Position = UDim2.new(0.8, -75, 0.9, -25) 
ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 50, 200)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "DESYNC"
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 20
ToggleButton.Parent = ScreenGui

local function clean_platform()
 local platform = workspace:FindFirstChild(GHOST_PLATFORM_NAME)
 if platform then
 platform:Destroy()
 end
end

local function create_ghost_platform(pos)
 local platform = Instance.new("Part")
 platform.Name = GHOST_PLATFORM_NAME
 platform.Size = Vector3.new(20, 1, 20)
 platform.Position = pos
 platform.Anchored = true
 platform.CanCollide = true
 platform.Transparency = 1 
 platform.Parent = workspace
 return platform
end

local function attempt_desync_loop()
 if not is_desynced or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end

 local hroot = player.Character.HumanoidRootPart
 if not hroot then return end

 pcall(function()
 hroot.CFrame = CFrame.new(under_map_position)
 end)

 hroot.CFrame = CFrame.new(surface_position)
end

local function start_desync(char)
 if is_desynced then return end 

 local hroot = char:WaitForChild("HumanoidRootPart", 5)

 if not hroot then return end

 clean_platform()
 is_desynced = true 

 surface_position = hroot.CFrame.Position
 under_map_position = surface_position - Vector3.new(0, DESYNC_HEIGHT, 0)

 local platform = create_ghost_platform(under_map_position)

 hroot.CFrame = platform.CFrame * CFrame.new(0, hroot.Size.Y / 2 + platform.Size.Y / 2, 0)

 hroot.CFrame = CFrame.new(surface_position)

 run_service:BindToRenderStep(DE_SYNC_STEP_NAME, Enum.RenderPriority.Heartbeat.Value, attempt_desync_loop)

 ToggleButton.Text = "ACTIVE"
 ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
end

ToggleButton.MouseButton1Click:Connect(function()
 if not is_desynced then
 start_desync(player.Character or player.CharacterAdded:Wait())
 end
end)

player.CharacterAdded:Connect(function(char)
 if is_desynced then
 wait(0.5) 
 is_desynced = false 
 start_desync(char)
 end
end)
