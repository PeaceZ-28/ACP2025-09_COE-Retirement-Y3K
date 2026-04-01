local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local remotes = ReplicatedStorage:WaitForChild("RobotRemotes")
local pointsEvent = remotes:WaitForChild("UpdatePoints")

local gui = script.Parent
local frame = gui:WaitForChild("PointsFrame")

local pointsLabel = frame:WaitForChild("PointsLabel")
local gainContainer = frame:WaitForChild("GainContainer")

local totalPoints = nil

--------------------------------------------------
-- FLOATING TEXT
--------------------------------------------------

local function createFloating(points)

	local label = Instance.new("TextLabel")

	label.Text = "+"..points
	label.Size = UDim2.new(0,100,0,40)
	label.Position = UDim2.new(0.5,-50,0,10)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255,220,0)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold

	label.Parent = gainContainer

	local tween = TweenService:Create(
		label,
		TweenInfo.new(1,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
		{
			Position = UDim2.new(0.5,-50,-0.5,0),
			TextTransparency = 1
		}
	)

	tween:Play()

	tween.Completed:Connect(function()
		label:Destroy()
	end)

end

--------------------------------------------------
-- POINT EVENT
--------------------------------------------------

pointsEvent.OnClientEvent:Connect(function(points)

	if totalPoints == nil then
		-- โหลดครั้งแรก
		totalPoints = points
	else
		-- ได้คะแนนเพิ่ม
		totalPoints += points
	end

	pointsLabel.Text = "Points: "..totalPoints

	createFloating(points)

	--------------------------------
	-- POP ANIMATION
	--------------------------------

	pointsLabel:TweenSize(
		UDim2.new(1.1,0,1.1,0),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Quad,
		0.1,
		true
	)

	task.wait(0.1)

	pointsLabel:TweenSize(
		UDim2.new(1,0,1,0),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Quad,
		0.1,
		true
	)

end)