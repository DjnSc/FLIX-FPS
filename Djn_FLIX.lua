--[[
    Djn TEAM - MM2 Script (Monochrome Smooth Edition)
    Theme: Black & White (Animated Breathing/Gradient)
    Updated for Solara v3
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configuration
local Config = {
    Visuals = {
        ESP = false
    },
    Combat = {
        AimbotOnAll = false,
        FOV = 100,
        Smoothness = 1
    },
    Player = {
        WalkSpeed = 16,
        JumpPower = 50,
        Fly = false,
        Noclip = false
    }
}

-- Colors (Red & Black Theme)
local Colors = {
    Background = Color3.fromRGB(10, 10, 10), -- Deep Black
    Sidebar = Color3.fromRGB(5, 5, 5),       -- Darker Black
    Content = Color3.fromRGB(20, 20, 20),    -- Dark Gray
    Accent = Color3.fromRGB(255, 0, 0),      -- Red
    AccentDim = Color3.fromRGB(150, 0, 0),   -- Dark Red
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(180, 180, 180),
    
    -- ESP Colors (Kept colored for gameplay clarity)
    MurdererESP = Color3.fromRGB(255, 0, 0),
    SheriffESP = Color3.fromRGB(0, 0, 255),
    GunESP = Color3.fromRGB(255, 255, 0),
    InnocentESP = Color3.fromRGB(0, 255, 0)
}

-- Asset Loader
local function GetCustomImage(url, filename)
    if writefile and readfile and isfile and makefolder and getcustomasset then
        local folder = "DjnAssets"
        if not isfolder(folder) then makefolder(folder) end
        
        local path = folder .. "/" .. filename
        if not isfile(path) then
            local success, response = pcall(function() return game:HttpGet(url) end)
            if success then
                writefile(path, response)
            end
        end
        
        if isfile(path) then
            return getcustomasset(path)
        end
    end
    return "rbxassetid://8761234062" 
end

local LogoURL = "https://i.pinimg.com/1200x/28/3b/e8/283be8ab0377665bca49261c6ab0efb3.jpg"
local LogoAsset = GetCustomImage(LogoURL, "DjnLogo_v3.jpg")

-- UI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Djn_MM2_Monochrome"
ScreenGui.ResetOnSpawn = false

if pcall(function() ScreenGui.Parent = CoreGui end) then
    ScreenGui.Parent = CoreGui
else
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 600, 0, 400)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = false
MainFrame.Parent = ScreenGui

-- Animated Border (Breathing White Effect)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Colors.Accent
MainStroke.Thickness = 2
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Breathing Animation Loop
task.spawn(function()
    local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
    local tween = TweenService:Create(MainStroke, tweenInfo, {Color = Color3.fromRGB(100, 0, 0)})
    tween:Play()
end)

-- Dragging
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, 0)
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.BackgroundColor3 = Colors.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 8)
SidebarCorner.Parent = Sidebar

local SidebarFix = Instance.new("Frame")
SidebarFix.Size = UDim2.new(0, 10, 1, 0)
SidebarFix.Position = UDim2.new(1, -10, 0, 0)
SidebarFix.BackgroundColor3 = Colors.Sidebar
SidebarFix.BorderSizePixel = 0
SidebarFix.Parent = Sidebar

-- Logo Area
local LogoContainer = Instance.new("Frame")
LogoContainer.Size = UDim2.new(1, 0, 0, 120)
LogoContainer.BackgroundTransparency = 1
LogoContainer.Parent = Sidebar

local Logo = Instance.new("ImageLabel")
Logo.Image = LogoAsset
Logo.Size = UDim2.new(0, 80, 0, 80)
Logo.Position = UDim2.new(0.5, -40, 0, 10)
Logo.BackgroundColor3 = Colors.Background
Logo.BorderSizePixel = 0
Logo.Parent = LogoContainer

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0)
LogoCorner.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Colors.Accent
LogoStroke.Thickness = 2
LogoStroke.Parent = Logo

-- Logo Stroke Breathing Animation
task.spawn(function()
    local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
    local tween = TweenService:Create(LogoStroke, tweenInfo, {Color = Color3.fromRGB(80, 0, 0)})
    tween:Play()
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "Djn TEAM"
TitleLabel.Size = UDim2.new(1, 0, 0, 20)
TitleLabel.Position = UDim2.new(0, 0, 0, 95)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextColor3 = Colors.Accent
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.Parent = LogoContainer

-- Sidebar Buttons Container (ScrollingFrame)
local SidebarButtons = Instance.new("ScrollingFrame")
SidebarButtons.Name = "SidebarButtons"
SidebarButtons.Size = UDim2.new(1, 0, 1, -120)
SidebarButtons.Position = UDim2.new(0, 0, 0, 120)
SidebarButtons.BackgroundTransparency = 1
SidebarButtons.ScrollBarThickness = 2
SidebarButtons.ScrollBarImageColor3 = Colors.Accent
SidebarButtons.ScrollBarImageTransparency = 0.3
SidebarButtons.CanvasSize = UDim2.new(0, 0, 0, 0)
SidebarButtons.AutomaticCanvasSize = Enum.AutomaticSize.Y
SidebarButtons.ScrollingDirection = Enum.ScrollingDirection.Y
SidebarButtons.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 3) -- Reduced padding from 5 to 3
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.Parent = SidebarButtons

-- Update canvas size when layout changes
SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    local contentSize = SidebarLayout.AbsoluteContentSize
    SidebarButtons.CanvasSize = UDim2.new(0, 0, 0, contentSize.Y + 10) -- Add 10px padding at bottom
end)

-- Content Area
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -170, 1, -20)
Content.Position = UDim2.new(0, 170, 0, 10)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Open Button (Small icon to reopen menu)
local OpenBtn = Instance.new("ImageButton")
OpenBtn.Name = "OpenButton"
OpenBtn.Size = UDim2.new(0, 50, 0, 50)
OpenBtn.Position = UDim2.new(0, 10, 0.5, -25) -- Left side of screen
OpenBtn.BackgroundColor3 = Colors.Background
OpenBtn.Image = LogoAsset
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

local OpenBtnCorner = Instance.new("UICorner")
OpenBtnCorner.CornerRadius = UDim.new(1, 0)
OpenBtnCorner.Parent = OpenBtn

local OpenBtnStroke = Instance.new("UIStroke")
OpenBtnStroke.Color = Colors.Accent
OpenBtnStroke.Thickness = 2
OpenBtnStroke.Parent = OpenBtn

OpenBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    OpenBtn.Visible = false
end)

-- Control Buttons Container (Floating Above)
local ControlContainer = Instance.new("Frame")
ControlContainer.Size = UDim2.new(0, 40, 0, 30)
ControlContainer.Position = UDim2.new(1, -45, 0, -35) -- Floating above top-right (Adjusted for single button)
ControlContainer.BackgroundColor3 = Colors.Sidebar
ControlContainer.Parent = MainFrame

local ControlCorner = Instance.new("UICorner")
ControlCorner.CornerRadius = UDim.new(0, 6)
ControlCorner.Parent = ControlContainer

local ControlStroke = Instance.new("UIStroke")
ControlStroke.Color = Colors.Accent
ControlStroke.Thickness = 1.5
ControlStroke.Parent = ControlContainer

-- Hide Button (-)
local HideBtn = Instance.new("TextButton")
HideBtn.Text = "-"
HideBtn.Size = UDim2.new(1, 0, 1, 0)
HideBtn.Position = UDim2.new(0, 0, 0, 0)
HideBtn.BackgroundTransparency = 1
HideBtn.TextColor3 = Colors.Accent
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 24
HideBtn.Parent = ControlContainer

HideBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenBtn.Visible = true
end)

-- Sky Changer Function
local function setSkyAll(id, clockTime, brightness, atmosphereDensity, atmosphereOffset, fogColor, fogStart, fogEnd, starCount, ambientColor)
    pcall(function()
        -- Clean up old skies
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Sky") or v:IsA("Atmosphere") then
                v:Destroy()
            end
        end
        
        -- Create new sky if ID is provided
        if id and id ~= "" then
            local sky = Instance.new("Sky", Lighting)
            sky.SkyboxBk = id
            sky.SkyboxDn = id
            sky.SkyboxFt = id
            sky.SkyboxLf = id
            sky.SkyboxRt = id
            sky.SkyboxUp = id
            sky.SunTextureId = ""
            sky.MoonTextureId = ""
        end
        
        -- Basic lighting settings
        Lighting.ClockTime = clockTime
        Lighting.Brightness = brightness
        
        -- Stars
        if starCount then
            Lighting.StarCount = starCount
        end
        
        -- Fog
        if fogColor then
            Lighting.FogColor = fogColor
            Lighting.FogStart = fogStart
            Lighting.FogEnd = fogEnd
        else
            Lighting.FogColor = Color3.fromRGB(192, 192, 192)
            Lighting.FogStart = 0
            Lighting.FogEnd = 100000
        end
        
        -- Ambient colors
        if ambientColor then
            Lighting.Ambient = ambientColor
            Lighting.OutdoorAmbient = ambientColor
        else
            Lighting.Ambient = Color3.fromRGB(0, 0, 0)
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        end
        
        -- Atmosphere
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if not atm then atm = Instance.new("Atmosphere", Lighting) end
        atm.Density = atmosphereDensity
        atm.Offset = atmosphereOffset
        
        -- Shadows based on time
        if clockTime >= 18 or clockTime <= 6 then
            Lighting.GlobalShadows = false
        else
            Lighting.GlobalShadows = true
        end
    end)
end


-- Component System
local tabs = {}

local function CreateTab(name)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Name = name
    TabBtn.Text = name
    TabBtn.Size = UDim2.new(0.9, 0, 0, 35) -- Reduced height from 40 to 35
    TabBtn.BackgroundColor3 = Colors.Content
    TabBtn.BackgroundTransparency = 1
    TabBtn.TextColor3 = Colors.TextDim
    TabBtn.Font = Enum.Font.GothamBold -- Bolder font
    TabBtn.TextSize = 15 -- Reduced text size from 16 to 15
    TabBtn.Parent = SidebarButtons
    
    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 6)
    TabCorner.Parent = TabBtn
    
    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 3, 0.6, 0)
    Indicator.Position = UDim2.new(0, 0, 0.2, 0)
    Indicator.BackgroundColor3 = Colors.Accent
    Indicator.Visible = false
    Indicator.Parent = TabBtn
    
    local TabFrame = Instance.new("ScrollingFrame")
    TabFrame.Size = UDim2.new(1, 0, 1, 0)
    TabFrame.BackgroundTransparency = 1
    TabFrame.ScrollBarThickness = 2
    TabFrame.ScrollBarImageColor3 = Colors.Accent
    TabFrame.Visible = false
    TabFrame.Parent = Content
    
    local TabList = Instance.new("UIListLayout")
    TabList.Padding = UDim.new(0, 8)
    TabList.SortOrder = Enum.SortOrder.LayoutOrder
    TabList.Parent = TabFrame

    TabBtn.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.Frame.Visible = false
            t.Btn.TextColor3 = Colors.TextDim
            t.Indicator.Visible = false
            t.Btn.BackgroundTransparency = 1
        end
        TabFrame.Visible = true
        TabBtn.TextColor3 = Colors.Accent
        Indicator.Visible = true
        TabBtn.BackgroundTransparency = 0.9
        TabBtn.BackgroundColor3 = Colors.Accent
    end)
    
    table.insert(tabs, {Btn = TabBtn, Frame = TabFrame, Indicator = Indicator})
    return TabFrame
end

local function CreateToggle(parent, text, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 40)
    Frame.BackgroundColor3 = Colors.Content
    Frame.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Colors.Accent
    Stroke.Transparency = 0.9
    Stroke.Parent = Frame
    
    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Colors.Text
    Label.Font = Enum.Font.GothamBold -- Bolder font
    Label.TextSize = 16 -- Increased text size
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    
    local Switch = Instance.new("TextButton")
    Switch.Text = ""
    Switch.Size = UDim2.new(0, 40, 0, 20)
    Switch.Position = UDim2.new(1, -50, 0.5, -10)
    Switch.BackgroundColor3 = Colors.Background
    Switch.Parent = Frame
    
    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = Switch
    
    local SwitchStroke = Instance.new("UIStroke")
    SwitchStroke.Color = Colors.Accent
    SwitchStroke.Thickness = 1
    SwitchStroke.Parent = Switch
    
    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 2, 0.5, -8)
    Circle.BackgroundColor3 = Colors.Accent
    Circle.Parent = Switch
    
    local CircleCorner = Instance.new("UICorner")
    CircleCorner.CornerRadius = UDim.new(1, 0)
    CircleCorner.Parent = Circle
    
    local toggled = false
    Switch.MouseButton1Click:Connect(function()
        toggled = not toggled
        if toggled then
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(1, -18, 0.5, -8)}):Play()
            TweenService:Create(Switch, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Accent}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Background}):Play()
        else
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0.5, -8)}):Play()
            TweenService:Create(Switch, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Background}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Accent}):Play()
        end
        callback(toggled)
    end)
end

local function CreateSlider(parent, text, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 50)
    Frame.BackgroundColor3 = Colors.Content
    Frame.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Colors.Accent
    Stroke.Transparency = 0.9
    Stroke.Parent = Frame
    
    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(1, -20, 0, 20)
    Label.Position = UDim2.new(0, 10, 0, 5)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Colors.Text
    Label.Font = Enum.Font.GothamBold -- Bolder font
    Label.TextSize = 16 -- Increased text size
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Text = tostring(default)
    ValueLabel.Size = UDim2.new(0, 40, 0, 20)
    ValueLabel.Position = UDim2.new(1, -50, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.TextColor3 = Colors.Accent
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextSize = 14
    ValueLabel.Parent = Frame
    
    local SliderBg = Instance.new("TextButton")
    SliderBg.Text = ""
    SliderBg.Size = UDim2.new(1, -20, 0, 6)
    SliderBg.Position = UDim2.new(0, 10, 0, 35)
    SliderBg.BackgroundColor3 = Colors.Background
    SliderBg.AutoButtonColor = false
    SliderBg.Parent = Frame
    
    local SliderCorner = Instance.new("UICorner")
    SliderCorner.CornerRadius = UDim.new(1, 0)
    SliderCorner.Parent = SliderBg
    
    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Colors.Accent
    Fill.Parent = SliderBg
    
    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = Fill
    
    local draggingSlider = false
    local function Update(input)
        local pos = math.clamp((input.Position.X - SliderBg.AbsolutePosition.X) / SliderBg.AbsoluteSize.X, 0, 1)
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        local val = math.floor(min + ((max - min) * pos))
        ValueLabel.Text = tostring(val)
        callback(val)
    end
    
    SliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = true; Update(input) end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = false end
    end)
    return Frame
end

local function CreateButton(parent, text, callback)
    local Button = Instance.new("TextButton")
    Button.Text = text
    Button.Size = UDim2.new(1, -10, 0, 40)
    Button.BackgroundColor3 = Colors.Content
    Button.TextColor3 = Colors.Text
    Button.Font = Enum.Font.GothamBold -- Bolder font
    Button.TextSize = 16 -- Increased text size
    Button.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Button
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Colors.Accent
    Stroke.Transparency = 0.5
    Stroke.Parent = Button
    
    Button.MouseEnter:Connect(function()
        TweenService:Create(Stroke, TweenInfo.new(0.2), {Transparency = 0}):Play()
        TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30,30,30)}):Play()
    end)
    
    Button.MouseLeave:Connect(function()
        TweenService:Create(Stroke, TweenInfo.new(0.2), {Transparency = 0.5}):Play()
        TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Content}):Play()
    end)
    
    Button.MouseButton1Click:Connect(function()
        -- Pulse effect
        local pulse = Stroke:Clone()
        pulse.Transparency = 0.2
        pulse.Parent = Button
        TweenService:Create(pulse, TweenInfo.new(0.5), {Transparency = 1, Thickness = 4}):Play()
        task.delay(0.5, function() pulse:Destroy() end)
        callback()
    end)
end

local function CreateDropdown(parent, text, options, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 40)
    Frame.BackgroundColor3 = Colors.Content
    Frame.Parent = parent
    Frame.ClipsDescendants = true -- Important for collapse
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Colors.Accent
    Stroke.Transparency = 0.9
    Stroke.Parent = Frame
    
    -- Header Elements
    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(0.5, 0, 0, 40)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Colors.Text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 16
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    
    local SelectedLabel = Instance.new("TextLabel")
    SelectedLabel.Text = "اختر..."
    SelectedLabel.Size = UDim2.new(0.4, 0, 0, 40)
    SelectedLabel.Position = UDim2.new(0.5, -35, 0, 0)
    SelectedLabel.BackgroundTransparency = 1
    SelectedLabel.TextColor3 = Colors.Accent
    SelectedLabel.Font = Enum.Font.Gotham
    SelectedLabel.TextSize = 14
    SelectedLabel.TextXAlignment = Enum.TextXAlignment.Right
    SelectedLabel.Parent = Frame
    
    local Arrow = Instance.new("TextLabel")
    Arrow.Text = "v"
    Arrow.Size = UDim2.new(0, 30, 0, 40)
    Arrow.Position = UDim2.new(1, -30, 0, 0)
    Arrow.BackgroundTransparency = 1
    Arrow.TextColor3 = Colors.TextDim
    Arrow.Font = Enum.Font.GothamBold
    Arrow.TextSize = 14
    Arrow.Parent = Frame
    
    local TriggerBtn = Instance.new("TextButton")
    TriggerBtn.Size = UDim2.new(1, 0, 0, 40)
    TriggerBtn.BackgroundTransparency = 1
    TriggerBtn.Text = ""
    TriggerBtn.Parent = Frame
    
    -- Options Container
    local OptionContainer = Instance.new("Frame")
    OptionContainer.Name = "OptionContainer"
    OptionContainer.Size = UDim2.new(1, 0, 0, 0) -- Height will be automatic via content? No, controlled by Tween
    OptionContainer.Position = UDim2.new(0, 0, 0, 40)
    OptionContainer.BackgroundTransparency = 1
    OptionContainer.Parent = Frame
    
    local OptionList = Instance.new("UIListLayout")
    OptionList.Padding = UDim.new(0, 5)
    OptionList.SortOrder = Enum.SortOrder.LayoutOrder
    OptionList.Parent = OptionContainer
    
    local ListPadding = Instance.new("UIPadding")
    ListPadding.PaddingTop = UDim.new(0, 5)
    ListPadding.PaddingLeft = UDim.new(0, 10)
    ListPadding.Parent = OptionContainer
    
    local isOpen = false
    local itemCount = 0
    
    local function RefreshOptions()
        -- Clear old options
        for _, v in pairs(OptionContainer:GetChildren()) do
            if v:IsA("TextButton") then v:Destroy() end
        end
        
        -- Resolve options
        local currentOptions = options
        if type(options) == "function" then
            currentOptions = options()
        end
        
        itemCount = #currentOptions
        print("Djn MM2: Dropdown refreshing with " .. tostring(itemCount) .. " items.")
        
        -- Add new options
        for _, opt in pairs(currentOptions) do
            local OptBtn = Instance.new("TextButton")
            OptBtn.Text = opt
            OptBtn.Size = UDim2.new(1, -20, 0, 30)
            OptBtn.BackgroundColor3 = Colors.Sidebar
            OptBtn.TextColor3 = Colors.TextDim
            OptBtn.Font = Enum.Font.Gotham
            OptBtn.TextSize = 14
            OptBtn.Parent = OptionContainer
            
            local OptCorner = Instance.new("UICorner")
            OptCorner.CornerRadius = UDim.new(0, 4)
            OptCorner.Parent = OptBtn
            
            OptBtn.MouseButton1Click:Connect(function()
                SelectedLabel.Text = opt
                isOpen = false
                Frame:TweenSize(UDim2.new(1, -10, 0, 40), "Out", "Quad", 0.2, true)
                Arrow.Text = "v"
                callback(opt)
            end)
        end
    end
    
    TriggerBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        if isOpen then
            RefreshOptions()
            local height = 50 + (itemCount * 35)
            Frame:TweenSize(UDim2.new(1, -10, 0, height), "Out", "Quad", 0.2, true)
            OptionContainer.Size = UDim2.new(1, 0, 0, itemCount * 35 + 10)
            Arrow.Text = "^"
        else
            Frame:TweenSize(UDim2.new(1, -10, 0, 40), "Out", "Quad", 0.2, true)
            Arrow.Text = "v"
        end
    end)
    
    return {
        Refresh = function(newOptions)
            options = newOptions
            if isOpen then RefreshOptions() end
        end
    }
end

-- Tabs
local MainTab = CreateTab("الرئيسية (Main)")
local VisualsTab = CreateTab("Visuals (بصريات)")
local WorldTab = CreateTab("تعديل العالم")
local PlayerTab = CreateTab("Player (اللاعب)")
local AutoTab = nil -- Removed
local CombatTab = CreateTab("Combat (قتال)")
local TeleportTab = CreateTab("الانتقال (Teleport)")

tabs[1].Frame.Visible = true
tabs[1].Btn.TextColor3 = Colors.Accent
tabs[1].Indicator.Visible = true
tabs[1].Btn.BackgroundTransparency = 0.9
tabs[1].Btn.BackgroundColor3 = Colors.Accent

-- ==================== FEATURES & LOGIC ====================

-- LOGIC FUNCTIONS
local function GetRole(plr)
    local isM, isS = false, false
    local function check(loc)
        for _, v in pairs(loc:GetChildren()) do
            if v:IsA("Tool") then
                if v.Name == "Knife" or v.Name:lower():find("knife") then isM = true end
                if v.Name == "Gun" or v.Name:lower():find("gun") or v.Name:lower():find("revolver") then isS = true end
            end
        end
    end
    if plr.Backpack then check(plr.Backpack) end
    if plr.Character then check(plr.Character) end
    return isM, isS
end

-- AutoShootMurderer removed

local function Highlight(obj, color)
    if not obj then return end
    local hl = obj:FindFirstChild("DjnHighlight")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "DjnHighlight"
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee = obj
        hl.Parent = obj
    end
    hl.FillColor = color
    hl.OutlineColor = Color3.new(1,1,1)
end

-- ==================== TELEPORT FUNCTIONS ====================

local function SafeTeleport(targetPart)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    if not targetPart then return end
    
    -- Teleport 5 studs above to avoid getting stuck
    LocalPlayer.Character.HumanoidRootPart.CFrame = targetPart.CFrame * CFrame.new(0, 5, 0)
end

-- Teleport functions removed

local function GetPlayerList()
    local list = {}
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(list, plr.DisplayName) -- Or plr.Name if preferred
        end
    end
    return list
end

local function TeleportToPlayer(targetName)
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.DisplayName == targetName or plr.Name == targetName then
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                SafeTeleport(plr.Character.HumanoidRootPart)
                print("Djn MM2: Teleported to " .. targetName)
            else
                print("Djn MM2: Target is dead or has no character.")
            end
            return
        end
    end
    print("Djn MM2: Player not found!")
end

-- Expose functions globally if needed for external UI binding
-- Removed exports
getgenv().TeleportToPlayer = TeleportToPlayer
getgenv().GetPlayerList = GetPlayerList

local function IsVisible(targetPart, ignoreList)
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = ignoreList
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.IgnoreWater = true
    
    local result = Workspace:Raycast(origin, direction, raycastParams)
    return not result or result.Instance:IsDescendantOf(targetPart.Parent)
end

-- 0. MAIN MENU
local ProfileContainer = Instance.new("Frame")
ProfileContainer.Size = UDim2.new(1, -10, 0, 100)
ProfileContainer.Position = UDim2.new(0, 5, 0, 0)
ProfileContainer.BackgroundColor3 = Colors.Content
ProfileContainer.Parent = MainTab

local ProfileCorner = Instance.new("UICorner")
ProfileCorner.CornerRadius = UDim.new(0, 8)
ProfileCorner.Parent = ProfileContainer

local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = Colors.Accent
ProfileStroke.Transparency = 0.8
ProfileStroke.Parent = ProfileContainer

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 80, 0, 80)
Avatar.Position = UDim2.new(0, 10, 0, 10)
Avatar.BackgroundColor3 = Colors.Background
Avatar.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
Avatar.Parent = ProfileContainer

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Colors.Accent
AvatarStroke.Thickness = 2
AvatarStroke.Parent = Avatar

local Username = Instance.new("TextLabel")
Username.Text = LocalPlayer.Name
Username.Size = UDim2.new(0, 200, 0, 30)
Username.Position = UDim2.new(0, 100, 0, 15)
Username.BackgroundTransparency = 1
Username.TextColor3 = Colors.Accent
Username.Font = Enum.Font.GothamBold
Username.TextSize = 24 -- Increased size
Username.TextXAlignment = Enum.TextXAlignment.Left
Username.Parent = ProfileContainer

local DisplayName = Instance.new("TextLabel")
DisplayName.Text = "@" .. LocalPlayer.DisplayName
DisplayName.Size = UDim2.new(0, 200, 0, 20)
DisplayName.Position = UDim2.new(0, 100, 0, 45)
DisplayName.BackgroundTransparency = 1
DisplayName.TextColor3 = Colors.TextDim
DisplayName.Font = Enum.Font.Gotham
DisplayName.TextSize = 18 -- Increased size
DisplayName.TextXAlignment = Enum.TextXAlignment.Left
DisplayName.Parent = ProfileContainer

-- Disclaimer/Footer
local Footer = Instance.new("Frame")
Footer.Size = UDim2.new(1, -10, 0, 120) -- Increased height slightly
Footer.Position = UDim2.new(0, 5, 0, 110) -- Below Profile
Footer.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Footer.Parent = MainTab

local FooterCorner = Instance.new("UICorner")
FooterCorner.CornerRadius = UDim.new(0, 0)
FooterCorner.Parent = Footer

local FooterStroke = Instance.new("UIStroke")
FooterStroke.Color = Colors.Accent
FooterStroke.Thickness = 2
FooterStroke.Parent = Footer

local DisclaimerTitle = Instance.new("TextLabel")
DisclaimerTitle.Text = "جميع الحقوق محفوظة لسيرفر Djn"
DisclaimerTitle.Size = UDim2.new(1, 0, 0, 40)
DisclaimerTitle.Position = UDim2.new(0, 0, 0, 10)
DisclaimerTitle.BackgroundTransparency = 1
DisclaimerTitle.TextColor3 = Colors.Accent
DisclaimerTitle.Font = Enum.Font.GothamBold
DisclaimerTitle.TextSize = 22 -- Large Title
DisclaimerTitle.Parent = Footer

local DisclaimerBody = Instance.new("TextLabel")
DisclaimerBody.Text = "المطورين غير مسؤولين عن سوء الاستخدام.\nنتمنى ان يعجبك السكربت."
DisclaimerBody.Size = UDim2.new(1, 0, 0, 60)
DisclaimerBody.Position = UDim2.new(0, 0, 0, 50)
DisclaimerBody.BackgroundTransparency = 1
DisclaimerBody.TextColor3 = Colors.Accent
DisclaimerBody.Font = Enum.Font.Gotham
DisclaimerBody.TextSize = 16 -- Medium Body
DisclaimerBody.TextWrapped = true
DisclaimerBody.Parent = Footer

local DiscordContainer = Instance.new("Frame")
DiscordContainer.Size = UDim2.new(1, -10, 0, 140)
DiscordContainer.Position = UDim2.new(0, 5, 0, 240)
DiscordContainer.BackgroundTransparency = 1
DiscordContainer.Parent = MainTab

local InviteLabel = Instance.new("TextLabel")
InviteLabel.Text = "لمزيد من السكربتات حياك الله في سيرفرنا الديسكورد"
InviteLabel.Size = UDim2.new(1, -10, 0, 40)
InviteLabel.Position = UDim2.new(0, 5, 0, 0)
InviteLabel.BackgroundTransparency = 1
InviteLabel.TextColor3 = Colors.Text
InviteLabel.Font = Enum.Font.GothamBold
InviteLabel.TextSize = 22
InviteLabel.TextXAlignment = Enum.TextXAlignment.Center
InviteLabel.Parent = DiscordContainer

local JoinBtn = Instance.new("TextButton")
JoinBtn.Text = "انضمام لسيرفر الديسكورد"
JoinBtn.Size = UDim2.new(0, 260, 0, 40)
JoinBtn.Position = UDim2.new(0.5, -130, 0, 50)
JoinBtn.BackgroundColor3 = Colors.Accent
JoinBtn.TextColor3 = Colors.Text
JoinBtn.Font = Enum.Font.GothamBold
JoinBtn.TextSize = 18
JoinBtn.Parent = DiscordContainer

local JoinCorner = Instance.new("UICorner")
JoinCorner.CornerRadius = UDim.new(0, 8)
JoinCorner.Parent = JoinBtn

local JoinStroke = Instance.new("UIStroke")
JoinStroke.Color = Colors.Accent
JoinStroke.Thickness = 2
JoinStroke.Transparency = 0.3
JoinStroke.Parent = JoinBtn

local InviteNote = Instance.new("TextLabel")
InviteNote.Text = ""
InviteNote.Size = UDim2.new(1, -10, 0, 20)
InviteNote.Position = UDim2.new(0, 5, 0, 95)
InviteNote.BackgroundTransparency = 1
InviteNote.TextColor3 = Colors.Text
InviteNote.Font = Enum.Font.Gotham
InviteNote.TextSize = 14
InviteNote.TextXAlignment = Enum.TextXAlignment.Center
InviteNote.Visible = false
InviteNote.Parent = DiscordContainer

JoinBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(" https://discord.gg/k246SVuSVU ")
    end
    InviteNote.Text = "تم نسخ رابط السيرفر، الصقه في المتصفح"
    InviteNote.Visible = true
    InviteNote.TextTransparency = 1
    TweenService:Create(InviteNote, TweenInfo.new(0.2), {TextTransparency = 0}):Play()
    task.delay(2, function()
        TweenService:Create(InviteNote, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        task.delay(0.4, function()
            InviteNote.Visible = false
            InviteNote.TextTransparency = 0
        end)
    end)
end)

-- 1. VISUALS
CreateToggle(VisualsTab, "كشف اللاعبين (ESP)", function(v) Config.Visuals.ESP = v end)

CreateButton(WorldTab, "🌍 الكواكب (نهار مشرق)", function()
    setSkyAll("rbxassetid://159454299",
        14,
        3,
        0.2,
        0,
        Color3.fromRGB(180, 200, 255),
        200,
        1000,
        2000,
        Color3.fromRGB(120, 140, 200)
    )
end)

CreateButton(WorldTab, "🕳️ الثقب الأسود (ليل)", function()
    setSkyAll("rbxassetid://6071575298",
        0,
        0.4,
        0.9,
        0.6,
        Color3.fromRGB(5, 0, 15),
        0,
        250,
        5000,
        Color3.fromRGB(10, 5, 30)
    )
end)

CreateButton(WorldTab, "🌌 المجرة (غروب)", function()
    setSkyAll("rbxassetid://570188240",
        18,
        1.5,
        0.6,
        0.3,
        Color3.fromRGB(150, 50, 100),
        50,
        600,
        8000,
        Color3.fromRGB(100, 40, 80)
    )
end)

CreateButton(WorldTab, "🐉 التنين الأحمر (فجر)", function()
    setSkyAll("rbxassetid://263539132",
        6,
        2,
        0.5,
        0.2,
        Color3.fromRGB(200, 80, 40),
        0,
        400,
        3000,
        Color3.fromRGB(180, 70, 50)
    )
end)

CreateButton(WorldTab, "🌃 ليل صافي (بدون صور)", function()
    setSkyAll("",
        0,
        0.3,
        0.05,
        0,
        Color3.fromRGB(10, 15, 40),
        0,
        1500,
        12000,
        Color3.fromRGB(15, 20, 50)
    )
    pcall(function()
        Lighting.StarCount = 12000
    end)
end)

CreateButton(WorldTab, "🌅 غروب حار (بدون صور)", function()
    setSkyAll("",
        19,
        1.8,
        0.7,
        0.4,
        Color3.fromRGB(200, 60, 20),
        0,
        700,
        4000,
        Color3.fromRGB(180, 50, 30)
    )
    pcall(function()
        Lighting.ColorShift_Bottom = Color3.fromRGB(220, 80, 40)
        Lighting.ColorShift_Top = Color3.fromRGB(140, 40, 90)
    end)
end)

CreateButton(WorldTab, "🌫️ جو ضبابي غامض", function()
    setSkyAll("",
        10,
        1.2,
        0.85,
        0.5,
        Color3.fromRGB(100, 100, 100),
        0,
        300,
        1000,
        Color3.fromRGB(80, 80, 80)
    )
end)

CreateButton(WorldTab, "🔄 إعادة التعيين إلى الإفتراضي", function()
    pcall(function()
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Sky") or v:IsA("Atmosphere") then
                v:Destroy()
            end
        end
        Lighting.ClockTime = 14
        Lighting.Brightness = 2
        Lighting.FogColor = Color3.fromRGB(255, 255, 255)
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
        Lighting.Ambient = Color3.fromRGB(0, 0, 0)
        Lighting.OutdoorAmbient = Color3.fromRGB(0, 0, 0)
        Lighting.StarCount = 3000
        Lighting.GlobalShadows = true
        Lighting.ColorShift_Bottom = Color3.new(0, 0, 0)
        Lighting.ColorShift_Top = Color3.new(0, 0, 0)
    end)
end)

-- 2. PLAYER
CreateSlider(PlayerTab, "السرعة (WalkSpeed)", 16, 200, 16, function(v) Config.Player.WalkSpeed = v end)
CreateSlider(PlayerTab, "القفز (JumpPower)", 50, 200, 50, function(v) Config.Player.JumpPower = v end)
CreateToggle(PlayerTab, "طيران (Fly)", function(v) 
    Config.Player.Fly = v 
    if not v and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local bv = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("DjnFly")
        if bv then bv:Destroy() end
    end
end)
CreateToggle(PlayerTab, "اختراق الجدران (Noclip)", function(v) Config.Player.Noclip = v end)

-- 3. AUTOMATION
-- Automation Section Removed

-- 4. COMBAT
CreateToggle(CombatTab, "ايم بوت على الجميع", function(v) Config.Combat.AimbotOnAll = v end)
CreateSlider(CombatTab, "مجال الايم (FOV)", 30, 360, 100, function(v) Config.Combat.FOV = v end)
CreateSlider(CombatTab, "نعومة الايم (Smoothness)", 1, 10, 1, function(v) Config.Combat.Smoothness = v end)

-- TELEPORT TAB
-- Teleport Buttons Modified

local selectedPlayerForTP = ""
local PlayerDropdown = CreateDropdown(TeleportTab, "اختر لاعباً (Select Player)", GetPlayerList, function(val)
    selectedPlayerForTP = val
end)

CreateButton(TeleportTab, "انتقال للاعب المحدد (Teleport)", function()
    if selectedPlayerForTP ~= "" and TeleportToPlayer then
        TeleportToPlayer(selectedPlayerForTP)
    else
        print("Djn MM2: No player selected!")
    end
end)

CreateButton(TeleportTab, "تحديث القائمة (Refresh)", function()
    if PlayerDropdown and GetPlayerList then
        PlayerDropdown.Refresh(GetPlayerList())
    end
end)

-- Auto-Refresh Player List
Players.PlayerAdded:Connect(function()
    if PlayerDropdown and GetPlayerList then
        PlayerDropdown.Refresh(GetPlayerList())
    end
end)

Players.PlayerRemoving:Connect(function()
    if PlayerDropdown and GetPlayerList then
        PlayerDropdown.Refresh(GetPlayerList())
    end
end)

-- Removed duplicate functions

-- FOV Circle Visualization
if getgenv().DjnFOVCircle then getgenv().DjnFOVCircle:Remove() end
local FOVCircle = Drawing.new("Circle")
getgenv().DjnFOVCircle = FOVCircle
FOVCircle.Visible = false
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 64
FOVCircle.Color = Color3.new(1, 1, 1)
FOVCircle.Filled = false
FOVCircle.Transparency = 1

-- GAME LOOP
RunService.RenderStepped:Connect(function()
    -- ESP & Aimbot Variables
    local closestM = nil
    local distM = math.huge
    
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            local isM, isS = GetRole(plr)
            local hrp = plr.Character.HumanoidRootPart
            
            -- ESP
            if Config.Visuals.ESP then
                 if isM then Highlight(plr.Character, Colors.MurdererESP)
                 elseif isS then Highlight(plr.Character, Colors.SheriffESP)
                 else Highlight(plr.Character, Colors.InnocentESP)
                 end
            else
                if plr.Character:FindFirstChild("DjnHighlight") then plr.Character.DjnHighlight:Destroy() end
            end
            
            -- Aimbot Logic
            local vector, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                local dist = (Vector2.new(vector.X, vector.Y) - mousePos).Magnitude
                if dist < Config.Combat.FOV * 2 then 
                    -- Wall Check
                    if IsVisible(hrp, {LocalPlayer.Character, plr.Character}) then
                        if Config.Combat.AimbotOnAll then
                            if dist < distM then distM = dist; closestM = hrp end
                        end
                    end
                end
            end
        end
    end
    
    -- Gun ESP handled by main loop? No, separate check.
    -- Removed as per request "Remove all Visual options" which included Gun ESP option? 
    -- User said "Remove all options in visuals and add new option Reveal Players". 
    -- So Gun ESP is removed.
    
    -- Aimbot Execution
    local aimTarget = nil
    
    if Config.Combat.AimbotOnAll then
        aimTarget = closestM
    end
    
    if aimTarget then
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, aimTarget.Position), 1/Config.Combat.Smoothness)
    end
    
    -- Update FOV Circle State
    if Config.Combat.AimbotOnAll then
        FOVCircle.Visible = true
        FOVCircle.Radius = Config.Combat.FOV * 2
        FOVCircle.Position = mousePos
        
        if aimTarget then
            FOVCircle.Color = Color3.new(1, 0, 0) -- Locked: Red
        else
            FOVCircle.Color = Color3.new(1, 1, 1) -- Default: White
        end
    else
        FOVCircle.Visible = false
    end
    
    -- Stats
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        if Config.Player.WalkSpeed ~= 16 then LocalPlayer.Character.Humanoid.WalkSpeed = Config.Player.WalkSpeed end
        if Config.Player.JumpPower ~= 50 then LocalPlayer.Character.Humanoid.JumpPower = Config.Player.JumpPower end
    end
    
    -- Fly
    if Config.Player.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local bv = hrp:FindFirstChild("DjnFly") or Instance.new("BodyVelocity", hrp)
        bv.Name = "DjnFly"
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        
        local camCF = Camera.CFrame
        local vel = Vector3.new()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0,1,0) end
        
        bv.Velocity = vel * 50
    end
    
    -- Noclip
    if Config.Player.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)
