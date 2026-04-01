local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local remotes = ReplicatedStorage:WaitForChild("RobotRemotes")
local executeEvent = remotes.ExecuteCommand
local terminalEvent = remotes.UpdateTerminal
local pointsEvent = remotes.UpdatePoints


local farm = workspace:WaitForChild("Farm")
local robot = workspace:WaitForChild("FarmingRobot")

local robotPos = Vector2.new(2,2)

local crops = {}

local cropData = {

	carrot = {grow=10,points=5},
	corn = {grow=15,points=10},
	wheat = {grow=12,points=7},
	potato = {grow=19,points=17}

}
local DataStoreService = game:GetService("DataStoreService")
local pointsStore = DataStoreService:GetDataStore("PlayerPoints")
local function saveData(player, points)

	for i = 1,3 do

		local success = pcall(function()
			pointsStore:UpdateAsync(player.UserId,function(oldData)
				return points
			end)
		end)

		if success then
			return
		end

		task.wait(1)

	end

	warn("Save failed for "..player.Name)

end

local playerPoints = {}
game.Players.PlayerAdded:Connect(function(player)
	local savedPoints = 0

	local success, result = pcall(function()
		return pointsStore:GetAsync(player.UserId)
	end)

	if success and result then
		savedPoints = result
	end

	playerPoints[player] = savedPoints
	
	pointsEvent:FireClient(player, savedPoints)
end)

game.Players.PlayerRemoving:Connect(function(player)

	local points = playerPoints[player]

	saveData(player, playerPoints[player])

	playerPoints[player] = nil

end)

game:BindToClose(function()

	for player,points in pairs(playerPoints) do
		saveData(player, points)
	end

	task.wait(2) -- สำคัญ

end)

function getTile(x,y)
	return farm:FindFirstChild("Tile_"..x.."_"..y)
end

function moveRobot(direction)

	local x = robotPos.X
	local y = robotPos.Y

	if direction=="north" then y-=1 end
	if direction=="south" then y+=1 end
	if direction=="east" then x+=1 end
	if direction=="west" then x-=1 end

	if x<1 or x>3 or y<1 or y>3 then
		return false,"Blocked: outside farm"
	end

	robotPos = Vector2.new(x,y)
	
	local tile = getTile(x,y)
	local targetPos = tile.Position + Vector3.new(0,3,0)

	-- Tween ด้วย NumberValue แล้วอัปเดต CFrame ทั้ง Model
	local startCFrame = robot:GetPivot()
	local endCFrame = CFrame.new(targetPos) * (startCFrame - startCFrame.Position)

	local progress = Instance.new("NumberValue")
	progress.Value = 0

	local tween = TweenService:Create(progress, TweenInfo.new(0.5), { Value = 1 })

	progress.Changed:Connect(function(v)
		robot:PivotTo(startCFrame:Lerp(endCFrame, v))
	end)

	tween:Play()
	tween.Completed:Connect(function()
		progress:Destroy()

	end)

	return true,"Moved "..direction
end


function plantCrop(type)

	local tile=getTile(robotPos.X,robotPos.Y)

	if crops[tile] then
		return false,"Tile already planted"
	end

	local data=cropData[type]

	if not data then
		return false,"Unknown crop"
	end

	local part=Instance.new("Part")
	part.Size=Vector3.new(4,1,4)
	part.Position=tile.Position+Vector3.new(0,1,0)
	part.Anchored=true
	part.Color=Color3.new(0,1,0)
	part.Parent=tile

	crops[tile]={

		part=part,
		type=type,
		ready=false,
		points=data.points

	}

	task.spawn(function()

		task.wait(data.grow)

		if part then
			part.Color=Color3.fromRGB(255,200,0)
		end

		crops[tile].ready=true

	end)

	return true,"Planted "..type

end

function harvest(player)

	local tile=getTile(robotPos.X,robotPos.Y)

	local crop=crops[tile]

	if not crop then
		return false,"Nothing planted"
	end

	if not crop.ready then
		return false,"Crop not ready"
	end

	local pts = cropData[crop.type].points
	
	-- Add this before line 118
	if not playerPoints[player] then
		playerPoints[player] = 0
	end

	playerPoints[player] += pts
	
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local stat = leaderstats:FindFirstChild("Points") -- เปลี่ยนชื่อให้ตรงกับ currency ใน leaderboard
		if stat then
			stat.Value = playerPoints[player]
		end
	end

	crop.part:Destroy()
	crops[tile] = nil

	pointsEvent:FireClient(player, pts)

	return true, "Harvest +" .. pts

end

executeEvent.OnServerEvent:Connect(function(player,cmd,arg)

	local success,msg

	if cmd=="walk" then
		success,msg = moveRobot(arg)
	end

	if cmd=="plant" then
		success,msg = plantCrop(arg)
	end

	if cmd=="harvest" then
		success,msg = harvest(player)
	end

	terminalEvent:FireClient(player,msg)

end)



