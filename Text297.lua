repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local placeId = game.PlaceId

-------------------------------------------------
-- GUI PRINCIPAL
-------------------------------------------------

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ServerBrowserPro"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 520, 0, 300) -- ALTURA 300
main.Position = UDim2.new(0.5, -260, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(25,25,25)
main.Parent = screenGui
Instance.new("UICorner", main)

-------------------------------------------------
-- TITULO
-------------------------------------------------

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,35)
title.BackgroundColor3 = Color3.fromRGB(30,30,30)
title.Text = "SERVER BROWSER PRO"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = main
Instance.new("UICorner", title)

-------------------------------------------------
-- DRAG COMPATIBLE PC + MOVIL
-------------------------------------------------

local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil

local function update(input)
	local delta = input.Position - dragStart
	main.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		
		dragging = true
		dragStart = input.Position
		startPos = main.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)

-------------------------------------------------
-- TABS
-------------------------------------------------

local tabButtons = Instance.new("Frame", main)
tabButtons.Size = UDim2.new(1,0,0,35)
tabButtons.Position = UDim2.new(0,0,0,40)
tabButtons.BackgroundTransparency = 1

local contentFrame = Instance.new("Frame", main)
contentFrame.Size = UDim2.new(1,-20,1,-120)
contentFrame.Position = UDim2.new(0,10,0,80)
contentFrame.BackgroundTransparency = 1

local function createTabButton(text, position)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.33,0,1,0)
	b.Position = UDim2.new(position,0,0,0)
	b.BackgroundColor3 = Color3.fromRGB(40,40,40)
	b.TextColor3 = Color3.new(1,1,1)
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.Parent = tabButtons
	Instance.new("UICorner", b)
	return b
end

local tab1 = createTabButton("Servers",0)
local tab2 = createTabButton("Join by ID",0.33)
local tab3 = createTabButton("Copy IDs",0.66)

-------------------------------------------------
-- SUBMENUS
-------------------------------------------------

local function createPage()
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1,0,1,0)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = contentFrame
	return f
end

local page1 = createPage()
local page2 = createPage()
local page3 = createPage()
page1.Visible = true

local function switchPage(page)
	page1.Visible = false
	page2.Visible = false
	page3.Visible = false
	page.Visible = true
end

tab1.MouseButton1Click:Connect(function() switchPage(page1) end)
tab2.MouseButton1Click:Connect(function() switchPage(page2) end)
tab3.MouseButton1Click:Connect(function() switchPage(page3) end)

-------------------------------------------------
-- PAGE 1 (LISTA + TELEPORT)
-------------------------------------------------

local scroll1 = Instance.new("ScrollingFrame", page1)
scroll1.Size = UDim2.new(1,0,1,0)
scroll1.CanvasSize = UDim2.new(0,0,0,0)
scroll1.ScrollBarThickness = 6
scroll1.BackgroundTransparency = 1

local layout1 = Instance.new("UIListLayout", scroll1)
layout1.Padding = UDim.new(0,6)

-------------------------------------------------
-- PAGE 2 (JOIN BY ID)
-------------------------------------------------

local box = Instance.new("TextBox", page2)
box.Size = UDim2.new(1,0,0,45)
box.PlaceholderText = "Enter Server ID..."
box.Text = "" -- YA NO DICE TEXTBOX
box.TextScaled = true
box.Font = Enum.Font.Gotham
box.BackgroundColor3 = Color3.fromRGB(40,40,40)
box.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", box)

local joinButton = Instance.new("TextButton", page2)
joinButton.Size = UDim2.new(1,0,0,45)
joinButton.Position = UDim2.new(0,0,0,60)
joinButton.Text = "JOIN SERVER"
joinButton.TextScaled = true
joinButton.Font = Enum.Font.GothamBold
joinButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
joinButton.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", joinButton)

joinButton.MouseButton1Click:Connect(function()
	if box.Text ~= "" then
		TeleportService:TeleportToPlaceInstance(placeId, box.Text, player)
	end
end)

-------------------------------------------------
-- PAGE 3 (COPY IDs)
-------------------------------------------------

local scroll3 = Instance.new("ScrollingFrame", page3)
scroll3.Size = UDim2.new(1,0,1,0)
scroll3.CanvasSize = UDim2.new(0,0,0,0)
scroll3.ScrollBarThickness = 6
scroll3.BackgroundTransparency = 1

local layout3 = Instance.new("UIListLayout", scroll3)
layout3.Padding = UDim.new(0,6)

-------------------------------------------------
-- FUNCIONES
-------------------------------------------------

local function copy(text)
	if setclipboard then
		setclipboard(text)
	end
end

local function createServerButton(parent, server, mode)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,-5,0,40)
	b.BackgroundColor3 = Color3.fromRGB(45,45,45)
	b.TextColor3 = Color3.new(1,1,1)
	b.TextScaled = true
	b.Font = Enum.Font.Gotham
	b.Text = server.id.." | "..server.playing.."/"..server.maxPlayers
	b.Parent = parent
	Instance.new("UICorner", b)

	if mode == "join" then
		b.MouseButton1Click:Connect(function()
			TeleportService:TeleportToPlaceInstance(placeId, server.id, player)
		end)
	elseif mode == "copy" then
		b.MouseButton1Click:Connect(function()
			copy(server.id)
		end)
	end
end

-------------------------------------------------
-- CARGAR SERVIDORES
-------------------------------------------------

local function loadServers()
	local cursor = ""
	local height1 = 0
	local height3 = 0

	local current = {
		id = game.JobId,
		playing = #Players:GetPlayers(),
		maxPlayers = Players.MaxPlayers
	}

	createServerButton(scroll3, current, "copy")
	height3 += 46

	repeat
		local url = "https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100"
		if cursor ~= "" then
			url = url.."&cursor="..cursor
		end

		local response = game:HttpGet(url)
		local data = HttpService:JSONDecode(response)

		for _, server in pairs(data.data) do
			if server.id ~= game.JobId then
				createServerButton(scroll1, server, "join")
				createServerButton(scroll3, server, "copy")
				height1 += 46
				height3 += 46
			end
		end

		scroll1.CanvasSize = UDim2.new(0,0,0,height1)
		scroll3.CanvasSize = UDim2.new(0,0,0,height3)

		cursor = data.nextPageCursor
	until not cursor
end

loadServers()
