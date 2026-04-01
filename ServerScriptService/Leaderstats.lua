local Player = game:GetService("Players")

Player.PlayerAdded:Connect(function(player)
	
	local leaderstats = Instance.new("Folder", player)
	leaderstats.Name = "leaderstats"
	
	local playerStats = Instance.new("Folder", player)
	playerStats.Name = "playerStats"
	
	--value inside of the leaderstats
	local Points = Instance.new("IntValue", leaderstats)
	Points.Name = "Points"

end)