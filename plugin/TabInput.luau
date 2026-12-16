--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local RunService = game:GetService("RunService")
local Tabs = require(script.Parent.core.Tabs)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

-- Studio widgets receive input independently of the game viewport.
return function(
	root: Frame,
	bar: ScrollingFrame,
	open: (string) -> (),
	move: (string, number) -> (),
	close: (string) -> ()
)
	local widget = root.Parent :: DockWidgetPluginGui
	local cancel: (() -> ())? = nil
	local function stop()
		if cancel then
			cancel()
		end
	end
	local function bind(
		button: TextButton,
		cross: TextButton,
		file: string,
		index: number,
		widths: { number }
	)
		local function press(input: InputObject)
			local middle = input.UserInputType == Enum.UserInputType.MouseButton3
			if not middle and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			stop()
			local start = Vector2.new(input.Position.X, input.Position.Y)
			local stripe: Frame? = nil
			local connections: { RBXScriptConnection } = {}
			local moved = false
			local destination: number? = nil
			local function finish()
				for _, signal in connections do
					signal:Disconnect()
				end
				if stripe then
					stripe:Destroy()
				end
				cancel = nil
			end
			cancel = finish
			local function update(dt: number)
				local pt = widget:GetRelativeMousePosition()
				local localPos = pt - bar.AbsolutePosition
				local w = bar.AbsoluteWindowSize.X
				local inside = localPos.X >= 0
					and localPos.X < w
					and localPos.Y >= 0
					and localPos.Y < bar.AbsoluteSize.Y
				if not moved and (pt - start).Magnitude >= 5 then
					moved = true
				end
				if not moved or not inside or middle then
					if stripe then
						stripe.Visible = false
					end
					destination = nil
					return inside
				end
				local scroll = bar.CanvasPosition.X
				local edge = if localPos.X < 26 then -1 elseif localPos.X > w - 26 then 1 else 0
				if edge ~= 0 then
					scroll = math.clamp(
						scroll + edge * math.ceil(dt * 375),
						0,
						math.max(0, bar.AbsoluteCanvasSize.X - w)
					)
					bar.CanvasPosition = Vector2.new(scroll, 0)
				end
				local target, x = Tabs.drop(widths, index, localPos.X + scroll)
				destination = target
				local marker = stripe or UI.frame(bar, "Drop", px(0, 0), px(3, 37), "accent")
				marker.ZIndex = 8
				stripe = marker
				marker.Position = px(math.clamp(x - 1, scroll, scroll + w - 3), 1)
				marker.Visible = target ~= index
				return true
			end
			table.insert(connections, button.Destroying:Connect(finish))
			table.insert(connections, widget.WindowFocusReleased:Connect(finish))
			table.insert(connections, widget:GetPropertyChangedSignal("Enabled"):Connect(finish))
			table.insert(
				connections,
				RunService.Heartbeat:Connect(function(dt)
					update(dt)
				end)
			)
			table.insert(
				connections,
				input:GetPropertyChangedSignal("UserInputState"):Connect(function()
					if input.UserInputState == Enum.UserInputState.Cancel then
						finish()
						return
					end
					if input.UserInputState ~= Enum.UserInputState.End then
						return
					end
					local inside = update(0)
					finish()
					if not inside or not button.Parent then
						return
					end
					if middle then
						if not moved then
							close(file)
						end
					elseif moved then
						if destination and destination ~= index then
							move(file, destination)
						end
					else
						open(file)
					end
				end)
			)
		end
		button.InputBegan:Connect(press)
		cross.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton3 then
				press(input)
			end
		end)
		button.Activated:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				open(file)
			end
		end)
	end
	return { bind = bind, cancel = stop }
end
