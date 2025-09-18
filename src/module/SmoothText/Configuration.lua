--[[
	Configuration Module
	
	Provides comprehensive configuration management for SmoothText
	All aspects of the text rendering and animation system are customizable through this module
]]

local Configuration = {}

-- Default configuration values
local DEFAULT_CONFIG = {
	-- Text rendering settings
	text = {
		letterSpacing = 2,
		lineSpacing = 10,
		alignment = "center", -- "left", "center", "right"
		verticalAlignment = "center", -- "top", "center", "bottom"
		usePointerReference = false,
	},
	
	-- Container settings  
	container = {
		parentPath = "PlayerGui.Content", -- Path to parent GUI element
		pointerPath = "PlayerGui.Content.Pointer", -- Path to pointer reference (if used)
		createIfMissing = true, -- Create container if it doesn't exist
	},
	
	-- Letter template settings
	template = {
		name = "letter", -- Name of the letter template child
		cloneFromScript = true, -- Whether to clone from script.letter or use provided template
		customTemplate = nil, -- Custom template to use instead of script.letter
	},
	
	-- Animation timing settings
	timing = {
		letterDelay = 0.05, -- Delay between each letter animation (seconds)
		animationDuration = 0.3, -- Default duration for individual animations
		easingStyle = Enum.EasingStyle.Quad,
		easingDirection = Enum.EasingDirection.Out,
		staggerDelay = 0.1, -- Additional delay for staggered animations
	},
	
	-- Animation combination settings
	animations = {
		allowCombining = true, -- Allow multiple animations to run simultaneously
		defaultAnimations = {}, -- Default animations to apply to all text
		animationOverride = {}, -- Override settings for specific animations
	},
	
	-- Performance settings
	performance = {
		maxLettersPerFrame = 10, -- Maximum letters to process per frame
		useHeartbeat = true, -- Use Heartbeat instead of wait() for timing
		cleanupOnDestroy = true, -- Automatically cleanup resources on destroy
	},
	
	-- Debug settings
	debug = {
		enabled = false,
		logAnimations = false,
		logPositioning = false,
		showBounds = false,
	}
}

--[[
	Gets the default configuration
	
	@return table - Deep copy of default configuration
]]
function Configuration.getDefault()
	return Configuration.deepCopy(DEFAULT_CONFIG)
end

--[[
	Merges two configuration tables, with the second overriding the first
	
	@param base table - Base configuration
	@param override table - Override configuration
	@return table - Merged configuration
]]
function Configuration.merge(base, override)
	local result = Configuration.deepCopy(base)
	
	for key, value in pairs(override) do
		if type(value) == "table" and type(result[key]) == "table" then
			result[key] = Configuration.merge(result[key], value)
		else
			result[key] = value
		end
	end
	
	return result
end

--[[
	Creates a deep copy of a table
	
	@param original table - Table to copy
	@return table - Deep copy of the table
]]
function Configuration.deepCopy(original)
	if type(original) ~= "table" then
		return original
	end
	
	local copy = {}
	for key, value in pairs(original) do
		copy[key] = Configuration.deepCopy(value)
	end
	
	return copy
end

--[[
	Validates a configuration table and returns any issues found
	
	@param config table - Configuration to validate
	@return boolean - Whether the configuration is valid
	@return table - Array of validation errors (if any)
]]
function Configuration.validate(config)
	local errors = {}
	
	-- Validate text settings
	if config.text then
		if config.text.letterSpacing and type(config.text.letterSpacing) ~= "number" then
			table.insert(errors, "text.letterSpacing must be a number")
		end
		
		if config.text.alignment and not table.find({"left", "center", "right"}, config.text.alignment) then
			table.insert(errors, "text.alignment must be 'left', 'center', or 'right'")
		end
		
		if config.text.verticalAlignment and not table.find({"top", "center", "bottom"}, config.text.verticalAlignment) then
			table.insert(errors, "text.verticalAlignment must be 'top', 'center', or 'bottom'")
		end
	end
	
	-- Validate timing settings
	if config.timing then
		if config.timing.letterDelay and type(config.timing.letterDelay) ~= "number" then
			table.insert(errors, "timing.letterDelay must be a number")
		end
		
		if config.timing.animationDuration and type(config.timing.animationDuration) ~= "number" then
			table.insert(errors, "timing.animationDuration must be a number")
		end
	end
	
	-- Validate container settings
	if config.container then
		if config.container.parentPath and type(config.container.parentPath) ~= "string" then
			table.insert(errors, "container.parentPath must be a string")
		end
	end
	
	return #errors == 0, errors
end

--[[
	Creates a configuration template with comments for easy customization
	
	@return table - Configuration template
]]
function Configuration.createTemplate()
	return {
		-- Text appearance and layout
		text = {
			letterSpacing = 2, -- Space between letters in pixels
			lineSpacing = 10, -- Space between lines in pixels
			alignment = "center", -- Text alignment: "left", "center", "right"
			verticalAlignment = "center", -- Vertical alignment: "top", "center", "bottom"
			usePointerReference = false, -- Use pointer as reference point
		},
		
		-- GUI container settings
		container = {
			parentPath = "PlayerGui.Content", -- Path to parent container
			pointerPath = "PlayerGui.Content.Pointer", -- Path to pointer reference
			createIfMissing = true, -- Auto-create missing containers
		},
		
		-- Animation timing and behavior
		timing = {
			letterDelay = 0.05, -- Delay between letters (seconds)
			animationDuration = 0.3, -- Default animation duration
			easingStyle = Enum.EasingStyle.Quad, -- Easing style
			easingDirection = Enum.EasingDirection.Out, -- Easing direction
		},
		
		-- Animation system settings
		animations = {
			allowCombining = true, -- Allow multiple animations
			defaultAnimations = {"fadeIn"}, -- Default animations to apply
		},
		
		-- Performance optimization
		performance = {
			maxLettersPerFrame = 10, -- Max letters processed per frame
			useHeartbeat = true, -- Use RunService.Heartbeat for timing
		}
	}
end

return Configuration