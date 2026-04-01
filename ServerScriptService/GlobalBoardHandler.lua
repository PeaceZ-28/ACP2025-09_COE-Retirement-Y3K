local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OrderedStores = {}

local MAX_ROWS = 100
local UPDATE_INTERVAL = 60 -- seconds  ถ้าปล่อยแมพจริงแก้เป็น 60 วินาทีกัน bug
local ROW_TEMPLATE = ReplicatedStorage:WaitForChild("LeaderboardRow")

-- Returns an OrderedDataStore for a currency
local function getOrderedStore(currencyName)
	if not OrderedStores[currencyName] then
		OrderedStores[currencyName] =
			DataStoreService:GetOrderedDataStore(currencyName .. "Leaderboard")
	end
	return OrderedStores[currencyName]
end

-- Clear leaderboard UI
local function clearLeaderboard(surfaceGui)
	for _, child in ipairs(surfaceGui.DataContent:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

-- Update one leaderboard
local function updateLeaderboard(leaderboardModel)

	local background = leaderboardModel:WaitForChild("Background")
	local surfaceGui = background:WaitForChild("SurfaceGui")
	local currencyName = leaderboardModel:WaitForChild("Currency").Value

	local store = getOrderedStore(currencyName)

	local success, page = pcall(function()
		return store:GetSortedAsync(false, MAX_ROWS)
	end)

	if not success then
		warn("Failed to get leaderboard page for", currencyName)
		return
	end

	clearLeaderboard(surfaceGui)

	local currentPage = page:GetCurrentPage()

	for rank, entry in ipairs(currentPage) do

		local userId = tonumber(entry.key)
		local value = entry.value

		local username = "Loading..."
		pcall(function()
			username = Players:GetNameFromUserIdAsync(userId)
		end)

		local row = ROW_TEMPLATE:Clone()

		row.PlayerLabel.Text = username
		row.PointLabel.Text = "#" .. rank -- สลับกันกับ rank (ถ้าไล่แก้มันเยอะมาก)
		row.RankLabel.Text = tostring(value) --สลับกันกับ point

		-- Colour rows
		if rank == 1 then
			row.PlayerLabel.BackgroundColor3 = Color3.fromRGB(255,191,0)
			row.PointLabel.BackgroundColor3 = Color3.fromRGB(255,191,0)
			row.RankLabel.BackgroundColor3 = Color3.fromRGB(255,191,0)

		elseif rank == 2 then
			row.PlayerLabel.BackgroundColor3 = Color3.fromRGB(136,132,130)
			row.PointLabel.BackgroundColor3 = Color3.fromRGB(136,132,130)
			row.RankLabel.BackgroundColor3 = Color3.fromRGB(136,132,130)

		elseif rank == 3 then
			row.PlayerLabel.BackgroundColor3 = Color3.fromRGB(136,99,74)
			row.PointLabel.BackgroundColor3 = Color3.fromRGB(136,99,74)
			row.RankLabel.BackgroundColor3 = Color3.fromRGB(136,99,74)
		end

		row.Parent = surfaceGui.DataContent
	end
end

-- Save players stats
local function saveAllPlayers()
	for _, player in ipairs(Players:GetPlayers()) do
		for _, leaderboardModel in ipairs(workspace.Leaderboards:GetChildren()) do

			if string.match(leaderboardModel.Name, "Leaderboard")
				and leaderboardModel:FindFirstChild("Currency")
				and leaderboardModel:FindFirstChild("FolderName") then

				local currency = leaderboardModel.Currency.Value
				local folderName = leaderboardModel.FolderName.Value

				local statsFolder = player:FindFirstChild(folderName)
				if not statsFolder then continue end

				local stat = statsFolder:FindFirstChild(currency)
				if not stat then continue end

				local store = getOrderedStore(currency)

				pcall(function()
					store:SetAsync(player.UserId, stat.Value)
				end)

			end
		end
	end
end

-- Loop update
while true do

	saveAllPlayers()

	for _, leaderboardModel in ipairs(workspace.Leaderboards:GetChildren()) do

		if string.match(leaderboardModel.Name, "Leaderboard")
			and leaderboardModel:FindFirstChild("Currency")
			and leaderboardModel:FindFirstChild("FolderName")
			and leaderboardModel:FindFirstChild("Background")
			and leaderboardModel.Background:FindFirstChild("SurfaceGui") then

			updateLeaderboard(leaderboardModel)

		end
	end

	print("All leaderboards updated.")

	task.wait(UPDATE_INTERVAL)

end