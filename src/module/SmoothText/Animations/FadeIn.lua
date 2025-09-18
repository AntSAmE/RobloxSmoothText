--[[
	FadeIn Animation
	
	Fades in letters from transparent to opaque with smooth transition
]]

local FadeIn = {}

local TweenService = game:GetService("TweenService")

--[[
	Default configuration for FadeIn animation
]]
local DEFAULT_CONFIG = {
	duration = 0.4,
	startTransparency = 1,
	endTransparency = 0,
	easingStyle = Enum.EasingStyle.Quad,
	easingDirection = Enum.EasingDirection.Out,
}

--[[
	Plays the FadeIn animation on a GUI element
	
	@param guiElement GuiObject - The letter GUI element to animate
	@param config table - Animation configuration
	@param context table - Animation context with instance info
	@return table - Animation instance for tracking
]]
function FadeIn.play(guiElement, config, context)
	-- Merge config with defaults
	local finalConfig = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		finalConfig[k] = v
	end
	for k, v in pairs(config or {}) do
		finalConfig[k] = v
	end
	
	-- Set initial state
	local originalTransparency = guiElement.TextTransparency
	guiElement.TextTransparency = finalConfig.startTransparency
	
	-- Create tween info
	local tweenInfo = TweenInfo.new(
		finalConfig.duration,
		finalConfig.easingStyle,
		finalConfig.easingDirection,
		0, -- RepeatCount
		false, -- Reverses
		0 -- DelayTime
	)
	
	-- Create tween
	local tween = TweenService:Create(guiElement, tweenInfo, {
		TextTransparency = finalConfig.endTransparency
	})
	
	-- Animation instance for tracking
	local animationInstance = {
		tween = tween,
		startTime = tick(),
		duration = finalConfig.duration,
		guiElement = guiElement,
		originalTransparency = originalTransparency,
		
		-- Interface methods
		cancel = function()
			tween:Cancel()
			guiElement.TextTransparency = originalTransparency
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
function FadeIn.getDefaultConfig()
	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end
	return config
end

return FadeIn