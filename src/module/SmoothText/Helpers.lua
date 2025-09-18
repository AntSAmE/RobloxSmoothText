--[[
	Helpers Module
	
	Utility functions for SmoothText system including:
	- Text positioning and alignment calculations
	- GUI element management
	- Text bounds calculations
	- Path resolution
]]

local Helpers = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

--[[
	Resolves a path string to an actual Roblox instance
	
	@param pathString string - Dot-separated path (e.g., "PlayerGui.Content")
	@param startInstance Instance - Starting instance (defaults to LocalPlayer)
	@return Instance|nil - Resolved instance or nil if not found
]]
function Helpers.resolvePath(pathString, startInstance)
	if not pathString or pathString == "" then
		return nil
	end
	
	local current = startInstance or Players.LocalPlayer
	local pathParts = string.split(pathString, ".")
	
	for _, part in ipairs(pathParts) do
		if not current then
			return nil
		end
		
		current = current:FindFirstChild(part)
	end
	
	return current
end

--[[
	Gets or creates a container at the specified path
	
	@param pathString string - Path to container
	@param createIfMissing boolean - Whether to create missing parts
	@param containerClass string - Class to use for created containers (default: "Frame")
	@return Instance|nil - Container instance
]]
function Helpers.getOrCreateContainer(pathString, createIfMissing, containerClass)
	createIfMissing = createIfMissing ~= false
	containerClass = containerClass or "Frame"
	
	local container = Helpers.resolvePath(pathString)
	
	if container then
		return container
	end
	
	if not createIfMissing then
		return nil
	end
	
	-- Create missing container path
	local pathParts = string.split(pathString, ".")
	local current = Players.LocalPlayer
	
	for i, part in ipairs(pathParts) do
		local child = current:FindFirstChild(part)
		
		if not child then
			if i == 1 and part == "PlayerGui" then
				child = current:WaitForChild("PlayerGui")
			else
				child = Instance.new(containerClass)
				child.Name = part
				child.Size = UDim2.new(1, 0, 1, 0)
				child.BackgroundTransparency = 1
				child.Parent = current
			end
		end
		
		current = child
	end
	
	return current
end

--[[
	Calculates text bounds for a string using a template
	
	@param text string - Text to measure
	@param template GuiObject - Template with text properties
	@return Vector2 - Text bounds size
]]
function Helpers.calculateTextBounds(text, template)
	if not template or not template.TextBounds then
		warn("Helpers.calculateTextBounds: Invalid template provided")
		return Vector2.new(0, 0)
	end
	
	local originalText = template.Text
	template.Text = text
	local bounds = template.TextBounds
	template.Text = originalText
	
	return bounds
end

--[[
	Calculates total width of text with letter spacing
	
	@param text string - Text to measure
	@param template GuiObject - Template for measuring
	@param letterSpacing number - Space between letters
	@return number - Total width including spacing
]]
function Helpers.calculateTotalWidth(text, template, letterSpacing)
	letterSpacing = letterSpacing or 0
	local totalWidth = 0
	
	for i = 1, #text do
		local char = string.sub(text, i, i)
		local bounds = Helpers.calculateTextBounds(char, template)
		totalWidth = totalWidth + bounds.X
		
		if i < #text then
			totalWidth = totalWidth + letterSpacing
		end
	end
	
	return totalWidth
end

--[[
	Calculates starting position for text based on alignment
	
	@param text string - Text to position
	@param template GuiObject - Template for measuring
	@param container GuiObject - Container for the text
	@param config table - Configuration with alignment settings
	@return Vector2 - Starting position
]]
function Helpers.calculateStartPosition(text, template, container, config)
	if not container or not container.AbsoluteSize then
		warn("Helpers.calculateStartPosition: Invalid container provided")
		return Vector2.new(0, 0)
	end
	
	local containerSize = container.AbsoluteSize
	local totalWidth = Helpers.calculateTotalWidth(text, template, config.text.letterSpacing)
	local textHeight = Helpers.calculateTextBounds(text, template).Y
	
	-- Calculate horizontal position
	local startX = 0
	if config.text.alignment == "center" then
		startX = (containerSize.X / 2) - (totalWidth / 2)
	elseif config.text.alignment == "right" then
		startX = containerSize.X - totalWidth
	end
	
	-- Calculate vertical position
	local startY = 0
	if config.text.verticalAlignment == "center" then
		startY = (containerSize.Y / 2) - (textHeight / 2)
	elseif config.text.verticalAlignment == "bottom" then
		startY = containerSize.Y - textHeight
	end
	
	return Vector2.new(startX, startY)
end

--[[
	Calculates position relative to a pointer/reference element
	
	@param pointer GuiObject - Reference element
	@param totalWidth number - Total width of text
	@param textHeight number - Height of text
	@return Vector2 - Calculated position
]]
function Helpers.calculatePointerPosition(pointer, totalWidth, textHeight)
	if not pointer or not pointer.AbsolutePosition or not pointer.AbsoluteSize then
		warn("Helpers.calculatePointerPosition: Invalid pointer provided")
		return Vector2.new(0, 0)
	end
	
	local pointerPos = pointer.AbsolutePosition
	local pointerSize = pointer.AbsoluteSize
	
	local centerX = pointerPos.X + (pointerSize.X / 2)
	local centerY = pointerPos.Y + (pointerSize.Y / 2)
	
	return Vector2.new(
		centerX - (totalWidth / 2),
		centerY - (textHeight / 2)
	)
end

--[[
	Creates a letter instance from a template
	
	@param template GuiObject - Letter template
	@param letter string - Letter character
	@param config table - Configuration
	@return GuiObject - Created letter instance
]]
function Helpers.createLetterInstance(template, letter, config)
	if not template then
		error("Helpers.createLetterInstance: No template provided")
	end
	
	local letterInstance = template:Clone()
	letterInstance.Name = "Letter_" .. letter
	letterInstance.Text = letter
	
	-- Set initial size based on text bounds
	local bounds = Helpers.calculateTextBounds(letter, letterInstance)
	letterInstance.Size = UDim2.fromOffset(bounds.X, bounds.Y)
	
	return letterInstance
end

--[[
	Positions letters in a sequence with proper spacing
	
	@param letters table - Array of letter instances
	@param startPosition Vector2 - Starting position
	@param letterSpacing number - Space between letters
]]
function Helpers.positionLetters(letters, startPosition, letterSpacing)
	letterSpacing = letterSpacing or 0
	local currentX = startPosition.X
	local baseY = startPosition.Y
	
	for _, letterInstance in ipairs(letters) do
		if letterInstance and letterInstance.Parent then
			letterInstance.Position = UDim2.fromOffset(currentX, baseY)
			currentX = currentX + letterInstance.Size.X.Offset + letterSpacing
		end
	end
end

--[[
	Repositions all letters to maintain centering
	
	@param instance table - SmoothText instance
]]
function Helpers.repositionAllLetters(instance)
	if #instance.letters == 0 then
		return
	end
	
	local config = instance.config
	local container = Helpers.resolvePath(config.container.parentPath)
	
	if not container then
		warn("Helpers.repositionAllLetters: Container not found")
		return
	end
	
	-- Calculate total text
	local fullText = ""
	for _, letterData in ipairs(instance.letters) do
		fullText = fullText .. letterData.letter
	end
	
	-- Get template for measurements
	local template = instance.letters[1] and instance.letters[1].instance
	if not template then
		return
	end
	
	-- Calculate positioning
	local startPosition
	if config.text.usePointerReference then
		local pointer = Helpers.resolvePath(config.container.pointerPath)
		if pointer then
			local totalWidth = Helpers.calculateTotalWidth(fullText, template, config.text.letterSpacing)
			local textHeight = Helpers.calculateTextBounds(fullText, template).Y
			startPosition = Helpers.calculatePointerPosition(pointer, totalWidth, textHeight)
		end
	else
		startPosition = Helpers.calculateStartPosition(fullText, template, container, config)
	end
	
	if startPosition then
		local letterInstances = {}
		for _, letterData in ipairs(instance.letters) do
			table.insert(letterInstances, letterData.instance)
		end
		Helpers.positionLetters(letterInstances, startPosition, config.text.letterSpacing)
	end
end

--[[
	Waits for a specified duration using the appropriate method
	
	@param duration number - Duration to wait in seconds
	@param useHeartbeat boolean - Whether to use RunService.Heartbeat
]]
function Helpers.wait(duration, useHeartbeat)
	if useHeartbeat ~= false then
		local elapsed = 0
		local connection
		connection = RunService.Heartbeat:Connect(function(deltaTime)
			elapsed = elapsed + deltaTime
			if elapsed >= duration then
				connection:Disconnect()
			end
		end)
		-- Wait for the connection to disconnect
		while connection.Connected do
			RunService.Heartbeat:Wait()
		end
	else
		wait(duration)
	end
end

--[[
	Logs debug information if debug mode is enabled
	
	@param config table - Configuration with debug settings
	@param category string - Debug category
	@param message string - Message to log
	@param ... any - Additional arguments to include
]]
function Helpers.debugLog(config, category, message, ...)
	if not config.debug.enabled then
		return
	end
	
	local categoryEnabled = false
	if category == "animations" and config.debug.logAnimations then
		categoryEnabled = true
	elseif category == "positioning" and config.debug.logPositioning then
		categoryEnabled = true
	elseif category == "general" then
		categoryEnabled = true
	end
	
	if categoryEnabled then
		print("[SmoothText:" .. category .. "]", message, ...)
	end
end

return Helpers