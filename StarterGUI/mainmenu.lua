local player = game.Players.LocalPlayer
local camera = game.Workspace.CurrentCamera
local camerapart = game.Workspace:FindFirstChild("CameraPart")



script.Parent.MouseButton1Down:Connect(function()

	camera.CameraType = Enum.CameraType.Custom
	script.Parent.Parent.Enabled = false
end)
