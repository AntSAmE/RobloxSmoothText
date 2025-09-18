--[[
	Wave Animation
	
	Creates a wave-like oscillating motion where letters move up and down in a sine wave pattern
]]

local Wave = {}

local RunService = game:GetService("RunService")

--[[
	Default configuration for Wave animation
]]
local DEFAULT_CONFIG = {
	duration = 2.0, -- Total duration of wave cycle
	amplitude = 15, -- How far up/down the wave goes (pixels)
	frequency = 1.5, -- How fast the wave oscillates
	damping = 0.8, -- How much the wave dampens over time (0-1)
	continuous = false, -- Whether to loop the wave
}

--[[
	Plays the Wave animation on a GUI element
	
	@param guiElement GuiObject - The letter GUI element to animate
	@param config table - Animation configuration
	@param context table - Animation context with instance info
	@return table - Animation instance for tracking
]]
function Wave.play(guiElement, config, context)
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
	local startTime = tick()
	
	-- Create animation connection
	local connection
	local animationInstance = {
		startTime = startTime,
		duration = finalConfig.duration,
		guiElement = guiElement,
		originalPosition = originalPosition,
		connection = nil, -- Will be set after creation
		isRunning = true,
		
		-- Interface methods
		cancel = function()
			if connection then
				connection:Disconnect()
			end
			guiElement.Position = originalPosition
			animationInstance.isRunning = false
		end,
		
		isFinished = function()
			if finalConfig.continuous then
				return false -- Continuous waves never finish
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
	
	-- Wave update function
	connection = RunService.Heartbeat:Connect(function()
		if not animationInstance.isRunning then
			connection:Disconnect()
			return
		end
		
		local elapsed = tick() - startTime
		local progress = elapsed / finalConfig.duration
		
		-- Calculate wave parameters
		local wavePhase = elapsed * finalConfig.frequency * 2 * math.pi
		local waveValue = math.sin(wavePhase) * finalConfig.amplitude
		
		-- Apply damping if not continuous
		if not finalConfig.continuous then
			local dampingFactor = math.max(0, 1 - progress * finalConfig.damping)
			waveValue = waveValue * dampingFactor
			
			-- Check if animation should end
			if progress >= 1 then
				guiElement.Position = originalPosition
				connection:Disconnect()
				animationInstance.isRunning = false
				return
			end
		end
		
		-- Apply wave offset to position
		local newPosition = UDim2.new(
			originalPosition.X.Scale,
			originalPosition.X.Offset,
			originalPosition.Y.Scale,
			originalPosition.Y.Offset + waveValue
		)
		
		guiElement.Position = newPosition
	end)
	
	-- Store connection in animation instance
	animationInstance.connection = connection
	
	return animationInstance
end

--[[
	Gets the default configuration for this animation
	
	@return table - Default configuration
]]
function Wave.getDefaultConfig()
	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end
	return config
end

return Wave