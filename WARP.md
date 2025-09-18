# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

SmoothText is a robust Roblox API for creating high-quality text cutscenes with stunning animations. The project provides a comprehensive text animation system featuring modular architecture, extensive customization, and multiple animation types that can be combined for complex effects.

## Architecture

### Modular Structure
- **`src/module/SmoothText/init.lua`**: Main API module with instance management
- **`src/module/SmoothText/Configuration.lua`**: Comprehensive configuration system
- **`src/module/SmoothText/TextRenderer.lua`**: Core text rendering and positioning logic
- **`src/module/SmoothText/AnimationManager.lua`**: Animation system with combination support
- **`src/module/SmoothText/Helpers.lua`**: Utility functions for positioning and GUI management
- **`src/module/SmoothText/Animations/`**: Individual animation modules (FadeIn, SlideUp, Bounce, Wave, Glow)

### Core Architecture Concepts

#### Instance-Based Design
Each SmoothText instance maintains its own state, configuration, and active animations, allowing multiple text renderers to operate independently.

#### Modular Animation System
- **Animation Registry**: Central registry of available animations
- **Combination Support**: Multiple animations can run simultaneously on the same text
- **Extensible Framework**: New animations can be easily added to the system
- **State Tracking**: Active animations are tracked per letter for proper cleanup

#### Configuration System
- **Deep Merging**: Configurations are merged recursively, allowing partial updates
- **Validation**: Built-in configuration validation with detailed error reporting
- **Templating**: Configuration templates for easy setup
- **Runtime Updates**: Configurations can be updated dynamically

#### Text Rendering Engine
- **Multi-Mode Rendering**: Support for full text, word-by-word, and letter-by-letter input
- **Dynamic Positioning**: Automatic repositioning maintains proper alignment
- **Template System**: Customizable letter templates for styling
- **Fallback Creation**: Automatic template generation when none provided

## Development Commands

### Building and Setup
```bash
# Build the Roblox place file from source
rojo build -o "SmoothText.rbxlx"

# Start development server for live sync with Roblox Studio  
rojo serve
```

### Tool Management
```bash
# Install/update tools via Aftman
aftman install
```

### Code Quality
```bash
# Run Selene (Lua linter) for code quality checks
selene src/
```

## API Usage

### Basic Usage
```lua
local SmoothText = require(game.ReplicatedStorage.Modules.SmoothText)

-- Create instance with default config
local textRenderer = SmoothText.new()

-- Write text with animations
textRenderer.writeText("Hello, World!", {"fadeIn", "slideUp"})
```

### Advanced Configuration
```lua
local config = {
    text = {
        letterSpacing = 3,
        alignment = "center"
    },
    timing = {
        letterDelay = 0.08,
        animationDuration = 0.5
    },
    animations = {
        defaultAnimations = {"fadeIn"},
        allowCombining = true
    }
}

local textRenderer = SmoothText.new(config)
```

### Available Animations
- **fadeIn**: Transparency transition from invisible to visible
- **slideUp**: Letters slide up from below with optional overshoot
- **bounce**: Elastic scaling effect with bouncy motion
- **wave**: Sine wave oscillation with customizable amplitude and frequency
- **glow**: Pulsing color and stroke effects

## Project Configuration

### Rojo Configuration (`default.project.json`)
- Maps `src/module` to `ReplicatedStorage.Modules` in the Roblox DataModel
- Modular structure allows for easy expansion and testing

### Development Tools
- **Rojo 7.5.1**: Project management and live syncing
- **Selene**: Lua linting with Roblox standard library
- **Aftman**: Cross-platform toolchain manager

## Key Implementation Details

### Animation System Architecture
- Each animation module implements a consistent interface with `play()` function
- Animation instances are tracked for proper cleanup and cancellation
- Support for both TweenService-based and RunService-based animations
- Automatic cleanup of finished animations to prevent memory leaks

### Configuration Management
- Deep merging of configuration tables allows partial updates
- Built-in validation system with detailed error reporting
- Template system provides starting points for common configurations
- Runtime configuration updates automatically reposition existing text

### Text Rendering Pipeline
1. **Template Resolution**: Attempts to find custom template, falls back to basic template
2. **Positioning Calculation**: Determines starting position based on alignment and container
3. **Letter Creation**: Individual GUI elements created for each character
4. **Animation Scheduling**: Animations applied with configurable delays and combinations
5. **State Tracking**: All letter instances tracked for repositioning and cleanup

### Performance Considerations
- Configurable frame limits for large text processing
- Efficient cleanup of completed animations
- Optional RunService.Heartbeat usage for consistent timing
- Modular loading prevents unused animation code from being loaded

### Extensibility
- New animations can be added by creating modules in `Animations/` folder
- Configuration system supports custom properties for new animations
- Animation registration system allows runtime addition of custom effects
- Helper functions provide common utilities for animation development
