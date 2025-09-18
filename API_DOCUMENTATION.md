# SmoothText API Documentation

A robust Roblox module for creating high-quality text cutscenes with stunning animations and complete customization options.

## Table of Contents
- [Quick Start](#quick-start)
- [Core API](#core-api)
- [Configuration](#configuration)
- [Animations](#animations)
- [Examples](#examples)
- [Advanced Usage](#advanced-usage)

## Quick Start

### Basic Setup

```lua
local SmoothText = require(game.ReplicatedStorage.Modules.SmoothText)

-- Create a new instance with default settings
local textRenderer = SmoothText.new()

-- Write text with fade-in animation
textRenderer.writeText("Hello, World!", {"fadeIn"})
```

### With Custom Configuration

```lua
local config = {
    text = {
        letterSpacing = 3,
        alignment = "center"
    },
    timing = {
        letterDelay = 0.08,
        animationDuration = 0.5
    }
}

local textRenderer = SmoothText.new(config)
textRenderer.writeText("Welcome!", {"slideUp", "fadeIn"})
```

## Core API

### SmoothText.new(config?)

Creates a new SmoothText instance.

**Parameters:**
- `config` (table, optional): Configuration table

**Returns:** SmoothTextInstance

**Example:**
```lua
local textRenderer = SmoothText.new({
    text = { letterSpacing = 4 },
    timing = { letterDelay = 0.1 }
})
```

### SmoothText.getAvailableAnimations()

Returns all available animation names.

**Returns:** table (array of strings)

**Example:**
```lua
local animations = SmoothText.getAvailableAnimations()
print(animations) -- {"fadeIn", "slideUp", "bounce", "wave", "glow"}
```

### SmoothText.getDefaultConfig()

Returns the default configuration table.

**Returns:** table

### SmoothText.createConfigTemplate()

Returns a commented configuration template for easy customization.

**Returns:** table

## Instance Methods

### writeText(text, animationNames?)

Writes full text with animations and proper spacing.

**Parameters:**
- `text` (string): Text to render
- `animationNames` (string|table, optional): Animation(s) to apply

**Returns:** boolean (success status)

**Example:**
```lua
-- Single animation
textRenderer.writeText("Hello!", "fadeIn")

-- Multiple animations
textRenderer.writeText("Amazing!", {"slideUp", "glow"})

-- No animations (uses defaults)
textRenderer.writeText("Simple text")
```

### writeWord(word, animationNames?)

Writes a single word (alias for writeText).

**Parameters:**
- `word` (string): Word to render
- `animationNames` (string|table, optional): Animation(s) to apply

**Returns:** boolean

### writeLetter(letter, animationNames?)

Adds a single letter to existing text with repositioning.

**Parameters:**
- `letter` (string): Letter to add
- `animationNames` (string|table, optional): Animation(s) to apply

**Returns:** boolean

**Example:**
```lua
-- Typewriter effect
local letters = {"H", "e", "l", "l", "o"}
for _, letter in ipairs(letters) do
    textRenderer.writeLetter(letter, "slideUp")
    wait(0.1)
end
```

### backspace()

Removes the last letter (backspace functionality).

**Returns:** boolean

**Example:**
```lua
textRenderer.writeLetter("X") -- Add wrong letter
wait(0.5)
textRenderer.backspace() -- Remove it
textRenderer.writeLetter("!") -- Add correct letter
```

### clear()

Clears all text from the instance.

**Example:**
```lua
textRenderer.clear()
```

### destroy()

Destroys the instance and cleans up all resources.

**Example:**
```lua
textRenderer.destroy()
```

### addAnimation(name, config?)

Adds an animation to the instance's available animations.

**Parameters:**
- `name` (string): Animation name
- `config` (table, optional): Animation-specific configuration

**Returns:** boolean

### removeAnimation(name)

Removes an animation from the instance.

**Parameters:**
- `name` (string): Animation name

**Returns:** boolean

### setConfig(config)

Updates the instance configuration.

**Parameters:**
- `config` (table): Configuration to merge with current settings

**Example:**
```lua
textRenderer.setConfig({
    timing = { letterDelay = 0.2 }
})
```

## Configuration

### Text Settings

```lua
text = {
    letterSpacing = 2,        -- Space between letters (pixels)
    lineSpacing = 10,         -- Space between lines (pixels)
    alignment = "center",     -- "left", "center", "right"
    verticalAlignment = "center", -- "top", "center", "bottom"
    usePointerReference = false   -- Use pointer as reference point
}
```

### Container Settings

```lua
container = {
    parentPath = "PlayerGui.Content",     -- Path to parent container
    pointerPath = "PlayerGui.Content.Pointer", -- Path to pointer reference
    createIfMissing = true                -- Auto-create missing containers
}
```

### Template Settings

```lua
template = {
    name = "letter",           -- Name of letter template child
    cloneFromScript = true,    -- Clone from script.letter
    customTemplate = nil       -- Custom template to use instead
}
```

### Animation Timing

```lua
timing = {
    letterDelay = 0.05,        -- Delay between letters (seconds)
    animationDuration = 0.3,   -- Default animation duration
    easingStyle = Enum.EasingStyle.Quad,
    easingDirection = Enum.EasingDirection.Out,
    staggerDelay = 0.1         -- Additional stagger delay
}
```

### Animation System

```lua
animations = {
    allowCombining = true,     -- Allow multiple animations
    defaultAnimations = {},    -- Default animations to apply
    animationOverride = {}     -- Override settings per animation
}
```

### Performance Settings

```lua
performance = {
    maxLettersPerFrame = 10,   -- Max letters processed per frame
    useHeartbeat = true,       -- Use RunService.Heartbeat
    cleanupOnDestroy = true    -- Auto cleanup resources
}
```

### Debug Settings

```lua
debug = {
    enabled = false,           -- Enable debug mode
    logAnimations = false,     -- Log animation events
    logPositioning = false,    -- Log positioning calculations
    showBounds = false         -- Show text bounds
}
```

## Animations

### Available Animations

1. **fadeIn** - Fades letters from transparent to opaque
2. **slideUp** - Letters slide up from below and lock into place
3. **bounce** - Bouncy scaling effect with elastic easing
4. **wave** - Oscillating wave motion
5. **glow** - Pulsing glow effect with color changes

### Animation Configuration

Each animation accepts its own configuration:

```lua
-- FadeIn configuration
{
    duration = 0.4,
    startTransparency = 1,
    endTransparency = 0,
    easingStyle = Enum.EasingStyle.Quad,
    easingDirection = Enum.EasingDirection.Out
}

-- SlideUp configuration  
{
    duration = 0.5,
    slideDistance = 50,
    easingStyle = Enum.EasingStyle.Back,
    easingDirection = Enum.EasingDirection.Out,
    overshoot = true
}

-- Bounce configuration
{
    duration = 0.6,
    bounceScale = 1.3,
    bounceIntensity = 2,
    easingStyle = Enum.EasingStyle.Elastic,
    easingDirection = Enum.EasingDirection.Out
}

-- Wave configuration
{
    duration = 2.0,
    amplitude = 15,
    frequency = 1.5,
    damping = 0.8,
    continuous = false
}

-- Glow configuration
{
    duration = 1.5,
    glowColor = Color3.fromRGB(255, 255, 100),
    pulseIntensity = 0.7,
    pulseSpeed = 2,
    addStroke = true,
    strokeThickness = 2,
    continuous = false
}
```

## Examples

### Basic Typewriter Effect

```lua
local SmoothText = require(game.ReplicatedStorage.Modules.SmoothText)
local textRenderer = SmoothText.new({
    timing = { letterDelay = 0.08 }
})

textRenderer.writeText("The quick brown fox...", "fadeIn")
```

### Dramatic Title Sequence

```lua
local config = {
    text = {
        letterSpacing = 5,
        alignment = "center"
    },
    timing = {
        letterDelay = 0.15,
        animationDuration = 0.8
    }
}

local titleRenderer = SmoothText.new(config)
titleRenderer.writeText("EPIC QUEST", {"slideUp", "glow"})
```

### Interactive Typing

```lua
local chatRenderer = SmoothText.new({
    text = { usePointerReference = true },
    timing = { letterDelay = 0 }
})

-- Simulate user typing
local message = "Hello there!"
for i = 1, #message do
    local char = string.sub(message, i, i)
    chatRenderer.writeLetter(char, {"bounce"})
    wait(math.random(50, 200) / 1000) -- Variable typing speed
end
```

### Wave Text Effect

```lua
local waveRenderer = SmoothText.new()

-- Create continuous wave effect
waveRenderer.addAnimation("wave", {
    continuous = true,
    amplitude = 8,
    frequency = 2
})

waveRenderer.writeText("Flowing Text", "wave")
```

### Custom Animation Combinations

```lua
local fancyRenderer = SmoothText.new({
    animations = {
        animationOverride = {
            fadeIn = { duration = 0.8 },
            slideUp = { slideDistance = 30 },
            glow = { glowColor = Color3.fromRGB(100, 255, 255) }
        }
    }
})

fancyRenderer.writeText("AMAZING!", {"fadeIn", "slideUp", "glow"})
```

## Advanced Usage

### Custom Letter Template

```lua
-- Create custom template in Studio as script.LetterTemplate
local customConfig = {
    template = {
        name = "LetterTemplate",
        cloneFromScript = true
    }
}

local customRenderer = SmoothText.new(customConfig)
```

### Dynamic Configuration Updates

```lua
local renderer = SmoothText.new()

-- Write initial text
renderer.writeText("Normal text", "fadeIn")

wait(2)

-- Update config and write new text
renderer.setConfig({
    text = { letterSpacing = 10 },
    timing = { letterDelay = 0.2 }
})

renderer.writeText("Spaced out text!", "slideUp")
```

### Performance Optimization

```lua
local performanceConfig = {
    performance = {
        maxLettersPerFrame = 5,  -- Reduce for better performance
        useHeartbeat = true      -- More consistent timing
    },
    timing = {
        letterDelay = 0.03       -- Faster but still smooth
    }
}

local fastRenderer = SmoothText.new(performanceConfig)
```

### Debug Mode

```lua
local debugRenderer = SmoothText.new({
    debug = {
        enabled = true,
        logAnimations = true,
        logPositioning = true
    }
})

-- Will output debug information to console
debugRenderer.writeText("Debug text", "fadeIn")
```

## Error Handling

The API includes comprehensive error handling:

```lua
local renderer = SmoothText.new()

-- Safe writing with error checking
local success = renderer.writeText("Test")
if not success then
    warn("Failed to write text!")
end

-- Validate configuration
local Configuration = require(game.ReplicatedStorage.Modules.SmoothText.Configuration)
local valid, errors = Configuration.validate(myConfig)
if not valid then
    for _, error in ipairs(errors) do
        warn("Config error:", error)
    end
end
```

This completes the comprehensive SmoothText API documentation. The system provides powerful text animation capabilities while maintaining ease of use and extensive customization options.