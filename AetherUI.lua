--!nocheck

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

-- Safe GUI Parent Resolution for Executor & Studio environments
local function GetSafeGuiParent()
	local ok, hui = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if ok and hui then
		return hui
	end
	local sOk, core = pcall(function()
		return CoreGui:FindFirstChild("RobloxGui") or CoreGui
	end)
	if sOk and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = GetSafeGuiParent()

-- Clean up previous instance on re-execution
pcall(function()
	local old = GuiParent:FindFirstChild("AetherUI_Luxe")
	if old then old:Destroy() end
	local oldBlur = Lighting:FindFirstChild("AetherLuxeBlur")
	if oldBlur then oldBlur:Destroy() end
end)

-- ═════════════════════════════════════════════════════════════════════════════
-- 1. CORE LIBRARY TABLE & SMART ICON DICTIONARY
-- ═════════════════════════════════════════════════════════════════════════════
local Aether = {
	Version = "5.5.0-Luxe",
	Flags = {},
	FlagControllers = {},
	Connections = {},
	ThemeListeners = {},
	ChromaListeners = {},
	Developers = {},
	ActiveTheme = "Nebula",
	TabTransition = "Cascade", -- "Cascade" | "Slide" | "Zoom" | "Fade"
	AnimationSpeed = 1.0,
	SoundEnabled = true,
	BlurEnabled = true,
	ToggleKey = Enum.KeyCode.RightShift,

	-- Built-in Lucide Vector Icons (rbxassetid://)
	Icons = {
		["home"] = "rbxassetid://10723407389",
		["combat"] = "rbxassetid://10734975486",
		["sword"] = "rbxassetid://10734975486",
		["swords"] = "rbxassetid://10734975692",
		["target"] = "rbxassetid://10734977012",
		["crosshair"] = "rbxassetid://10709818534",
		["eye"] = "rbxassetid://10723346959",
		["visuals"] = "rbxassetid://10723346959",
		["user"] = "rbxassetid://10747373176",
		["player"] = "rbxassetid://10747373176",
		["users"] = "rbxassetid://10747373426",
		["shield"] = "rbxassetid://10734951847",
		["zap"] = "rbxassetid://10709781460",
		["bolt"] = "rbxassetid://10709781460",
		["settings"] = "rbxassetid://10734950309",
		["cog"] = "rbxassetid://10734950309",
		["sliders"] = "rbxassetid://10734963400",
		["sparkles"] = "rbxassetid://10734966248",
		["star"] = "rbxassetid://10734966248",
		["code"] = "rbxassetid://10709798174",
		["terminal"] = "rbxassetid://10709798174",
		["cpu"] = "rbxassetid://10709813383",
		["globe"] = "rbxassetid://10723404337",
		["world"] = "rbxassetid://10723404337",
		["lock"] = "rbxassetid://10723434711",
		["unlock"] = "rbxassetid://10747366027",
		["bell"] = "rbxassetid://10709775704",
		["search"] = "rbxassetid://10734943674",
		["refresh"] = "rbxassetid://10734933266",
		["check"] = "rbxassetid://10709790644",
		["warning"] = "rbxassetid://10709753149",
		["alert"] = "rbxassetid://10709753149",
		["info"] = "rbxassetid://10723415903",
		["trash"] = "rbxassetid://10747362393",
		["heart"] = "rbxassetid://10723406885",
		["download"] = "rbxassetid://10723344270",
		["upload"] = "rbxassetid://10747366434",
		["copy"] = "rbxassetid://10709812159",
		["crown"] = "rbxassetid://10709818626",
		["compass"] = "rbxassetid://10709811445",
		["layers"] = "rbxassetid://10723424505",
		["sliders_h"] = "rbxassetid://10734963400",
		["chevron_down"] = "rbxassetid://10709790948",
		["chevron_right"] = "rbxassetid://10709791437",
		["close"] = "rbxassetid://10747384394",
		["minus"] = "rbxassetid://10734896206",
	},
}

function Aether:RegisterIcon(name, assetId)
	if type(name) == "string" and assetId then
		if type(assetId) == "number" or tostring(assetId):match("^%d+$") then
			assetId = "rbxassetid://" .. tostring(assetId)
		end
		self.Icons[name:lower()] = tostring(assetId)
	end
end

-- Resolves any icon input into (isImage: boolean, resolvedValue: string)
local function ResolveIconValue(iconInput, fallbackText)
	if iconInput == nil or iconInput == "" then
		if fallbackText and fallbackText ~= "" then
			return ResolveIconValue(fallbackText, nil)
		end
		return true, Aether.Icons["sparkles"]
	end

	-- 1. Raw number Asset ID (e.g. 10723407389)
	if type(iconInput) == "number" then
		return true, "rbxassetid://" .. tostring(math.floor(iconInput))
	end

	local str = tostring(iconInput)
	local trimmed = str:match("^%s*(.-)%s*$") or str
	local lower = trimmed:lower()

	-- 2. Built-in Lucide icon dictionary lookup (e.g. "sword", "settings")
	if Aether.Icons[lower] then
		return true, Aether.Icons[lower]
	end

	-- 3. Numeric string Asset ID (e.g. "10723407389")
	if trimmed:match("^%d+$") and #trimmed >= 5 then
		return true, "rbxassetid://" .. trimmed
	end

	-- 4. Explicit rbxassetid://, rbxthumb://, rbxasset://, or http asset URL
	if lower:match("^rbxassetid://")
		or lower:match("^rbxthumb://")
		or lower:match("^rbxasset://")
		or lower:match("^https?://")
		or lower:match("roblox%.com/asset")
	then
		return true, trimmed
	end

	-- 5. Fallback to Unicode / Emoji / Text symbol
	return false, trimmed
end

Aether.Themes = {
	Nebula = {
		Background = Color3.fromRGB(11, 12, 18),
		Sidebar = Color3.fromRGB(15, 16, 24),
		Card = Color3.fromRGB(20, 22, 34),
		CardElevated = Color3.fromRGB(27, 30, 46),
		CardHover = Color3.fromRGB(33, 37, 56),
		Accent = Color3.fromRGB(138, 92, 246),
		AccentSecondary = Color3.fromRGB(56, 189, 248),
		Text = Color3.fromRGB(245, 247, 255),
		SubText = Color3.fromRGB(156, 163, 189),
		Muted = Color3.fromRGB(98, 105, 135),
		Border = Color3.fromRGB(58, 64, 94),
		Success = Color3.fromRGB(16, 185, 129),
		Warning = Color3.fromRGB(245, 158, 11),
		Danger = Color3.fromRGB(239, 68, 68),
	},
	CyberAurora = {
		Background = Color3.fromRGB(8, 14, 18),
		Sidebar = Color3.fromRGB(11, 19, 25),
		Card = Color3.fromRGB(16, 27, 35),
		CardElevated = Color3.fromRGB(22, 36, 47),
		CardHover = Color3.fromRGB(28, 45, 58),
		Accent = Color3.fromRGB(16, 185, 129),
		AccentSecondary = Color3.fromRGB(34, 211, 238),
		Text = Color3.fromRGB(240, 253, 250),
		SubText = Color3.fromRGB(148, 184, 178),
		Muted = Color3.fromRGB(88, 122, 118),
		Border = Color3.fromRGB(45, 78, 82),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(248, 113, 113),
	},
	SunsetBlaze = {
		Background = Color3.fromRGB(16, 10, 14),
		Sidebar = Color3.fromRGB(22, 14, 19),
		Card = Color3.fromRGB(30, 19, 26),
		CardElevated = Color3.fromRGB(40, 25, 35),
		CardHover = Color3.fromRGB(50, 32, 44),
		Accent = Color3.fromRGB(244, 63, 94),
		AccentSecondary = Color3.fromRGB(251, 146, 60),
		Text = Color3.fromRGB(255, 245, 247),
		SubText = Color3.fromRGB(190, 155, 168),
		Muted = Color3.fromRGB(130, 95, 110),
		Border = Color3.fromRGB(82, 48, 64),
		Success = Color3.fromRGB(34, 197, 94),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(239, 68, 68),
	},
	MidnightGold = {
		Background = Color3.fromRGB(10, 10, 12),
		Sidebar = Color3.fromRGB(15, 15, 18),
		Card = Color3.fromRGB(22, 21, 26),
		CardElevated = Color3.fromRGB(30, 28, 35),
		CardHover = Color3.fromRGB(38, 35, 44),
		Accent = Color3.fromRGB(245, 185, 55),
		AccentSecondary = Color3.fromRGB(217, 119, 6),
		Text = Color3.fromRGB(252, 250, 245),
		SubText = Color3.fromRGB(175, 168, 155),
		Muted = Color3.fromRGB(115, 108, 96),
		Border = Color3.fromRGB(72, 66, 54),
		Success = Color3.fromRGB(34, 197, 94),
		Warning = Color3.fromRGB(245, 158, 11),
		Danger = Color3.fromRGB(239, 68, 68),
	},
	FrostGlass = {
		Background = Color3.fromRGB(14, 19, 28),
		Sidebar = Color3.fromRGB(18, 25, 37),
		Card = Color3.fromRGB(24, 34, 50),
		CardElevated = Color3.fromRGB(32, 45, 65),
		CardHover = Color3.fromRGB(40, 56, 80),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentSecondary = Color3.fromRGB(129, 140, 248),
		Text = Color3.fromRGB(248, 252, 255),
		SubText = Color3.fromRGB(155, 178, 205),
		Muted = Color3.fromRGB(98, 120, 148),
		Border = Color3.fromRGB(64, 88, 122),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(248, 113, 113),
	}
}

-- ═════════════════════════════════════════════════════════════════════════════
-- 2. VISUAL & LUXE STYLING HELPERS
-- ═════════════════════════════════════════════════════════════════════════════
local function GetTheme()
	return Aether.Themes[Aether.ActiveTheme] or Aether.Themes.Nebula
end

-- Automatically returns dark or white text depending on background brightness
local function GetContrastText(bgColor)
	local c = bgColor or GetTheme().Accent
	local lum = (0.299 * c.R) + (0.587 * c.G) + (0.114 * c.B)
	if lum > 0.62 then
		return Color3.fromRGB(14, 15, 20)
	end
	return Color3.fromRGB(255, 255, 255)
end

local function Connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Aether.Connections, c)
	return c
end

local function Create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local function Tween(inst, duration, props, style, dir)
	if not inst or not inst.Parent then return end
	local scaledDuration = (duration or 0.22) * (Aether.AnimationSpeed or 1)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(scaledDuration, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

-- Smart Icon Component: Renders either an ImageLabel (for rbxassetid:// / IDs / Lucide) or TextLabel
local function CreateSmartIcon(config)
	config = config or {}
	local isImg, resolved = ResolveIconValue(config.Icon, config.Fallback)
	local color = config.Color or GetTheme().Text
	local size = config.Size or UDim2.fromOffset(18, 18)
	local pos = config.Position or UDim2.fromOffset(0, 0)
	local anchor = config.AnchorPoint or Vector2.new(0, 0)
	local zIndex = config.ZIndex or 2

	local holder = Create("Frame", {
		Name = config.Name or "SmartIcon",
		BackgroundTransparency = 1,
		Position = pos,
		Size = size,
		AnchorPoint = anchor,
		ZIndex = zIndex,
		Parent = config.Parent,
	})

	local imgLabel = Create("ImageLabel", {
		Name = "VectorIcon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Image = isImg and resolved or "",
		ImageColor3 = color,
		ImageTransparency = config.Transparency or 0,
		ScaleType = Enum.ScaleType.Fit,
		Visible = isImg,
		ZIndex = zIndex,
		Parent = holder,
	})

	local txtLabel = Create("TextLabel", {
		Name = "GlyphIcon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Font = config.Font or Enum.Font.GothamBold,
		Text = (not isImg) and resolved or "",
		TextColor3 = color,
		TextTransparency = config.Transparency or 0,
		TextSize = config.TextSize or 14,
		Visible = not isImg,
		ZIndex = zIndex,
		Parent = holder,
	})

	local Controller = {
		Instance = holder,
		ImageLabel = imgLabel,
		TextLabel = txtLabel,
		IsImage = isImg,
	}

	function Controller:SetColor(newColor, duration)
		if duration and duration > 0 then
			Tween(imgLabel, duration, { ImageColor3 = newColor })
			Tween(txtLabel, duration, { TextColor3 = newColor })
		else
			imgLabel.ImageColor3 = newColor
			txtLabel.TextColor3 = newColor
		end
	end

	function Controller:SetTransparency(alpha, duration)
		if duration and duration > 0 then
			Tween(imgLabel, duration, { ImageTransparency = alpha })
			Tween(txtLabel, duration, { TextTransparency = alpha })
		else
			imgLabel.ImageTransparency = alpha
			txtLabel.TextTransparency = alpha
		end
	end

	function Controller:SetIcon(newIcon)
		local newIsImg, newResolved = ResolveIconValue(newIcon, config.Fallback)
		Controller.IsImage = newIsImg
		imgLabel.Visible = newIsImg
		txtLabel.Visible = not newIsImg
		if newIsImg then
			imgLabel.Image = newResolved
		else
			txtLabel.Text = newResolved
		end
	end

	return Controller
end

local function AttachHoverPhysics(frame, stroke, isPrimary)
	local scale = frame:FindFirstChildOfClass("UIScale") or Create("UIScale", { Scale = 1, Parent = frame })
	Connect(frame.MouseEnter, function()
		Tween(scale, 0.2, { Scale = 1.01 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		if stroke and not isPrimary then
			Tween(stroke, 0.2, { Color = GetTheme().Accent, Transparency = 0.15 })
		end
	end)
	Connect(frame.MouseLeave, function()
		Tween(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		if stroke and not isPrimary then
			Tween(stroke, 0.22, { Color = GetTheme().Border, Transparency = 0.28 })
		end
	end)
	return scale
end

local function Round(inst, radius)
	return Create("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
		Parent = inst,
	})
end

local function AddSpecularStroke(inst, color, thickness, topAlpha, bottomAlpha)
	local stroke = Create("UIStroke", {
		Color = color or GetTheme().Border,
		Thickness = thickness or 1,
		Transparency = 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = inst,
	})
	Create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, topAlpha or 0.15),
			NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(1, bottomAlpha or 0.82),
		}),
		Parent = stroke,
	})
	return stroke
end

local function AddAccentGradient(inst, rotation)
	local t = GetTheme()
	local grad = Create("UIGradient", {
		Rotation = rotation or 35,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.Accent),
			ColorSequenceKeypoint.new(1, t.AccentSecondary),
		}),
		Parent = inst,
	})
	return grad
end

local function AddSurfaceSheen(inst)
	return Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 205, 220)),
		}),
		Parent = inst,
	})
end

local function AddShadow(inst, transparency, sizeOffset)
	return Create("ImageLabel", {
		Name = "AmbientShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 6),
		Size = UDim2.new(1, sizeOffset or 42, 1, sizeOffset or 42),
		ZIndex = math.max(0, (inst.ZIndex or 1) - 1),
		Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = transparency or 0.35,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		Parent = inst,
	})
end

local function OnThemeUpdate(fn)
	table.insert(Aether.ThemeListeners, fn)
	return fn
end

local SoundParent = Create("Folder", { Name = "AetherAudio" })
local function PlaySound(id, volume, pitch)
	if not Aether.SoundEnabled then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = volume or 0.2
		s.PlaybackSpeed = pitch or 1
		s.Parent = SoundParent
		s:Play()
		task.delay(1, function()
			if s then s:Destroy() end
		end)
	end)
end

local function Ripple(button, color)
	pcall(function()
		button.ClipsDescendants = true
		local mouse = UserInputService:GetMouseLocation()
		local relX = mouse.X - button.AbsolutePosition.X
		local relY = mouse.Y - button.AbsolutePosition.Y - 36
		local circle = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color or Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.72,
			Position = UDim2.fromOffset(relX, relY),
			Size = UDim2.fromOffset(0, 0),
			ZIndex = button.ZIndex + 4,
			Parent = button,
		})
		Round(circle, 999)
		local maxDim = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.3
		Tween(circle, 0.45, {
			Size = UDim2.fromOffset(maxDim, maxDim),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.47, function()
			if circle then circle:Destroy() end
		end)
	end)
end

-- ═════════════════════════════════════════════════════════════════════════════
-- 3. SCREEN GUI, WORLD BLUR, TOOLTIP & NOTIFICATION ENGINE
-- ═════════════════════════════════════════════════════════════════════════════
local ScreenGui = Create("ScreenGui", {
	Name = "AetherUI_Luxe",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	Parent = GuiParent,
})
SoundParent.Parent = ScreenGui

local WorldBlur = Create("BlurEffect", {
	Name = "AetherLuxeBlur",
	Size = 14,
	Enabled = Aether.BlurEnabled,
	Parent = Lighting,
})

local TooltipFrame = Create("Frame", {
	Name = "Tooltip",
	BackgroundColor3 = GetTheme().CardElevated,
	BackgroundTransparency = 0.05,
	Size = UDim2.fromOffset(180, 28),
	Visible = false,
	ZIndex = 300,
	Parent = ScreenGui,
})
Round(TooltipFrame, 7)
local TooltipStroke = AddSpecularStroke(TooltipFrame, GetTheme().Accent, 1, 0.1, 0.5)
local TooltipLabel = Create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.new(1, -20, 1, 0),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = GetTheme().Text,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 301,
	Parent = TooltipFrame,
})

local function BindTooltip(inst, text)
	if not text or text == "" then return end
	Connect(inst.MouseEnter, function()
		TooltipLabel.Text = text
		TooltipFrame.Size = UDim2.fromOffset(TooltipLabel.TextBounds.X + 24, 28)
		TooltipFrame.Visible = true
	end)
	Connect(inst.MouseLeave, function()
		TooltipFrame.Visible = false
	end)
end

Connect(UserInputService.InputChanged, function(input)
	if TooltipFrame.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
		local pos = UserInputService:GetMouseLocation()
		TooltipFrame.Position = UDim2.fromOffset(pos.X + 16, pos.Y + 12)
	end
end)

-- Notification Stack
local NotifHolder = Create("Frame", {
	Name = "Notifications",
	AnchorPoint = Vector2.new(1, 1),
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -24, 1, -24),
	Size = UDim2.fromOffset(330, 500),
	ZIndex = 250,
	Parent = ScreenGui,
}, {
	Create("UIListLayout", {
		Padding = UDim.new(0, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
})

function Aether:Notify(cfg)
	cfg = cfg or {}
	local title = cfg.Title or "Notification"
	local content = cfg.Content or ""
	local duration = cfg.Duration or 4
	local nType = cfg.Type or "Info"
	local t = GetTheme()

	local accentMap = {
		Info = t.Accent,
		Success = t.Success,
		Warning = t.Warning,
		Danger = t.Danger,
	}
	local defaultIconMap = {
		Info = "info",
		Success = "check",
		Warning = "warning",
		Danger = "alert",
	}
	local color = accentMap[nType] or t.Accent

	local card = Create("Frame", {
		BackgroundColor3 = t.CardElevated,
		BackgroundTransparency = 0.04,
		Size = UDim2.fromOffset(325, 76),
		Position = UDim2.fromOffset(360, 0),
		ClipsDescendants = true,
		ZIndex = 251,
		Parent = NotifHolder,
	})
	Round(card, 12)
	AddSpecularStroke(card, color, 1.2, 0.1, 0.65)
	AddSurfaceSheen(card)

	local iconBadge = Create("Frame", {
		BackgroundColor3 = color,
		BackgroundTransparency = 0.84,
		Position = UDim2.fromOffset(14, 15),
		Size = UDim2.fromOffset(36, 36),
		ZIndex = 252,
		Parent = card,
	})
	Round(iconBadge, 10)
	AddSpecularStroke(iconBadge, color, 1, 0.2, 0.7)

	CreateSmartIcon({
		Icon = cfg.Icon or defaultIconMap[nType] or "sparkles",
		Color = color,
		Size = UDim2.fromOffset(18, 18),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		TextSize = 15,
		ZIndex = 253,
		Parent = iconBadge,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(62, 13),
		Size = UDim2.new(1, -74, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = title,
		TextColor3 = t.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 252,
		Parent = card,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(62, 33),
		Size = UDim2.new(1, -74, 0, 32),
		Font = Enum.Font.Gotham,
		Text = content,
		TextColor3 = t.SubText,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 252,
		Parent = card,
	})

	local barBg = Create("Frame", {
		BackgroundColor3 = t.Border,
		BackgroundTransparency = 0.65,
		Position = UDim2.new(0, 0, 1, -3),
		Size = UDim2.new(1, 0, 0, 3),
		ZIndex = 253,
		Parent = card,
	})
	local barFill = Create("Frame", {
		BackgroundColor3 = color,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 254,
		Parent = barBg,
	})

	PlaySound("rbxassetid://6026984224", 0.18, 1.08)
	Tween(barFill, duration, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)

	task.delay(duration, function()
		Tween(card, 0.3, { BackgroundTransparency = 1, Size = UDim2.fromOffset(325, 0) })
		task.wait(0.32)
		if card then card:Destroy() end
	end)
end

-- ═════════════════════════════════════════════════════════════════════════════
-- 4. THEME, CONFIG & DEVELOPER REGISTRY API
-- ═════════════════════════════════════════════════════════════════════════════
local function NormalizeDeveloperEntry(entry)
	if type(entry) == "number" then
		return { UserId = entry, Username = nil, Role = "Developer" }
	elseif type(entry) == "string" then
		local asNum = tonumber(entry)
		if asNum then
			return { UserId = asNum, Username = nil, Role = "Developer" }
		else
			return { UserId = nil, Username = entry, Role = "Developer" }
		end
	elseif type(entry) == "table" then
		local uid = tonumber(entry.UserId or entry.Id or entry.userid or entry[2])
		local uname = entry.Username or entry.Name or entry.username or (type(entry[1]) == "string" and entry[1])
		if type(entry[1]) == "number" and not uid then
			uid = entry[1]
		end
		return {
			UserId = uid,
			Username = uname,
			Role = entry.Role or entry.Title or entry.Badge or "Developer",
		}
	end
	return nil
end

local function ResolveDeveloperIdentity(devData, callback)
	task.spawn(function()
		local userId = devData.UserId
		local username = devData.Username
		local displayName = devData.DisplayName
		local role = devData.Role or "Developer"

		if userId and (not username or username == "") then
			local ok, name = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)
			if ok and name then username = name end
		elseif username and not userId then
			local ok, uid = pcall(function()
				return Players:GetUserIdFromNameAsync(username)
			end)
			if ok and uid then userId = uid end
		end

		username = username or (userId and ("User_" .. tostring(userId))) or "UnknownDev"
		displayName = displayName or username

		local avatarUrl = "rbxassetid://0"
		if userId and userId > 0 then
			local ok, thumb = pcall(function()
				return Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and thumb then avatarUrl = thumb end
		end

		local inServer = false
		for _, plr in ipairs(Players:GetPlayers()) do
			if (userId and plr.UserId == userId) or (plr.Name:lower() == username:lower()) then
				inServer = true
				displayName = plr.DisplayName
				username = plr.Name
				userId = plr.UserId
				break
			end
		end

		devData.UserId = userId
		devData.Username = username
		devData.DisplayName = displayName
		devData.Avatar = avatarUrl
		devData.InServer = inServer
		devData.Role = role

		if callback then callback(devData) end
	end)
end

function Aether:AddDeveloper(entry)
	local norm = NormalizeDeveloperEntry(entry)
	if norm then
		table.insert(self.Developers, norm)
		ResolveDeveloperIdentity(norm)
	end
	return norm
end

function Aether:SetDevelopers(list)
	self.Developers = {}
	for _, entry in ipairs(list or {}) do
		self:AddDeveloper(entry)
	end
end

function Aether:IsDeveloper(player)
	player = player or LocalPlayer
	if not player then return false, nil end
	for _, dev in ipairs(self.Developers) do
		if (dev.UserId and dev.UserId == player.UserId)
			or (dev.Username and dev.Username:lower() == player.Name:lower())
		then
			return true, dev.Role or "Developer"
		end
	end
	return false, nil
end

function Aether:SetTheme(themeName)
	if not self.Themes[themeName] then return end
	self.ActiveTheme = themeName
	local t = GetTheme()
	TooltipFrame.BackgroundColor3 = t.CardElevated
	TooltipStroke.Color = t.Accent
	TooltipLabel.TextColor3 = t.Text
	for _, fn in ipairs(self.ThemeListeners) do
		task.spawn(fn, t)
	end
end

function Aether:SetAccentColor(color3)
	local t = GetTheme()
	t.Accent = color3
	local h, s, v = color3:ToHSV()
	t.AccentSecondary = Color3.fromHSV((h + 0.08) % 1, math.clamp(s * 0.9, 0, 1), math.clamp(v * 0.88, 0, 1))
	for _, fn in ipairs(self.ThemeListeners) do
		task.spawn(fn, t)
	end
end

function Aether:ExportConfig()
	local data = {}
	for flag, val in pairs(self.Flags) do
		if typeof(val) == "Color3" then
			data[flag] = { __color = { val.R, val.G, val.B } }
		else
			data[flag] = val
		end
	end
	return HttpService:JSONEncode(data)
end

function Aether:ImportConfig(jsonStr)
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(jsonStr)
	end)
	if not ok or type(decoded) ~= "table" then
		self:Notify({ Title = "Import Failed", Content = "Invalid JSON string.", Type = "Danger" })
		return false
	end
	for flag, val in pairs(decoded) do
		local ctrl = self.FlagControllers[flag]
		if ctrl and ctrl.Set then
			if type(val) == "table" and val.__color then
				ctrl:Set(Color3.new(val.__color[1], val.__color[2], val.__color[3]))
			else
				ctrl:Set(val)
			end
		end
	end
	self:Notify({ Title = "Config Loaded", Content = "All settings applied successfully.", Type = "Success" })
	return true
end

function Aether:Destroy()
	for _, c in ipairs(self.Connections) do
		pcall(function() c:Disconnect() end)
	end
	if WorldBlur then WorldBlur:Destroy() end
	if ScreenGui then ScreenGui:Destroy() end
end

Connect(RunService.RenderStepped, function()
	if #Aether.ChromaListeners > 0 then
		local hue = (os.clock() * 0.2) % 1
		local col = Color3.fromHSV(hue, 0.85, 1)
		for _, fn in ipairs(Aether.ChromaListeners) do
			pcall(fn, col)
		end
	end
end)

-- ═════════════════════════════════════════════════════════════════════════════
-- 5. WINDOW BUILDER (GLASSMORPHIC LUXE SHELL)
-- ═════════════════════════════════════════════════════════════════════════════
function Aether:CreateWindow(cfg)
	cfg = cfg or {}
	local windowTitle = cfg.Title or "AETHER LUXE"
	local windowSubtitle = cfg.Subtitle or "PREMIUM INTERFACE"
	local windowIcon = cfg.Icon or "sparkles"
	local windowSize = cfg.Size or UDim2.fromOffset(760, 530)
	if cfg.Theme and self.Themes[cfg.Theme] then
		self.ActiveTheme = cfg.Theme
	end
	if cfg.TabTransition then
		self.TabTransition = cfg.TabTransition
	end
	if cfg.Developers and type(cfg.Developers) == "table" then
		self:SetDevelopers(cfg.Developers)
	end
	if cfg.ToggleKey then
		self.ToggleKey = cfg.ToggleKey
	end
	if cfg.Blur ~= nil then
		self.BlurEnabled = cfg.Blur
		WorldBlur.Enabled = cfg.Blur
	end

	local t = GetTheme()
	local Window = {
		Tabs = {},
		ActiveTab = nil,
		Minimized = false,
		Visible = true,
		FullSize = windowSize,
	}

	local MainFrame = Create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = t.Background,
		BackgroundTransparency = 0.04,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = windowSize,
		ZIndex = 10,
		Parent = ScreenGui,
	})
	Round(MainFrame, 14)
	AddShadow(MainFrame, 0.25, 58)
	local MainStroke = AddSpecularStroke(MainFrame, t.Border, 1.3, 0.08, 0.7)

	local WindowScale = Create("UIScale", { Scale = 0.92, Parent = MainFrame })
	Tween(WindowScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local TopGlow = Create("Frame", {
		BackgroundColor3 = t.Accent,
		BackgroundTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(0.65, 0, 0, 2),
		ZIndex = 15,
		Parent = MainFrame,
	})
	Round(TopGlow, 99)
	Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.75, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = TopGlow,
	})

	-- ─── SIDEBAR ───────────────────────────────────────────────────────────
	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = t.Sidebar,
		BackgroundTransparency = 0.02,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 200, 1, 0),
		ZIndex = 11,
		Parent = MainFrame,
	})
	Round(Sidebar, 14)

	local SidebarDivider = Create("Frame", {
		BackgroundColor3 = t.Border,
		BackgroundTransparency = 0.45,
		Position = UDim2.new(1, -1, 0, 12),
		Size = UDim2.new(0, 1, 1, -24),
		ZIndex = 12,
		Parent = Sidebar,
	})

	local BrandHeader = Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.new(1, -28, 0, 46),
		ZIndex = 12,
		Parent = Sidebar,
	})

	local LogoBox = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.fromOffset(38, 38),
		ZIndex = 13,
		Parent = BrandHeader,
	})
	Round(LogoBox, 11)
	local LogoGrad = AddAccentGradient(LogoBox, 45)
	AddSpecularStroke(LogoBox, Color3.fromRGB(255, 255, 255), 1, 0.25, 0.85)

	local BrandLogoCtrl = CreateSmartIcon({
		Icon = windowIcon,
		Color = GetContrastText(t.Accent),
		Size = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		TextSize = 18,
		ZIndex = 14,
		Parent = LogoBox,
	})

	local BrandTitle = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(48, 4),
		Size = UDim2.new(1, -48, 0, 18),
		Font = Enum.Font.GothamBlack,
		Text = windowTitle,
		TextColor3 = t.Text,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = BrandHeader,
	})

	local BrandSub = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(48, 22),
		Size = UDim2.new(1, -48, 0, 14),
		Font = Enum.Font.GothamBold,
		Text = windowSubtitle,
		TextColor3 = t.Accent,
		TextSize = 10,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = BrandHeader,
	})

	local NavSectionLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 68),
		Size = UDim2.new(1, -36, 0, 14),
		Font = Enum.Font.GothamBold,
		Text = "NAVIGATION",
		TextColor3 = t.Muted,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
		Parent = Sidebar,
	})

	local TabListWrapper = Create("Frame", {
		Name = "TabListWrapper",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 86),
		Size = UDim2.new(1, -24, 1, -162),
		ClipsDescendants = true,
		ZIndex = 12,
		Parent = Sidebar,
	})

	local GlidingPill = Create("Frame", {
		Name = "GlidingPill",
		BackgroundColor3 = t.CardElevated,
		BackgroundTransparency = 0.06,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 38),
		Visible = false,
		ZIndex = 12,
		Parent = TabListWrapper,
	})
	Round(GlidingPill, 10)
	local GlidingPillStroke = AddSpecularStroke(GlidingPill, t.Accent, 1, 0.25, 0.85)
	AddSurfaceSheen(GlidingPill)

	local GlidingAccentBar = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 20),
		ZIndex = 14,
		Parent = GlidingPill,
	})
	Round(GlidingAccentBar, 99)
	local GlidingBarGrad = AddAccentGradient(GlidingAccentBar, 90)

	local TabList = Create("ScrollingFrame", {
		Name = "TabList",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ZIndex = 13,
		Parent = TabListWrapper,
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
	})

	-- User Profile Footer Card
	local ProfileCard = Create("Frame", {
		BackgroundColor3 = t.Card,
		BackgroundTransparency = 0.1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(1, -24, 0, 56),
		ZIndex = 12,
		Parent = Sidebar,
	})
	Round(ProfileCard, 11)
	local ProfileStroke = AddSpecularStroke(ProfileCard, t.Border, 1, 0.25, 0.8)

	local AvatarImg = Create("ImageLabel", {
		BackgroundColor3 = t.CardElevated,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		Image = "rbxassetid://0",
		ZIndex = 13,
		Parent = ProfileCard,
	})
	Round(AvatarImg, 99)
	AddSpecularStroke(AvatarImg, t.Accent, 1.2, 0.1, 0.5)

	task.spawn(function()
		pcall(function()
			AvatarImg.Image = Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
	end)

	local ProfileName = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(54, 9),
		Size = UDim2.new(1, -62, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = LocalPlayer and LocalPlayer.DisplayName or "Player",
		TextColor3 = t.Text,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = ProfileCard,
	})

	local RoleBadge = Create("Frame", {
		BackgroundColor3 = t.Accent,
		BackgroundTransparency = 0.84,
		Position = UDim2.fromOffset(54, 28),
		Size = UDim2.fromOffset(54, 17),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 13,
		Parent = ProfileCard,
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
	})
	Round(RoleBadge, 5)
	local RoleText = Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 17),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = Enum.Font.GothamBold,
		Text = "USER",
		TextColor3 = t.Accent,
		TextSize = 9,
		ZIndex = 14,
		Parent = RoleBadge,
	})

	local function RefreshLocalDevBadge()
		local isDev, devRole = Aether:IsDeveloper(LocalPlayer)
		if isDev then
			RoleText.Text = string.upper(devRole or "DEV")
		end
	end
	RefreshLocalDevBadge()
	task.delay(1.2, RefreshLocalDevBadge)

	-- ─── TOP HEADER BAR (FIXED BOUNDING SO SEARCH NEVER OVERLAPS) ──────────
	local TopBar = Create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(200, 0),
		Size = UDim2.new(1, -200, 0, 56),
		ClipsDescendants = true,
		ZIndex = 12,
		Parent = MainFrame,
	})

	local TopBarDivider = Create("Frame", {
		BackgroundColor3 = t.Border,
		BackgroundTransparency = 0.5,
		Position = UDim2.new(0, 18, 1, -1),
		Size = UDim2.new(1, -36, 0, 1),
		ZIndex = 12,
		Parent = TopBar,
	})

	local ActiveTabHeader = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 10),
		Size = UDim2.new(1, -295, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = "Dashboard",
		TextColor3 = t.Text,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = TopBar,
	})

	local BreadcrumbSub = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 30),
		Size = UDim2.new(1, -295, 0, 15),
		Font = Enum.Font.Gotham,
		Text = "Configure active modules & parameters",
		TextColor3 = t.SubText,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = TopBar,
	})

	-- Search Bar Pill
	local SearchBoxFrame = Create("Frame", {
		BackgroundColor3 = t.Card,
		BackgroundTransparency = 0.1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -88, 0.5, 0),
		Size = UDim2.fromOffset(175, 32),
		ZIndex = 13,
		Parent = TopBar,
	})
	Round(SearchBoxFrame, 9)
	local SearchStroke = AddSpecularStroke(SearchBoxFrame, t.Border, 1, 0.25, 0.8)

	local SearchIconCtrl = CreateSmartIcon({
		Icon = "search",
		Color = t.Muted,
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		TextSize = 12,
		ZIndex = 14,
		Parent = SearchBoxFrame,
	})

	local SearchInput = Create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Font = Enum.Font.Gotham,
		PlaceholderText = "Filter controls...",
		PlaceholderColor3 = t.Muted,
		Text = "",
		TextColor3 = t.Text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 14,
		Parent = SearchBoxFrame,
	})

	Connect(SearchInput.Focused, function()
		Tween(SearchBoxFrame, 0.2, { Size = UDim2.fromOffset(195, 32) })
		SearchStroke.Color = GetTheme().Accent
		SearchIconCtrl:SetColor(GetTheme().Accent, 0.2)
	end)
	Connect(SearchInput.FocusLost, function()
		if SearchInput.Text == "" then
			Tween(SearchBoxFrame, 0.2, { Size = UDim2.fromOffset(175, 32) })
		end
		SearchStroke.Color = GetTheme().Border
		SearchIconCtrl:SetColor(GetTheme().Muted, 0.2)
	end)

	-- Window Action Buttons (Using crisp vector icons)
	local MinBtn = Create("TextButton", {
		BackgroundColor3 = t.Card,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -50, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 13,
		Parent = TopBar,
	})
	Round(MinBtn, 8)
	AddSpecularStroke(MinBtn, t.Border, 1, 0.25, 0.8)
	local MinIcon = CreateSmartIcon({
		Icon = "minus",
		Color = t.SubText,
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 14,
		Parent = MinBtn,
	})

	local CloseBtn = Create("TextButton", {
		BackgroundColor3 = t.Card,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 13,
		Parent = TopBar,
	})
	Round(CloseBtn, 8)
	AddSpecularStroke(CloseBtn, t.Border, 1, 0.25, 0.8)
	local CloseIcon = CreateSmartIcon({
		Icon = "close",
		Color = t.SubText,
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 14,
		Parent = CloseBtn,
	})

	Connect(MinBtn.MouseEnter, function()
		Tween(MinBtn, 0.15, { BackgroundColor3 = GetTheme().CardHover })
		MinIcon:SetColor(GetTheme().Text, 0.15)
	end)
	Connect(MinBtn.MouseLeave, function()
		Tween(MinBtn, 0.15, { BackgroundColor3 = GetTheme().Card })
		MinIcon:SetColor(GetTheme().SubText, 0.15)
	end)
	Connect(CloseBtn.MouseEnter, function()
		Tween(CloseBtn, 0.15, { BackgroundColor3 = GetTheme().Danger })
		CloseIcon:SetColor(Color3.new(1, 1, 1), 0.15)
	end)
	Connect(CloseBtn.MouseLeave, function()
		Tween(CloseBtn, 0.15, { BackgroundColor3 = GetTheme().Card })
		CloseIcon:SetColor(GetTheme().SubText, 0.15)
	end)

	-- ─── CONTENT CONTAINER ─────────────────────────────────────────────────
	local ContentContainer = Create("Frame", {
		Name = "ContentContainer",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(200, 56),
		Size = UDim2.new(1, -200, 1, -56),
		ClipsDescendants = true,
		ZIndex = 11,
		Parent = MainFrame,
	})

	Connect(MinBtn.MouseButton1Click, function()
		Window.Minimized = not Window.Minimized
		if Window.Minimized then
			Sidebar.Visible = false
			ContentContainer.Visible = false
			TopBar.Position = UDim2.fromOffset(0, 0)
			TopBar.Size = UDim2.new(1, 0, 0, 56)
			Tween(MainFrame, 0.28, { Size = UDim2.fromOffset(Window.FullSize.X.Offset, 56) })
		else
			TopBar.Position = UDim2.fromOffset(200, 0)
			TopBar.Size = UDim2.new(1, -200, 0, 56)
			Tween(MainFrame, 0.28, { Size = Window.FullSize })
			task.delay(0.12, function()
				Sidebar.Visible = true
				ContentContainer.Visible = true
			end)
		end
	end)

	Connect(CloseBtn.MouseButton1Click, function()
		Window.Visible = false
		WorldBlur.Enabled = false
		Tween(WindowScale, 0.22, { Scale = 0.9 })
		task.delay(0.2, function()
			if not Window.Visible then MainFrame.Visible = false end
		end)
		Aether:Notify({
			Title = "Interface Hidden",
			Content = "Press [" .. Aether.ToggleKey.Name .. "] to reopen.",
			Duration = 3,
			Type = "Info"
		})
	end)

	Connect(UserInputService.InputBegan, function(input, gpe)
		if not gpe and input.KeyCode == Aether.ToggleKey then
			Window.Visible = not Window.Visible
			if Window.Visible then
				MainFrame.Visible = true
				WorldBlur.Enabled = Aether.BlurEnabled
				WindowScale.Scale = 0.92
				Tween(WindowScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			else
				WorldBlur.Enabled = false
				Tween(WindowScale, 0.2, { Scale = 0.92 })
				task.delay(0.2, function()
					if not Window.Visible then MainFrame.Visible = false end
				end)
			end
		end
	end)

	-- Smooth Window Dragging
	do
		local dragging, dragStart, startPos = false, nil, nil
		local function beginDrag(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = MainFrame.Position
			end
		end
		Connect(TopBar.InputBegan, beginDrag)
		Connect(BrandHeader.InputBegan, beginDrag)
		Connect(UserInputService.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				Tween(MainFrame, 0.08, {
					Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				})
			end
		end)
		Connect(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	-- Resize Grip
	local ResizeGrip = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -2, 1, -2),
		Size = UDim2.fromOffset(18, 18),
		Text = "",
		ZIndex = 20,
		Parent = MainFrame,
	})
	local GripDot = Create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = t.Muted,
		BackgroundTransparency = 0.4,
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(6, 6),
		ZIndex = 21,
		Parent = ResizeGrip,
	})
	Round(GripDot, 99)

	do
		local resizing, rStart, startSz = false, nil, nil
		Connect(ResizeGrip.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and not Window.Minimized then
				resizing = true
				rStart = input.Position
				startSz = MainFrame.Size
			end
		end)
		Connect(UserInputService.InputChanged, function(input)
			if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
				local d = input.Position - rStart
				local w = math.clamp(startSz.X.Offset + d.X, 680, 1150)
				local h = math.clamp(startSz.Y.Offset + d.Y, 440, 820)
				Window.FullSize = UDim2.fromOffset(w, h)
				MainFrame.Size = Window.FullSize
			end
		end)
		Connect(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
		end)
	end

	Connect(SearchInput:GetPropertyChangedSignal("Text"), function()
		local query = SearchInput.Text:lower()
		if not Window.ActiveTab then return end
		for _, sec in ipairs(Window.ActiveTab.Sections) do
			local anyVisible = false
			for _, item in ipairs(sec.Items) do
				local match = (query == "") or (item.SearchText:lower():find(query, 1, true) ~= nil)
				item.Frame.Visible = match
				if match then anyVisible = true end
			end
			sec.Frame.Visible = (query == "") or anyVisible
		end
	end)

	OnThemeUpdate(function(nt)
		MainFrame.BackgroundColor3 = nt.Background
		MainStroke.Color = nt.Border
		TopGlow.BackgroundColor3 = nt.Accent
		Sidebar.BackgroundColor3 = nt.Sidebar
		SidebarDivider.BackgroundColor3 = nt.Border
		LogoGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
		BrandLogoCtrl:SetColor(GetContrastText(nt.Accent))
		BrandTitle.TextColor3 = nt.Text
		BrandSub.TextColor3 = nt.Accent
		NavSectionLabel.TextColor3 = nt.Muted
		GlidingPill.BackgroundColor3 = nt.CardElevated
		GlidingPillStroke.Color = nt.Accent
		GlidingBarGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
		ProfileCard.BackgroundColor3 = nt.Card
		ProfileStroke.Color = nt.Border
		ProfileName.TextColor3 = nt.Text
		RoleBadge.BackgroundColor3 = nt.Accent
		RoleText.TextColor3 = nt.Accent
		TopBarDivider.BackgroundColor3 = nt.Border
		ActiveTabHeader.TextColor3 = nt.Text
		BreadcrumbSub.TextColor3 = nt.SubText
		SearchBoxFrame.BackgroundColor3 = nt.Card
		SearchStroke.Color = nt.Border
		SearchInput.TextColor3 = nt.Text
		SearchInput.PlaceholderColor3 = nt.Muted
		MinBtn.BackgroundColor3 = nt.Card
		CloseBtn.BackgroundColor3 = nt.Card
	end)

	-- ═════════════════════════════════════════════════════════════════════════
	-- 6. TAB BUILDER (WITH SMART ICON + KINETIC TRANSITION ENGINE)
	-- ═════════════════════════════════════════════════════════════════════════
	local TransitionToken = 0

	function Window:CreateTab(tabCfg)
		tabCfg = tabCfg or {}
		local tabName = tabCfg.Name or "Tab"
		local tabIcon = tabCfg.Icon or "sparkles"
		local tabIndex = #Window.Tabs + 1
		local ct = GetTheme()

		local Tab = {
			Name = tabName,
			Index = tabIndex,
			Sections = {},
		}

		local TabBtn = Create("TextButton", {
			Name = tabName .. "_Tab",
			BackgroundColor3 = ct.CardElevated,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 38),
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = tabIndex,
			ZIndex = 14,
			Parent = TabList,
		})
		Round(TabBtn, 10)

		local IconHolder = Create("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			ZIndex = 15,
			Parent = TabBtn,
		})
		local IconScale = Create("UIScale", { Scale = 1, Parent = IconHolder })

		local TabIconCtrl = CreateSmartIcon({
			Icon = tabIcon,
			Color = ct.SubText,
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			TextSize = 15,
			ZIndex = 15,
			Parent = IconHolder,
		})

		local TabLabel = Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Font = Enum.Font.GothamMedium,
			Text = tabName,
			TextColor3 = ct.SubText,
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 15,
			Parent = TabBtn,
		})

		local PageCanvas = Create("CanvasGroup", {
			Name = tabName .. "_Canvas",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromScale(1, 1),
			GroupTransparency = 1,
			Visible = false,
			ZIndex = 12,
			Parent = ContentContainer,
		})
		local PageScale = Create("UIScale", { Scale = 1, Parent = PageCanvas })

		local Page = Create("ScrollingFrame", {
			Name = tabName .. "_Page",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 14),
			Size = UDim2.new(1, -28, 1, -28),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = ct.Accent,
			ZIndex = 12,
			Parent = PageCanvas,
		})

		local LeftCol = Create("Frame", {
			Name = "LeftColumn",
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(0.5, -6, 1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 12,
			Parent = Page,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Create("UIPadding", { PaddingBottom = UDim.new(0, 18) })
		})

		local RightCol = Create("Frame", {
			Name = "RightColumn",
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 6, 0, 0),
			Size = UDim2.new(0.5, -6, 1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 12,
			Parent = Page,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Create("UIPadding", { PaddingBottom = UDim.new(0, 18) })
		})

		Tab.Button = TabBtn
		Tab.Page = Page
		Tab.PageCanvas = PageCanvas
		Tab.PageScale = PageScale
		Tab.IconCtrl = TabIconCtrl
		Tab.IconHolder = IconHolder
		Tab.IconScale = IconScale
		Tab.Label = TabLabel

		function Tab:Activate(instant)
			if Window.ActiveTab == Tab and not instant then return end
			TransitionToken += 1
			local myToken = TransitionToken
			local th = GetTheme()
			local prevTab = Window.ActiveTab
			local prevIndex = prevTab and prevTab.Index or Tab.Index
			local direction = (Tab.Index >= prevIndex) and 1 or -1
			local mode = Aether.TabTransition or "Cascade"

			local targetY = (Tab.Index - 1) * 44
			GlidingPill.Visible = true
			if instant then
				GlidingPill.Position = UDim2.fromOffset(0, targetY)
			else
				Tween(GlidingAccentBar, 0.14, { Size = UDim2.fromOffset(3, 28) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				Tween(GlidingPill, 0.34, { Position = UDim2.fromOffset(0, targetY) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				task.delay(0.15, function()
					Tween(GlidingAccentBar, 0.22, { Size = UDim2.fromOffset(3, 18) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end)
			end

			for _, other in ipairs(Window.Tabs) do
				if other ~= Tab then
					Tween(other.Button, 0.2, { BackgroundTransparency = 1 })
					other.IconCtrl:SetColor(th.SubText, 0.2)
					Tween(other.Label, 0.2, { TextColor3 = th.SubText, Position = UDim2.fromOffset(40, 0) })
					Tween(other.IconScale, 0.2, { Scale = 1 })
					Tween(other.IconHolder, 0.2, { Rotation = 0 })
				end
			end

			Tab.Label.Font = Enum.Font.GothamBold
			TabIconCtrl:SetColor(th.Accent, 0.25)
			Tween(TabLabel, 0.25, { TextColor3 = th.Text, Position = UDim2.fromOffset(44, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			IconScale.Scale = 0.8
			IconHolder.Rotation = -14 * direction
			Tween(IconScale, 0.32, { Scale = 1.12 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Tween(IconHolder, 0.32, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

			if not instant then
				Tween(ActiveTabHeader, 0.12, { TextTransparency = 0.65, Position = UDim2.fromOffset(20, 10 - (4 * direction)) })
				Tween(BreadcrumbSub, 0.12, { TextTransparency = 0.75 })
				task.delay(0.11, function()
					ActiveTabHeader.Text = tabName
					BreadcrumbSub.Text = "Viewing " .. tabName:lower() .. " modules & controls"
					ActiveTabHeader.Position = UDim2.fromOffset(20, 10 + (6 * direction))
					Tween(ActiveTabHeader, 0.26, { TextTransparency = 0, Position = UDim2.fromOffset(20, 10) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					Tween(BreadcrumbSub, 0.26, { TextTransparency = 0 })
				end)
			else
				ActiveTabHeader.Text = tabName
				BreadcrumbSub.Text = "Viewing " .. tabName:lower() .. " modules & controls"
			end

			if prevTab and prevTab ~= Tab then
				prevTab.Label.Font = Enum.Font.GothamMedium
				local oldCanvas = prevTab.PageCanvas
				local oldScale = prevTab.PageScale
				if instant then
					oldCanvas.Visible = false
				else
					local exitPos = UDim2.fromOffset(0, -18 * direction)
					if mode == "Zoom" then
						exitPos = UDim2.fromOffset(0, 0)
						Tween(oldScale, 0.22, { Scale = 0.94 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
					Tween(oldCanvas, 0.2, { GroupTransparency = 1, Position = exitPos }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.21, function()
						if Window.ActiveTab ~= prevTab then
							oldCanvas.Visible = false
						end
					end)
				end
			end

			Window.ActiveTab = Tab
			Page.CanvasPosition = Vector2.new(0, 0)
			PageCanvas.Visible = true

			if instant then
				PageCanvas.GroupTransparency = 0
				PageCanvas.Position = UDim2.fromOffset(0, 0)
				PageScale.Scale = 1
				return
			end

			if mode == "Slide" then
				PageScale.Scale = 1
				PageCanvas.GroupTransparency = 0.85
				PageCanvas.Position = UDim2.fromOffset(0, 28 * direction)
				Tween(PageCanvas, 0.34, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			elseif mode == "Zoom" then
				PageCanvas.Position = UDim2.fromOffset(0, 0)
				PageCanvas.GroupTransparency = 0.85
				PageScale.Scale = 0.92
				Tween(PageCanvas, 0.32, { GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				Tween(PageScale, 0.36, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			elseif mode == "Fade" then
				PageScale.Scale = 1
				PageCanvas.Position = UDim2.fromOffset(0, 0)
				PageCanvas.GroupTransparency = 1
				Tween(PageCanvas, 0.28, { GroupTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			else -- "Cascade"
				PageScale.Scale = 0.985
				PageCanvas.GroupTransparency = 0.65
				PageCanvas.Position = UDim2.fromOffset(0, 14 * direction)
				Tween(PageCanvas, 0.3, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				Tween(PageScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

				for idx, sec in ipairs(Tab.Sections) do
					local secScale = sec.Scale
					local secFrame = sec.Frame
					if secScale and secFrame then
						secScale.Scale = 0.93
						secFrame.BackgroundTransparency = 0.45
						task.delay((idx - 1) * 0.045 * (Aether.AnimationSpeed or 1), function()
							if myToken ~= TransitionToken then return end
							Tween(secScale, 0.36, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
							Tween(secFrame, 0.28, { BackgroundTransparency = 0.04 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						end)
					end
				end
			end

			PlaySound("rbxassetid://6895079853", 0.14, 1.05)
		end

		Connect(TabBtn.MouseEnter, function()
			if Window.ActiveTab ~= Tab then
				Tween(TabBtn, 0.18, { BackgroundTransparency = 0.55 })
				Tween(TabLabel, 0.18, { TextColor3 = GetTheme().Text, Position = UDim2.fromOffset(43, 0) })
				TabIconCtrl:SetColor(GetTheme().Text, 0.18)
				Tween(IconScale, 0.2, { Scale = 1.08 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end)
		Connect(TabBtn.MouseLeave, function()
			if Window.ActiveTab ~= Tab then
				Tween(TabBtn, 0.18, { BackgroundTransparency = 1 })
				Tween(TabLabel, 0.18, { TextColor3 = GetTheme().SubText, Position = UDim2.fromOffset(40, 0) })
				TabIconCtrl:SetColor(GetTheme().SubText, 0.18)
				Tween(IconScale, 0.2, { Scale = 1 })
			end
		end)
		Connect(TabBtn.MouseButton1Click, function()
			Tab:Activate(false)
		end)

		OnThemeUpdate(function(nt)
			TabBtn.BackgroundColor3 = nt.CardElevated
			Page.ScrollBarImageColor3 = nt.Accent
			if Window.ActiveTab == Tab then
				TabIconCtrl:SetColor(nt.Accent)
				TabLabel.TextColor3 = nt.Text
			else
				TabIconCtrl:SetColor(nt.SubText)
				TabLabel.TextColor3 = nt.SubText
			end
		end)

		-- ═════════════════════════════════════════════════════════════════════
		-- 7. SECTION & RICH COMPONENT BUILDERS
		-- ═════════════════════════════════════════════════════════════════════
		function Tab:CreateSection(secCfg)
			secCfg = secCfg or {}
			local secName = secCfg.Name or "Section"
			local secIcon = secCfg.Icon or "sparkles"
			local side = (secCfg.Side or "Left"):lower() == "right" and RightCol or LeftCol
			local st = GetTheme()

			local Section = { Items = {} }

			local SecCard = Create("Frame", {
				Name = secName .. "_Section",
				BackgroundColor3 = st.Card,
				BackgroundTransparency = 0.04,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 13,
				Parent = side,
			})
			Round(SecCard, 12)
			local SecStroke = AddSpecularStroke(SecCard, st.Border, 1, 0.2, 0.8)
			local SecScale = Create("UIScale", { Scale = 1, Parent = SecCard })

			local SecHeader = Create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 38),
				ZIndex = 14,
				Parent = SecCard,
			})

			local SecIconBox = Create("Frame", {
				BackgroundColor3 = st.Accent,
				BackgroundTransparency = 0.86,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(22, 22),
				ZIndex = 14,
				Parent = SecHeader,
			})
			Round(SecIconBox, 6)

			local SecIconCtrl = CreateSmartIcon({
				Icon = secIcon,
				Color = st.Accent,
				Size = UDim2.fromOffset(13, 13),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				TextSize = 11,
				ZIndex = 15,
				Parent = SecIconBox,
			})

			local SecTitle = Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(42, 0),
				Size = UDim2.new(1, -54, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = secName,
				TextColor3 = st.Text,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 14,
				Parent = SecHeader,
			})

			local SecHeaderLine = Create("Frame", {
				BackgroundColor3 = st.Border,
				BackgroundTransparency = 0.55,
				Position = UDim2.new(0, 12, 1, -1),
				Size = UDim2.new(1, -24, 0, 1),
				ZIndex = 14,
				Parent = SecHeader,
			})

			local ItemContainer = Create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 46),
				Size = UDim2.new(1, -20, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 14,
				Parent = SecCard,
			}, {
				Create("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Create("UIPadding", { PaddingBottom = UDim.new(0, 12) })
			})

			Section.Frame = SecCard
			Section.Scale = SecScale
			table.insert(Tab.Sections, Section)

			local function RegisterItem(frame, searchText)
				table.insert(Section.Items, { Frame = frame, SearchText = searchText or "" })
			end

			OnThemeUpdate(function(nt)
				SecCard.BackgroundColor3 = nt.Card
				SecStroke.Color = nt.Border
				SecIconBox.BackgroundColor3 = nt.Accent
				SecIconCtrl:SetColor(nt.Accent)
				SecTitle.TextColor3 = nt.Text
				SecHeaderLine.BackgroundColor3 = nt.Border
			end)

			-- ─────────────────────────────────────────────────────────────────
			-- 7.1 HERO BANNER CARD (FIXED WRAPPING & CONTRAST ON GOLD THEME)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateBanner(bCfg)
				bCfg = bCfg or {}
				local bTitle = bCfg.Title or "AETHER LUXE"
				local bSub = bCfg.Subtitle or "Next-generation glassmorphic control suite."
				local bBadge = bCfg.Badge or "PRO"
				local it = GetTheme()
				local contrastCol = GetContrastText(it.Accent)

				local Banner = Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Size = UDim2.new(1, 0, 0, bCfg.Height or 82),
					ClipsDescendants = true,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Banner, 10)
				local bGrad = AddAccentGradient(Banner, 25)
				AddSpecularStroke(Banner, Color3.fromRGB(255, 255, 255), 1, 0.25, 0.8)

				local BadgePill = Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.45,
					Position = UDim2.fromOffset(12, 10),
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					ZIndex = 16,
					Parent = Banner,
				}, {
					Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
				})
				Round(BadgePill, 6)
				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					Font = Enum.Font.GothamBlack,
					Text = bBadge,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 9,
					ZIndex = 17,
					Parent = BadgePill,
				})

				local TitleLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 32),
					Size = UDim2.new(1, -24, 0, 18),
					Font = Enum.Font.GothamBlack,
					Text = bTitle,
					TextColor3 = contrastCol,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Banner,
				})

				local SubLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 50),
					Size = UDim2.new(1, -24, 0, 26),
					Font = Enum.Font.GothamMedium,
					Text = bSub,
					TextColor3 = contrastCol,
					TextTransparency = 0.15,
					TextSize = 11,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 16,
					Parent = Banner,
				})

				RegisterItem(Banner, bTitle .. " " .. bSub)
				OnThemeUpdate(function(nt)
					bGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
					local nc = GetContrastText(nt.Accent)
					TitleLbl.TextColor3 = nc
					SubLbl.TextColor3 = nc
				end)

				return {
					SetTitle = function(_, newT, newS)
						if newT then TitleLbl.Text = newT end
						if newS then SubLbl.Text = newS end
					end
				}
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.2 METRIC STAT CARD (WITH SMART ICON)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateStatCard(sCfg)
				sCfg = sCfg or {}
				local sTitle = sCfg.Title or "Metric"
				local sValue = sCfg.Value or "100%"
				local sDelta = sCfg.Delta or "+12.4%"
				local sIcon = sCfg.Icon or "zap"
				local isPositive = (sCfg.Positive ~= false)
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 62),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 10)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.25, 0.8)

				local IconBox = Create("Frame", {
					BackgroundColor3 = it.Accent,
					BackgroundTransparency = 0.86,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 12, 0.5, 0),
					Size = UDim2.fromOffset(38, 38),
					ZIndex = 16,
					Parent = Card,
				})
				Round(IconBox, 10)
				local StatIconCtrl = CreateSmartIcon({
					Icon = sIcon,
					Color = it.Accent,
					Size = UDim2.fromOffset(18, 18),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					TextSize = 16,
					ZIndex = 17,
					Parent = IconBox,
				})

				local TitleLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(60, 11),
					Size = UDim2.new(1, -130, 0, 14),
					Font = Enum.Font.GothamMedium,
					Text = sTitle,
					TextColor3 = it.SubText,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local ValLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(60, 27),
					Size = UDim2.new(1, -130, 0, 24),
					Font = Enum.Font.GothamBlack,
					Text = sValue,
					TextColor3 = it.Text,
					TextSize = 17,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local DeltaBadge = Create("Frame", {
					BackgroundColor3 = isPositive and it.Success or it.Danger,
					BackgroundTransparency = 0.85,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(58, 22),
					ZIndex = 16,
					Parent = Card,
				})
				Round(DeltaBadge, 6)
				local DeltaLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Font = Enum.Font.GothamBold,
					Text = sDelta,
					TextColor3 = isPositive and it.Success or it.Danger,
					TextSize = 10,
					ZIndex = 17,
					Parent = DeltaBadge,
				})

				RegisterItem(Card, sTitle .. " " .. sValue)
				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					IconBox.BackgroundColor3 = nt.Accent
					StatIconCtrl:SetColor(nt.Accent)
					TitleLbl.TextColor3 = nt.SubText
					ValLbl.TextColor3 = nt.Text
				end)

				return {
					SetValue = function(_, newVal, newDelta)
						ValLbl.Text = tostring(newVal)
						if newDelta then DeltaLbl.Text = tostring(newDelta) end
					end,
					SetIcon = function(_, newIcon)
						StatIconCtrl:SetIcon(newIcon)
					end
				}
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.3 RICH BUTTON (FIXED TRUNCATION, CONTRAST & VECTOR CHEVRON)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateButton(bCfg)
				bCfg = bCfg or {}
				local bName = bCfg.Name or "Button"
				local bDesc = bCfg.Description or ""
				local bIcon = bCfg.Icon or "zap"
				local bBadge = bCfg.Badge
				local bStyle = bCfg.Style or "Default" -- Default | Primary | Success | Danger
				local doubleClick = bCfg.DoubleClickConfirm or false
				local callback = bCfg.Callback or function() end
				local it = GetTheme()

				local isPrimary = (bStyle == "Primary")
				local height = (bDesc ~= "") and 50 or 38
				local priTextCol = GetContrastText(it.Accent)

				local Btn = Create("TextButton", {
					BackgroundColor3 = isPrimary and Color3.fromRGB(255, 255, 255) or it.CardElevated,
					Size = UDim2.new(1, 0, 0, height),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Btn, 9)

				local primaryGrad = nil
				if isPrimary then
					primaryGrad = AddAccentGradient(Btn, 25)
				end

				local styleColor = (bStyle == "Danger" and it.Danger)
					or (bStyle == "Success" and it.Success)
					or (isPrimary and Color3.fromRGB(255, 255, 255))
					or it.Border

				local bStroke = AddSpecularStroke(Btn, styleColor, 1, isPrimary and 0.25 or 0.3, 0.8)
				AttachHoverPhysics(Btn, bStroke, isPrimary)
				BindTooltip(Btn, bCfg.Tooltip)

				local IconBadge = Create("Frame", {
					BackgroundColor3 = isPrimary and Color3.fromRGB(0, 0, 0) or (bStyle == "Default" and it.Accent or styleColor),
					BackgroundTransparency = isPrimary and 0.78 or 0.85,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 10, 0.5, 0),
					Size = UDim2.fromOffset(26, 26),
					ZIndex = 16,
					Parent = Btn,
				})
				Round(IconBadge, 7)

				local BtnIconCtrl = CreateSmartIcon({
					Icon = bIcon,
					Color = isPrimary and Color3.fromRGB(255, 255, 255) or (bStyle == "Default" and it.Accent or styleColor),
					Size = UDim2.fromOffset(14, 14),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					TextSize = 12,
					ZIndex = 17,
					Parent = IconBadge,
				})

				local rightOffset = bBadge and -95 or -68
				local TitleLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(44, bDesc ~= "" and 7 or 0),
					Size = UDim2.new(1, rightOffset, 0, bDesc ~= "" and 18 or height),
					Font = Enum.Font.GothamBold,
					Text = bName,
					TextColor3 = isPrimary and priTextCol or it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Btn,
				})

				local DescLbl = nil
				if bDesc ~= "" then
					DescLbl = Create("TextLabel", {
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(44, 25),
						Size = UDim2.new(1, rightOffset, 0, 16),
						Font = Enum.Font.Gotham,
						Text = bDesc,
						TextColor3 = isPrimary and priTextCol or it.SubText,
						TextTransparency = isPrimary and 0.2 or 0,
						TextSize = 11,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 16,
						Parent = Btn,
					})
				end

				local RightRow = Create("Frame", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(100, 24),
					ZIndex = 16,
					Parent = Btn,
				}, {
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					})
				})

				if bBadge then
					local BadgeFrame = Create("Frame", {
						BackgroundColor3 = isPrimary and Color3.fromRGB(0, 0, 0) or it.Accent,
						BackgroundTransparency = isPrimary and 0.55 or 0.84,
						Size = UDim2.fromOffset(math.max(34, #bBadge * 6 + 12), 18),
						ZIndex = 17,
						Parent = RightRow,
					})
					Round(BadgeFrame, 5)
					Create("TextLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Font = Enum.Font.GothamBold,
						Text = bBadge,
						TextColor3 = isPrimary and Color3.fromRGB(255, 255, 255) or it.Accent,
						TextSize = 9,
						ZIndex = 18,
						Parent = BadgeFrame,
					})
				end

				local ChevronCtrl = CreateSmartIcon({
					Icon = "chevron_right",
					Color = isPrimary and priTextCol or it.Muted,
					Size = UDim2.fromOffset(14, 14),
					ZIndex = 17,
					Parent = RightRow,
				})

				local confirming = false
				local locked = bCfg.Locked or false

				Connect(Btn.MouseEnter, function()
					if locked then return end
					if not isPrimary then
						Tween(Btn, 0.15, { BackgroundColor3 = GetTheme().CardHover })
						bStroke.Color = GetTheme().Accent
					end
				end)
				Connect(Btn.MouseLeave, function()
					if not isPrimary then
						Tween(Btn, 0.15, { BackgroundColor3 = GetTheme().CardElevated })
						bStroke.Color = styleColor
					end
				end)

				local function TriggerButton()
					if locked then
						PlaySound("rbxassetid://6026984224", 0.15, 0.7)
						return
					end
					if doubleClick and not confirming then
						confirming = true
						TitleLbl.Text = "Click again to confirm..."
						PlaySound("rbxassetid://6895079853", 0.18, 1.15)
						task.delay(2.2, function()
							if confirming then
								confirming = false
								TitleLbl.Text = bName
							end
						end)
						return
					end
					confirming = false
					TitleLbl.Text = bName
					Ripple(Btn)
					PlaySound("rbxassetid://6895079853", 0.2, 1.02)
					task.spawn(callback)
				end

				Connect(Btn.MouseButton1Click, TriggerButton)
				RegisterItem(Btn, bName .. " " .. bDesc)

				OnThemeUpdate(function(nt)
					if isPrimary and primaryGrad then
						primaryGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
						local nc = GetContrastText(nt.Accent)
						TitleLbl.TextColor3 = nc
						if DescLbl then DescLbl.TextColor3 = nc end
						ChevronCtrl:SetColor(nc)
					else
						Btn.BackgroundColor3 = nt.CardElevated
						TitleLbl.TextColor3 = nt.Text
						if DescLbl then DescLbl.TextColor3 = nt.SubText end
						ChevronCtrl:SetColor(nt.Muted)
						if bStyle == "Default" then
							bStroke.Color = nt.Border
							IconBadge.BackgroundColor3 = nt.Accent
							BtnIconCtrl:SetColor(nt.Accent)
						end
					end
				end)

				local Controller = {}
				function Controller:Fire() TriggerButton() end
				function Controller:SetText(t) bName = t; TitleLbl.Text = t end
				function Controller:SetIcon(newIcon) BtnIconCtrl:SetIcon(newIcon) end
				function Controller:SetLocked(state)
					locked = state
					Btn.BackgroundTransparency = state and 0.45 or 0
				end
				function Controller:AddSubButton(subCfg)
					subCfg = subCfg or {}
					TitleLbl.Size = UDim2.new(1, -135, 0, bDesc ~= "" and 18 or height)
					local SubBtn = Create("TextButton", {
						BackgroundColor3 = isPrimary and Color3.fromRGB(0, 0, 0) or GetTheme().Card,
						BackgroundTransparency = isPrimary and 0.55 or 0,
						Size = UDim2.fromOffset(math.max(48, #(subCfg.Name or "Sub") * 7 + 16), 22),
						Font = Enum.Font.GothamBold,
						Text = subCfg.Name or "Action",
						TextColor3 = isPrimary and Color3.fromRGB(255, 255, 255) or GetTheme().Text,
						TextSize = 10,
						AutoButtonColor = false,
						ZIndex = 18,
						Parent = RightRow,
					})
					Round(SubBtn, 6)
					AddSpecularStroke(SubBtn, GetTheme().Border, 1, 0.3, 0.8)
					Connect(SubBtn.MouseButton1Click, function()
						Ripple(SubBtn)
						if subCfg.Callback then task.spawn(subCfg.Callback) end
					end)
					return SubBtn
				end
				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.4 HORIZONTAL MULTI-BUTTON ROW (FIXED EXPORT JSON VISIBILITY)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateButtonRow(buttonsList)
				buttonsList = buttonsList or {}
				local Row = Create("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 34),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				local count = math.max(1, #buttonsList)
				for idx, bInfo in ipairs(buttonsList) do
					local isPri = (bInfo.Style == "Primary")
					local it = GetTheme()

					-- Use empty Text on TextButton so UIGradient NEVER tints the text invisible!
					local Cell = Create("TextButton", {
						BackgroundColor3 = isPri and Color3.fromRGB(255, 255, 255) or it.CardElevated,
						Position = UDim2.new((idx - 1) / count, idx > 1 and 3 or 0, 0, 0),
						Size = UDim2.new(1 / count, idx < count and -3 or 0, 1, 0),
						Text = "",
						AutoButtonColor = false,
						ZIndex = 16,
						Parent = Row,
					})
					Round(Cell, 8)
					local cellGrad = isPri and AddAccentGradient(Cell, 25) or nil
					local cellStroke = AddSpecularStroke(Cell, isPri and Color3.new(1, 1, 1) or it.Border, 1, 0.25, 0.8)

					local CellLbl = Create("TextLabel", {
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(4, 0),
						Size = UDim2.new(1, -8, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = bInfo.Name or ("Button " .. idx),
						TextColor3 = isPri and GetContrastText(it.Accent) or it.Text,
						TextSize = 11,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 17,
						Parent = Cell,
					})

					Connect(Cell.MouseButton1Click, function()
						Ripple(Cell)
						PlaySound("rbxassetid://6895079853", 0.18, 1.05)
						if bInfo.Callback then task.spawn(bInfo.Callback) end
					end)

					OnThemeUpdate(function(nt)
						if isPri and cellGrad then
							cellGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
							CellLbl.TextColor3 = GetContrastText(nt.Accent)
						else
							Cell.BackgroundColor3 = nt.CardElevated
							cellStroke.Color = nt.Border
							CellLbl.TextColor3 = nt.Text
						end
					end)
				end
				RegisterItem(Row, "Button Row")
				return Row
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.5 TOGGLE SWITCH (FIXED LABEL WIDTH & KEYBIND COLLISION)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateToggle(tCfg)
				tCfg = tCfg or {}
				local tName = tCfg.Name or "Toggle"
				local state = tCfg.Default or false
				local flag = tCfg.Flag or tName
				local callback = tCfg.Callback or function() end
				local it = GetTheme()

				local Row = Create("TextButton", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 38),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Row, 9)
				local rStroke = AddSpecularStroke(Row, it.Border, 1, 0.28, 0.82)
				AttachHoverPhysics(Row, rStroke, false)
				BindTooltip(Row, tCfg.Tooltip)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -68, 1, 0),
					Font = Enum.Font.GothamMedium,
					Text = tName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Row,
				})

				local SwitchTrack = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or it.Background,
					Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(42, 22),
					ZIndex = 16,
					Parent = Row,
				})
				Round(SwitchTrack, 99)
				local TrackGrad = AddAccentGradient(SwitchTrack, 25)
				TrackGrad.Enabled = state
				local TrackStroke = AddSpecularStroke(SwitchTrack, state and it.Accent or it.Border, 1, 0.2, 0.7)

				local Knob = Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					ZIndex = 17,
					Parent = SwitchTrack,
				})
				Round(Knob, 99)

				local function SetState(val, silent)
					state = (val == true)
					Aether.Flags[flag] = state
					local th = GetTheme()
					TrackGrad.Enabled = state
					Tween(SwitchTrack, 0.2, { BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or th.Background })
					Tween(Knob, 0.22, {
						Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
					}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					TrackStroke.Color = state and th.Accent or th.Border
					if not silent then
						PlaySound("rbxassetid://6895079853", 0.16, state and 1.15 or 0.92)
						task.spawn(callback, state)
					end
				end

				Connect(Row.MouseButton1Click, function()
					SetState(not state)
				end)

				Aether.Flags[flag] = state
				if state then task.spawn(callback, state) end

				local Controller = { Set = function(_, v) SetState(v) end, Get = function() return state end }
				function Controller:AddKeybind(kCfg)
					kCfg = kCfg or {}
					local key = kCfg.Default or Enum.KeyCode.None
					local listening = false

					-- Shrink Label width so it never collides with the Keybind button
					Label.Size = UDim2.new(1, -116, 1, 0)

					local KeyBtn = Create("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = GetTheme().Background,
						Position = UDim2.new(1, -60, 0.5, 0),
						Size = UDim2.fromOffset(42, 20),
						Font = Enum.Font.GothamBold,
						Text = key == Enum.KeyCode.None and "NONE" or key.Name,
						TextColor3 = GetTheme().SubText,
						TextSize = 10,
						AutoButtonColor = false,
						ZIndex = 17,
						Parent = Row,
					})
					Round(KeyBtn, 6)
					AddSpecularStroke(KeyBtn, GetTheme().Border, 1, 0.3, 0.8)

					Connect(KeyBtn.MouseButton1Click, function()
						listening = true
						KeyBtn.Text = "..."
						KeyBtn.TextColor3 = GetTheme().Accent
					end)

					Connect(UserInputService.InputBegan, function(input, gpe)
						if listening then
							if input.UserInputType == Enum.UserInputType.Keyboard then
								key = (input.KeyCode == Enum.KeyCode.Backspace) and Enum.KeyCode.None or input.KeyCode
								listening = false
								KeyBtn.Text = key == Enum.KeyCode.None and "NONE" or key.Name
								KeyBtn.TextColor3 = GetTheme().SubText
							end
						elseif not gpe and key ~= Enum.KeyCode.None and input.KeyCode == key then
							SetState(not state)
						end
					end)
					return Controller
				end

				Aether.FlagControllers[flag] = Controller
				RegisterItem(Row, tName)

				OnThemeUpdate(function(nt)
					Row.BackgroundColor3 = nt.CardElevated
					rStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					TrackGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
					if not state then SwitchTrack.BackgroundColor3 = nt.Background end
				end)

				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.6 PRECISION SLIDER (FIXED LABEL TRUNCATION SO NO OVERLAP)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateSlider(sCfg)
				sCfg = sCfg or {}
				local sName = sCfg.Name or "Slider"
				local min = sCfg.Min or 0
				local max = sCfg.Max or 100
				local inc = sCfg.Increment or 1
				local suffix = sCfg.Suffix or ""
				local val = math.clamp(sCfg.Default or min, min, max)
				local flag = sCfg.Flag or sName
				local callback = sCfg.Callback or function() end
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 52),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 9)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.28, 0.82)
				AttachHoverPhysics(Card, cStroke, false)
				BindTooltip(Card, sCfg.Tooltip)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 8),
					Size = UDim2.new(1, -86, 0, 18),
					Font = Enum.Font.GothamMedium,
					Text = sName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local ValInput = Create("TextBox", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = it.Background,
					Position = UDim2.new(1, -12, 0, 7),
					Size = UDim2.fromOffset(58, 20),
					Font = Enum.Font.GothamBold,
					Text = tostring(val) .. suffix,
					TextColor3 = it.Accent,
					TextSize = 10,
					ClearTextOnFocus = true,
					ZIndex = 16,
					Parent = Card,
				})
				Round(ValInput, 6)
				AddSpecularStroke(ValInput, it.Border, 1, 0.3, 0.8)

				local Track = Create("Frame", {
					BackgroundColor3 = it.Background,
					Position = UDim2.new(0, 12, 0, 35),
					Size = UDim2.new(1, -24, 0, 7),
					ZIndex = 16,
					Parent = Card,
				})
				Round(Track, 99)

				local initPct = (val - min) / math.max(0.0001, max - min)
				local Fill = Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Size = UDim2.new(initPct, 0, 1, 0),
					ZIndex = 17,
					Parent = Track,
				})
				Round(Fill, 99)
				local FillGrad = AddAccentGradient(Fill, 0)

				local Knob = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Position = UDim2.new(initPct, 0, 0.5, 0),
					Size = UDim2.fromOffset(14, 14),
					ZIndex = 18,
					Parent = Track,
				})
				Round(Knob, 99)
				AddSpecularStroke(Knob, it.Accent, 1.5, 0, 0.2)

				local function SetValue(raw, silent)
					local stepped = math.floor((raw - min) / inc + 0.5) * inc + min
					val = tonumber(string.format("%.4f", math.clamp(stepped, min, max)))
					local pct = (val - min) / math.max(0.0001, max - min)
					Aether.Flags[flag] = val
					ValInput.Text = tostring(val) .. suffix
					Tween(Fill, 0.08, { Size = UDim2.new(pct, 0, 1, 0) })
					Tween(Knob, 0.08, { Position = UDim2.new(pct, 0, 0.5, 0) })
					if not silent then task.spawn(callback, val) end
				end

				local sliding = false
				local function UpdateFromMouse(input)
					local pct = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
					SetValue(min + (max - min) * pct)
				end

				Connect(Track.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						sliding = true
						UpdateFromMouse(input)
					end
				end)
				Connect(UserInputService.InputChanged, function(input)
					if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						UpdateFromMouse(input)
					end
				end)
				Connect(UserInputService.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						sliding = false
					end
				end)
				Connect(ValInput.FocusLost, function()
					local num = tonumber(ValInput.Text:match("[-%d%.]+"))
					if num then SetValue(num) else ValInput.Text = tostring(val) .. suffix end
				end)

				Aether.Flags[flag] = val
				local Controller = { Set = function(_, v) SetValue(v) end, Get = function() return val end }
				Aether.FlagControllers[flag] = Controller
				RegisterItem(Card, sName)

				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					ValInput.BackgroundColor3 = nt.Background
					ValInput.TextColor3 = nt.Accent
					Track.BackgroundColor3 = nt.Background
					FillGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
				end)

				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.7 DUAL-HANDLE RANGE SLIDER (MIN / MAX INTERVAL)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateRangeSlider(rCfg)
				rCfg = rCfg or {}
				local rName = rCfg.Name or "Range Slider"
				local min = rCfg.Min or 0
				local max = rCfg.Max or 100
				local inc = rCfg.Increment or 1
				local suffix = rCfg.Suffix or ""
				local valMin = math.clamp(rCfg.DefaultMin or min, min, max)
				local valMax = math.clamp(rCfg.DefaultMax or max, valMin, max)
				local flag = rCfg.Flag or rName
				local callback = rCfg.Callback or function() end
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 52),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 9)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.28, 0.82)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 8),
					Size = UDim2.new(1, -112, 0, 18),
					Font = Enum.Font.GothamMedium,
					Text = rName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local RangeBadge = Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = it.Background,
					Position = UDim2.new(1, -12, 0, 7),
					Size = UDim2.fromOffset(88, 20),
					Font = Enum.Font.GothamBold,
					Text = tostring(valMin) .. suffix .. " - " .. tostring(valMax) .. suffix,
					TextColor3 = it.Accent,
					TextSize = 10,
					ZIndex = 16,
					Parent = Card,
				})
				Round(RangeBadge, 6)

				local Track = Create("Frame", {
					BackgroundColor3 = it.Background,
					Position = UDim2.new(0, 12, 0, 35),
					Size = UDim2.new(1, -24, 0, 7),
					ZIndex = 16,
					Parent = Card,
				})
				Round(Track, 99)

				local Fill = Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					ZIndex = 17,
					Parent = Track,
				})
				Round(Fill, 99)
				local FillGrad = AddAccentGradient(Fill, 0)

				local KnobMin = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Size = UDim2.fromOffset(13, 13),
					ZIndex = 18,
					Parent = Track,
				})
				Round(KnobMin, 99)

				local KnobMax = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Size = UDim2.fromOffset(13, 13),
					ZIndex = 18,
					Parent = Track,
				})
				Round(KnobMax, 99)

				local function RefreshRange(silent)
					local p1 = (valMin - min) / math.max(0.0001, max - min)
					local p2 = (valMax - min) / math.max(0.0001, max - min)
					Fill.Position = UDim2.new(p1, 0, 0, 0)
					Fill.Size = UDim2.new(math.max(0.01, p2 - p1), 0, 1, 0)
					KnobMin.Position = UDim2.new(p1, 0, 0.5, 0)
					KnobMax.Position = UDim2.new(p2, 0, 0.5, 0)
					RangeBadge.Text = tostring(valMin) .. suffix .. " - " .. tostring(valMax) .. suffix
					Aether.Flags[flag] = { Min = valMin, Max = valMax }
					if not silent then task.spawn(callback, valMin, valMax) end
				end
				RefreshRange(true)

				local activeHandle = nil
				Connect(Track.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						local pct = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
						local raw = min + (max - min) * pct
						activeHandle = (math.abs(raw - valMin) <= math.abs(raw - valMax)) and "Min" or "Max"
					end
				end)
				Connect(UserInputService.InputChanged, function(input)
					if activeHandle and input.UserInputType == Enum.UserInputType.MouseMovement then
						local pct = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
						local stepped = math.floor(((min + (max - min) * pct) - min) / inc + 0.5) * inc + min
						if activeHandle == "Min" then
							valMin = math.clamp(stepped, min, valMax)
						else
							valMax = math.clamp(stepped, valMin, max)
						end
						RefreshRange(false)
					end
				end)
				Connect(UserInputService.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then activeHandle = nil end
				end)

				RegisterItem(Card, rName)
				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					RangeBadge.BackgroundColor3 = nt.Background
					RangeBadge.TextColor3 = nt.Accent
					Track.BackgroundColor3 = nt.Background
					FillGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
				end)

				return {
					Set = function(_, newMin, newMax)
						valMin = math.clamp(newMin or valMin, min, max)
						valMax = math.clamp(newMax or valMax, valMin, max)
						RefreshRange(false)
					end
				}
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.8 SEARCHABLE DROPDOWN (FIXED VECTOR CHEVRON & LABEL SPACING)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateDropdown(dCfg)
				dCfg = dCfg or {}
				local dName = dCfg.Name or "Dropdown"
				local options = dCfg.Options or {}
				local multi = dCfg.Multi or false
				local flag = dCfg.Flag or dName
				local callback = dCfg.Callback or function() end
				local it = GetTheme()

				local selected = multi and {} or (dCfg.Default or options[1] or "None")
				if multi and type(dCfg.Default) == "table" then
					for _, v in ipairs(dCfg.Default) do selected[v] = true end
				end

				local open = false
				local Wrapper = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 38),
					ClipsDescendants = true,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Wrapper, 9)
				local wStroke = AddSpecularStroke(Wrapper, it.Border, 1, 0.28, 0.82)
				AttachHoverPhysics(Wrapper, wStroke, false)
				BindTooltip(Wrapper, dCfg.Tooltip)

				local HeaderBtn = Create("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 38),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 16,
					Parent = Wrapper,
				})

				local TitleLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -130, 1, 0),
					Font = Enum.Font.GothamMedium,
					Text = dName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 17,
					Parent = HeaderBtn,
				})

				local ValPill = Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = it.Background,
					Position = UDim2.new(1, -28, 0.5, 0),
					Size = UDim2.fromOffset(86, 22),
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = it.Accent,
					TextSize = 10,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 17,
					Parent = HeaderBtn,
				}, {
					Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
				})
				Round(ValPill, 6)

				-- Crisp Vector Chevron-Down (Never renders [] tofu box!)
				local ArrowCtrl = CreateSmartIcon({
					Icon = "chevron_down",
					Color = it.SubText,
					Size = UDim2.fromOffset(13, 13),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					ZIndex = 17,
					Parent = HeaderBtn,
				})

				local FilterBox = Create("TextBox", {
					BackgroundColor3 = it.Background,
					Position = UDim2.fromOffset(8, 42),
					Size = UDim2.new(1, -16, 0, 26),
					Font = Enum.Font.Gotham,
					PlaceholderText = "Search options...",
					PlaceholderColor3 = it.Muted,
					Text = "",
					TextColor3 = it.Text,
					TextSize = 11,
					ClearTextOnFocus = false,
					ZIndex = 16,
					Parent = Wrapper,
				}, {
					Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
				})
				Round(FilterBox, 6)

				local OptScroll = Create("ScrollingFrame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 72),
					Size = UDim2.new(1, -16, 0, 115),
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = it.Accent,
					ZIndex = 16,
					Parent = Wrapper,
				}, {
					Create("UIListLayout", { Padding = UDim.new(0, 4) })
				})

				local function FormatDisplay()
					if not multi then return tostring(selected) end
					local list = {}
					for _, o in ipairs(options) do
						if selected[o] then table.insert(list, o) end
					end
					return #list == 0 and "None" or table.concat(list, ", ")
				end

				local function RebuildOptions()
					for _, ch in ipairs(OptScroll:GetChildren()) do
						if ch:IsA("TextButton") then ch:Destroy() end
					end
					local q = FilterBox.Text:lower()
					local th = GetTheme()
					for _, opt in ipairs(options) do
						if q == "" or tostring(opt):lower():find(q, 1, true) then
							local isSel = multi and selected[opt] or (selected == opt)
							local OptBtn = Create("TextButton", {
								BackgroundColor3 = isSel and th.Accent or th.Background,
								BackgroundTransparency = isSel and 0.82 or 0.2,
								Size = UDim2.new(1, 0, 0, 26),
								Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
								Text = (isSel and "   • " or "   ") .. tostring(opt),
								TextColor3 = isSel and th.Accent or th.SubText,
								TextSize = 11,
								TextXAlignment = Enum.TextXAlignment.Left,
								AutoButtonColor = false,
								ZIndex = 17,
								Parent = OptScroll,
							})
							Round(OptBtn, 6)
							Connect(OptBtn.MouseButton1Click, function()
								if multi then
									selected[opt] = not selected[opt]
								else
									selected = opt
									open = false
									Tween(Wrapper, 0.22, { Size = UDim2.new(1, 0, 0, 38) })
									Tween(ArrowCtrl.Instance, 0.22, { Rotation = 0 })
								end
								ValPill.Text = FormatDisplay()
								Aether.Flags[flag] = selected
								RebuildOptions()
								PlaySound("rbxassetid://6895079853", 0.15, 1.08)
								task.spawn(callback, selected)
							end)
						end
					end
				end

				ValPill.Text = FormatDisplay()
				Aether.Flags[flag] = selected
				RebuildOptions()

				Connect(FilterBox:GetPropertyChangedSignal("Text"), RebuildOptions)
				Connect(HeaderBtn.MouseButton1Click, function()
					open = not open
					local targetH = open and math.min(196, 80 + #options * 30) or 38
					Tween(Wrapper, 0.24, { Size = UDim2.new(1, 0, 0, targetH) })
					Tween(ArrowCtrl.Instance, 0.24, { Rotation = open and 180 or 0 })
				end)

				local Controller = {
					Set = function(_, val)
						selected = val
						ValPill.Text = FormatDisplay()
						Aether.Flags[flag] = selected
						RebuildOptions()
						task.spawn(callback, selected)
					end,
					Refresh = function(_, newOpts, newDef)
						options = newOpts or {}
						if newDef ~= nil then selected = newDef end
						ValPill.Text = FormatDisplay()
						RebuildOptions()
					end
				}
				Aether.FlagControllers[flag] = Controller
				RegisterItem(Wrapper, dName)

				OnThemeUpdate(function(nt)
					Wrapper.BackgroundColor3 = nt.CardElevated
					wStroke.Color = nt.Border
					TitleLbl.TextColor3 = nt.Text
					ValPill.BackgroundColor3 = nt.Background
					ValPill.TextColor3 = nt.Accent
					ArrowCtrl:SetColor(nt.SubText)
					FilterBox.BackgroundColor3 = nt.Background
					FilterBox.TextColor3 = nt.Text
					RebuildOptions()
				end)

				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.9 LIVE PLAYER SELECTOR DROPDOWN
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreatePlayerSelector(pCfg)
				pCfg = pCfg or {}
				local includeSelf = (pCfg.IncludeSelf ~= false)
				local function GetPlayerNames()
					local names = {}
					for _, plr in ipairs(Players:GetPlayers()) do
						if includeSelf or plr ~= LocalPlayer then
							table.insert(names, plr.Name)
						end
					end
					return #names > 0 and names or { "No Players" }
				end
				local dd = Section:CreateDropdown({
					Name = pCfg.Name or "Target Player",
					Options = GetPlayerNames(),
					Default = GetPlayerNames()[1],
					Flag = pCfg.Flag or "TargetPlayer",
					Callback = function(plrName)
						local found = Players:FindFirstChild(plrName)
						if pCfg.Callback then pCfg.Callback(found, plrName) end
					end
				})
				Connect(Players.PlayerAdded, function() dd:Refresh(GetPlayerNames()) end)
				Connect(Players.PlayerRemoving, function() task.defer(function() dd:Refresh(GetPlayerNames()) end) end)
				return dd
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.10 HSV COLOR PICKER (HEX INPUT + CHROMA MODE)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateColorPicker(cCfg)
				cCfg = cCfg or {}
				local cName = cCfg.Name or "Color Picker"
				local color = cCfg.Default or GetTheme().Accent
				local flag = cCfg.Flag or cName
				local callback = cCfg.Callback or function() end
				local it = GetTheme()

				local h, s, v = color:ToHSV()
				local expanded = false
				local chroma = false

				local Wrapper = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 38),
					ClipsDescendants = true,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Wrapper, 9)
				local wStroke = AddSpecularStroke(Wrapper, it.Border, 1, 0.28, 0.82)

				local Header = Create("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 38),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 16,
					Parent = Wrapper,
				})

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -64, 1, 0),
					Font = Enum.Font.GothamMedium,
					Text = cName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 17,
					Parent = Header,
				})

				local Swatch = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = color,
					Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(36, 20),
					ZIndex = 17,
					Parent = Header,
				})
				Round(Swatch, 6)
				AddSpecularStroke(Swatch, Color3.fromRGB(255, 255, 255), 1, 0.2, 0.7)

				local SVBox = Create("Frame", {
					BackgroundColor3 = Color3.fromHSV(h, 1, 1),
					Position = UDim2.fromOffset(12, 44),
					Size = UDim2.new(1, -24, 0, 88),
					ZIndex = 16,
					Parent = Wrapper,
				})
				Round(SVBox, 7)
				Create("UIGradient", {
					Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new(0, 1),
					Parent = SVBox,
				})
				local BlackOverlay = Create("Frame", {
					BackgroundColor3 = Color3.new(0, 0, 0),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 17,
					Parent = SVBox,
				})
				Round(BlackOverlay, 7)
				Create("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new(1, 0),
					Parent = BlackOverlay,
				})

				local SVCursor = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					Position = UDim2.new(s, 0, 1 - v, 0),
					Size = UDim2.fromOffset(10, 10),
					ZIndex = 18,
					Parent = SVBox,
				})
				Round(SVCursor, 99)
				AddSpecularStroke(SVCursor, Color3.new(0, 0, 0), 1.5, 0, 0)

				local HueBar = Create("Frame", {
					BackgroundColor3 = Color3.new(1, 1, 1),
					Position = UDim2.fromOffset(12, 140),
					Size = UDim2.new(1, -24, 0, 10),
					ZIndex = 16,
					Parent = Wrapper,
				})
				Round(HueBar, 99)
				Create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
						ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
					}),
					Parent = HueBar,
				})

				local HueCursor = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					Position = UDim2.new(h, 0, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					ZIndex = 17,
					Parent = HueBar,
				})
				Round(HueCursor, 99)

				local HexBox = Create("TextBox", {
					BackgroundColor3 = it.Background,
					Position = UDim2.fromOffset(12, 158),
					Size = UDim2.new(0.55, -14, 0, 22),
					Font = Enum.Font.Code,
					Text = string.format("#%02X%02X%02X", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255)),
					TextColor3 = it.Text,
					TextSize = 11,
					ClearTextOnFocus = false,
					ZIndex = 16,
					Parent = Wrapper,
				})
				Round(HexBox, 6)

				local ChromaBtn = Create("TextButton", {
					BackgroundColor3 = it.Background,
					Position = UDim2.new(0.55, 4, 0, 158),
					Size = UDim2.new(0.45, -16, 0, 22),
					Font = Enum.Font.GothamBold,
					Text = "Chroma",
					TextColor3 = it.SubText,
					TextSize = 10,
					AutoButtonColor = false,
					ZIndex = 16,
					Parent = Wrapper,
				})
				Round(ChromaBtn, 6)

				local function ApplyColor(newCol, silent)
					color = newCol
					Swatch.BackgroundColor3 = color
					SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					SVCursor.Position = UDim2.new(s, 0, 1 - v, 0)
					HueCursor.Position = UDim2.new(h, 0, 0.5, 0)
					HexBox.Text = string.format("#%02X%02X%02X", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
					Aether.Flags[flag] = color
					if not silent then task.spawn(callback, color) end
				end

				local dragSV, dragHue = false, false
				Connect(SVBox.InputBegan, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 then dragSV = true end
				end)
				Connect(HueBar.InputBegan, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 then dragHue = true end
				end)
				Connect(UserInputService.InputChanged, function(i)
					if i.UserInputType == Enum.UserInputType.MouseMovement then
						if dragSV then
							s = math.clamp((i.Position.X - SVBox.AbsolutePosition.X) / SVBox.AbsoluteSize.X, 0, 1)
							v = 1 - math.clamp((i.Position.Y - SVBox.AbsolutePosition.Y) / SVBox.AbsoluteSize.Y, 0, 1)
							ApplyColor(Color3.fromHSV(h, s, v))
						elseif dragHue then
							h = math.clamp((i.Position.X - HueBar.AbsolutePosition.X) / HueBar.AbsoluteSize.X, 0, 1)
							ApplyColor(Color3.fromHSV(h, s, v))
						end
					end
				end)
				Connect(UserInputService.InputEnded, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 then
						dragSV = false
						dragHue = false
					end
				end)
				Connect(HexBox.FocusLost, function()
					local hex = HexBox.Text:gsub("#", "")
					if #hex == 6 then
						local r = tonumber(hex:sub(1, 2), 16)
						local g = tonumber(hex:sub(3, 4), 16)
						local b = tonumber(hex:sub(5, 6), 16)
						if r and g and b then
							local c = Color3.fromRGB(r, g, b)
							h, s, v = c:ToHSV()
							ApplyColor(c)
						end
					end
				end)
				Connect(ChromaBtn.MouseButton1Click, function()
					chroma = not chroma
					ChromaBtn.TextColor3 = chroma and GetTheme().Accent or GetTheme().SubText
				end)
				table.insert(Aether.ChromaListeners, function(col)
					if chroma then
						h, s, v = col:ToHSV()
						ApplyColor(col)
					end
				end)

				Connect(Header.MouseButton1Click, function()
					expanded = not expanded
					Tween(Wrapper, 0.24, { Size = UDim2.new(1, 0, 0, expanded and 190 or 38) })
				end)

				Aether.Flags[flag] = color
				local Controller = {
					Set = function(_, c)
						h, s, v = c:ToHSV()
						ApplyColor(c)
					end
				}
				Aether.FlagControllers[flag] = Controller
				RegisterItem(Wrapper, cName)

				OnThemeUpdate(function(nt)
					Wrapper.BackgroundColor3 = nt.CardElevated
					wStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					HexBox.BackgroundColor3 = nt.Background
					HexBox.TextColor3 = nt.Text
					ChromaBtn.BackgroundColor3 = nt.Background
				end)

				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.11 TEXT INPUT FIELD (FIXED LABEL & INPUT SPACING)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateInput(iCfg)
				iCfg = iCfg or {}
				local iName = iCfg.Name or "Input"
				local placeholder = iCfg.Placeholder or "Enter value..."
				local def = iCfg.Default or ""
				local flag = iCfg.Flag or iName
				local callback = iCfg.Callback or function() end
				local it = GetTheme()

				local Row = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 40),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Row, 9)
				local rStroke = AddSpecularStroke(Row, it.Border, 1, 0.28, 0.82)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(0.42, -16, 1, 0),
					Font = Enum.Font.GothamMedium,
					Text = iName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Row,
				})

				local Box = Create("TextBox", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = it.Background,
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.new(0.56, -8, 0, 26),
					Font = Enum.Font.Gotham,
					PlaceholderText = placeholder,
					PlaceholderColor3 = it.Muted,
					Text = def,
					TextColor3 = it.Text,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ClearTextOnFocus = false,
					ZIndex = 16,
					Parent = Row,
				}, {
					Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
				})
				Round(Box, 6)
				local bStroke = AddSpecularStroke(Box, it.Border, 1, 0.3, 0.8)

				Connect(Box.Focused, function() bStroke.Color = GetTheme().Accent end)
				Connect(Box.FocusLost, function(enter)
					bStroke.Color = GetTheme().Border
					Aether.Flags[flag] = Box.Text
					task.spawn(callback, Box.Text, enter)
				end)

				Aether.Flags[flag] = def
				local Controller = {
					Set = function(_, txt)
						Box.Text = tostring(txt)
						Aether.Flags[flag] = Box.Text
						task.spawn(callback, Box.Text, false)
					end
				}
				Aether.FlagControllers[flag] = Controller
				RegisterItem(Row, iName)

				OnThemeUpdate(function(nt)
					Row.BackgroundColor3 = nt.CardElevated
					rStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					Box.BackgroundColor3 = nt.Background
					Box.TextColor3 = nt.Text
					Box.PlaceholderColor3 = nt.Muted
					bStroke.Color = nt.Border
				end)

				return Controller
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.12 KEYBIND SELECTOR (KEYBOARD + MOUSE SUPPORT)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateKeybind(kCfg)
				kCfg = kCfg or {}
				local kName = kCfg.Name or "Keybind"
				local key = kCfg.Default or Enum.KeyCode.F
				local flag = kCfg.Flag or kName
				local callback = kCfg.Callback or function() end
				local it = GetTheme()
				local listening = false

				local Row = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 38),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Row, 9)
				local rStroke = AddSpecularStroke(Row, it.Border, 1, 0.28, 0.82)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -95, 1, 0),
					Font = Enum.Font.GothamMedium,
					Text = kName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Row,
				})

				local BindBtn = Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = it.Background,
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(72, 22),
					Font = Enum.Font.GothamBold,
					Text = key.Name,
					TextColor3 = it.Accent,
					TextSize = 10,
					AutoButtonColor = false,
					ZIndex = 16,
					Parent = Row,
				})
				Round(BindBtn, 6)
				AddSpecularStroke(BindBtn, it.Border, 1, 0.3, 0.8)

				Connect(BindBtn.MouseButton1Click, function()
					listening = true
					BindBtn.Text = "..."
				end)

				Connect(UserInputService.InputBegan, function(input, gpe)
					if listening then
						if input.UserInputType == Enum.UserInputType.Keyboard then
							key = (input.KeyCode == Enum.KeyCode.Backspace) and Enum.KeyCode.Unknown or input.KeyCode
							listening = false
							BindBtn.Text = key == Enum.KeyCode.Unknown and "NONE" or key.Name
							Aether.Flags[flag] = key.Name
						elseif input.UserInputType == Enum.UserInputType.MouseButton1
							or input.UserInputType == Enum.UserInputType.MouseButton2
							or input.UserInputType == Enum.UserInputType.MouseButton3
						then
							key = input.UserInputType
							listening = false
							BindBtn.Text = key.Name
							Aether.Flags[flag] = key.Name
						end
					elseif not gpe then
						if input.KeyCode == key or input.UserInputType == key then
							task.spawn(callback, key.Name)
						end
					end
				end)

				Aether.Flags[flag] = key.Name
				RegisterItem(Row, kName)

				OnThemeUpdate(function(nt)
					Row.BackgroundColor3 = nt.CardElevated
					rStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					BindBtn.BackgroundColor3 = nt.Background
					BindBtn.TextColor3 = nt.Accent
				end)
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.13 SEGMENTED RADIO GROUP (FIXED CONTRAST & FIT)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateRadioGroup(rgCfg)
				rgCfg = rgCfg or {}
				local rgName = rgCfg.Name or "Mode"
				local options = rgCfg.Options or { "Option A", "Option B" }
				local current = rgCfg.Default or options[1]
				local flag = rgCfg.Flag or rgName
				local callback = rgCfg.Callback or function() end
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 62),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 9)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.28, 0.82)

				local Label = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 6),
					Size = UDim2.new(1, -24, 0, 18),
					Font = Enum.Font.GothamMedium,
					Text = rgName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local SegRow = Create("Frame", {
					BackgroundColor3 = it.Background,
					Position = UDim2.fromOffset(10, 28),
					Size = UDim2.new(1, -20, 0, 26),
					ZIndex = 16,
					Parent = Card,
				})
				Round(SegRow, 7)

				local count = math.max(1, #options)
				local buttons = {}

				local function UpdateVisuals()
					local th = GetTheme()
					local activeTextCol = GetContrastText(th.Accent)
					for opt, btn in pairs(buttons) do
						local active = (opt == current)
						Tween(btn, 0.16, {
							BackgroundColor3 = active and th.Accent or th.Background,
							BackgroundTransparency = active and 0 or 1,
							TextColor3 = active and activeTextCol or th.SubText,
						})
					end
				end

				for idx, opt in ipairs(options) do
					local b = Create("TextButton", {
						BackgroundColor3 = it.Background,
						BackgroundTransparency = 1,
						Position = UDim2.new((idx - 1) / count, 2, 0, 2),
						Size = UDim2.new(1 / count, -4, 1, -4),
						Font = Enum.Font.GothamBold,
						Text = tostring(opt),
						TextColor3 = it.SubText,
						TextSize = 10,
						TextTruncate = Enum.TextTruncate.AtEnd,
						AutoButtonColor = false,
						ZIndex = 17,
						Parent = SegRow,
					})
					Round(b, 5)
					buttons[opt] = b
					Connect(b.MouseButton1Click, function()
						current = opt
						Aether.Flags[flag] = current
						UpdateVisuals()
						PlaySound("rbxassetid://6895079853", 0.15, 1.08)
						task.spawn(callback, current)
					end)
				end

				UpdateVisuals()
				Aether.Flags[flag] = current
				RegisterItem(Card, rgName)

				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					Label.TextColor3 = nt.Text
					SegRow.BackgroundColor3 = nt.Background
					UpdateVisuals()
				end)
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.14 ANIMATED PROGRESS BAR
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateProgressBar(pCfg)
				pCfg = pCfg or {}
				local pName = pCfg.Name or "Progress"
				local pct = math.clamp(pCfg.Default or 50, 0, 100)
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 46),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 9)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.28, 0.82)

				local Title = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 6),
					Size = UDim2.new(1, -65, 0, 18),
					Font = Enum.Font.GothamMedium,
					Text = pName,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local PctLbl = Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -12, 0, 6),
					Size = UDim2.fromOffset(48, 18),
					Font = Enum.Font.GothamBold,
					Text = tostring(pct) .. "%",
					TextColor3 = it.Accent,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 16,
					Parent = Card,
				})

				local Track = Create("Frame", {
					BackgroundColor3 = it.Background,
					Position = UDim2.new(0, 12, 0, 30),
					Size = UDim2.new(1, -24, 0, 7),
					ZIndex = 16,
					Parent = Card,
				})
				Round(Track, 99)

				local Fill = Create("Frame", {
					BackgroundColor3 = Color3.new(1, 1, 1),
					Size = UDim2.new(pct / 100, 0, 1, 0),
					ZIndex = 17,
					Parent = Track,
				})
				Round(Fill, 99)
				local fGrad = AddAccentGradient(Fill, 0)

				RegisterItem(Card, pName)
				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					Title.TextColor3 = nt.Text
					PctLbl.TextColor3 = nt.Accent
					Track.BackgroundColor3 = nt.Background
					fGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
				end)

				return {
					Set = function(_, newPct, customTitle)
						pct = math.clamp(newPct or 0, 0, 100)
						PctLbl.Text = tostring(math.floor(pct)) .. "%"
						if customTitle then Title.Text = customTitle end
						Tween(Fill, 0.22, { Size = UDim2.new(pct / 100, 0, 1, 0) })
					end
				}
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.15 DEVELOPER PROFILE CARD (FIXED 2-ROW NON-OVERLAPPING LAYOUT)
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateDeveloperCard(entry)
				local devData = NormalizeDeveloperEntry(entry)
				if not devData then return end
				local it = GetTheme()

				local Card = Create("TextButton", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 60),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 15,
					Parent = ItemContainer,
				})
				Round(Card, 10)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.22, 0.8)
				AttachHoverPhysics(Card, cStroke, false)
				BindTooltip(Card, "Click to copy developer info")

				local AvatarFrame = Create("ImageLabel", {
					BackgroundColor3 = it.Background,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 10, 0.5, 0),
					Size = UDim2.fromOffset(40, 40),
					Image = "rbxassetid://0",
					ZIndex = 16,
					Parent = Card,
				})
				Round(AvatarFrame, 99)
				local avStroke = AddSpecularStroke(AvatarFrame, it.Accent, 1.3, 0.1, 0.5)

				local StatusDot = Create("Frame", {
					AnchorPoint = Vector2.new(1, 1),
					BackgroundColor3 = it.Muted,
					Position = UDim2.new(1, 1, 1, 1),
					Size = UDim2.fromOffset(11, 11),
					ZIndex = 18,
					Parent = AvatarFrame,
				})
				Round(StatusDot, 99)
				AddSpecularStroke(StatusDot, it.CardElevated, 1.5, 0, 0)

				-- Row 1: Full-width DisplayName (@Username) — Never overlapped!
				local NameLabel = Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(58, 9),
					Size = UDim2.new(1, -68, 0, 18),
					Font = Enum.Font.GothamBold,
					Text = devData.Username or ("ID: " .. tostring(devData.UserId or "...")),
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				-- Row 2: Role Badge Pill + UserId side-by-side
				local MetaRow = Create("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(58, 31),
					Size = UDim2.new(1, -68, 0, 19),
					ClipsDescendants = true,
					ZIndex = 16,
					Parent = Card,
				}, {
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
						SortOrder = Enum.SortOrder.LayoutOrder,
					})
				})

				local RolePill = Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					LayoutOrder = 1,
					ZIndex = 17,
					Parent = MetaRow,
				}, {
					Create("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) })
				})
				Round(RolePill, 5)
				local roleGrad = AddAccentGradient(RolePill, 25)

				local RoleLbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					Font = Enum.Font.GothamBlack,
					Text = string.upper(devData.Role or "DEVELOPER"),
					TextColor3 = GetContrastText(it.Accent),
					TextSize = 9,
					ZIndex = 18,
					Parent = RolePill,
				})

				local SubInfoLabel = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(120, 18),
					Font = Enum.Font.GothamMedium,
					Text = "Loading...",
					TextColor3 = it.SubText,
					TextSize = 10,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 2,
					ZIndex = 17,
					Parent = MetaRow,
				})

				ResolveDeveloperIdentity(devData, function(resolved)
					if not Card or not Card.Parent then return end
					AvatarFrame.Image = resolved.Avatar or "rbxassetid://0"
					if resolved.DisplayName and resolved.DisplayName ~= resolved.Username then
						NameLabel.Text = resolved.DisplayName .. " (@" .. resolved.Username .. ")"
					else
						NameLabel.Text = "@" .. tostring(resolved.Username)
					end
					SubInfoLabel.Text = (resolved.InServer and "Online" or ("ID: " .. tostring(resolved.UserId or "N/A")))
					StatusDot.BackgroundColor3 = resolved.InServer and GetTheme().Success or GetTheme().Muted
				end)

				Connect(Card.MouseButton1Click, function()
					Ripple(Card)
					local copyStr = (devData.Username or "Developer") .. " (" .. tostring(devData.UserId or "") .. ")"
					pcall(function()
						if setclipboard then setclipboard(copyStr) end
					end)
					Aether:Notify({
						Title = "Developer Info",
						Content = copyStr .. " — " .. (devData.Role or "Developer"),
						Duration = 3,
						Type = "Info",
					})
				end)

				RegisterItem(Card, (devData.Username or "") .. " " .. tostring(devData.UserId or "") .. " " .. (devData.Role or "Developer"))

				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					AvatarFrame.BackgroundColor3 = nt.Background
					avStroke.Color = nt.Accent
					NameLabel.TextColor3 = nt.Text
					SubInfoLabel.TextColor3 = nt.SubText
					roleGrad.Color = ColorSequence.new(nt.Accent, nt.AccentSecondary)
					RoleLbl.TextColor3 = GetContrastText(nt.Accent)
				end)

				return Card
			end

			function Section:CreateDeveloperList(devList)
				local listToRender = devList or Aether.Developers
				for _, entry in ipairs(listToRender) do
					Section:CreateDeveloperCard(entry)
				end
			end

			-- ─────────────────────────────────────────────────────────────────
			-- 7.16 PARAGRAPH & DIVIDER
			-- ─────────────────────────────────────────────────────────────────
			function Section:CreateParagraph(pCfg)
				pCfg = pCfg or {}
				local pTitle = pCfg.Title or "Note"
				local pContent = pCfg.Content or ""
				local it = GetTheme()

				local Card = Create("Frame", {
					BackgroundColor3 = it.CardElevated,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 15,
					Parent = ItemContainer,
				}, {
					Create("UIPadding", {
						PaddingTop = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 12),
						PaddingRight = UDim.new(0, 12),
					}),
					Create("UIListLayout", { Padding = UDim.new(0, 4) })
				})
				Round(Card, 9)
				local cStroke = AddSpecularStroke(Card, it.Border, 1, 0.3, 0.85)

				local Title = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 16),
					Font = Enum.Font.GothamBold,
					Text = pTitle,
					TextColor3 = it.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				local Body = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Font = Enum.Font.Gotham,
					Text = pContent,
					TextColor3 = it.SubText,
					TextSize = 11,
					TextWrapped = true,
					RichText = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 16,
					Parent = Card,
				})

				RegisterItem(Card, pTitle .. " " .. pContent)
				OnThemeUpdate(function(nt)
					Card.BackgroundColor3 = nt.CardElevated
					cStroke.Color = nt.Border
					Title.TextColor3 = nt.Text
					Body.TextColor3 = nt.SubText
				end)

				return {
					Set = function(_, newTitle, newBody)
						if newTitle then Title.Text = newTitle end
						if newBody then Body.Text = newBody end
					end
				}
			end

			function Section:CreateDivider(text)
				local it = GetTheme()
				local Div = Create("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 18),
					ZIndex = 15,
					Parent = ItemContainer,
				})
				local Line = Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = it.Border,
					BackgroundTransparency = 0.45,
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 1),
					ZIndex = 15,
					Parent = Div,
				})
				if text and text ~= "" then
					local Lbl = Create("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = it.Card,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(#text * 6 + 18, 16),
						Font = Enum.Font.GothamBold,
						Text = text:upper(),
						TextColor3 = it.Muted,
						TextSize = 9,
						ZIndex = 16,
						Parent = Div,
					})
					OnThemeUpdate(function(nt)
						Lbl.BackgroundColor3 = nt.Card
						Lbl.TextColor3 = nt.Muted
					end)
				end
				OnThemeUpdate(function(nt) Line.BackgroundColor3 = nt.Border end)
				return Div
			end

			return Section
		end

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then
			Tab:Activate(true)
		end

		return Tab
	end

	-- ═════════════════════════════════════════════════════════════════════════
	-- 8. BUILT-IN THEME & CONFIGURATION MANAGER TAB
	-- ═════════════════════════════════════════════════════════════════════════
	function Window:BuildConfigTab()
		local CfgTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })
		local ThemeSec = CfgTab:CreateSection({ Name = "Appearance & Theme", Icon = "sparkles", Side = "Left" })
		local ConfigSec = CfgTab:CreateSection({ Name = "Configuration Data", Icon = "sliders", Side = "Right" })

		local themeNames = {}
		for k in pairs(Aether.Themes) do table.insert(themeNames, k) end
		table.sort(themeNames)

		ThemeSec:CreateDropdown({
			Name = "Preset Theme",
			Options = themeNames,
			Default = Aether.ActiveTheme,
			Callback = function(choice)
				Aether:SetTheme(choice)
			end
		})

		ThemeSec:CreateRadioGroup({
			Name = "Tab Switch Animation",
			Options = { "Cascade", "Slide", "Zoom", "Fade" },
			Default = Aether.TabTransition,
			Callback = function(mode)
				Aether.TabTransition = mode
			end
		})

		ThemeSec:CreateSlider({
			Name = "Animation Speed",
			Min = 0.5,
			Max = 2.0,
			Default = Aether.AnimationSpeed,
			Increment = 0.1,
			Suffix = "x",
			Callback = function(mult)
				Aether.AnimationSpeed = mult
			end
		})

		ThemeSec:CreateColorPicker({
			Name = "Custom Accent",
			Default = GetTheme().Accent,
			Callback = function(col)
				Aether:SetAccentColor(col)
			end
		})

		ThemeSec:CreateToggle({
			Name = "World Glass Blur",
			Default = Aether.BlurEnabled,
			Callback = function(state)
				Aether.BlurEnabled = state
				WorldBlur.Enabled = state and Window.Visible
			end
		})

		ThemeSec:CreateToggle({
			Name = "UI Sound Effects",
			Default = Aether.SoundEnabled,
			Callback = function(state)
				Aether.SoundEnabled = state
			end
		})

		local jsonBuffer = ""
		local JsonInput = ConfigSec:CreateInput({
			Name = "Config JSON",
			Placeholder = "Paste JSON here...",
			Callback = function(txt) jsonBuffer = txt end
		})

		ConfigSec:CreateButtonRow({
			{
				Name = "Export JSON",
				Style = "Primary",
				Callback = function()
					jsonBuffer = Aether:ExportConfig()
					JsonInput:Set(jsonBuffer)
					pcall(function() if setclipboard then setclipboard(jsonBuffer) end end)
					Aether:Notify({ Title = "Exported", Content = "Config copied to clipboard.", Type = "Success" })
				end
			},
			{
				Name = "Import JSON",
				Style = "Default",
				Callback = function()
					Aether:ImportConfig(jsonBuffer)
				end
			}
		})

		if #Aether.Developers > 0 then
			local DevSec = CfgTab:CreateSection({ Name = "Developers & Credits", Icon = "crown", Side = "Right" })
			DevSec:CreateDeveloperList(Aether.Developers)
		end

		return CfgTab
	end

	return Window
end

-- Export globally for executor convenience AND return for loadstring / require
pcall(function()
	if getgenv then
		getgenv().AetherUI = Aether
	end
end)

return Aether
