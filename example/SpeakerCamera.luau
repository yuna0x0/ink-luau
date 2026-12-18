--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- A close view of the character who speaks: a longer lens, black bars, a soft
-- background and a slow approach. Players do not stand in the picture.
-- Afterwards the camera returns to the player.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local MOVE = TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local APPROACH = TweenInfo.new(14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local LENS = 40
local BAR = 0.09
local RENDER_NAME = "FerrySpeakerCamera"

local SpeakerCamera = {}

local current: Model? = nil
local home: { frame: CFrame, focus: CFrame, lens: number, origin: Vector3, mode: Enum.CameraType }? =
	nil
local render: ((Camera, number) -> ())? = nil

local bars: { Frame } = {}
local blur = Instance.new("DepthOfFieldEffect")
blur.Enabled = false
blur.FarIntensity = 0
blur.InFocusRadius = 6
blur.NearIntensity = 0
blur.Parent = Lighting

local function createBars()
	local gui = Instance.new("ScreenGui")
	gui.DisplayOrder = 5
	gui.Name = "CinemaBars"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.None
	for side = 0, 1 do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0, side)
		bar.BackgroundColor3 = Color3.new(0, 0, 0)
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromScale(0, side)
		bar.Size = UDim2.fromScale(1, 0)
		bar.Parent = gui
		table.insert(bars, bar)
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end
createBars()

local function playerRoot(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character.PrimaryPart else nil
end

-- Waits until the change is complete.
local function animate(object: Instance, info: TweenInfo, goal: { [string]: any })
	if GuiService.ReducedMotionEnabled then
		for name, value in goal do
			(object :: any)[name] = value
		end
		return
	end
	local tween = TweenService:Create(object, info, goal)
	tween:Play()
	tween.Completed:Wait()
end

-- Only this client hides the players. The scripts of the default camera set the
-- transparency too, so it is set in each frame.
local hiding: RBXScriptConnection? = nil
-- Things that stay visible on a transparent part, with the value to restore
local switched: { [any]: { name: string, value: any } } = {}
local DRAWN = {
	"Beam",
	"Fire",
	"Highlight",
	"LayerCollector",
	"Light",
	"ParticleEmitter",
	"Smoke",
	"Sparkles",
	"Trail",
}

local function switch(object: any, name: string, value: any)
	if object[name] ~= value then
		switched[object] = { name = name, value = object[name] }
		object[name] = value
	end
end

local function hide(object: any)
	if object:IsA("BasePart") or object:IsA("Decal") then
		object.LocalTransparencyModifier = 1
	elseif object:IsA("Humanoid") then
		-- The name above the head
		switch(object, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
	else
		for _, class in DRAWN do
			if object:IsA(class) then
				switch(object, "Enabled", false)
				return
			end
		end
	end
end

local function eachPart(action: (object: any) -> ())
	for _, player in Players:GetPlayers() do
		if player.Character then
			for _, object in player.Character:GetDescendants() do
				action(object)
			end
		end
	end
end

local function hidePlayers()
	hiding = hiding or RunService.PreRender:Connect(function()
		eachPart(hide)
	end)
end

local function showPlayers()
	if hiding then
		hiding:Disconnect()
		hiding = nil
	end
	eachPart(function(object)
		if object:IsA("BasePart") or object:IsA("Decal") then
			object.LocalTransparencyModifier = 0
		end
	end)
	for object, before in switched do
		object[before.name] = before.value
	end
	table.clear(switched)
end

local function setEffects(on: boolean)
	blur.Enabled = true
	task.spawn(animate, blur, MOVE, { FarIntensity = if on then 0.55 else 0 })
	for _, bar in bars do
		task.spawn(animate, bar, MOVE, { Size = UDim2.fromScale(1, if on then BAR else 0) })
	end
end

-- Hold the last shot after the approach ends. The default camera can regain
-- control during a conversation, including when Studio restores its camera.
local function update(dt: number)
	local camera = Workspace.CurrentCamera
	if camera and render then
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		render(camera, dt)
	end
end

local function ease(seconds: number, info: TweenInfo): number
	return TweenService:GetValue(
		math.clamp(seconds / info.Time, 0, 1),
		info.EasingStyle,
		info.EasingDirection
	)
end

-- Replacing the render function cancels any previous move, including a
-- return to the player that was interrupted by a new conversation.
local function transition(goal: CFrame, focus: CFrame, lens: number, approach: CFrame?)
	local camera = Workspace.CurrentCamera
	local start, startFocus, startLens = camera.CFrame, camera.Focus, camera.FieldOfView
	local elapsed = 0
	render = function(view: Camera, dt: number)
		elapsed += dt
		local reduced = GuiService.ReducedMotionEnabled
		local alpha = if reduced then 1 else ease(elapsed, MOVE)
		local destination, target = goal, focus
		local saved = home
		if approach and not reduced then
			destination = goal:Lerp(approach, ease(elapsed - MOVE.Time, APPROACH))
		elseif not approach and saved then
			local player = playerRoot()
			if player then
				local offset = player.Position - saved.origin
				destination += offset
				target += offset
			end
		end
		view.CFrame = start:Lerp(destination, alpha)
		view.Focus = startFocus:Lerp(target, alpha)
		view.FieldOfView = startLens + (lens - startLens) * alpha
		if not approach and saved and alpha >= 1 then
			RunService:UnbindFromRenderStep(RENDER_NAME)
			render = nil
			home = nil
			view.CameraType = saved.mode
			showPlayers()
			blur.Enabled = false
		end
	end
end

-- Moves the camera to a picture of the speaker that fits the screen.
local function frame(character: Model)
	local root = character.PrimaryPart
	if not root then
		return
	end
	local camera = Workspace.CurrentCamera

	-- From the front and a little to the side, with the face above the box. A tall
	-- screen shows less to the sides, so stay further away.
	local size = camera.ViewportSize
	local distance = if size.X < size.Y then 14 else 10
	local head = character:FindFirstChild("Head")
	local face = if head and head:IsA("BasePart") then head.Position else root.Position
	local direction = (root.CFrame * CFrame.Angles(0, math.rad(-32), 0)).LookVector
	local from = face + direction * distance + Vector3.yAxis * 0.3
	local target = face - Vector3.yAxis * distance * 0.14
	if size.X > size.Y then
		-- The speaker stands at the left, and the choices are at the right.
		local side = direction:Cross(Vector3.yAxis) * -distance * 0.095 * size.X / size.Y
		from += side
		target += side
	end
	blur.FocusDistance = distance
	transition(
		CFrame.lookAt(from, target),
		CFrame.new(face),
		LENS,
		CFrame.lookAt(from:Lerp(target, 0.14), target)
	)
end

local resized: RBXScriptConnection? = nil

function SpeakerCamera.focus(character: Model)
	if not character.PrimaryPart or current == character then
		return
	end
	local camera = Workspace.CurrentCamera
	if not home then
		local player = playerRoot()
		home = {
			frame = camera.CFrame,
			focus = camera.Focus,
			lens = camera.FieldOfView,
			origin = if player then player.Position else camera.Focus.Position,
			mode = camera.CameraType,
		}
		RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Camera.Value + 1, update)
	end
	current = character
	camera.CameraType = Enum.CameraType.Scriptable
	setEffects(true)
	hidePlayers()
	frame(character)
	-- A phone can be turned, and a window can change its size.
	resized = resized
		or camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if current then
				frame(current)
			end
		end)
end

function SpeakerCamera.release()
	local saved = home
	if not current or not saved then
		return
	end
	current = nil
	if resized then
		resized:Disconnect()
		resized = nil
	end
	setEffects(false)
	transition(saved.frame, saved.focus, saved.lens, nil)
end

return SpeakerCamera
