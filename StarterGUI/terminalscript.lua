local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("RobotRemotes")
local ExecuteCommand = remotes:WaitForChild("ExecuteCommand")

local saveCode = remotes:WaitForChild("SaveCode")
local loadCode = remotes:WaitForChild("LoadCode")

local gui = script.Parent
local frame = gui:WaitForChild("TerminalFrame")

--------------------------------------------------
-- CODE BOX
--------------------------------------------------

local codeBox = frame:WaitForChild("ScrollingFrame")
local codeText = codeBox:WaitForChild("CodeText")

--------------------------------------------------
-- AUTO SCROLL SIZE
--------------------------------------------------

codeText:GetPropertyChangedSignal("Text"):Connect(function()

	local lines = select(2, codeText.Text:gsub("\n","")) + 1
	local height = lines * 22

	if height < 150 then
		height = 150
	end

	codeText.Size = UDim2.new(1,-10,0,height)
	codeBox.CanvasSize = UDim2.new(0,0,0,height + 20)

	-- ⭐ เช็คว่ากำลังพิมพ์ท้ายข้อความหรือไม่
	local cursor = codeText.CursorPosition
	local textLength = #codeText.Text

	if cursor ~= -1 and cursor >= textLength - 2 then
		local maxScroll = math.max(0, (height + 20) - codeBox.AbsoluteSize.Y)
		codeBox.CanvasPosition = Vector2.new(0, maxScroll)
	end

end)

--------------------------------------------------
-- BUTTONS
--------------------------------------------------

local runButton = frame:WaitForChild("RunButton")
local clearButton = frame:WaitForChild("ClearButton")
local exampleButton = frame:WaitForChild("ExampleButton")
local loopToggle = frame:WaitForChild("LoopToggle")

local outputLabel = frame:WaitForChild("OutputLabel")

local openButton = gui:WaitForChild("OpenTerminalButton")
local closeButton = frame:WaitForChild("CloseButton")

--------------------------------------------------
-- VARIABLES
--------------------------------------------------

local loopMode = false
local running = false

--------------------------------------------------
-- TERMINAL OUTPUT
--------------------------------------------------

local function printOutput(text)

	outputLabel.Text = text

end

--------------------------------------------------
-- RUN CODE
--------------------------------------------------

local function runCode()

	if running then return end
	running = true

	repeat

		local code = codeText.Text

		for line in string.gmatch(code,"[^\n]+") do

			line = string.lower(line)

			--------------------------------
			-- WALK
			--------------------------------

			local direction = string.match(line,"walk%((.-)%)")

			if direction then

				ExecuteCommand:FireServer("walk",direction)
				printOutput("Robot walking "..direction)

			end

			--------------------------------
			-- PLANT
			--------------------------------

			local crop = string.match(line,"plant%((.-)%)")

			if crop then

				ExecuteCommand:FireServer("plant",crop)
				printOutput("Planting "..crop)

			end

			--------------------------------
			-- HARVEST
			--------------------------------

			if string.find(line,"harvest") then

				ExecuteCommand:FireServer("harvest")
				printOutput("Harvesting crop")

			end

			--------------------------------
			-- DELAY
			--------------------------------

			local delayTime = string.match(line,"delay%((.-)%)")

			if delayTime then

				local t = tonumber(delayTime)

				if t then

					printOutput("Waiting "..t.." seconds")
					task.wait(t)

				end

			end

			task.wait(0.2)

		end

	until loopMode == false

	running = false

end

--------------------------------------------------
-- RUN BUTTON
--------------------------------------------------

runButton.MouseButton1Click:Connect(function()

	runCode()

end)

--------------------------------------------------
-- CLEAR BUTTON
--------------------------------------------------

clearButton.MouseButton1Click:Connect(function()

	codeText.Text = ""
	codeText:CaptureFocus()
	printOutput("Terminal cleared")


end)

--------------------------------------------------
-- EXAMPLE BUTTON
--------------------------------------------------

exampleButton.MouseButton1Click:Connect(function()

	codeText.Text =
[[walk(north)
plant(corn)
delay(5)
harvest()

[if(!plant())
plant(corn)
walk(north)
else
walk(south)] ]]

	printOutput("Example code loaded")

end)

--------------------------------------------------
-- LOOP TOGGLE
--------------------------------------------------

loopToggle.MouseButton1Click:Connect(function()

	loopMode = not loopMode

	if loopMode then

		loopToggle.Text = "Loop: ON"
		printOutput("Loop mode enabled")

	else

		loopToggle.Text = "Loop: OFF"
		printOutput("Loop mode disabled")

	end

end)

--------------------------------------------------
-- OPEN TERMINAL
--------------------------------------------------

openButton.MouseButton1Click:Connect(function()

	frame.Visible = true

end)

--------------------------------------------------
-- CLOSE TERMINAL
--------------------------------------------------

closeButton.MouseButton1Click:Connect(function()

	frame.Visible = false

end)

--------------------------------------------------
-- DRAG TERMINAL WINDOW
--------------------------------------------------

local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragInput
local dragStart
local startPos

frame.Active = true

frame.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end

end)

frame.InputChanged:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end

end)

UserInputService.InputChanged:Connect(function(input)

	if input == dragInput and dragging then

		local delta = input.Position - dragStart

		local newX = startPos.X.Offset + delta.X
		local newY = startPos.Y.Offset + delta.Y

		local screen = gui.AbsoluteSize
		local size = frame.AbsoluteSize

		newX = math.clamp(newX,0,screen.X - size.X)
		newY = math.clamp(newY,0,screen.Y - size.Y)

		frame.Position = UDim2.new(0,newX,0,newY)

	end

end)




loadCode.OnClientEvent:Connect(function(text)
	codeText.Text = text
	printOutput("Code loaded from last session")
end)

-- Auto-save every 30 seconds
task.spawn(function()
	while true do
		task.wait(30)
		if codeText.Text ~= "" then
			saveCode:FireServer(codeText.Text)
		end
	end
end)

-- Save when player closes the terminal
closeButton.MouseButton1Click:Connect(function()
	saveCode:FireServer(codeText.Text)
end)