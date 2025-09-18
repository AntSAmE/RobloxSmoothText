--[[
	SlideUp Animation
	
	Makes letters slide up from below their final position and lock into place
]]

local SlideUp = {}

local TweenService = game:GetService("TweenService")

--[[
	Default configuration for SlideUp animation
]]
local DEFAULT_CONFIG = {
	duration = 0.5,
	slideDistance = 50, -- Pixels to slide from below
	easingStyle = Enum.EasingStyle.Back,
	easingDirection = Enum.EasingDirection.Out,
	overshoot = true, -- Whether to use Back easing for overshoot effect
}

--[[
	Plays the SlideUp animation on a GUI element
	
	@param guiElement GuiObject - The letter GUI element to animate
	@param config table - Animation configuration
	@param context table - Animation context with instance info
	@return table - Animation instance for tracking
]]
function SlideUp.play(guiElement, config, context)
	-- Merge config with defaults
	local finalConfig = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		finalConfig[k] = v
	end
	for k, v in pairs(config or {}) do
		finalConfig[k] = v
	end
	
	-- Store original position
	local originalPosition = guiElement.Position
	
	-- Calculate starting position (below the target)
	local startPosition = UDim2.new(
		originalPosition.X.Scale,
		originalPosition.X.Offset,
		originalPosition.Y.Scale,
		originalPosition.Y.Offset + finalConfig.slideDistance
	)
	
	-- Set initial state
	guiElement.Position = startPosition
	
	-- Choose easing style based on overshoot setting
	local easingStyle = finalConfig.overshoot and Enum.EasingStyle.Back or finalConfig.easingStyle
	
	-- Create tween info
	local tweenInfo = TweenInfo.new(
		finalConfig.duration,
		easingStyle,
		finalConfig.easingDirection,
		0, -- RepeatCount
		false, -- Reverses
		0 -- DelayTime
	)
	
	-- Create tween
	local tween = TweenService:Create(guiElement, tweenInfo, {
		Position = originalPosition
	})
	
	-- Animation instance for tracking
	local animationInstance = {
		tween = tween,
		startTime = tick(),
		duration = finalConfig.duration,
		guiElement = guiElement,
		originalPosition = originalPosition,
		
		-- Interface methods
		cancel = function()
			tween:Cancel()
			guiElement.Position = originalPosition
		end,
		
		isFinished = function()
			return tween.PlaybackState == Enum.PlaybackState.Completed
		end,
		
		getProgress = function()
			local elapsed = tick() - animationInstance.startTime
			return math.min(elapsed / finalConfig.duration, 1)
		end
	}
	
	-- Play the tween
	tween:Play()
	
	return animationInstance
end

--[[
	Gets the default configuration for this animation
	
	@return table - Default configuration
]]
function SlideUp.getDefaultConfig()
	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end
	return config
end

return SlideUp