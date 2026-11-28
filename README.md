
<div align="center">

# ✦ AetherUI — Kinetic Luxe Edition (v5.4)
**A Glassmorphic, 60fps Kinetic-Animated Luau UI Library for Roblox**

[![Luau](https://img.shields.io/badge/Language-Luau-00A2FF?style=for-the-badge&logo=roblox&logoColor=white)](#)
[![Version](https://img.shields.io/badge/Version-v5.4_Luxe-8A5CF6?style=for-the-badge)](#)
[![Icons](https://img.shields.io/badge/Icons-rbxassetid_%2F_Lucide-22D3EE?style=for-the-badge)](#)
[![Execution](https://img.shields.io/badge/Support-loadstring_%2F_ModuleScript-10B981?style=for-the-badge)](#)

*Specular glass borders • 60fps kinetic tab transitions • Smart `rbxassetid://` icon engine • Live Developer Credits system • 5 built-in multi-stop themes*

---

[Quick Start](#-quick-start) •
[Smart Icon System](#-smart-icon-system-rbxassetid) •
[Tab Animations](#-kinetic-tab-animations) •
[Developer System](#-developer-list--credits-system) •
[Components](#-component-documentation) •
[Themes & Config](#-themes--configuration-api)

</div>

---

## ✨ Key Features

- 🖼️ **Smart `rbxassetid://` Icon Engine** — Pass `"rbxassetid://123456"`, raw numbers (`10723407389`), built-in Lucide icon names (`"sword"`, `"eye"`, `"settings"`), or Unicode symbols (`"⚡"`) to **any** `Icon` property. Automatically renders and tints `ImageLabel` vectors during hover and tab transitions.
- 🎞️ **Kinetic Tab Transition Engine** — Choose between `"Cascade"` (staggered card pop-in), `"Slide"` (directional vertical glide), `"Zoom"` (scale crossfade), or `"Fade"` with a physical gliding sidebar pill and adjustable animation speed (`0.5x` – `2.0x`).
- 👨‍💻 **Live Developer Registry & Credits** — Register developers by **Username**, **UserId**, or **Table**. Automatically fetches live Roblox headshots, resolves names/IDs, displays a green online indicator if the developer is in your server, and upgrades the sidebar badge to `✦ DEVELOPER`.
- 💎 **Luxe Glassmorphic Rendering** — Top-down specular border highlights, dual-tone gradient controls, ambient drop-shadows, and world `Lighting` depth-of-field blur.
- 🧩 **17+ Interactive Components** — Multi-style Buttons with Sub-Buttons, Double-Click Confirm, Inline Keybind Toggles, Single & Dual-Handle Range Sliders, Searchable Multi-Select Dropdowns, Live Player Selectors, HSV + `#HEX` + Chroma ColorPickers, Stat Cards, Banners, and Developer Cards.

---

## 🚀 Quick Start

### Load via `loadstring` (Executors)
```lua
local main = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/AetherUI.lua"))()
```

### Load via `ModuleScript` (Roblox Studio)
```lua
local main = require(game:GetService("ReplicatedStorage"):WaitForChild("AetherUI"))
```

### Minimal Example
```lua
local main = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/AetherUI.lua"))()

local Window = main:CreateWindow({
    Title = "AETHER LUXE",
    Subtitle = "v5.4 • KINETIC EDITION",
    Icon = "rbxassetid://10734950309", -- Window logo supports rbxassetid://
    Theme = "Nebula",
    TabTransition = "Cascade",         -- "Cascade" | "Slide" | "Zoom" | "Fade"
    Developers = {
        { Username = "Builderman", Role = "Founder & Lead Dev" },
        261,                           -- Raw UserId
    },
    Size = UDim2.fromOffset(750, 520),
    Blur = true,
    ToggleKey = Enum.KeyCode.RightShift
})

local MainTab = Window:CreateTab({
    Name = "Combat",
    Icon = "rbxassetid://10734975486"  -- Supports rbxassetid://, numbers, Lucide names, or emojis
})

local LeftSection = MainTab:CreateSection({
    Name = "Silent Aim",
    Icon = "rbxassetid://10734977012",
    Side = "Left"
})

LeftSection:CreateToggle({
    Name = "Enable Silent Aim",
    Default = true,
    Flag = "SilentAim",
    Callback = function(state)
        print("Silent Aim:", state)
    end
}):AddKeybind({ Default = Enum.KeyCode.Q })

LeftSection:CreateButton({
    Name = "Refresh Targets",
    Description = "Rescans all active players in workspace",
    Icon = "rbxassetid://10734933266",
    Style = "Primary",
    Callback = function()
        main:Notify({
            Title = "Targets Refreshed",
            Content = "Successfully synced player hitbox cache.",
            Icon = "rbxassetid://10709790644",
            Type = "Success"
        })
    end
})

-- Automatically adds the Settings + Developers & Credits tab
Window:BuildConfigTab()
```

---

## 🖼️ Smart Icon System (`rbxassetid://`)

Every `Icon` property across **AetherUI** (`CreateWindow`, `CreateTab`, `CreateSection`, `CreateButton`, `CreateStatCard`, and `Notify`) is powered by the **Smart Icon Engine**. It automatically detects the format you provide and creates either a dynamically tinted `ImageLabel` or `TextLabel`.

### Supported Icon Formats

| Format | Example | Behavior |
| :--- | :--- | :--- |
| **`rbxassetid://` String** | `Icon = "rbxassetid://10723407389"` | Renders a crisp `ImageLabel` with automatic theme/hover color tinting. |
| **Raw Asset ID (Number / String)** | `Icon = 10723407389` or `"10723407389"` | Automatically converts to `"rbxassetid://10723407389"` and renders an `ImageLabel`. |
| **Built-in Lucide Name** | `Icon = "sword"` or `"settings"` | Looks up the built-in `main.Icons` dictionary and renders the matching `rbxassetid://` vector. |
| **Full Roblox Asset URL / Thumb** | `Icon = "rbxthumb://..."` | Renders an `ImageLabel` directly from the thumbnail/asset URL. |
| **Unicode / Emoji Glyph** | `Icon = "⚡"` or `"✦"` | Automatically falls back to a crisp `TextLabel`. |

### Built-in Lucide Icon Dictionary (`main.Icons`)
You can pass any of these lowercase names directly to `Icon = "..."`, or register your own custom icons via `main:RegisterIcon("my_icon", "rbxassetid://123456")`:

| Name | Asset ID | Name | Asset ID | Name | Asset ID |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `"home"` | `rbxassetid://10723407389` | `"sword"` / `"combat"` | `rbxassetid://10734975486` | `"target"` | `rbxassetid://10734977012` |
| `"eye"` / `"visuals"` | `rbxassetid://10723346959` | `"user"` / `"player"` | `rbxassetid://10747373176` | `"users"` | `rbxassetid://10747373426` |
| `"shield"` | `rbxassetid://10734951847` | `"zap"` / `"bolt"` | `rbxassetid://10709781460` | `"settings"` | `rbxassetid://10734950309` |
| `"sliders"` | `rbxassetid://10734963400` | `"sparkles"` | `rbxassetid://10734966248` | `"star"` | `rbxassetid://10734966248` |
| `"code"` / `"terminal"`| `rbxassetid://10709798174` | `"cpu"` | `rbxassetid://10709813383` | `"globe"` / `"world"` | `rbxassetid://10723404337` |
| `"lock"` | `rbxassetid://10723434711` | `"bell"` | `rbxassetid://10709775704` | `"search"` | `rbxassetid://10734943674` |
| `"refresh"` | `rbxassetid://10734933266` | `"check"` | `rbxassetid://10709790644` | `"warning"` | `rbxassetid://10709753149` |
| `"info"` | `rbxassetid://10723415903` | `"trash"` | `rbxassetid://10747362393` | `"heart"` | `rbxassetid://10723406885` |

```lua
-- Registering a custom named icon:
main:RegisterIcon("dragon", "rbxassetid://10734975486")

local Tab = Window:CreateTab({
    Name = "Boss Farm",
    Icon = "dragon" -- or "rbxassetid://10734975486" or 10734975486
})
```

---

## 🎞️ Kinetic Tab Animations

AetherUI includes a **60fps Kinetic Tab Transition Engine** with a gliding sidebar pill, spring-animated tab icons, and directional page transitions.

```lua
-- Change transition mode in CreateWindow or at runtime:
main.TabTransition = "Cascade" -- "Cascade" | "Slide" | "Zoom" | "Fade"
main.AnimationSpeed = 1.0      -- 0.5 (Fast) to 2.0 (Slow)
```

| Mode | Description |
| :--- | :--- |
| **`"Cascade"`** *(Default)* | Crossfades the page while each Section card pops in sequentially with a `45ms` stagger and spring scale (`0.93` → `1.0`). |
| **`"Slide"`** | Calculates whether the new tab is above or below the previous tab and glides the page vertically with `Back`/`Quint` easing. |
| **`"Zoom"`** | Smooth depth-zoom crossfade (`UIScale` `0.92` → `1.0`). |
| **`"Fade"`** | Clean hardware-accelerated `CanvasGroup` alpha crossfade. |

---

## 👨‍💻 Developer List & Credits System

You can register developers by **Username**, **UserId**, or **structured table**. AetherUI automatically resolves missing usernames/IDs via `Players` API, fetches `100x100` avatar headshots, lights up a green online indicator if the developer is in your server, and upgrades the LocalPlayer's sidebar badge to `✦ [ROLE]` if they are on the list.

### 1. Passing Developers in `CreateWindow`
```lua
local Window = main:CreateWindow({
    Title = "AETHER LUXE",
    Developers = {
        -- Method A: Table with Username or UserId + custom Role
        { Username = "Builderman", Role = "Founder & Lead Dev" },
        { UserId = 261, Role = "Core Engineer" },

        -- Method B: Raw Username string (auto-fetches UserId & Avatar)
        "Roblox",

        -- Method C: Raw UserId number (auto-fetches Username & Avatar)
        1,
    }
})
```

### 2. Adding Developers & Rendering Cards Anywhere
```lua
-- Add developers dynamically at runtime:
main:AddDeveloper({ Username = "Shedletsky", Role = "UI Architect" })
main:AddDeveloper(156)

-- Check if LocalPlayer (or another Player) is a registered developer:
local isDev, devRole = main:IsDeveloper()
if isDev then
    print("Welcome back, " .. devRole)
end

-- Render the full developer list inside any Section:
Section:CreateDeveloperList()

-- Or render a single developer card by Username, UserId, or Table:
Section:CreateDeveloperCard({ Username = "Builderman", Role = "Project Lead" })
Section:CreateDeveloperCard(261)
```

---

## 🧩 Component Documentation

### 1. Window & Tabs
```lua
local Window = main:CreateWindow({
    Title = "AETHER LUXE",
    Subtitle = "v5.4 • KINETIC EDITION",
    Icon = "rbxassetid://10734950309",
    Theme = "Nebula",
    TabTransition = "Cascade",
    Developers = {},
    Size = UDim2.fromOffset(750, 520),
    Blur = true,
    ToggleKey = Enum.KeyCode.RightShift
})

local Tab = Window:CreateTab({
    Name = "Combat",
    Icon = "rbxassetid://10734975486" -- or 10734975486 or "sword"
})

-- Programmatically switch to a tab:
Tab:Activate()

local LeftSection = Tab:CreateSection({
    Name = "Primary Controls",
    Icon = "rbxassetid://10734977012",
    Side = "Left" -- "Left" or "Right"
})
```

---

### 2. Hero Banner & Live Stat Card
```lua
local Banner = LeftSection:CreateBanner({
    Title = "AETHER KINETIC v5.4",
    Subtitle = "Hardware-accelerated glassmorphic interface.",
    Badge = "PREMIUM",
    Height = 78
})
Banner:SetTitle("UPDATED TITLE", "New subtitle text")

local Stat = LeftSection:CreateStatCard({
    Title = "TARGET VELOCITY",
    Value = "142.8 studs/s",
    Delta = "+12.4%",
    Positive = true,
    Icon = "rbxassetid://10709781460"
})
Stat:SetValue("160.0 studs/s", "+18.1%")
```

---

### 3. Rich Button (Styles, Badges, `rbxassetid://` Icons, Sub-Buttons & Confirm)
Supports `"Primary"` (dual-tone accent gradient), `"Default"` (glass card), `"Success"`, and `"Danger"` styles.

```lua
local Btn = LeftSection:CreateButton({
    Name = "Execute Payload",
    Description = "Runs the primary sequence with safety checks",
    Icon = "rbxassetid://10709781460", -- Supports rbxassetid://, number, Lucide name, or emoji
    Badge = "HOT",
    Style = "Primary",                 -- "Default" | "Primary" | "Success" | "Danger"
    DoubleClickConfirm = true,         -- Requires 2 clicks to trigger
    Locked = false,
    Tooltip = "Double click to confirm execution",
    Callback = function()
        print("Executed!")
    end
})

-- Attach inline quick-action buttons on the right side:
Btn:AddSubButton({
    Name = "Copy",
    Callback = function()
        print("Sub-button clicked!")
    end
})

-- Methods:
Btn:SetText("New Button Title")
Btn:SetIcon("rbxassetid://10709790644")
Btn:SetLocked(true)
Btn:Fire()
```

#### Horizontal Multi-Button Row
```lua
LeftSection:CreateButtonRow({
    { Name = "Save State", Style = "Primary", Callback = function() end },
    { Name = "Load State", Style = "Default", Callback = function() end },
    { Name = "Reset",      Style = "Danger",  Callback = function() end }
})
```

---

### 4. Toggle & Inline Keybind Attachment
```lua
local AimToggle = LeftSection:CreateToggle({
    Name = "Silent Aim",
    Default = true,
    Flag = "SilentAim_Enabled",
    Tooltip = "Redirects projectiles toward the locked target",
    Callback = function(state)
        print("Silent Aim:", state)
    end
})

-- Attach a keyboard shortcut pill directly onto the toggle:
AimToggle:AddKeybind({
    Default = Enum.KeyCode.Q
})

-- Methods:
AimToggle:Set(false)
print(AimToggle:Get())
```

---

### 5. Slider & Dual-Handle Range Slider
```lua
local FovSlider = LeftSection:CreateSlider({
    Name = "FOV Radius",
    Min = 10,
    Max = 500,
    Default = 180,
    Increment = 5,
    Suffix = "px",
    Flag = "FOV_Radius",
    Tooltip = "Tip: Click the number badge to type an exact value!",
    Callback = function(value)
        print("FOV:", value)
    end
})
FovSlider:Set(240)

local DelayRange = LeftSection:CreateRangeSlider({
    Name = "Reaction Window",
    Min = 0,
    Max = 500,
    DefaultMin = 45,
    DefaultMax = 135,
    Increment = 5,
    Suffix = "ms",
    Flag = "Reaction_Window",
    Callback = function(minVal, maxVal)
        print("Range:", minVal, "to", maxVal)
    end
})
DelayRange:Set(60, 180)
```

---

### 6. Searchable Dropdown & Live Player Selector
```lua
-- Single-Select Dropdown
local AimPart = LeftSection:CreateDropdown({
    Name = "Target Hitbox",
    Options = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" },
    Default = "Head",
    Multi = false,
    Flag = "Target_Hitbox",
    Callback = function(selected)
        print("Selected Hitbox:", selected)
    end
})

-- Multi-Select Dropdown
local EspFilters = LeftSection:CreateDropdown({
    Name = "ESP Elements",
    Options = { "Bounding Box", "Tracers", "Health Bar", "Name Tag", "Distance" },
    Default = { "Bounding Box", "Health Bar" },
    Multi = true,
    Flag = "ESP_Elements",
    Callback = function(activeTable)
        -- activeTable = { ["Bounding Box"] = true, ["Health Bar"] = true }
    end
})

-- Methods:
AimPart:Set("UpperTorso")
AimPart:Refresh({ "Head", "Torso" }, "Head")

-- Live Server Player Selector (auto-updates on PlayerAdded / PlayerRemoving)
LeftSection:CreatePlayerSelector({
    Name = "Whitelist Player",
    IncludeSelf = true,
    Flag = "Whitelisted_Player",
    Callback = function(playerObj, playerName)
        if playerObj then
            print("Selected Player:", playerObj.Name, playerObj.UserId)
        end
    end
})
```

---

### 7. HSV ColorPicker (`#HEX` Input + Rainbow Chroma Mode)
```lua
local EspColor = LeftSection:CreateColorPicker({
    Name = "ESP Highlight Color",
    Default = Color3.fromRGB(138, 92, 246),
    Flag = "ESP_Color",
    Callback = function(color3)
        print("New Color:", color3)
    end
})
EspColor:Set(Color3.fromRGB(34, 211, 238))
```

---

### 8. Text Input, Keybind, RadioGroup & ProgressBar
```lua
-- Text Input
local WebhookInput = LeftSection:CreateInput({
    Name = "Webhook URL",
    Placeholder = "https://discord.com/api/webhooks/...",
    Default = "",
    Flag = "Webhook_URL",
    Callback = function(text, enterPressed)
        print("Input:", text)
    end
})
WebhookInput:Set("New text")

-- Standalone Keybind (supports Keyboard + MouseButton1/2/3; Backspace to unbind)
LeftSection:CreateKeybind({
    Name = "Panic Key",
    Default = Enum.KeyCode.End,
    Flag = "Panic_Key",
    Callback = function(inputString)
        print("Keybind pressed:", inputString)
    end
})

-- Segmented Radio Group
LeftSection:CreateRadioGroup({
    Name = "Prediction Mode",
    Options = { "Linear", "Velocity", "CFrame", "Off" },
    Default = "Velocity",
    Flag = "Prediction_Mode",
    Callback = function(choice)
        print("Mode:", choice)
    end
})

-- Animated Progress Bar
local Progress = LeftSection:CreateProgressBar({
    Name = "Scanner Progress",
    Default = 65
})
Progress:Set(100, "Scan Complete")

-- Paragraph & Divider
LeftSection:CreateDivider("INFORMATION")
local Note = LeftSection:CreateParagraph({
    Title = "Configuration Note",
    Content = "Supports RichText and dynamic updates."
})
Note:Set("Updated Title", "Updated body content.")
```

---

## 🎨 Themes & Configuration API

### Built-in Themes
- `"Nebula"` *(Deep Space Violet & Electric Cyan)*
- `"CyberAurora"` *(Emerald Neon & Aqua Mint)*
- `"SunsetBlaze"` *(Crimson Coral & Warm Amber)*
- `"MidnightGold"` *(Obsidian & Royal Gold)*
- `"FrostGlass"` *(Arctic Blue & Crisp Indigo)*

```lua
-- Switch theme dynamically:
main:SetTheme("MidnightGold")

-- Override accent color dynamically:
main:SetAccentColor(Color3.fromRGB(255, 75, 125))
```

### Toast Notifications (Supports `rbxassetid://` Icons)
```lua
main:Notify({
    Title = "Config Loaded",
    Content = "All settings have been applied.",
    Duration = 4,
    Icon = "rbxassetid://10709790644", -- Optional custom rbxassetid:// icon
    Type = "Success"                   -- "Info" | "Success" | "Warning" | "Danger"
})
```

### Accessing Flags & JSON Configs
```lua
-- Read any flag value globally:
print(main.Flags["SilentAim_Enabled"])

-- Export all flags as a JSON string:
local json = main:ExportConfig()

-- Import a JSON string and update all UI elements:
main:ImportConfig(json)

-- Unload and clean up the UI:
main:Destroy()
```
````

---
