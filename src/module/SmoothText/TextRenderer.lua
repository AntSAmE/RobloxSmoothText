--[[
	TextRenderer Module
	
	Handles core text rendering functionality including:
	- Letter creation and positioning
	- Text writing modes (full text, word, single letter)
	- Integration with animation system
	- Template management
]]

local TextRenderer = {}

local Helpers = require(script.Parent.Helpers)
local AnimationManager = require(script.Parent.AnimationManager)

--[[
	Writes full text with animations and proper spacing
	
	@param instance table - SmoothText instance
	@param text string - Text to write
	@param animationNames table|string - Animation name(s) to apply
	@return boolean - Success status
]]
function TextRenderer.writeText(instance, text, animationNames)
	if not text or text == "" then
		return false
	end
	
	Helpers.debugLog(instance.config, "general", "Writing text:", text)
	
	-- Clear existing text if any
	TextRenderer.clear(instance)
	
	-- Get or create container
	local container = Helpers.getOrCreateContainer(
		instance.config.container.parentPath,
		instance.config.container.createIfMissing
	)
	
	if not container then
		warn("TextRenderer.writeText: Failed to get container")
		return false
	end
	
	-- Get letter template
	local template = TextRenderer.getLetterTemplate(instance)
	if not template then
		warn("TextRenderer.writeText: No letter template found")
		return false
	end
	
	-- Calculate positioning
	local startPosition = Helpers.calculateStartPosition(text, template, container, instance.config)
	
	-- Create letters with staggered timing
	local letterDelay = instance.config.timing.letterDelay
	local currentX = startPosition.X
	
	for i = 1, #text do
		local char = string.sub(text, i, i)
		
		-- Skip spaces (but still advance position)
		if char ~= " " then
			-- Create letter instance
			local letterInstance = Helpers.createLetterInstance(template, char, instance.config)
			letterInstance.Parent = container
			
			-- Position the letter
			letterInstance.Position = UDim2.fromOffset(currentX, startPosition.Y)
			
			-- Store letter data
			local letterData = {
				letter = char,
				instance = letterInstance,
				index = i,
			}
			table.insert(instance.letters, letterData)
			
			-- Schedule animations with stagger
			local delay = letterDelay * (i - 1)
			AnimationManager.playAnimations(instance, letterData, animationNames, delay)
		end
		
		-- Advance position (including for spaces)
		local charWidth = char == " " and instance.config.text.letterSpacing * 2 or 
		                  Helpers.calculateTextBounds(char, template).X
		currentX = currentX + charWidth + instance.config.text.letterSpacing
	end
	
	instance.isActive = true
	return true
end

--[[
	Writes a single word with animations
	
	@param instance table - SmoothText instance
	@param word string - Word to write
	@param animationNames table|string - Animation name(s) to apply
	@return boolean - Success status
]]
function TextRenderer.writeWord(instance, word, animationNames)
	-- writeWord is essentially the same as writeText for single words
	return TextRenderer.writeText(instance, word, animationNames)
end

--[[
	Adds a single letter to existing text with repositioning
	
	@param instance table - SmoothText instance
	@param letter string - Letter to add
	@param animationNames table|string - Animation name(s) to apply
	@return boolean - Success status
]]
function TextRenderer.writeLetter(instance, letter, animationNames)
	if not letter or letter == "" then
		return false
	end
	
	Helpers.debugLog(instance.config, "general", "Writing letter:", letter)
	
	-- Get or create container
	local container = Helpers.getOrCreateContainer(
		instance.config.container.parentPath,
		instance.config.container.createIfMissing
	)
	
	if not container then
		warn("TextRenderer.writeLetter: Failed to get container")
		return false
	end
	
	-- Get letter template
	local template = TextRenderer.getLetterTemplate(instance)
	if not template then
		warn("TextRenderer.writeLetter: No letter template found")
		return false
	end
	
	-- Create letter instance
	local letterInstance = Helpers.createLetterInstance(template, letter, instance.config)
	letterInstance.Parent = container
	
	-- Store letter data
	local letterData = {
		letter = letter,
		instance = letterInstance,
		index = #instance.letters + 1,
	}
	table.insert(instance.letters, letterData)
	
	-- Reposition all letters to maintain proper alignment
	Helpers.repositionAllLetters(instance)
	
	-- Play animations on the new letter
	AnimationManager.playAnimations(instance, letterData, animationNames, 0)
	
	instance.isActive = true
	return true
end

--[[
	Removes the last letter (backspace functionality)
	
	@param instance table - SmoothText instance
	@return boolean - Success status
]]
function TextRenderer.backspace(instance)
	if #instance.letters == 0 then
		return false
	end
	
	Helpers.debugLog(instance.config, "general", "Backspacing letter")
	
	-- Get the last letter
	local lastLetterData = instance.letters[#instance.letters]
	
	-- Cancel any active animations
	AnimationManager.cancelAnimation(instance, nil, lastLetterData)
	
	-- Remove the letter GUI
	if lastLetterData.instance then
		lastLetterData.instance:Destroy()
	end
	
	-- Remove from letters table
	table.remove(instance.letters, #instance.letters)
	
	-- Reposition remaining letters
	if #instance.letters > 0 then
		Helpers.repositionAllLetters(instance)
	else
		instance.isActive = false
	end
	
	return true
end

--[[
	Clears all text from the instance
	
	@param instance table - SmoothText instance
]]
function TextRenderer.clear(instance)
	Helpers.debugLog(instance.config, "general", "Clearing all text")
	
	-- Cancel all animations
	AnimationManager.clearAnimations(instance)
	
	-- Destroy all letter instances
	for _, letterData in ipairs(instance.letters) do
		if letterData.instance then
			letterData.instance:Destroy()
		end
	end
	
	-- Clear letters table
	instance.letters = {}
	instance.isActive = false
end

--[[
	Gets the letter template for creating new letters
	
	@param instance table - SmoothText instance
	@return GuiObject|nil - Letter template or nil if not found
]]
function TextRenderer.getLetterTemplate(instance)
	local config = instance.config.template
	
	-- Use custom template if provided
	if config.customTemplate then
		return config.customTemplate
	end
	
	-- Try to get template from script
	if config.cloneFromScript then
		local scriptParent = getfenv(0).script.Parent -- Get the SmoothText script
		local template = scriptParent:FindFirstChild(config.name)
		
		if template then
			return template
		else
			warn("TextRenderer.getLetterTemplate: Template '" .. config.name .. "' not found in script")
		end
	end
	
	-- Fallback: create basic template
	return TextRenderer.createBasicTemplate(instance)
end

--[[
	Creates a basic letter template as fallback
	
	@param instance table - SmoothText instance
	@return GuiObject - Basic letter template
]]
function TextRenderer.createBasicTemplate(instance)
	local template = Instance.new("TextLabel")
	template.Name = "Letter"
	template.BackgroundTransparency = 1
	template.Font = Enum.Font.SourceSans
	template.TextSize = 24
	template.TextColor3 = Color3.fromRGB(255, 255, 255)
	template.Text = "A" -- Default for measuring
	template.Size = UDim2.fromOffset(20, 30)
	
	Helpers.debugLog(instance.config, "general", "Created basic template")
	
	return template
end

--[[
	Gets information about the current text state
	
	@param instance table - SmoothText instance
	@return table - Text information
]]
function TextRenderer.getTextInfo(instance)
	local fullText = ""
	for _, letterData in ipairs(instance.letters) do
		fullText = fullText .. letterData.letter
	end
	
	return {
		text = fullText,
		letterCount = #instance.letters,
		isActive = instance.isActive,
		letters = instance.letters, -- Reference to letter data
	}
end

--[[
	Updates the configuration for the renderer
	
	@param instance table - SmoothText instance
	@param newConfig table - New configuration to merge
]]
function TextRenderer.updateConfig(instance, newConfig)
	local Configuration = require(script.Parent.Configuration)
	instance.config = Configuration.merge(instance.config, newConfig)
	
	-- Reposition letters if they exist
	if #instance.letters > 0 then
		Helpers.repositionAllLetters(instance)
	end
end

return TextRenderer