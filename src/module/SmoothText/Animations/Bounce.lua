--[[
	Bounce Animation
	
	Creates a bouncy scale effect where letters grow larger then settle to normal size
]]

local Bounce = {}

local TweenService = game:GetService("TweenService")

--[[
	Default configuration for Bounce animation
]]
local DEFAULT_CONFIG = {
	duration = 0.6,
	bounceScale = 1.3, -- Maximum scale during bounce
	bounceIntensity = 2, -- How many bounces (2-3 recommended)
	easingStyle = Enum.EasingStyle.Elastic,
	easingDirection = Enum.EasingDirection.Out,
}

--[[
	Plays the Bounce animation on a GUI element
	
	@param guiElement GuiObject - The letter GUI element to animate
	@param config table - Animation configuration
	@param context table - Animation context with instance info
	@return table - Animation instance for tracking
]]
function Bounce.play(guiElement, config, context)
	-- Merge config with defaults
	local finalConfig = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		finalConfig[k] = v
	end
	for k, v in pairs(config or {}) do
		finalConfig[k] = v
	end
	
	-- Store original size
	local originalSize = guiElement.Size
	
	-- Calculate bounce size
	local bounceSize = UDim2.new(
		originalSize.X.Scale * finalConfig.bounceScale,
		originalSize.X.Offset * finalConfig.bounceScale,
		originalSize.Y.Scale * finalConfig.bounceScale,
		originalSize.Y.Offset * finalConfig.bounceScale
	)
	
	-- Set initial state (start small)
	guiElement.Size = UDim2.new(0, 0, 0, 0)
	
	-- Create tween info for elastic bounce
	local tweenInfo = TweenInfo.new(
		finalConfig.duration,
		finalConfig.easingStyle,
		finalConfig.easingDirection,
		0, -- RepeatCount
		false, -- Reverses
		0 -- DelayTime
	)
	
	-- Create tween to original size (elastic will create bounce effect)
	local tween = TweenService:Create(guiElement, tweenInfo, {
		Size = originalSize
	})
	
	-- Animation instance for tracking
	local animationInstance = {
		tween = tween,
		startTime = tick(),
		duration = finalConfig.duration,
		guiElement = guiElement,
		originalSize = originalSize,
		
		-- Interface methods
		cancel = function()
			tween:Cancel()
			guiElement.Size = originalSize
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
function Bounce.getDefaultConfig()
	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end
	return config
end

return Bounce