--[[
	AnimationManager Module
	
	Manages animation system for SmoothText including:
	- Animation registration and discovery
	- Animation combination logic
	- Animation lifecycle management
	- Performance optimization
]]

local AnimationManager = {}

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Import animation modules
local FadeInAnimation = require(script.Parent.Animations.FadeIn)
local SlideUpAnimation = require(script.Parent.Animations.SlideUp)
local BounceAnimation = require(script.Parent.Animations.Bounce)
local WaveAnimation = require(script.Parent.Animations.Wave)
local GlowAnimation = require(script.Parent.Animations.Glow)

-- Animation registry
local ANIMATIONS = {
	fadeIn = FadeInAnimation,
	slideUp = SlideUpAnimation,
	bounce = BounceAnimation,
	wave = WaveAnimation,
	glow = GlowAnimation,
}

-- Active animation tracking
local activeAnimations = {}

--[[
	Gets all available animation names
	
	@return table - Array of animation names
]]
function AnimationManager.getAvailableAnimations()
	local names = {}
	for name, _ in pairs(ANIMATIONS) do
		table.insert(names, name)
	end
	return names
end

--[[
	Registers a new animation
	
	@param name string - Animation name
	@param animationModule table - Animation module with required interface
]]
function AnimationManager.registerAnimation(name, animationModule)
	-- Validate animation module interface
	if not animationModule.play then
		error("Animation module must have a 'play' function")
	end
	
	ANIMATIONS[name] = animationModule
end

--[[
	Adds an animation to a SmoothText instance
	
	@param instance table - SmoothText instance
	@param animationName string - Name of animation to add
	@param config table - Animation-specific configuration
	@return boolean - Success status
]]
function AnimationManager.addAnimation(instance, animationName, config)
	if not ANIMATIONS[animationName] then
		warn("AnimationManager.addAnimation: Unknown animation '" .. animationName .. "'")
		return false
	end
	
	-- Initialize animations table if it doesn't exist
	if not instance.animations then
		instance.animations = {}
	end
	
	-- Store animation configuration
	instance.animations[animationName] = config or {}
	
	return true
end

--[[
	Removes an animation from a SmoothText instance
	
	@param instance table - SmoothText instance
	@param animationName string - Name of animation to remove
	@return boolean - Success status
]]
function AnimationManager.removeAnimation(instance, animationName)
	if not instance.animations then
		return false
	end
	
	-- Cancel any active animations of this type
	AnimationManager.cancelAnimation(instance, animationName)
	
	instance.animations[animationName] = nil
	return true
end

--[[
	Clears all animations from a SmoothText instance
	
	@param instance table - SmoothText instance
]]
function AnimationManager.clearAnimations(instance)
	if not instance.animations then
		return
	end
	
	-- Cancel all active animations for this instance
	for animationName in pairs(instance.animations) do
		AnimationManager.cancelAnimation(instance, animationName)
	end
	
	instance.animations = {}
end

--[[
	Plays animations on a letter with combination support
	
	@param instance table - SmoothText instance
	@param letterData table - Letter data with instance
	@param animationNames table|string - Animation name(s) to play
	@param delay number - Delay before playing (optional)
]]
function AnimationManager.playAnimations(instance, letterData, animationNames, delay)
	delay = delay or 0
	
	-- Convert single animation to table
	if type(animationNames) == "string" then
		animationNames = {animationNames}
	end
	
	-- Use default animations if none provided
	if not animationNames or #animationNames == 0 then
		animationNames = instance.config.animations.defaultAnimations or {}
	end
	
	-- Skip if no animations to play
	if #animationNames == 0 then
		return
	end
	
	-- Schedule animation playback
	local function playAnimationsAsync()
		if delay > 0 then
			local Helpers = require(script.Parent.Helpers)
			Helpers.wait(delay, instance.config.performance.useHeartbeat)
		end
		
		-- Create animation context
		local animationContext = {
			instance = instance,
			letterData = letterData,
			config = instance.config,
			startTime = tick(),
		}
		
		-- Track active animations for this letter
		local letterKey = tostring(letterData.instance)
		if not activeAnimations[letterKey] then
			activeAnimations[letterKey] = {}
		end
		
		-- Play each animation
		for _, animationName in ipairs(animationNames) do
			local animation = ANIMATIONS[animationName]
			if animation then
				-- Get animation-specific config
				local animConfig = instance.animations[animationName] or {}
				
				-- Merge with global config
				local finalConfig = {}
				if instance.config.animations.animationOverride[animationName] then
					for k, v in pairs(instance.config.animations.animationOverride[animationName]) do
						finalConfig[k] = v
					end
				end
				for k, v in pairs(animConfig) do
					finalConfig[k] = v
				end
				
				-- Play animation
				local animationInstance = animation.play(letterData.instance, finalConfig, animationContext)
				
				-- Track animation
				if animationInstance then
					activeAnimations[letterKey][animationName] = animationInstance
				end
				
				-- Debug logging
				local Helpers = require(script.Parent.Helpers)
				Helpers.debugLog(instance.config, "animations", "Playing animation", animationName, "on letter", letterData.letter)
			else
				warn("AnimationManager.playAnimations: Unknown animation '" .. animationName .. "'")
			end
		end
	end
	
	-- Run animations asynchronously
	spawn(playAnimationsAsync)
end

--[[
	Cancels active animations for a specific letter or all letters in an instance
	
	@param instance table - SmoothText instance
	@param animationName string - Specific animation to cancel (optional)
	@param letterData table - Specific letter to cancel animations for (optional)
]]
function AnimationManager.cancelAnimation(instance, animationName, letterData)
	-- If specific letter provided, only cancel for that letter
	if letterData then
		local letterKey = tostring(letterData.instance)
		local letterAnimations = activeAnimations[letterKey]
		
		if letterAnimations then
			if animationName and letterAnimations[animationName] then
				-- Cancel specific animation
				local animInstance = letterAnimations[animationName]
				if animInstance.cancel then
					animInstance.cancel()
				elseif animInstance.Disconnect then
					animInstance:Disconnect()
				elseif animInstance.Destroy then
					animInstance:Destroy()
				end
				letterAnimations[animationName] = nil
			else
				-- Cancel all animations for this letter
				for name, animInstance in pairs(letterAnimations) do
					if animInstance.cancel then
						animInstance.cancel()
					elseif animInstance.Disconnect then
						animInstance:Disconnect()
					elseif animInstance.Destroy then
						animInstance:Destroy()
					end
				end
				activeAnimations[letterKey] = nil
			end
		end
	else
		-- Cancel for all letters in instance
		for _, letterData in ipairs(instance.letters) do
			AnimationManager.cancelAnimation(instance, animationName, letterData)
		end
	end
end

--[[
	Gets the status of animations for a letter
	
	@param letterData table - Letter data
	@return table - Status information about active animations
]]
function AnimationManager.getAnimationStatus(letterData)
	local letterKey = tostring(letterData.instance)
	local letterAnimations = activeAnimations[letterKey]
	
	if not letterAnimations then
		return {
			hasActiveAnimations = false,
			activeAnimations = {},
		}
	end
	
	local activeNames = {}
	for name, _ in pairs(letterAnimations) do
		table.insert(activeNames, name)
	end
	
	return {
		hasActiveAnimations = #activeNames > 0,
		activeAnimations = activeNames,
	}
end

--[[
	Creates an animation sequence that plays animations in order
	
	@param instance table - SmoothText instance
	@param letterData table - Letter data
	@param sequence table - Array of {animationName, config, delay} tables
]]
function AnimationManager.playSequence(instance, letterData, sequence)
	local function playSequenceAsync()
		for i, step in ipairs(sequence) do
			local animationName = step.animationName or step[1]
			local config = step.config or step[2] or {}
			local delay = step.delay or step[3] or 0
			
			AnimationManager.playAnimations(instance, letterData, {animationName}, delay)
			
			-- Wait for this animation to complete before starting next
			if i < #sequence then
				local duration = config.duration or instance.config.timing.animationDuration
				local Helpers = require(script.Parent.Helpers)
				Helpers.wait(duration, instance.config.performance.useHeartbeat)
			end
		end
	end
	
	spawn(playSequenceAsync)
end

--[[
	Cleanup function to remove finished animations from tracking
]]
function AnimationManager.cleanup()
	for letterKey, letterAnimations in pairs(activeAnimations) do
		for animationName, animInstance in pairs(letterAnimations) do
			-- Check if animation is finished (implementation depends on animation type)
			local isFinished = false
			
			if animInstance.isFinished then
				isFinished = animInstance.isFinished()
			elseif animInstance.PlaybackState and animInstance.PlaybackState == Enum.PlaybackState.Completed then
				isFinished = true
			end
			
			if isFinished then
				letterAnimations[animationName] = nil
			end
		end
		
		-- Remove empty animation tables
		if next(letterAnimations) == nil then
			activeAnimations[letterKey] = nil
		end
	end
end

-- Schedule periodic cleanup
spawn(function()
	while true do
		wait(5) -- Cleanup every 5 seconds
		AnimationManager.cleanup()
	end
end)

return AnimationManager