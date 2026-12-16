--!strict

-- The items that the story can give and take. A story can only name an item of
-- this list.

local ServerStorage = game:GetService("ServerStorage")

local function createTicket(): Tool
	local tool = Instance.new("Tool")
	tool.CanBeDropped = false
	tool.Name = "Ticket"
	tool.ToolTip = "One trip on the ferry"
	tool.Grip = CFrame.Angles(math.rad(-90), 0, 0) + Vector3.new(0, -0.3, 0)
	local handle = Instance.new("Part")
	handle.CanCollide = false
	handle.Color = Color3.fromRGB(236, 205, 138)
	handle.Massless = true
	handle.Material = Enum.Material.SmoothPlastic
	handle.Name = "Handle"
	handle.Size = Vector3.new(1.6, 0.08, 0.9)
	handle.Parent = tool
	for _, face in { Enum.NormalId.Top, Enum.NormalId.Bottom } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.PixelsPerStud = 100
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.Parent = handle
		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.FontFace = Font.fromEnum(Enum.Font.BuilderSansBold)
		text.Size = UDim2.fromScale(1, 1)
		text.Text = "FERRY"
		text.TextColor3 = Color3.fromRGB(88, 64, 46)
		text.TextSize = 44
		text.Parent = gui
	end
	return tool
end

local templates: { [string]: Tool } = {}
for _, tool in { createTicket() } do
	templates[tool.Name] = tool
	tool.Parent = ServerStorage
end

local Items = {}

-- A tool that is held is in the character. Roblox copies the tools in
-- StarterGear to the backpack when the player spawns again.
local function places(player: Player): { Instance }
	local list: { Instance? } = {
		player.Character,
		player:FindFirstChildOfClass("Backpack"),
		player:FindFirstChild("StarterGear"),
	}
	local found = {}
	for index = 1, 3 do
		local place = list[index]
		if place then
			table.insert(found, place)
		end
	end
	return found
end

function Items.has(player: Player, name: any): boolean
	if not templates[name] then
		return false
	end
	for _, place in places(player) do
		local tool = place:FindFirstChild(name)
		if tool and tool:IsA("Tool") then
			return true
		end
	end
	return false
end

function Items.give(player: Player, name: any): boolean
	local template = templates[name]
	if not template or Items.has(player, name) then
		return false
	end
	for _, place in places(player) do
		if place ~= player.Character then
			template:Clone().Parent = place
		end
	end
	return true
end

function Items.take(player: Player, name: any): boolean
	if not Items.has(player, name) then
		return false
	end
	for _, place in places(player) do
		local tool = place:FindFirstChild(name)
		if tool and tool:IsA("Tool") then
			tool:Destroy()
		end
	end
	return true
end

return Items
