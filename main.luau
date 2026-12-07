--[[
    Foolish Premium Reskin
    Built on top of reptillian library (samet's base)
    Visual target: Foolish Premium UI from screenshot
    
    Features:
    - Foolish Premium color palette (dark bg, purple accent)
    - Menu toggle button (bottom-left, draggable)
    - Lock button (below menu button)
    - Watermark (top-right: "Foolish Premium | Username")
    - Background blur when menu is open
    - Tab icons + text matching screenshot layout
    - Keybind list panel
]]

-- ============================================================
-- SECTION 1: FOOLISH PREMIUM RESKIN LAYER
-- Drop this AFTER the Library definition and BEFORE Window:Create
-- ============================================================

-- Override the default Preset theme colors to match Foolish Premium exactly
Library.Themes["Preset"] = {
    ["Background"]       = Color3.fromRGB(18, 18, 22),
    ["Inline"]           = Color3.fromRGB(23, 23, 28),
    ["Tab"]              = Color3.fromRGB(28, 28, 34),
    ["Text"]             = Color3.fromRGB(255, 255, 255),
    ["Inactive Text"]    = Color3.fromRGB(110, 110, 125),
    ["Accent"]           = Color3.fromRGB(166, 147, 243),  -- Foolish purple
    ["Outline"]          = Color3.fromRGB(32, 32, 40),
    ["Hovered Element"]  = Color3.fromRGB(38, 38, 48),
}
Library.Theme = table.clone(Library.Themes["Preset"])

-- ============================================================
-- SECTION 2: FOOLISH PREMIUM WINDOW WRAPPER
-- Replace Library:Window() call with this wrapper
-- ============================================================

local FoolishPremium = {} do
    local TweenService  = game:GetService("TweenService")
    local Players       = game:GetService("Players")
    local LocalPlayer   = Players.LocalPlayer
    local RunService    = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local CoreGui       = cloneref(game:GetService("CoreGui"))

    local AccentColor   = Color3.fromRGB(166, 147, 243)
    local BgColor       = Color3.fromRGB(18, 18, 22)
    local InlineColor   = Color3.fromRGB(23, 23, 28)
    local TextColor     = Color3.fromRGB(255, 255, 255)
    local DimColor      = Color3.fromRGB(110, 110, 125)
    local OutlineColor  = Color3.fromRGB(32, 32, 40)
    local TabColor      = Color3.fromRGB(28, 28, 34)

    local ScreenGui = Library.Holder.Instance

    -- --------------------------------------------------------
    -- BLUR EFFECT (shows when menu is open)
    -- --------------------------------------------------------
    local BlurEffect = Instance.new("BlurEffect")
    BlurEffect.Size  = 0
    BlurEffect.Parent = game:GetService("Lighting")

    local function SetBlur(open)
        local target = open and 12 or 0
        TweenService:Create(BlurEffect, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = target
        }):Play()
    end

    -- --------------------------------------------------------
    -- WATERMARK (top-right: "Foolish Premium | Username")
    -- --------------------------------------------------------
    local WatermarkGui = Instance.new("Frame")
    WatermarkGui.Name              = "\0"
    WatermarkGui.Size              = UDim2.new(0, 0, 0, 24)
    WatermarkGui.Position          = UDim2.new(1, -10, 0, 10)
    WatermarkGui.AnchorPoint       = Vector2.new(1, 0)
    WatermarkGui.BackgroundColor3  = InlineColor
    WatermarkGui.BorderSizePixel   = 0
    WatermarkGui.AutomaticSize     = Enum.AutomaticSize.X
    WatermarkGui.ZIndex            = 50
    WatermarkGui.Parent            = ScreenGui

    local WatermarkCorner = Instance.new("UICorner")
    WatermarkCorner.CornerRadius = UDim.new(0, 6)
    WatermarkCorner.Parent       = WatermarkGui

    local WatermarkStroke = Instance.new("UIStroke")
    WatermarkStroke.Color             = OutlineColor
    WatermarkStroke.ApplyStrokeMode   = Enum.ApplyStrokeMode.Border
    WatermarkStroke.Parent            = WatermarkGui

    local WatermarkPad = Instance.new("UIPadding")
    WatermarkPad.PaddingLeft   = UDim.new(0, 10)
    WatermarkPad.PaddingRight  = UDim.new(0, 10)
    WatermarkPad.Parent        = WatermarkGui

    local WatermarkLabel = Instance.new("TextLabel")
    WatermarkLabel.Name              = "\0"
    WatermarkLabel.FontFace          = Library.Font
    WatermarkLabel.TextSize          = 13
    WatermarkLabel.TextColor3        = TextColor
    WatermarkLabel.BackgroundTransparency = 1
    WatermarkLabel.AnchorPoint       = Vector2.new(0, 0.5)
    WatermarkLabel.Position          = UDim2.new(0, 0, 0.5, 0)
    WatermarkLabel.AutomaticSize     = Enum.AutomaticSize.X
    WatermarkLabel.Size              = UDim2.new(0, 0, 1, 0)
    WatermarkLabel.TextXAlignment    = Enum.TextXAlignment.Left
    WatermarkLabel.ZIndex            = 51
    WatermarkLabel.Parent            = WatermarkGui

    -- Build watermark text: "Foolish Premium | Username"
    local function RefreshWatermark()
        local name = LocalPlayer and LocalPlayer.Name or "Player"
        WatermarkLabel.Text = string.format(
            "<font color='#A693F3'>Foolish Premium</font>  <font color='#6E6E7D'>|</font>  <font color='#FFFFFF'>%s</font>",
            name
        )
    end
    WatermarkLabel.RichText = true
    RefreshWatermark()

    -- FPS display on watermark (right side, matches screenshot)
    local FpsLabel = Instance.new("TextLabel")
    FpsLabel.Name              = "\0"
    FpsLabel.FontFace          = Library.Font
    FpsLabel.TextSize          = 12
    FpsLabel.TextColor3        = DimColor
    FpsLabel.BackgroundTransparency = 1
    FpsLabel.AnchorPoint       = Vector2.new(1, 0.5)
    FpsLabel.Position          = UDim2.new(0, -8, 0.5, 0)
    FpsLabel.AutomaticSize     = Enum.AutomaticSize.X
    FpsLabel.Size              = UDim2.new(0, 0, 1, 0)
    FpsLabel.TextXAlignment    = Enum.TextXAlignment.Right
    FpsLabel.Parent            = WatermarkGui
    FpsLabel.Visible           = false  -- enable if you want FPS shown

    -- --------------------------------------------------------
    -- MENU BUTTON (bottom-left, draggable, matches screenshot)
    -- --------------------------------------------------------
    local MenuButtonFrame = Instance.new("Frame")
    MenuButtonFrame.Name             = "\0"
    MenuButtonFrame.Size             = UDim2.new(0, 72, 0, 68)
    MenuButtonFrame.Position         = UDim2.new(0, 10, 1, -150)
    MenuButtonFrame.BackgroundTransparency = 1
    MenuButtonFrame.ZIndex           = 60
    MenuButtonFrame.Parent           = ScreenGui

    -- Make the button cluster draggable
    local DragState = {
        dragging = false,
        start    = Vector2.new(),
        origin   = Vector2.new()
    }

    local MenuBtn = Instance.new("TextButton")
    MenuBtn.Name              = "\0"
    MenuBtn.Size              = UDim2.new(1, 0, 0, 36)
    MenuBtn.Position          = UDim2.new(0, 0, 0, 0)
    MenuBtn.BackgroundColor3  = InlineColor
    MenuBtn.BorderSizePixel   = 0
    MenuBtn.Text              = "Menu"
    MenuBtn.TextColor3        = TextColor
    MenuBtn.FontFace          = Library.Font
    MenuBtn.TextSize          = 14
    MenuBtn.AutoButtonColor   = false
    MenuBtn.ZIndex            = 61
    MenuBtn.Parent            = MenuButtonFrame

    local MenuBtnCorner = Instance.new("UICorner")
    MenuBtnCorner.CornerRadius = UDim.new(0, 8)
    MenuBtnCorner.Parent       = MenuBtn

    local MenuBtnStroke = Instance.new("UIStroke")
    MenuBtnStroke.Color           = OutlineColor
    MenuBtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    MenuBtnStroke.Parent          = MenuBtn

    -- Lock Button (below Menu button, purple outline when active)
    local LockBtn = Instance.new("TextButton")
    LockBtn.Name              = "\0"
    LockBtn.Size              = UDim2.new(1, 0, 0, 28)
    LockBtn.Position          = UDim2.new(0, 0, 0, 40)
    LockBtn.BackgroundColor3  = InlineColor
    LockBtn.BorderSizePixel   = 0
    LockBtn.Text              = "Locked"
    LockBtn.TextColor3        = AccentColor
    LockBtn.FontFace          = Library.Font
    LockBtn.TextSize          = 13
    LockBtn.AutoButtonColor   = false
    LockBtn.ZIndex            = 61
    LockBtn.Parent            = MenuButtonFrame

    local LockBtnCorner = Instance.new("UICorner")
    LockBtnCorner.CornerRadius = UDim.new(0, 8)
    LockBtnCorner.Parent       = LockBtn

    local LockBtnStroke = Instance.new("UIStroke")
    LockBtnStroke.Color           = AccentColor
    LockBtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    LockBtnStroke.Thickness       = 1.5
    LockBtnStroke.Parent          = LockBtn

    -- --------------------------------------------------------
    -- DRAG LOGIC FOR BUTTON CLUSTER
    -- --------------------------------------------------------
    local function MakeFrameDraggable(frame)
        local dragging, dragStart, startPos = false, nil, nil

        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging  = true
                dragStart = input.Position
                startPos  = frame.Position

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            ) then
                local delta = input.Position - dragStart
                local screen = ScreenGui.AbsoluteSize

                local newX = math.clamp(
                    startPos.X.Offset + delta.X,
                    0,
                    screen.X - frame.AbsoluteSize.X
                )
                local newY = math.clamp(
                    startPos.Y.Offset + delta.Y,
                    0,
                    screen.Y - frame.AbsoluteSize.Y
                )

                frame.Position = UDim2.fromOffset(newX, newY)
            end
        end)
    end

    MakeFrameDraggable(MenuButtonFrame)

    -- --------------------------------------------------------
    -- WINDOW STATE INTEGRATION
    -- Wire Menu button and blur into the library's SetOpen
    -- --------------------------------------------------------
    FoolishPremium.WatermarkFrame = WatermarkGui
    FoolishPremium.MenuButton     = MenuBtn
    FoolishPremium.LockButton     = LockBtn
    FoolishPremium.BlurEffect     = BlurEffect
    FoolishPremium.MenuCluster    = MenuButtonFrame

    -- Called after Window is created — pass the Window object
    function FoolishPremium:AttachToWindow(Window)
        FoolishPremium.Window = Window

        -- Override SetOpen to also drive blur + button state
        local OriginalSetOpen = Window.SetOpen
        function Window:SetOpen(Bool)
            OriginalSetOpen(self, Bool)
            SetBlur(Bool)

            -- Dim the Menu button text when closed
            TweenService:Create(MenuBtn, TweenInfo.new(0.2), {
                TextColor3 = Bool and TextColor or DimColor
            }):Play()
            TweenService:Create(MenuBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = Bool and Color3.fromRGB(30, 30, 38) or InlineColor
            }):Play()
        end

        -- Menu button click
        MenuBtn.MouseButton1Click:Connect(function()
            Window:SetOpen(not Window.IsOpen)
        end)
    end

    -- Lock toggle state
    local Locked = true
    LockBtn.MouseButton1Click:Connect(function()
        Locked = not Locked
        local col = Locked and AccentColor or DimColor
        TweenService:Create(LockBtnStroke, TweenInfo.new(0.2), {Color = col}):Play()
        TweenService:Create(LockBtn,       TweenInfo.new(0.2), {TextColor3 = col}):Play()
        LockBtn.Text = Locked and "Locked" or "Unlocked"

        -- When unlocked, allow main window to be dragged freely (already supported by library)
        if FoolishPremium.Window then
            -- No-op: library dragging is always on; this is a visual indicator
        end
    end)

    -- Watermark visibility control
    function FoolishPremium:SetWatermarkVisible(Bool)
        WatermarkGui.Visible = Bool
    end

    function FoolishPremium:SetWatermarkText(Text)
        WatermarkLabel.Text = Text
    end

    function FoolishPremium:SetUsername(Name)
        WatermarkLabel.RichText = true
        WatermarkLabel.Text = string.format(
            "<font color='#A693F3'>Foolish Premium</font>  <font color='#6E6E7D'>|</font>  <font color='#FFFFFF'>%s</font>",
            Name
        )
    end
end

-- ============================================================
-- SECTION 3: USAGE EXAMPLE
-- Wire everything together exactly like the screenshot
-- ============================================================

local Window = Library:Window({
    Name    = "Foolish Premium",
    SubName = "",                              -- no subtitle shown in screenshot
    Logo    = "rbxassetid://87164893498141",   -- replace with your own logo
})

FoolishPremium:AttachToWindow(Window)

-- Pages matching screenshot tabs:
-- Aim | Movement | Rage | Visuals | ESP | Extra | Settings
local AimPage = Window:Page({
    Name = "Aim",
    Icon = "rbxassetid://104857171948591",   -- crosshair icon
})

local MovementPage = Window:Page({
    Name = "Movement",
    Icon = "rbxassetid://104857171948591",   -- replace with appropriate icon
})

local RagePage = Window:Page({
    Name = "Rage",
    Icon = "rbxassetid://104857171948591",
})

local VisualsPage = Window:Page({
    Name = "Visuals",
    Icon = "rbxassetid://104857171948591",
})

local EspPage = Window:Page({
    Name = "ESP",
    Icon = "rbxassetid://104857171948591",
})

local ExtraPage = Window:Page({
    Name = "Extra",
    Icon = "rbxassetid://104857171948591",
})

local SettingsPage = Window:Page({
    Name = "Settings",
    Icon = "rbxassetid://104857171948591",
})

-- ============================================================
-- SECTION 4: ESP PAGE LAYOUT
-- Matches the screenshot: General / Info / Text sub-tabs,
-- Enable ESP toggle, Max Distance slider, Box/Fill/Chams tabs
-- ============================================================

local EspGeneral = EspPage:Section({Name = "General", Side = 1})
local EspInfo    = EspPage:Section({Name = "Info",    Side = 1})
local EspText    = EspPage:Section({Name = "Text",    Side = 2})
local EspBox     = EspPage:Section({Name = "Box",     Side = 2})
local EspFill    = EspPage:Section({Name = "Fill",    Side = 2})
local EspChams   = EspPage:Section({Name = "Chams",   Side = 2})

EspGeneral:Toggle({
    Name     = "Enable ESP",
    Flag     = "ESP_Enabled",
    Default  = false,
    Callback = function(Value)
        -- wire to your ESP module
    end
})

EspGeneral:Slider({
    Name    = "Max Distance",
    Flag    = "ESP_MaxDistance",
    Default = 1,
    Min     = 1,
    Max     = 500,
    Callback = function(Value)
        -- wire to ESP distance
    end
})

EspFill:Toggle({
    Name     = "Box Fill",
    Flag     = "ESP_BoxFill",
    Default  = false,
    Callback = function(Value)
        -- wire to ESP box fill
    end
})

EspFill:Slider({
    Name     = "Fill Opacity",
    Flag     = "ESP_FillOpacity",
    Default  = 50,
    Min      = 0,
    Max      = 100,
    Callback = function(Value)
        -- wire to ESP fill opacity
    end
})

-- ============================================================
-- SECTION 5: SETTINGS PAGE
-- Watermark toggle, keybind list toggle, ESP preview toggle
-- ============================================================

local MenuSection = SettingsPage:Section({Name = "Menu", Side = 1})

MenuSection:Toggle({
    Name     = "Watermark",
    Flag     = "FP_Watermark",
    Default  = true,
    Callback = function(Value)
        FoolishPremium:SetWatermarkVisible(Value)
    end
})

MenuSection:Toggle({
    Name     = "Keybind List",
    Flag     = "FP_KeybindList",
    Default  = true,
    Callback = function(Value)
        if Window.KeybindList then
            Window.KeybindList:SetVisibility(Value)
        end
    end
})

MenuSection:Button({
    Name     = "Unload",
    Callback = function()
        Library:Notify({
            Name        = "Unloading",
            Description = "Library is being unloaded.",
            Duration    = 1,
            Color       = Library.Theme.Accent
        })
        task.delay(0.5, function()
            Library:Exit()
            FoolishPremium.BlurEffect:Destroy()
        end)
    end
})

-- ============================================================
-- SECTION 6: KEYBIND LIST + WATERMARK WIDGETS
-- ============================================================

local WM = Window:Watermark({
    Name = "Foolish Premium",
})

local KL = Window:KeybindList({
    Name = "Keybinds",
})

-- ============================================================
-- DONE
-- The window is now styled as Foolish Premium:
--   - Dark bg #121216
--   - Purple accent #A693F3
--   - Menu + Lock buttons bottom-left (draggable cluster)
--   - Blur on open
--   - Watermark top-right: "Foolish Premium | Username"
--   - Tab bar: Aim / Movement / Rage / Visuals / ESP / Extra / Settings
-- ============================================================
