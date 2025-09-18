--[[
	Glow Animation
	
	Creates a pulsing glow effect by animating text color and stroke properties
]]

local Glow = {}

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

--[[
	Default configuration for Glow animation
]]
local DEFAULT_CONFIG = {
	duration = 1.5,
	glowColor = Color3.fromRGB(255, 255, 100), -- Bright yellow glow
	originalColor = nil, -- Will use element's current color
	pulseIntensity = 0.7, -- How intense the glow effect is (0-1)
	pulseSpeed = 2, -- Speed of pulsing (multiplier)
	addStroke = true, -- Whether to add stroke effect
	strokeThickness = 2, -- Thickness of stroke outline
	continuous = false, -- Whether to loop the glow
}

--[[
	Plays the Glow animation on a GUI element
	
	@param guiElement GuiObject - The letter GUI element to animate
	@param config table - Animation configuration
	@param context table - Animation context with instance info
	@return table - Animation instance for tracking
]]
function Glow.play(guiElement, config, context)
	-- Merge config with defaults
	local finalConfig = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		finalConfig[k] = v
	end
	for k, v in pairs(config or {}) do
		finalConfig[k] = v
	end
	
	-- Store original properties
	local originalColor = finalConfig.originalColor or guiElement.TextColor3
	local originalStroke = guiElement:FindFirstChild("UIStroke")
	local addedStroke = false
	
	-- Add stroke if needed and not present
	local stroke = originalStroke
	if finalConfig.addStroke and not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Color = finalConfig.glowColor
		stroke.Thickness = finalConfig.strokeThickness
		stroke.Transparency = 1 -- Start invisible
		stroke.Parent = guiElement
		addedStroke = true
	end
	
	local startTime = tick()
	
	-- Create animation connection for continuous glow effect
	local connection
	local animationInstance = {
		startTime = startTime,
		duration = finalConfig.duration,
		guiElement = guiElement,
		originalColor = originalColor,
		stroke = stroke,
		addedStroke = addedStroke,
		connection = nil,
		isRunning = true,
		
		-- Interface methods
		cancel = function()
			if connection then
				connection:Disconnect()
			end
			-- Restore original properties
			guiElement.TextColor3 = originalColor
			if addedStroke and stroke then
				stroke:Destroy()
			elseif stroke then
				-- Restore original stroke if it existed
				stroke.Transparency = originalStroke and originalStroke.Transparency or 0
			end
			animationInstance.isRunning = false
		end,
		
		isFinished = function()
			if finalConfig.continuous then
				return false
			end
			local elapsed = tick() - startTime
			return elapsed >= finalConfig.duration
		end,
		
		getProgress = function()
			local elapsed = tick() - startTime
			if finalConfig.continuous then
				return (elapsed % finalConfig.duration) / finalConfig.duration
			else
				return math.min(elapsed / finalConfig.duration, 1)
			end
		end
	}
	
	-- Glow update function
	connection = RunService.Heartbeat:Connect(function()
		if not animationInstance.isRunning then
			connection:Disconnect()
			return
		end
		
		local elapsed = tick() - startTime
		local progress = elapsed / finalConfig.duration
		
		-- Calculate glow intensity using sine wave
		local glowPhase = elapsed * finalConfig.pulseSpeed * 2 * math.pi
		local glowIntensity = (math.sin(glowPhase) + 1) / 2 -- Normalize to 0-1
		
		-- Apply pulse intensity modifier
		glowIntensity = glowIntensity * finalConfig.pulseIntensity
		
		-- Apply damping if not continuous
		local dampingFactor = 1
		if not finalConfig.continuous then
			dampingFactor = math.max(0, 1 - progress)
			
			-- Check if animation should end
			if progress >= 1 then
				-- Restore original state
				guiElement.TextColor3 = originalColor
				if stroke then
					if addedStroke then
						stroke:Destroy()
					else
						stroke.Transparency = originalStroke.Transparency
					end
				end
				connection:Disconnect()
				animationInstance.isRunning = false
				return
			end
		end
		
		-- Apply glow effect with damping
		local finalGlowIntensity = glowIntensity * dampingFactor
		
		-- Interpolate between original color and glow color
		local currentColor = originalColor:lerp(finalConfig.glowColor, finalGlowIntensity)
		guiElement.TextColor3 = currentColor
		
		-- Update stroke if present
		if stroke then
			stroke.Transparency = 1 - finalGlowIntensity
			stroke.Color = finalConfig.glowColor
		end
	end)
	
	-- Store connection in animation instance
	animationInstance.connection = connection
	
	return animationInstance
end

--[[
	Gets the default configuration for this animation
	
	@return table - Default configuration
]]
function Glow.getDefaultConfig()
	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end
	return config
end

return Glow