--[[
	SmoothText - A robust API for creating high-quality text cutscenes in Roblox
	
	This module provides a comprehensive text animation system with the following features:
	- Multiple animation types that can be combined
	- Highly customizable configuration
	- Modular architecture for easy expansion
	- Clean API for easy integration
	
	Author: SmoothText Team
	Version: 2.0.0
]]

local SmoothText = {}

-- Import sub-modules
local Configuration = require(script.Configuration)
local TextRenderer = require(script.TextRenderer)
local AnimationManager = require(script.AnimationManager)
local Helpers = require(script.Helpers)

-- Constants
local DEFAULT_CONFIG = Configuration.getDefault()

-- Private state
local activeInstances = {}
local instanceCounter = 0

--[[
	Creates a new SmoothText instance with the given configuration
	
	@param config table - Configuration table (optional, uses defaults if nil)
	@return SmoothTextInstance - A new instance for text rendering
]]
function SmoothText.new(config)
	instanceCounter = instanceCounter + 1
	local instanceId = "SmoothText_" .. instanceCounter
	
	-- Merge provided config with defaults
	local finalConfig = Configuration.merge(DEFAULT_CONFIG, config or {})
	
	-- Create instance
	local instance = {
		id = instanceId,
		config = finalConfig,
		letters = {},
		isActive = false,
		animations = {},
		
		-- Public methods
		writeText = nil,
		writeWord = nil,
		writeLetter = nil,
		addAnimation = nil,
		removeAnimation = nil,
		clearAnimations = nil,
		backspace = nil,
		clear = nil,
		destroy = nil,
		setConfig = nil,
	}
	
	-- Bind methods
	instance.writeText = function(text, animationNames)
		return TextRenderer.writeText(instance, text, animationNames)
	end
	
	instance.writeWord = function(word, animationNames)
		return TextRenderer.writeWord(instance, word, animationNames)
	end
	
	instance.writeLetter = function(letter, animationNames)
		return TextRenderer.writeLetter(instance, letter, animationNames)
	end
	
	instance.addAnimation = function(animationName, config)
		return AnimationManager.addAnimation(instance, animationName, config)
	end
	
	instance.removeAnimation = function(animationName)
		return AnimationManager.removeAnimation(instance, animationName)
	end
	
	instance.clearAnimations = function()
		return AnimationManager.clearAnimations(instance)
	end
	
	instance.backspace = function()
		return TextRenderer.backspace(instance)
	end
	
	instance.clear = function()
		return TextRenderer.clear(instance)
	end
	
	instance.setConfig = function(newConfig)
		instance.config = Configuration.merge(instance.config, newConfig)
	end
	
	instance.destroy = function()
		TextRenderer.clear(instance)
		AnimationManager.clearAnimations(instance)
		activeInstances[instanceId] = nil
	end
	
	-- Store instance
	activeInstances[instanceId] = instance
	
	return instance
end

--[[
	Gets all available animation types
	
	@return table - Array of available animation names
]]
function SmoothText.getAvailableAnimations()
	return AnimationManager.getAvailableAnimations()
end

--[[
	Gets the default configuration
	
	@return table - Default configuration table
]]
function SmoothText.getDefaultConfig()
	return Configuration.getDefault()
end
end

--[[
	Creates a configuration template for easy customization
	
	@return table - Configuration template with comments
]]
function SmoothText.createConfigTemplate()
	return Configuration.createTemplate()
end
end

return SmoothText
