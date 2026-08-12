--============================================================
-- AIMBOT
-- Premium Control Panel + Drawing ESP + Character Highlight
-- Made by seabur
--
-- HOTKEYS:
-- PageDown = Aimlock + Head Aim
-- V        = Toggle ALL ESP
-- RMB      = Hold Aimlock
--============================================================

--============================================================
-- SETTINGS
--============================================================

local ESP_ENABLED = true
local TEAM_CHECK = false

local FOV = 120
local LOCK_PART = "HumanoidRootPart"

local AIMLOCK_ENABLED = false
local HEAD_AIM_ENABLED = false

local CURRENT_TARGET = nil
local CURRENT_TARGET_DISTANCE = "N/A"

local CURRENT_THEME = "Dark"

--============================================================
-- SERVICES
--============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--============================================================
-- THEMES
--============================================================

local Themes = {

	Dark = {
		panel = Color3.fromRGB(20, 20, 23),
		button = Color3.fromRGB(26, 26, 29),
		buttonActive = Color3.fromRGB(48, 25, 28),

		border = Color3.fromRGB(88, 32, 35),
		accent = Color3.fromRGB(150, 0, 0),

		text = Color3.fromRGB(238, 238, 238),
		secondaryText = Color3.fromRGB(145, 145, 150),

		shadow = Color3.fromRGB(0, 0, 0)
	},

	Pearl = {
		panel = Color3.fromRGB(244, 243, 239),
		button = Color3.fromRGB(236, 235, 231),
		buttonActive = Color3.fromRGB(225, 211, 211),

		border = Color3.fromRGB(190, 184, 181),
		accent = Color3.fromRGB(145, 62, 66),

		text = Color3.fromRGB(35, 33, 36),
		secondaryText = Color3.fromRGB(85, 82, 87),

		shadow = Color3.fromRGB(70, 68, 68)
	},

	Purple = {
		panel = Color3.fromRGB(23, 20, 30),
		button = Color3.fromRGB(29, 25, 37),
		buttonActive = Color3.fromRGB(53, 39, 68),

		border = Color3.fromRGB(83, 59, 104),
		accent = Color3.fromRGB(132, 88, 170),

		text = Color3.fromRGB(238, 235, 242),
		secondaryText = Color3.fromRGB(154, 147, 164),

		shadow = Color3.fromRGB(0, 0, 0)
	}
}

local Theme = Themes[CURRENT_THEME]

--============================================================
-- ESP STORAGE
--============================================================

local ESP_CACHE = {}

--============================================================
-- SKELETON
--============================================================

local R15_BONES = {
	{"Head", "UpperTorso"},
	{"UpperTorso", "LowerTorso"},

	{"UpperTorso", "LeftUpperArm"},
	{"LeftUpperArm", "LeftLowerArm"},
	{"LeftLowerArm", "LeftHand"},

	{"UpperTorso", "RightUpperArm"},
	{"RightUpperArm", "RightLowerArm"},
	{"RightLowerArm", "RightHand"},

	{"LowerTorso", "LeftUpperLeg"},
	{"LeftUpperLeg", "LeftLowerLeg"},
	{"LeftLowerLeg", "LeftFoot"},

	{"LowerTorso", "RightUpperLeg"},
	{"RightUpperLeg", "RightLowerLeg"},
	{"RightLowerLeg", "RightFoot"}
}

local R6_BONES = {
	{"Head", "Torso"},
	{"Torso", "Left Arm"},
	{"Torso", "Right Arm"},
	{"Torso", "Left Leg"},
	{"Torso", "Right Leg"}
}

--============================================================
-- DRAWING CREATOR
--============================================================

local function CreateDrawing(className, properties)

	local object = Drawing.new(className)

	for property, value in pairs(properties) do
		object[property] = value
	end

	return object
end

--============================================================
-- HIDE ESP
--============================================================

local function HideESP(data)

	if not data then
		return
	end

	if data.Box then
		data.Box.Visible = false
	end

	if data.Text then
		data.Text.Visible = false
	end

	if data.HealthBackground then
		data.HealthBackground.Visible = false
	end

	if data.HealthBar then
		data.HealthBar.Visible = false
	end

	if data.Bones then
		for _, line in ipairs(data.Bones) do
			line.Visible = false
		end
	end

	if data.Highlight then
		data.Highlight.Enabled = false
	end
end

--============================================================
-- CREATE ESP
--============================================================

local function CreateESP(player)

	if player == LocalPlayer then
		return
	end

	if ESP_CACHE[player] then
		return
	end

	--========================================================
	-- BOX
	--========================================================

	local box = CreateDrawing("Square", {
		Color = Theme.accent,
		Thickness = 1,
		Filled = false,
		Visible = false
	})

	--========================================================
	-- PLAYER TEXT
	--========================================================

	local text = CreateDrawing("Text", {
		Color = Color3.fromRGB(255, 255, 255),
		Size = 14,
		Center = true,
		Outline = true,
		OutlineColor = Color3.fromRGB(10, 10, 10),
		Visible = false
	})

	--========================================================
	-- HEALTH BACKGROUND
	--========================================================

	local healthBackground = CreateDrawing("Square", {
		Color = Color3.fromRGB(8, 8, 8),
		Thickness = 1,
		Filled = true,
		Visible = false
	})

	--========================================================
	-- HEALTH BAR
	--========================================================

	local healthBar = CreateDrawing("Square", {
		Color = Color3.fromRGB(60, 190, 90),
		Thickness = 1,
		Filled = true,
		Visible = false
	})

	--========================================================
	-- SKELETON
	--========================================================

	local bones = {}

	for i = 1, #R15_BONES do

		bones[i] = CreateDrawing("Line", {
			Color = Theme.accent,
			Thickness = 1,
			Visible = false
		})

	end

	--========================================================
	-- CHARACTER HIGHLIGHT
	--========================================================

	local highlight = Instance.new("Highlight")

	highlight.Name = "AimbotESPHighlight"

	highlight.FillColor = Theme.accent
	highlight.FillTransparency = 0.78

	highlight.OutlineColor = Theme.accent
	highlight.OutlineTransparency = 0.15

	highlight.DepthMode = Enum.HighlightDepthMode.Occluded

	highlight.Enabled = false

	highlight.Parent = game:GetService("CoreGui")

	--========================================================
	-- CACHE
	--========================================================

	ESP_CACHE[player] = {
		Box = box,
		Text = text,
		HealthBackground = healthBackground,
		HealthBar = healthBar,
		Bones = bones,
		Highlight = highlight
	}
end

--============================================================
-- REMOVE ESP
--============================================================

local function RemoveESP(player)

	local data = ESP_CACHE[player]

	if not data then
		return
	end

	if data.Box then
		data.Box:Remove()
	end

	if data.Text then
		data.Text:Remove()
	end

	if data.HealthBackground then
		data.HealthBackground:Remove()
	end

	if data.HealthBar then
		data.HealthBar:Remove()
	end

	if data.Bones then
		for _, line in ipairs(data.Bones) do
			line:Remove()
		end
	end

	if data.Highlight then
		data.Highlight:Destroy()
	end

	ESP_CACHE[player] = nil
end

--============================================================
-- INITIAL PLAYERS
--============================================================

for _, player in ipairs(Players:GetPlayers()) do
	if player ~= LocalPlayer then
		CreateESP(player)
	end
end

--============================================================
-- PLAYER JOIN
--============================================================

Players.PlayerAdded:Connect(function(player)

	if player ~= LocalPlayer then
		CreateESP(player)
	end

end)

--============================================================
-- PLAYER LEAVE
--============================================================

Players.PlayerRemoving:Connect(function(player)

	RemoveESP(player)

	if CURRENT_TARGET == player then
		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"
	end

end)

--============================================================
-- GET BONE SET
--============================================================

local function GetBoneSet(character)

	if character:FindFirstChild("UpperTorso") then
		return R15_BONES
	end

	if character:FindFirstChild("Torso") then
		return R6_BONES
	end

	return nil
end

--============================================================
-- UPDATE ESP
--============================================================

local function UpdateESP()

	for player, data in pairs(ESP_CACHE) do

		if not ESP_ENABLED then
			HideESP(data)
			continue
		end

		local character = player.Character

		local humanoid =
			character
			and character:FindFirstChildOfClass("Humanoid")

		local rootPart =
			character
			and (
				character:FindFirstChild("HumanoidRootPart")
				or character.PrimaryPart
			)

		if not character
			or not humanoid
			or not rootPart
			or humanoid.Health <= 0 then

			HideESP(data)
			continue
		end

		--====================================================
		-- CHARACTER HIGHLIGHT
		--====================================================

		if data.Highlight then

			data.Highlight.Adornee = character

			data.Highlight.FillColor =
				Theme.accent

			data.Highlight.OutlineColor =
				Theme.accent

			data.Highlight.Enabled = true

		end

		--====================================================
		-- ROOT POSITION
		--====================================================

		local rootScreen, rootVisible =
			Camera:WorldToViewportPoint(
				rootPart.Position
			)

		if not rootVisible or rootScreen.Z <= 0 then

			if data.Highlight then
				data.Highlight.Enabled = true
			end

			data.Box.Visible = false
			data.Text.Visible = false
			data.HealthBackground.Visible = false
			data.HealthBar.Visible = false

			for _, line in ipairs(data.Bones) do
				line.Visible = false
			end

			continue
		end

		--====================================================
		-- BOX SIZE
		--====================================================

		local distance = rootScreen.Z

		local boxHeight =
			math.clamp(
				3000 / distance,
				20,
				600
			)

		local boxWidth =
			boxHeight * 0.48

		local boxX =
			rootScreen.X - boxWidth / 2

		local boxY =
			rootScreen.Y - boxHeight / 2

		--====================================================
		-- BOX
		--====================================================

		data.Box.Color =
			Theme.accent

		data.Box.Position =
			Vector2.new(
				boxX,
				boxY
			)

		data.Box.Size =
			Vector2.new(
				boxWidth,
				boxHeight
			)

		data.Box.Visible = true

		--====================================================
		-- NAME + HEALTH TEXT
		--====================================================

		local health =
			math.max(
				0,
				math.floor(
					humanoid.Health
				)
			)

		local maxHealth =
			math.max(
				1,
				math.floor(
					humanoid.MaxHealth
				)
			)

		data.Text.Color =
			Color3.fromRGB(
				255,
				255,
				255
			)

		data.Text.OutlineColor =
			Color3.fromRGB(
				10,
				10,
				10
			)

		data.Text.Text =
			string.format(
				"%s [%d/%d]",
				player.Name,
				health,
				maxHealth
			)

		data.Text.Position =
			Vector2.new(
				rootScreen.X,
				boxY - 18
			)

		data.Text.Visible = true

		--====================================================
		-- DYNAMIC HEALTH BAR
		--====================================================

		local healthRatio =
			math.clamp(
				humanoid.Health /
				humanoid.MaxHealth,
				0,
				1
			)

		local barWidth = 4

		local barX =
			boxX - 8

		data.HealthBackground.Color =
			Color3.fromRGB(
				8,
				8,
				8
			)

		data.HealthBackground.Position =
			Vector2.new(
				barX,
				boxY
			)

		data.HealthBackground.Size =
			Vector2.new(
				barWidth,
				boxHeight
			)

		data.HealthBackground.Visible = true

		local currentHealthHeight =
			boxHeight * healthRatio

		data.HealthBar.Color =
			Color3.fromRGB(
				60,
				190,
				90
			)

		data.HealthBar.Position =
			Vector2.new(
				barX,
				boxY
					+ boxHeight
					- currentHealthHeight
			)

		data.HealthBar.Size =
			Vector2.new(
				barWidth,
				currentHealthHeight
			)

		data.HealthBar.Visible =
			healthRatio > 0

		--====================================================
		-- SKELETON
		--====================================================

		local boneSet =
			GetBoneSet(character)

		if not boneSet then

			for _, line in ipairs(data.Bones) do
				line.Visible = false
			end

			continue
		end

		for index, bonePair in ipairs(boneSet) do

			local line =
				data.Bones[index]

			if not line then
				continue
			end

			local partA =
				character:FindFirstChild(
					bonePair[1]
				)

			local partB =
				character:FindFirstChild(
					bonePair[2]
				)

			if not partA or not partB then

				line.Visible = false
				continue

			end

			local positionA, visibleA =
				Camera:WorldToViewportPoint(
					partA.Position
				)

			local positionB, visibleB =
				Camera:WorldToViewportPoint(
					partB.Position
				)

			if visibleA
				and visibleB
				and positionA.Z > 0
				and positionB.Z > 0 then

				line.Color =
					Theme.accent

				line.From =
					Vector2.new(
						positionA.X,
						positionA.Y
					)

				line.To =
					Vector2.new(
						positionB.X,
						positionB.Y
					)

				line.Visible = true

			else

				line.Visible = false

			end

		end

		for i = #boneSet + 1, #data.Bones do
			data.Bones[i].Visible = false
		end

	end
end

--============================================================
-- ESP RENDER LOOP
--============================================================

RunService.RenderStepped:Connect(function()
	UpdateESP()
end)

--============================================================
-- AIM TARGET
--============================================================

local function GetClosestTarget()

	local closestTarget = nil
	local shortestDistance = math.huge

	local screenCenter =
		Camera.ViewportSize / 2

	local localCharacter =
		LocalPlayer.Character

	local localRoot =
		localCharacter
		and localCharacter:FindFirstChild(
			"HumanoidRootPart"
		)

	local playerPosition =
		localRoot
		and localRoot.Position
		or Vector3.zero

	for _, player in ipairs(Players:GetPlayers()) do

		if player ~= LocalPlayer
			and player.Character then

			local character =
				player.Character

			local targetPart

			if HEAD_AIM_ENABLED then
				targetPart =
					character:FindFirstChild("Head")
			else
				targetPart =
					character:FindFirstChild(LOCK_PART)
			end

			local humanoid =
				character:FindFirstChildOfClass(
					"Humanoid"
				)

			if targetPart
				and humanoid
				and humanoid.Health > 0 then

				local distanceFromPlayer =
					(
						playerPosition
						- targetPart.Position
					).Magnitude

				local screenPoint, onScreen =
					Camera:WorldToViewportPoint(
						targetPart.Position
					)

				local distanceOnScreen =
					(
						Vector2.new(
							screenPoint.X,
							screenPoint.Y
						)
						- screenCenter
					).Magnitude

				if onScreen
					and distanceOnScreen <= FOV
					and distanceOnScreen < shortestDistance then

					if not TEAM_CHECK
						or player.Team ~= LocalPlayer.Team then

						closestTarget =
							player

						shortestDistance =
							distanceOnScreen

						CURRENT_TARGET_DISTANCE =
							math.floor(
								distanceFromPlayer
							)

					end
				end
			end
		end
	end

	return closestTarget
end

--============================================================
-- AIMLOCK
--============================================================

local function LockOnTarget()

	if not CURRENT_TARGET then
		return
	end

	local character =
		CURRENT_TARGET.Character

	if not character then

		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"

		return
	end

	local targetPart

	if HEAD_AIM_ENABLED then
		targetPart =
			character:FindFirstChild("Head")
	else
		targetPart =
			character:FindFirstChild(LOCK_PART)
	end

	local humanoid =
		character:FindFirstChildOfClass(
			"Humanoid"
		)

	if not targetPart
		or not humanoid
		or humanoid.Health <= 0 then

		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"

		return
	end

	local velocity =
		targetPart.AssemblyLinearVelocity

	local distance =
		tonumber(
			CURRENT_TARGET_DISTANCE
		)
		or 0

	local prediction =
		math.clamp(
			0.05 + distance / 2000,
			0.02,
			0.1
		)

	local predictedPosition =
		targetPart.Position
		+ velocity * prediction

	local targetCFrame =
		CFrame.new(
			Camera.CFrame.Position,
			predictedPosition
		)

	Camera.CFrame =
		Camera.CFrame:Lerp(
			targetCFrame,
			0.2
		)
end

--============================================================
-- AIM LOOP
--============================================================

RunService.RenderStepped:Connect(function()

	if not AIMLOCK_ENABLED then

		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"

		return
	end

	if not UserInputService:IsMouseButtonPressed(
		Enum.UserInputType.MouseButton2
	) then

		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"

		return
	end

	if not CURRENT_TARGET then
		CURRENT_TARGET = GetClosestTarget()
	end

	if CURRENT_TARGET then
		LockOnTarget()
	end

end)

--============================================================
-- CONTROL PANEL
--============================================================

local PlayerGui =
	LocalPlayer:WaitForChild("PlayerGui")

local oldGUI =
	PlayerGui:FindFirstChild(
		"Aimlock_GUI"
	)

if oldGUI then
	oldGUI:Destroy()
end

local ScreenGui =
	Instance.new("ScreenGui")

ScreenGui.Name =
	"Aimlock_GUI"

ScreenGui.ResetOnSpawn =
	false

ScreenGui.ZIndexBehavior =
	Enum.ZIndexBehavior.Sibling

ScreenGui.Parent =
	PlayerGui

--============================================================
-- DRAG CONTAINER
--============================================================

local DragContainer =
	Instance.new("Frame")

DragContainer.Name =
	"DragContainer"

DragContainer.Size =
	UDim2.new(
		0,
		230,
		0,
		270
	)

DragContainer.Position =
	UDim2.new(
		1,
		-245,
		0,
		40
	)

DragContainer.BackgroundTransparency =
	1

DragContainer.BorderSizePixel =
	0

DragContainer.Active =
	true

DragContainer.Draggable =
	true

DragContainer.Parent =
	ScreenGui

--============================================================
-- SHADOW
--============================================================

local Shadow =
	Instance.new("Frame")

Shadow.Size =
	UDim2.new(
		0,
		226,
		0,
		266
	)

Shadow.Position =
	UDim2.new(
		0,
		4,
		0,
		7
	)

Shadow.BackgroundColor3 =
	Theme.shadow

Shadow.BackgroundTransparency =
	0.72

Shadow.BorderSizePixel =
	0

Shadow.ZIndex =
	1

Shadow.Parent =
	DragContainer

local shadowCorner =
	Instance.new("UICorner")

shadowCorner.CornerRadius =
	UDim.new(
		0,
		14
	)

shadowCorner.Parent =
	Shadow

--============================================================
-- MAIN PANEL
--============================================================

local Frame =
	Instance.new("Frame")

Frame.Size =
	UDim2.new(
		0,
		220,
		0,
		260
	)

Frame.Position =
	UDim2.new(
		0,
		0,
		0,
		0
	)

Frame.BackgroundColor3 =
	Theme.panel

Frame.BorderSizePixel =
	1

Frame.BorderColor3 =
	Theme.border

Frame.ZIndex =
	2

Frame.Parent =
	DragContainer

local frameCorner =
	Instance.new("UICorner")

frameCorner.CornerRadius =
	UDim.new(
		0,
		14
	)

frameCorner.Parent =
	Frame

--============================================================
-- HEADER
--============================================================

local Title =
	Instance.new("TextLabel")

Title.Size =
	UDim2.new(
		1,
		-20,
		0,
		24
	)

Title.Position =
	UDim2.new(
		0,
		10,
		0,
		8
	)

Title.BackgroundTransparency =
	1

Title.Text =
	"AIMBOT"

Title.TextColor3 =
	Theme.text

Title.TextSize =
	18

Title.Font =
	Enum.Font.GothamBold

Title.TextXAlignment =
	Enum.TextXAlignment.Left

Title.ZIndex =
	3

Title.Parent =
	Frame

local Subtitle =
	Instance.new("TextLabel")

Subtitle.Size =
	UDim2.new(
		1,
		-20,
		0,
		15
	)

Subtitle.Position =
	UDim2.new(
		0,
		11,
		0,
		31
	)

Subtitle.BackgroundTransparency =
	1

Subtitle.Text =
	"CONTROL PANEL"

Subtitle.TextColor3 =
	Theme.secondaryText

Subtitle.TextSize =
	9

Subtitle.Font =
	Enum.Font.GothamMedium

Subtitle.TextXAlignment =
	Enum.TextXAlignment.Left

Subtitle.ZIndex =
	3

Subtitle.Parent =
	Frame

local Divider =
	Instance.new("Frame")

Divider.Size =
	UDim2.new(
		1,
		-20,
		0,
		1
	)

Divider.Position =
	UDim2.new(
		0,
		10,
		0,
		52
	)

Divider.BackgroundColor3 =
	Theme.border

Divider.BorderSizePixel =
	0

Divider.ZIndex =
	3

Divider.Parent =
	Frame

--============================================================
-- BUTTON REFERENCES
--============================================================

local AimlockButton
local HeadAimButton
local ESPButton
local ThemeButton

local DistanceLabel
local Credit

--============================================================
-- BUTTON STATE
--============================================================

local function UpdateButtonState(button, enabled)

	if not button then
		return
	end

	button.BackgroundColor3 =
		enabled
		and Theme.buttonActive
		or Theme.button

	local stroke =
		button:FindFirstChild(
			"StateStroke"
		)

	if stroke then

		stroke.Color =
			enabled
			and Theme.accent
			or Theme.border

		stroke.Transparency =
			enabled
			and 0
			or 0.35

	end

	local label =
		button:FindFirstChild(
			"Label"
		)

	if label then
		label.TextColor3 =
			Theme.text
	end
end

--============================================================
-- BUTTON CREATOR
--============================================================

local function CreateButton(name, y)

	local button =
		Instance.new("TextButton")

	button.Size =
		UDim2.new(
			1,
			-20,
			0,
			34
		)

	button.Position =
		UDim2.new(
			0,
			10,
			0,
			y
		)

	button.BackgroundColor3 =
		Theme.button

	button.BorderSizePixel =
		0

	button.AutoButtonColor =
		false

	button.Text =
		""

	button.ZIndex =
		3

	button.Parent =
		Frame

	local corner =
		Instance.new("UICorner")

	corner.CornerRadius =
		UDim.new(
			0,
			9
		)

	corner.Parent =
		button

	local stroke =
		Instance.new("UIStroke")

	stroke.Name =
		"StateStroke"

	stroke.Thickness =
		1

	stroke.Color =
		Theme.border

	stroke.Transparency =
		0.35

	stroke.Parent =
		button

	local label =
		Instance.new("TextLabel")

	label.Name =
		"Label"

	label.Size =
		UDim2.new(
			1,
			-20,
			1,
			0
		)

	label.Position =
		UDim2.new(
		0,
		12,
		0,
		0
	)

	label.BackgroundTransparency =
		1

	label.Text =
		name

	label.TextColor3 =
		Theme.text

	label.TextSize =
		13

	label.Font =
		Enum.Font.GothamMedium

	label.TextXAlignment =
		Enum.TextXAlignment.Left

	label.ZIndex =
		4

	label.Parent =
		button

	return button
end

--============================================================
-- AIMLOCK BUTTON
--============================================================

AimlockButton =
	CreateButton(
		"Aimlock",
		64
	)

AimlockButton.MouseButton1Click:Connect(function()

	AIMLOCK_ENABLED =
		not AIMLOCK_ENABLED

	if not AIMLOCK_ENABLED then
		CURRENT_TARGET = nil
		CURRENT_TARGET_DISTANCE = "N/A"
	end

	UpdateButtonState(
		AimlockButton,
		AIMLOCK_ENABLED
	)

end)

--============================================================
-- HEAD AIM BUTTON
--============================================================

HeadAimButton =
	CreateButton(
		"Head Aim",
		104
	)

HeadAimButton.MouseButton1Click:Connect(function()

	HEAD_AIM_ENABLED =
		not HEAD_AIM_ENABLED

	UpdateButtonState(
		HeadAimButton,
		HEAD_AIM_ENABLED
	)

end)

--============================================================
-- ESP BUTTON
--============================================================

ESPButton =
	CreateButton(
		"ESP",
		144
	)

ESPButton.MouseButton1Click:Connect(function()

	ESP_ENABLED =
		not ESP_ENABLED

	if not ESP_ENABLED then

		for _, data in pairs(ESP_CACHE) do
			HideESP(data)
		end

	end

	UpdateButtonState(
		ESPButton,
		ESP_ENABLED
	)

end)

--============================================================
-- THEME BUTTON
--============================================================

ThemeButton =
	CreateButton(
		"Appearance: " .. CURRENT_THEME,
		184
	)

ThemeButton.MouseButton1Click:Connect(function()

	--========================================================
	-- CYCLE THEME
	--========================================================

	if CURRENT_THEME == "Dark" then

		CURRENT_THEME = "Pearl"

	elseif CURRENT_THEME == "Pearl" then

		CURRENT_THEME = "Purple"

	else

		CURRENT_THEME = "Dark"

	end

	Theme =
		Themes[CURRENT_THEME]

	--========================================================
	-- PANEL
	--========================================================

	Frame.BackgroundColor3 =
		Theme.panel

	Frame.BorderColor3 =
		Theme.border

	Shadow.BackgroundColor3 =
		Theme.shadow

	--========================================================
	-- HEADER
	--========================================================

	Title.TextColor3 =
		Theme.text

	Subtitle.TextColor3 =
		Theme.secondaryText

	Divider.BackgroundColor3 =
		Theme.border

	--========================================================
	-- UPDATE ALL BUTTONS
	--========================================================
	-- This fixes the Appearance button staying black
	-- when switching to Pearl.

	local allButtons = {
		AimlockButton,
		HeadAimButton,
		ESPButton,
		ThemeButton
	}

	for _, button in ipairs(allButtons) do

		if button then

			-- Reset every button to the new theme's
			-- normal background first.
			button.BackgroundColor3 =
				Theme.button

			local label =
				button:FindFirstChild(
					"Label"
				)

			if label then

				label.TextColor3 =
					Theme.text

			end

			local stroke =
				button:FindFirstChild(
					"StateStroke"
				)

			if stroke then

				stroke.Color =
					Theme.border

				stroke.Transparency =
					0.35

			end

		end
	end

	--========================================================
	-- RESTORE ACTIVE STATES
	--========================================================

	UpdateButtonState(
		AimlockButton,
		AIMLOCK_ENABLED
	)

	UpdateButtonState(
		HeadAimButton,
		HEAD_AIM_ENABLED
	)

	UpdateButtonState(
		ESPButton,
		ESP_ENABLED
	)

	--========================================================
	-- APPEARANCE TEXT
	--========================================================

	local themeLabel =
		ThemeButton:FindFirstChild(
			"Label"
		)

	if themeLabel then

		themeLabel.Text =
			"Appearance: "
			.. CURRENT_THEME

		themeLabel.TextColor3 =
			Theme.text

	end

	--========================================================
	-- DISTANCE + CREDIT
	--========================================================

	if DistanceLabel then

		DistanceLabel.TextColor3 =
			Theme.secondaryText

	end

	if Credit then

		Credit.TextColor3 =
			Theme.secondaryText

	end

	--========================================================
	-- UPDATE ESP COLORS
	--========================================================

	for _, data in pairs(ESP_CACHE) do

		if data.Box then

			data.Box.Color =
				Theme.accent

		end

		if data.Bones then

			for _, line in ipairs(data.Bones) do

				line.Color =
					Theme.accent

			end

		end

		if data.Highlight then

			data.Highlight.FillColor =
				Theme.accent

			data.Highlight.OutlineColor =
				Theme.accent

		end

	end

end)

--============================================================
-- DISTANCE
--============================================================

DistanceLabel =
	Instance.new("TextLabel")

DistanceLabel.Size =
	UDim2.new(
		0,
		180,
		0,
		18
	)

DistanceLabel.Position =
	UDim2.new(
		0,
		10,
		0,
		222
	)

DistanceLabel.BackgroundTransparency =
	1

DistanceLabel.Text =
	"Distance  •  N/A"

DistanceLabel.TextColor3 =
	Theme.secondaryText

DistanceLabel.TextSize =
	10

DistanceLabel.Font =
	Enum.Font.GothamMedium

DistanceLabel.TextXAlignment =
	Enum.TextXAlignment.Left

DistanceLabel.ZIndex =
	3

DistanceLabel.Parent =
	Frame

--============================================================
-- CREDIT
--============================================================

Credit =
	Instance.new("TextLabel")

Credit.Size =
	UDim2.new(
		0,
		100,
		0,
		14
	)

Credit.Position =
	UDim2.new(
		1,
		-108,
		1,
		-19
	)

Credit.BackgroundTransparency =
	1

Credit.Text =
	"made by seabur"

Credit.TextColor3 =
	Theme.secondaryText

Credit.TextTransparency =
	0.25

Credit.TextSize =
	8

Credit.Font =
	Enum.Font.Gotham

Credit.TextXAlignment =
	Enum.TextXAlignment.Right

Credit.ZIndex =
	3

Credit.Parent =
	Frame

--============================================================
-- DISTANCE UPDATE
--============================================================

RunService.RenderStepped:Connect(function()

	DistanceLabel.Text =
		"Distance  •  "
		.. tostring(CURRENT_TARGET_DISTANCE)
		.. "m"

end)

--============================================================
-- KEYBOARD CONTROLS
--============================================================

UserInputService.InputBegan:Connect(function(
	input,
	gameProcessed
)

	if gameProcessed then
		return
	end

	--========================================================
	-- V = ENTIRE ESP
	--========================================================

	if input.KeyCode == Enum.KeyCode.V then

		ESP_ENABLED =
			not ESP_ENABLED

		if not ESP_ENABLED then

			for _, data in pairs(ESP_CACHE) do
				HideESP(data)
			end

		end

		UpdateButtonState(
			ESPButton,
			ESP_ENABLED
		)

	--========================================================
	-- PAGEDOWN = AIMLOCK + HEAD AIM
	--========================================================

	elseif input.KeyCode == Enum.KeyCode.PageDown then

		AIMLOCK_ENABLED =
			not AIMLOCK_ENABLED

		HEAD_AIM_ENABLED =
			AIMLOCK_ENABLED

		if not AIMLOCK_ENABLED then

			CURRENT_TARGET = nil
			CURRENT_TARGET_DISTANCE = "N/A"

		end

		UpdateButtonState(
			AimlockButton,
			AIMLOCK_ENABLED
		)

		UpdateButtonState(
			HeadAimButton,
			HEAD_AIM_ENABLED
		)

	end

end)

--============================================================
-- INITIAL STATES
--============================================================

UpdateButtonState(
	AimlockButton,
	AIMLOCK_ENABLED
)

UpdateButtonState(
	HeadAimButton,
	HEAD_AIM_ENABLED
)

UpdateButtonState(
	ESPButton,
	ESP_ENABLED
)
