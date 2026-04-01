local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local codeStore = DataStoreService:GetDataStore("TerminalCode")

-- Put the RemoteEvent inside your existing RobotRemotes folder
local remotes = ReplicatedStorage:WaitForChild("RobotRemotes")

local saveCode = Instance.new("RemoteEvent", remotes)
saveCode.Name = "SaveCode"

local loadCode = Instance.new("RemoteEvent", remotes)
loadCode.Name = "LoadCode"

-- Load saved code when player joins
Players.PlayerAdded:Connect(function(player)
	local key = "code_" .. player.UserId
	local success, text = pcall(function()
		return codeStore:GetAsync(key)
	end)
	if success and text then
		loadCode:FireClient(player, text)
	end
end)

-- Save code when client sends it
saveCode.OnServerEvent:Connect(function(player, text)
	local key = "code_" .. player.UserId
	pcall(function()
		codeStore:SetAsync(key, text)
	end)
end)

-- Save when player leaves
Players.PlayerRemoving:Connect(function(player)
	-- handled by client firing SaveCode before disconnect
end)